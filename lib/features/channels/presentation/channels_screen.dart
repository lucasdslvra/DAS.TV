import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_channel_row.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/channel.dart';
import 'channels_providers.dart';

/// Largeur maximale de la colonne des chaînes sur PC (maquette PC-05).
const double _desktopListMaxWidth = 460;

/// Écran Direct : chaînes groupées par `group-title` (US01 ; maquettes
/// PC-05 et MO-05).
///
/// Un chip « Toutes » puis un chip par groupe, dans l'ordre d'apparition
/// dans la playlist, « Sans groupe » en dernier. Recherche et favoris
/// arrivent avec US03, le programme en cours avec US04, la lecture et
/// l'aperçu PC avec US02.
class ChannelsScreen extends ConsumerStatefulWidget {
  const ChannelsScreen({super.key, required this.onAddSource});

  final VoidCallback onAddSource;

  @override
  ConsumerState<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends ConsumerState<ChannelsScreen> {
  ChannelFilter _filter = const AllChannels();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final groups = ref.watch(channelGroupsProvider).value ?? const [];

    // Groupe disparu (source désactivée, US11) : retour à « Toutes ».
    var filter = _filter;
    if (filter case GroupChannels(:final group) when !groups.contains(group)) {
      filter = const AllChannels();
    }
    final filters = <ChannelFilter>[
      const AllChannels(),
      for (final group in groups) GroupChannels(group),
    ];
    final chips = VChips(
      semanticLabel: l10n.channelsGroups,
      labels: [
        l10n.channelsAll,
        for (final group in groups) group ?? l10n.channelsUngrouped,
      ],
      selectedIndex: filters.indexOf(filter),
      onSelected: (index) => setState(() => _filter = filters[index]),
    );
    final addButton = VIconButton(
      icon: VIcons.plus,
      semanticLabel: l10n.actionAddSource,
      variant: VIconButtonVariant.solid,
      size: VIconButtonSize.small,
      onPressed: widget.onAddSource,
    );
    final list = _ChannelList(
      filter: filter,
      card: !mobile,
      onAddSource: widget.onAddSource,
    );

    if (mobile) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VMobileHeader(
              title: l10n.navLive,
              actions: [addButton],
              bottom: [chips],
            ),
            SizedBox(height: verre.space.s2),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: verre.space.s5),
                child: list,
              ),
            ),
          ],
        ),
      );
    }

    final count = ref.watch(channelCountProvider).value;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            verre.space.s12,
            verre.space.s10,
            verre.space.s12,
            0,
          ),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _desktopListMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(l10n.navLive, style: verre.text.title2),
                        ),
                      ),
                      if (count != null)
                        Text(
                          l10n.channelsCount(count),
                          style: verre.text.footnote.copyWith(
                            color: verre.colors.textTertiary,
                          ),
                        ),
                      SizedBox(width: verre.space.s3),
                      addButton,
                    ],
                  ),
                  SizedBox(height: verre.space.s4),
                  chips,
                  SizedBox(height: verre.space.s4),
                  Expanded(child: list),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Liste paresseuse des chaînes d'un filtre (`ListView.builder`, hauteur
/// de ligne fixée par un prototype : 10 000 lignes défilent sans mesure).
class _ChannelList extends ConsumerWidget {
  const _ChannelList({
    required this.filter,
    required this.card,
    required this.onAddSource,
  });

  final ChannelFilter filter;
  final bool card;
  final VoidCallback onAddSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final channels = ref.watch(channelsProvider(filter)).value;
    if (channels == null) return const SizedBox.shrink();
    if (channels.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.channelsEmpty,
              textAlign: TextAlign.center,
              style: verre.text.body.copyWith(
                color: verre.colors.textSecondary,
              ),
            ),
            SizedBox(height: verre.space.s4),
            VButton(
              label: l10n.actionAddSource,
              icon: VIcons.plus,
              size: VButtonSize.small,
              onPressed: onAddSource,
            ),
          ],
        ),
      );
    }
    final logoImage = ref.watch(channelLogoImageProvider);

    VChannelRow row(Channel channel, {required bool last}) => VChannelRow(
      name: channel.name,
      card: card,
      showSeparator: !last,
      logo: VChannelLogo(name: channel.name, image: logoImage(channel.logo)),
    );

    return FocusTraversalGroup(
      child: ListView.builder(
        key: PageStorageKey(filter),
        padding: EdgeInsets.only(
          bottom: verre.space.s8 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: channels.length,
        // Sans image : le prototype ne sert qu'à mesurer la hauteur.
        prototypeItem: VChannelRow(
          name: channels.first.name,
          card: card,
          logo: VChannelLogo(name: channels.first.name),
        ),
        itemBuilder: (context, index) =>
            row(channels[index], last: index == channels.length - 1),
      ),
    );
  }
}
