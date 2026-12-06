import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_channel_row.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_search_field.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/name_normalizer.dart';
import '../../channels/domain/channel.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../player/presentation/live_player_controller.dart';
import '../../sources/presentation/sources_providers.dart';

/// Attente après la dernière frappe avant de lancer la recherche, comme
/// dans Direct (US03).
const Duration _searchDebounce = Duration(milliseconds: 150);

/// Largeur maximale du contenu (PC-13).
const double _desktopMaxWidth = 1200;

/// Largeur maximale du grand champ (PC-13).
const double _desktopFieldMaxWidth = 720;

/// Écart entre le champ et les résultats (PC-13).
const double _desktopSectionGap = 36;

/// Écran Recherche (US16) : un champ, puis les résultats par catégorie.
///
/// Au MVP seules les chaînes sont cherchables : pas d'onglets (chips Tout,
/// Chaînes, Programmes, Films, Séries de PC-13 et MO-13), une seule
/// section. Mêmes règles que la recherche de Direct (US03) : dès le 2e
/// caractère, sans tenir compte de la casse ni des accents, dans toutes les
/// sources actives. Quand plusieurs sources sont actives, chaque résultat
/// indique la sienne (RG2).
///
/// - PC (PC-13) : barre du haut, grand champ centré, résultats dessous.
/// - Mobile (MO-13) : champ et bouton Annuler, sans barre d'onglets.
///
/// Un résultat lance la chaîne en plein écran ; le zapping parcourt les
/// résultats.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    required this.onOpenPlayer,
    required this.onCancel,
    this.topBar,
  });

  /// Ouvre le lecteur plein écran ; se termine quand il se ferme.
  final Future<void> Function() onOpenPlayer;

  /// Bouton Annuler (mobile) : quitte la recherche.
  final VoidCallback onCancel;

  /// Barre de navigation PC, en tête de l'écran.
  final Widget? topBar;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _search = TextEditingController();
  Timer? _searchTimer;

  /// Recherche en cours, après l'attente de [_searchDebounce].
  String _query = '';

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    _searchTimer?.cancel();
    if (text.isEmpty) {
      setState(() => _query = '');
      return;
    }
    _searchTimer = Timer(_searchDebounce, () {
      if (mounted) setState(() => _query = text);
    });
  }

  /// Lance `channels[index]` en plein écran ; le zapping parcourt
  /// [channels], les résultats affichés.
  Future<void> _play(List<Channel> channels, int index) async {
    final player = ref.read(livePlayerProvider.notifier);
    final language = Localizations.localeOf(context).languageCode;
    unawaited(player.start(channels, index, appLanguage: language));
    await widget.onOpenPlayer();
    await player.close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final field = VSearchField(
      label: l10n.actionSearch,
      placeholder: l10n.channelsSearch,
      clearLabel: l10n.actionClearSearch,
      controller: _search,
      onChanged: _onSearchChanged,
      autofocus: true,
      size: mobile ? VSearchFieldSize.compact : VSearchFieldSize.large,
    );
    final results = _SearchResults(
      search: SearchChannels(_query),
      mobile: mobile,
      onPressed: _play,
    );

    if (mobile) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  verre.space.s5,
                  verre.space.s3,
                  verre.space.s5,
                  0,
                ),
                child: FocusTraversalGroup(
                  child: Row(
                    children: [
                      Expanded(child: field),
                      SizedBox(width: verre.space.s3),
                      VButton(
                        label: l10n.actionCancel,
                        variant: VButtonVariant.link,
                        onPressed: widget.onCancel,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: verre.space.s4),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: verre.space.s5),
                  child: results,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final topBar = widget.topBar;
    final body = SafeArea(
      top: topBar == null,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _desktopMaxWidth),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              verre.space.s12,
              verre.space.s12,
              verre.space.s12,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _desktopFieldMaxWidth,
                    ),
                    child: FocusTraversalGroup(child: field),
                  ),
                ),
                const SizedBox(height: _desktopSectionGap),
                Expanded(child: results),
              ],
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?topBar,
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Résultats d'une recherche : section « Chaînes » en liste paresseuse, ou
/// état vide. Rien sous le 2e caractère.
///
/// Pendant le chargement d'une nouvelle saisie, les résultats précédents
/// restent affichés : pas d'écran vide d'une image.
class _SearchResults extends ConsumerStatefulWidget {
  const _SearchResults({
    required this.search,
    required this.mobile,
    required this.onPressed,
  });

  final SearchChannels search;
  final bool mobile;

  /// Tap ou clic sur `channels[index]`, les résultats affichés.
  final void Function(List<Channel> channels, int index) onPressed;

  @override
  ConsumerState<_SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends ConsumerState<_SearchResults> {
  /// Derniers résultats reçus, avec leur recherche.
  (SearchChannels, List<Channel>)? _last;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final search = widget.search;
    // Source indiquée dès que plusieurs sources sont actives : la même
    // chaîne peut alors revenir deux fois (RG2). Lu dès l'ouverture, pour
    // être connu avant les premiers résultats.
    final showSource = (ref.watch(activeSourceCountProvider).value ?? 0) > 1;
    if (!search.isActive) {
      _last = null;
      return const SizedBox.shrink();
    }
    final loaded = ref.watch(channelsProvider(search)).value;
    if (loaded != null) _last = (search, loaded);
    final last = _last;
    if (last == null) return const SizedBox.shrink();
    final (shown, channels) = last;

    // Nombre de résultats annoncé aux lecteurs d'écran.
    final announce = Semantics(
      liveRegion: true,
      label: l10n.channelsSearchResults(channels.length),
      child: const SizedBox.shrink(),
    );
    if (channels.isEmpty) {
      return Stack(
        children: [
          announce,
          Positioned.fill(
            child: VEmptyState(
              icon: VIcons.search,
              title: l10n.channelsNoResultsTitle,
              text: l10n.channelsNoResultsText(shown.query.trim()),
            ),
          ),
        ],
      );
    }

    final logoImage = ref.watch(channelLogoImageProvider);
    final onPressed = widget.onPressed;

    VChannelRow row(int index) {
      final channel = channels[index];
      final match = findNormalizedMatch(channel.name, shown.query);
      return VChannelRow(
        name: channel.name,
        highlight: match == null
            ? null
            : TextRange(start: match.$1, end: match.$2),
        trailing: showSource ? channel.sourceName : null,
        showSeparator: index < channels.length - 1,
        logo: VChannelLogo(
          name: channel.name,
          image: logoImage(channel.logo),
          size: widget.mobile
              ? VChannelLogoSize.small
              : VChannelLogoSize.regular,
        ),
        onPressed: () => onPressed(channels, index),
      );
    }

    final heading = Semantics(
      header: true,
      child: Text(
        l10n.searchChannelsSection,
        style: widget.mobile ? verre.text.headline : verre.text.title3,
      ),
    );
    return Stack(
      children: [
        announce,
        Positioned.fill(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              SizedBox(height: verre.space.s2),
              Expanded(
                child: FocusTraversalGroup(
                  child: ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(
                      bottom:
                          verre.space.s8 + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: channels.length,
                    // Sans image : le prototype ne sert qu'à mesurer la
                    // hauteur.
                    prototypeItem: VChannelRow(
                      name: channels.first.name,
                      trailing: showSource ? channels.first.sourceName : null,
                      logo: VChannelLogo(
                        name: channels.first.name,
                        size: widget.mobile
                            ? VChannelLogoSize.small
                            : VChannelLogoSize.regular,
                      ),
                    ),
                    itemBuilder: (context, index) => row(index),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
