import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_channel_row.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_search_field.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/name_normalizer.dart';
import '../../channels/domain/channel.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../epg/domain/epg_repository.dart';
import '../../epg/presentation/channel_schedule_builder.dart';
import '../../epg/presentation/epg_providers.dart';
import '../../epg/presentation/programme_labels.dart';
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
/// Mêmes règles que la recherche de Direct (US03) : dès le 2e caractère,
/// sans tenir compte de la casse ni des accents, dans toutes les sources
/// actives. Quand plusieurs sources sont actives, chaque chaîne trouvée
/// indique la sienne (RG2).
///
/// Seuls les onglets disponibles s'affichent : sans guide des programmes,
/// pas de chips et une seule section, « Chaînes ». Avec un guide (US04),
/// chips Tout, Chaînes, Programmes ; la section « Programmes » liste les
/// programmes en cours (DIRECT) ou à venir dont le titre correspond, et les
/// chaînes trouvées montrent leur programme en cours. Films et Séries
/// viendront avec la v1.2.
///
/// - PC (PC-13) : barre du haut, grand champ centré, chips dessous ; sur
///   Tout, Programmes et Chaînes côte à côte.
/// - Mobile (MO-13) : champ et bouton Annuler, chips, sections empilées.
///
/// Une chaîne trouvée lance la lecture en plein écran ; le zapping
/// parcourt les chaînes trouvées. Un programme en cours lance sa chaîne,
/// le zapping parcourant les chaînes des programmes en cours trouvés ; un
/// programme à venir ouvre le Guide.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    required this.onOpenPlayer,
    required this.onCancel,
    required this.onOpenGuide,
    this.topBar,
  });

  /// Ouvre le lecteur plein écran ; se termine quand il se ferme.
  final Future<void> Function() onOpenPlayer;

  /// Bouton Annuler (mobile) : quitte la recherche.
  final VoidCallback onCancel;

  /// Guide des programmes : tap sur un programme à venir.
  final VoidCallback onOpenGuide;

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

  /// Chip sélectionnée, quand le guide les fait apparaître.
  SearchFilter _filter = SearchFilter.all;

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
    // Sans guide, ni chips ni programmes : la recherche porte sur les
    // chaînes seules (US16).
    final withGuide = ref.watch(hasGuideProvider).value ?? false;
    final filter = withGuide ? _filter : SearchFilter.channels;
    final chips = withGuide
        ? VChips(
            semanticLabel: l10n.actionSearch,
            labels: [
              l10n.searchFilterAll,
              l10n.searchFilterChannels,
              l10n.searchFilterProgrammes,
            ],
            selectedIndex: _filter.index,
            onSelected: (index) =>
                setState(() => _filter = SearchFilter.values[index]),
            // Mobile : les chips défilent jusqu'au bord de l'écran.
            padding: mobile
                ? EdgeInsets.symmetric(horizontal: verre.space.s5)
                : EdgeInsets.zero,
          )
        : null;
    final results = _SearchResults(
      search: SearchChannels(_query),
      filter: filter,
      withGuide: withGuide,
      mobile: mobile,
      onPressed: _play,
      onOpenGuide: widget.onOpenGuide,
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
              if (chips != null) ...[
                SizedBox(height: VerreMetrics.searchChipsGapMobile),
                chips,
              ],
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
                if (chips != null) ...[
                  SizedBox(height: verre.space.s4),
                  Center(child: chips),
                ],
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

/// Chips de la Recherche, dans l'ordre affiché (PC-13, MO-13).
enum SearchFilter { all, channels, programmes }

/// Résultats d'une recherche : sections « Programmes » et « Chaînes » en
/// listes paresseuses, selon [filter], ou état vide. Rien sous le 2e
/// caractère.
///
/// Pendant le chargement d'une nouvelle saisie, les résultats précédents
/// restent affichés : pas d'écran vide d'une image.
class _SearchResults extends ConsumerStatefulWidget {
  const _SearchResults({
    required this.search,
    required this.filter,
    required this.withGuide,
    required this.mobile,
    required this.onPressed,
    required this.onOpenGuide,
  });

  final SearchChannels search;
  final SearchFilter filter;

  /// Une source au moins a un guide : programme en cours sous les chaînes.
  final bool withGuide;
  final bool mobile;

  /// Tap ou clic sur `channels[index]`, la file de zapping.
  final void Function(List<Channel> channels, int index) onPressed;

  /// Tap sur un programme à venir.
  final VoidCallback onOpenGuide;

  @override
  ConsumerState<_SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends ConsumerState<_SearchResults> {
  /// Derniers résultats reçus, avec leur recherche.
  (SearchChannels, List<Channel>)? _last;
  (SearchChannels, List<ProgrammeMatch>)? _lastProgrammes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final search = widget.search;
    final mobile = widget.mobile;
    final filter = widget.filter;
    // Source indiquée dès que plusieurs sources sont actives : la même
    // chaîne peut alors revenir deux fois (RG2). Lu dès l'ouverture, pour
    // être connu avant les premiers résultats.
    final showSource = (ref.watch(activeSourceCountProvider).value ?? 0) > 1;
    if (!search.isActive) {
      _last = null;
      _lastProgrammes = null;
      return const SizedBox.shrink();
    }
    final showChannels = filter != SearchFilter.programmes;
    final showProgrammes = filter != SearchFilter.channels;
    if (showChannels) {
      final loaded = ref.watch(channelsProvider(search)).value;
      if (loaded != null) _last = (search, loaded);
    }
    if (showProgrammes) {
      final loaded = ref.watch(programmeSearchProvider(search.query)).value;
      if (loaded != null) _lastProgrammes = (search, loaded);
    }
    final last = _last;
    final lastProgrammes = _lastProgrammes;
    if ((showChannels && last == null) ||
        (showProgrammes && lastProgrammes == null)) {
      return const SizedBox.shrink();
    }
    final channels = showChannels ? last!.$2 : const <Channel>[];
    final programmes = showProgrammes
        ? lastProgrammes!.$2
        : const <ProgrammeMatch>[];
    final shown = (showChannels ? last! : lastProgrammes!).$1;
    final now = ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();

    // Nombre de résultats annoncé aux lecteurs d'écran.
    final announce = Semantics(
      liveRegion: true,
      label: l10n.channelsSearchResults(channels.length + programmes.length),
      child: const SizedBox.shrink(),
    );
    if (channels.isEmpty && programmes.isEmpty) {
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
    final logoSize = mobile ? VChannelLogoSize.small : VChannelLogoSize.regular;
    TextRange? highlight(String text) {
      final match = findNormalizedMatch(text, shown.query);
      return match == null ? null : TextRange(start: match.$1, end: match.$2);
    }

    VChannelRow channelRow(int index) {
      final channel = channels[index];
      return VChannelRow(
        name: channel.name,
        highlight: highlight(channel.name),
        trailing: showSource ? channel.sourceName : null,
        showSeparator: index < channels.length - 1,
        logo: VChannelLogo(
          name: channel.name,
          image: logoImage(channel.logo),
          size: logoSize,
        ),
        onPressed: () => onPressed(channels, index),
      );
    }

    // File de zapping d'un programme en cours : les chaînes des programmes
    // en cours trouvés, sans doublon.
    final liveChannels = <Channel>[];
    for (final match in programmes) {
      if (match.programme.isLiveAt(now) &&
          !liveChannels.any((c) => c.key == match.channel.key)) {
        liveChannels.add(match.channel);
      }
    }

    VChannelRow programmeRow(int index) {
      final ProgrammeMatch(:channel, :programme) = programmes[index];
      final live = programme.isLiveAt(now);
      final String subtitle;
      String? trailing;
      if (live) {
        subtitle = mobile
            ? '${channel.name} · '
                  '${l10n.programmeUntil(programmeTime(l10n, programme.end))}'
            : '${channel.name} · ${programmeRange(l10n, programme)}';
      } else if (mobile) {
        trailing = guideDayLabel(l10n, localDay(programme.start), now);
        subtitle = '${channel.name} · ${programmeTime(l10n, programme.start)}';
      } else {
        trailing = programmeWhen(l10n, programme, now);
        subtitle = [channel.name, ?programme.category].join(' · ');
      }
      return VChannelRow(
        name: programme.title,
        highlight: highlight(programme.title),
        badge: live
            ? VBadge(label: l10n.searchLiveBadge, tone: VBadgeTone.live)
            : null,
        trailing: trailing,
        subtitle: subtitle,
        progress: live && !mobile ? programme.progressAt(now) : null,
        showSeparator: index < programmes.length - 1,
        semanticLabel: l10n.searchProgrammeSemantics(
          programme.title,
          channel.name,
          live ? l10n.searchLiveBadge : programmeWhen(l10n, programme, now),
        ),
        logo: VChannelLogo(
          name: channel.name,
          image: logoImage(channel.logo),
          size: logoSize,
        ),
        onPressed: live
            ? () => onPressed(
                liveChannels,
                liveChannels.indexWhere((c) => c.key == channel.key),
              )
            : widget.onOpenGuide,
      );
    }

    Widget heading(String title) => SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(bottom: verre.space.s2),
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: mobile ? verre.text.headline : verre.text.title3,
          ),
        ),
      ),
    );

    final programmeSlivers = [
      heading(l10n.searchProgrammesSection),
      SliverList.builder(
        itemCount: programmes.length,
        itemBuilder: (context, index) => programmeRow(index),
      ),
    ];

    // Avec un guide, la ligne prend la hauteur d'une ligne avec programme
    // (et barre de progression sur PC), comme dans Direct.
    final prototype = VChannelRow(
      name: channels.isEmpty ? '' : channels.first.name,
      trailing: showSource && channels.isNotEmpty
          ? channels.first.sourceName
          : null,
      subtitle: widget.withGuide ? ' ' : null,
      progress: widget.withGuide && !mobile ? 0 : null,
      // Sans image : le prototype ne sert qu'à mesurer la hauteur.
      logo: VChannelLogo(
        name: channels.isEmpty ? '' : channels.first.name,
        size: logoSize,
      ),
    );
    final channelSlivers = [
      heading(l10n.searchChannelsSection),
      SliverPrototypeExtentList.builder(
        itemCount: channels.length,
        prototypeItem: prototype,
        itemBuilder: (context, index) {
          final row = channelRow(index);
          if (!widget.withGuide) return row;
          return ChannelScheduleBuilder(
            guideId: channels[index].guideId,
            builder: (context, schedule, now) {
              final programme = schedule.current;
              if (programme == null) return row;
              return VChannelRow(
                name: row.name,
                highlight: row.highlight,
                trailing: row.trailing,
                subtitle: programme.title,
                progress: mobile ? null : programme.progressAt(now),
                showSeparator: row.showSeparator,
                logo: row.logo,
                onPressed: row.onPressed,
              );
            },
          );
        },
      ),
    ];

    final bottom = verre.space.s8 + MediaQuery.paddingOf(context).bottom;
    Widget scroll(List<Widget> slivers) => FocusTraversalGroup(
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          ...slivers,
          SliverPadding(padding: EdgeInsets.only(bottom: bottom)),
        ],
      ),
    );

    final hasProgrammes = programmes.isNotEmpty;
    final hasChannels = channels.isNotEmpty;
    final Widget body;
    if (hasProgrammes && hasChannels && !mobile) {
      // PC, Tout : Programmes et Chaînes côte à côte (PC-13).
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: scroll(programmeSlivers)),
          const SizedBox(width: VerreMetrics.searchColumnGap),
          Expanded(child: scroll(channelSlivers)),
        ],
      );
    } else {
      body = scroll([
        if (hasProgrammes) ...programmeSlivers,
        if (hasProgrammes && hasChannels)
          const SliverToBoxAdapter(
            child: SizedBox(height: VerreMetrics.searchSectionGapMobile),
          ),
        if (hasChannels) ...channelSlivers,
      ]);
    }
    return Stack(
      children: [
        announce,
        Positioned.fill(child: body),
      ],
    );
  }
}
