import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/layout/v_tv_initial_focus.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_channel_row.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_media_card.dart';
import '../../../core/design/widgets/v_poster.dart';
import '../../../core/design/widgets/v_search_field.dart';
import '../../../core/design/widgets/v_tv_keyboard.dart';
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
import '../../vod/domain/series_repository.dart';
import '../../vod/presentation/movies_screen.dart';
import '../../vod/presentation/vod_providers.dart';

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
/// Seuls les onglets disponibles s'affichent : sans guide des programmes
/// ni films, pas de chips et une seule section, « Chaînes ». Avec un guide
/// (US04), chip Programmes ; la section « Programmes » liste les
/// programmes en cours (DIRECT) ou à venir dont le titre correspond, et les
/// chaînes trouvées montrent leur programme en cours. Avec des films
/// (US06), chip Films ; avec des séries (US07), chip Séries. La section
/// « Films et séries » montre leurs affiches ; une affiche ouvre la fiche
/// du film ou de la série.
///
/// - PC (PC-13) : barre du haut, grand champ centré, chips dessous ; sur
///   Tout, Programmes et Chaînes côte à côte.
/// - Mobile (MO-13) : champ et bouton Annuler, chips, sections empilées.
/// - TV (TV-13, T10) : ni barre ni chips. À gauche, la saisie (affichée,
///   pas de clavier système) et le clavier à l'écran ; à droite, une
///   rangée par section : Programmes et Chaînes en cartes 16:9 (logo de la
///   chaîne sans image), Films et séries en affiches.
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
    required this.onOpenMovie,
    required this.onOpenSeries,
    this.topBar,
  });

  /// Ouvre le lecteur plein écran ; se termine quand il se ferme.
  final Future<void> Function() onOpenPlayer;

  /// Bouton Annuler (mobile) : quitte la recherche.
  final VoidCallback onCancel;

  /// Guide des programmes : tap sur un programme à venir.
  final VoidCallback onOpenGuide;

  /// Fiche du film d'id donné.
  final ValueChanged<int> onOpenMovie;

  /// Fiche de la série d'id donné.
  final ValueChanged<int> onOpenSeries;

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
    if (FormFactor.of(context) == FormFactor.tv) return _buildTv(context);
    final field = VSearchField(
      label: l10n.actionSearch,
      placeholder: l10n.channelsSearch,
      clearLabel: l10n.actionClearSearch,
      controller: _search,
      onChanged: _onSearchChanged,
      autofocus: true,
      size: mobile ? VSearchFieldSize.compact : VSearchFieldSize.large,
    );
    // Sans guide ni films, ni chips ni programmes : la recherche porte sur
    // les chaînes seules (US16).
    final withGuide = ref.watch(hasGuideProvider).value ?? false;
    final withMovies = ref.watch(hasMoviesProvider);
    final withSeries = ref.watch(hasSeriesProvider);
    final filters = [
      SearchFilter.all,
      SearchFilter.channels,
      if (withGuide) SearchFilter.programmes,
      if (withMovies) SearchFilter.movies,
      if (withSeries) SearchFilter.series,
    ];
    final withChips = filters.length > 2;
    final filter = !withChips
        ? SearchFilter.channels
        : filters.contains(_filter)
        ? _filter
        : SearchFilter.all;
    final chips = withChips
        ? VChips(
            semanticLabel: l10n.actionSearch,
            labels: [
              for (final filter in filters)
                switch (filter) {
                  SearchFilter.all => l10n.searchFilterAll,
                  SearchFilter.channels => l10n.searchFilterChannels,
                  SearchFilter.programmes => l10n.searchFilterProgrammes,
                  SearchFilter.movies => l10n.searchFilterMovies,
                  SearchFilter.series => l10n.searchFilterSeries,
                },
            ],
            selectedIndex: filters.indexOf(filter),
            onSelected: (index) => setState(() => _filter = filters[index]),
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
      withMovies: withMovies,
      withSeries: withSeries,
      mobile: mobile,
      onPressed: _play,
      onOpenGuide: widget.onOpenGuide,
      onOpenMovie: widget.onOpenMovie,
      onOpenSeries: widget.onOpenSeries,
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

  /// TV (TV-13) : saisie et clavier à gauche, résultats à droite.
  Widget _buildTv(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final results = _SearchResults(
      search: SearchChannels(_query),
      filter: SearchFilter.all,
      withGuide: ref.watch(hasGuideProvider).value ?? false,
      withMovies: ref.watch(hasMoviesProvider),
      withSeries: ref.watch(hasSeriesProvider),
      mobile: false,
      onPressed: _play,
      onOpenGuide: widget.onOpenGuide,
      onOpenMovie: widget.onOpenMovie,
      onOpenSeries: widget.onOpenSeries,
    );
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          verre.space.tv,
          VerreMetrics.tvSafeVertical + VerreMetrics.tvSearchColumnTop,
          verre.space.tv,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: VerreMetrics.tvSearchColumnWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TvSearchText(
                    controller: _search,
                    placeholder: l10n.channelsSearch,
                    label: l10n.actionSearch,
                  ),
                  const SizedBox(height: VerreMetrics.tvSearchBlockGap),
                  VTvInitialFocus(
                    child: VTvKeyboard(
                      controller: _search,
                      size: VTvKeyboardSize.large,
                      layout: VTvKeyboardLayout.search,
                      onChanged: _onSearchChanged,
                      labels: VTvKeyboardLabels(
                        keyboard: l10n.tvKeyboardLabel,
                        backspace: l10n.tvKeyBackspace,
                        enter: l10n.tvKeyEnter,
                        shift: l10n.tvKeyShift,
                        shiftKey: l10n.tvKeyShiftShort,
                        symbols: l10n.tvKeySymbols,
                        letters: l10n.tvKeyLetters,
                        space: l10n.tvKeySpace,
                        clear: l10n.tvKeyClear,
                      ),
                    ),
                  ),
                  const SizedBox(height: VerreMetrics.tvSearchBlockGap),
                  Text(
                    l10n.searchTvHint,
                    style: verre.text.tvCaption.copyWith(
                      color: verre.colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: VerreMetrics.tvSearchColumnGap),
            Expanded(child: results),
          ],
        ),
      ),
    );
  }
}

/// Chips de la Recherche, dans l'ordre affiché (PC-13, MO-13).
enum SearchFilter { all, channels, programmes, movies, series }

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
    required this.withMovies,
    required this.withSeries,
    required this.mobile,
    required this.onPressed,
    required this.onOpenGuide,
    required this.onOpenMovie,
    required this.onOpenSeries,
  });

  final SearchChannels search;
  final SearchFilter filter;

  /// Une source au moins a un guide : programme en cours sous les chaînes.
  final bool withGuide;

  /// Une source active au moins a des films : section Films.
  final bool withMovies;

  /// Une source active au moins a des séries (US07).
  final bool withSeries;
  final bool mobile;

  /// Tap ou clic sur `channels[index]`, la file de zapping.
  final void Function(List<Channel> channels, int index) onPressed;

  /// Tap sur un programme à venir.
  final VoidCallback onOpenGuide;

  /// Tap sur une affiche de film.
  final ValueChanged<int> onOpenMovie;

  /// Tap sur une affiche de série.
  final ValueChanged<int> onOpenSeries;

  @override
  ConsumerState<_SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends ConsumerState<_SearchResults> {
  /// Derniers résultats reçus, avec leur recherche.
  (SearchChannels, List<Channel>)? _last;
  (SearchChannels, List<ProgrammeMatch>)? _lastProgrammes;
  (SearchChannels, List<Movie>)? _lastMovies;
  (SearchChannels, List<TvSeries>)? _lastSeries;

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
      _lastMovies = null;
      _lastSeries = null;
      return const SizedBox.shrink();
    }
    final showChannels =
        filter == SearchFilter.all || filter == SearchFilter.channels;
    final showProgrammes =
        widget.withGuide &&
        (filter == SearchFilter.all || filter == SearchFilter.programmes);
    final showMovies =
        widget.withMovies &&
        (filter == SearchFilter.all || filter == SearchFilter.movies);
    if (showChannels) {
      final loaded = ref.watch(channelsProvider(search)).value;
      if (loaded != null) _last = (search, loaded);
    }
    if (showProgrammes) {
      final loaded = ref.watch(programmeSearchProvider(search.query)).value;
      if (loaded != null) _lastProgrammes = (search, loaded);
    }
    final showSeries =
        widget.withSeries &&
        (filter == SearchFilter.all || filter == SearchFilter.series);
    if (showMovies) {
      final loaded = ref.watch(movieSearchProvider(search.query)).value;
      if (loaded != null) _lastMovies = (search, loaded);
    }
    if (showSeries) {
      final loaded = ref.watch(seriesSearchProvider(search.query)).value;
      if (loaded != null) _lastSeries = (search, loaded);
    }
    final last = _last;
    final lastProgrammes = _lastProgrammes;
    final lastMovies = _lastMovies;
    final lastSeries = _lastSeries;
    if ((showChannels && last == null) ||
        (showProgrammes && lastProgrammes == null) ||
        (showMovies && lastMovies == null) ||
        (showSeries && lastSeries == null)) {
      return const SizedBox.shrink();
    }
    final channels = showChannels ? last!.$2 : const <Channel>[];
    final programmes = showProgrammes
        ? lastProgrammes!.$2
        : const <ProgrammeMatch>[];
    final movies = showMovies ? lastMovies!.$2 : const <Movie>[];
    final seriesList = showSeries ? lastSeries!.$2 : const <TvSeries>[];
    final shown = showChannels
        ? last!.$1
        : showProgrammes
        ? lastProgrammes!.$1
        : showMovies
        ? lastMovies!.$1
        : lastSeries!.$1;
    final now = ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();

    // Nombre de résultats annoncé aux lecteurs d'écran.
    final announce = Semantics(
      liveRegion: true,
      label: l10n.channelsSearchResults(
        channels.length + programmes.length + movies.length + seriesList.length,
      ),
      child: const SizedBox.shrink(),
    );
    if (channels.isEmpty &&
        programmes.isEmpty &&
        movies.isEmpty &&
        seriesList.isEmpty) {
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
        // Un écran d'avance : les affiches suivantes se chargent avant
        // d'y arriver.
        scrollCacheExtent: const ScrollCacheExtent.viewport(1),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          ...slivers,
          SliverPadding(padding: EdgeInsets.only(bottom: bottom)),
        ],
      ),
    );

    final hasProgrammes = programmes.isNotEmpty;
    final hasChannels = channels.isNotEmpty;
    final posterCount = movies.length + seriesList.length;
    final hasMovies = posterCount > 0;
    const sectionGap = SliverToBoxAdapter(
      child: SizedBox(height: VerreMetrics.searchSectionGapMobile),
    );
    final movieImage = ref.watch(movieImageProvider);
    final prefetch = ref.watch(movieDetailsPrefetcherProvider);
    final seriesImage = ref.watch(seriesImageProvider);
    VPoster seriesPoster(TvSeries series, {required bool fluid}) {
      final caption = [
        l10n.seriesKind,
        if (series.year case final year?) '$year',
      ].join(' · ');
      return VPoster(
        title: series.title,
        image: seriesImage(series),
        fluid: fluid,
        size: mobile ? VPosterSize.small : VPosterSize.regular,
        caption: !mobile,
        subtitle: mobile ? null : caption,
        semanticLabel: '${series.title}, $caption',
        onPressed: () => widget.onOpenSeries(series.id),
      );
    }

    VPoster moviePoster(Movie movie, {required bool fluid}) {
      final caption = [
        l10n.movieKind,
        if (movie.year case final year?) '$year',
      ].join(' · ');
      return VPoster(
        title: movie.title,
        image: movieImage(movie),
        fluid: fluid,
        size: mobile ? VPosterSize.small : VPosterSize.regular,
        caption: !mobile,
        subtitle: mobile ? null : caption,
        semanticLabel: '${movie.title}, $caption',
        onPressed: () => widget.onOpenMovie(movie.id),
        onIntent: (intent) =>
            prefetch.hint(movie, now: intent == VPosterIntent.press),
      );
    }

    VPoster poster(int index, {required bool fluid}) => index < movies.length
        ? moviePoster(movies[index], fluid: fluid)
        : seriesPoster(seriesList[index - movies.length], fluid: fluid);

    final movieSlivers = <Widget>[
      if (hasMovies)
        heading(
          movies.isEmpty
              ? l10n.navSeries
              : seriesList.isEmpty
              ? l10n.searchMoviesSection
              : l10n.searchMoviesAndSeriesSection,
        ),
      // Chip Films : grille ; Tout : une rangée sous les autres sections
      // (PC-13, MO-13).
      if (!hasMovies)
        ...const <Widget>[]
      else if (filter == SearchFilter.movies || filter == SearchFilter.series)
        SliverGrid.builder(
          gridDelegate: mobile
              ? const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: VerreMetrics.posterGridColumnsMobile,
                  mainAxisSpacing: VerreMetrics.posterGridRowGapMobile,
                  crossAxisSpacing: VerreMetrics.posterGridColumnGapMobile,
                  childAspectRatio: VerreMetrics.posterAspectRatio,
                )
              : MoviePosterGridDelegate(
                  captionExtent: VPoster.captionExtent(context),
                ),
          itemCount: posterCount,
          itemBuilder: (context, index) => poster(index, fluid: true),
        )
      else
        SliverToBoxAdapter(
          child: _PosterRow(
            prototype: poster(0, fluid: false),
            itemCount: posterCount,
            itemBuilder: (context, index) => poster(index, fluid: false),
          ),
        ),
    ];

    if (FormFactor.of(context) == FormFactor.tv) {
      // TV-13 : une rangée par section, cartes 16:9 et affiches.
      Widget section(String title, int count, IndexedWidgetBuilder item) =>
          Padding(
            padding: const EdgeInsets.only(
              bottom: VerreMetrics.tvSearchSectionGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: verre.text.tvTitle),
                ),
                const SizedBox(height: VerreMetrics.tvSearchSectionTitleGap),
                _PosterRow(
                  prototype: item(context, 0),
                  itemCount: count,
                  itemBuilder: item,
                  gap: VerreMetrics.tvSearchCardGap,
                ),
              ],
            ),
          );
      VChannelLogo bigLogo(Channel channel) => VChannelLogo(
        name: channel.name,
        image: logoImage(channel.logo),
        size: VChannelLogoSize.large,
      );
      Widget programmeCard(BuildContext context, int index) {
        final ProgrammeMatch(:channel, :programme) = programmes[index];
        final live = programme.isLiveAt(now);
        final when = live
            ? l10n.searchLiveBadge
            : programmeWhen(l10n, programme, now);
        return VMediaCard(
          width: VerreMetrics.tvSearchCardWidth,
          title: programme.title,
          meta: channel.name,
          trailing: live ? null : when,
          badge: live
              ? VBadge(label: l10n.playerLive, tone: VBadgeTone.live)
              : null,
          progress: live ? programme.progressAt(now) : null,
          placeholder: bigLogo(channel),
          semanticLabel: l10n.searchProgrammeSemantics(
            programme.title,
            channel.name,
            when,
          ),
          onPressed: live
              ? () => onPressed(
                  liveChannels,
                  liveChannels.indexWhere((c) => c.key == channel.key),
                )
              : widget.onOpenGuide,
        );
      }

      Widget channelCard(BuildContext context, int index) {
        final channel = channels[index];
        return ChannelScheduleBuilder(
          guideId: channel.guideId,
          builder: (context, schedule, now) {
            final current = schedule.current;
            return VMediaCard(
              width: VerreMetrics.tvSearchCardWidth,
              title: channel.name,
              meta: current?.title ?? channel.name,
              trailing: showSource ? channel.sourceName : null,
              progress: current?.progressAt(now),
              placeholder: bigLogo(channel),
              onPressed: () => onPressed(channels, index),
            );
          },
        );
      }

      return Stack(
        children: [
          announce,
          Positioned.fill(
            child: FocusTraversalGroup(
              child: ListView(
                clipBehavior: Clip.none,
                padding: EdgeInsets.only(bottom: bottom),
                children: [
                  if (hasProgrammes)
                    section(
                      l10n.searchProgrammesSection,
                      programmes.length,
                      programmeCard,
                    ),
                  if (hasChannels)
                    section(
                      l10n.searchChannelsSection,
                      channels.length,
                      channelCard,
                    ),
                  if (hasMovies)
                    section(
                      movies.isEmpty
                          ? l10n.navSeries
                          : seriesList.isEmpty
                          ? l10n.searchMoviesSection
                          : l10n.searchMoviesAndSeriesSection,
                      posterCount,
                      (context, index) => poster(index, fluid: false),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final Widget body;
    if (hasProgrammes && hasChannels && !mobile) {
      // PC, Tout : Programmes et Chaînes côte à côte (PC-13), les films
      // dessous.
      final columns = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: scroll(programmeSlivers)),
          const SizedBox(width: VerreMetrics.searchColumnGap),
          Expanded(child: scroll(channelSlivers)),
        ],
      );
      body = !hasMovies
          ? columns
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: columns),
                CustomScrollView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  slivers: [
                    sectionGap,
                    ...movieSlivers,
                    SliverPadding(padding: EdgeInsets.only(bottom: bottom)),
                  ],
                ),
              ],
            );
    } else {
      body = scroll([
        if (hasProgrammes) ...programmeSlivers,
        if (hasProgrammes && hasChannels) sectionGap,
        if (hasChannels) ...channelSlivers,
        if (hasMovies && (hasProgrammes || hasChannels)) sectionGap,
        if (hasMovies) ...movieSlivers,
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

/// Rangée d'affiches de la section Films (`.v-rail`, PC-13), à la largeur
/// des résultats ; [prototype] lui donne sa hauteur.
class _PosterRow extends StatelessWidget {
  const _PosterRow({
    required this.prototype,
    required this.itemCount,
    required this.itemBuilder,
    this.gap,
  });

  final Widget prototype;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Écart entre les éléments ; par défaut celui des affiches.
  final double? gap;

  @override
  Widget build(BuildContext context) {
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final gap =
        this.gap ??
        (mobile ? context.verre.space.s3 : VerreMetrics.posterRailGap);
    return FocusTraversalGroup(
      child: Stack(
        children: [
          ExcludeFocus(
            child: ExcludeSemantics(
              child: Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: prototype,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: itemCount,
              separatorBuilder: (context, index) => SizedBox(width: gap),
              itemBuilder: (context, index) => Align(
                alignment: Alignment.topCenter,
                child: itemBuilder(context, index),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Saisie de la Recherche TV (TV-13) : le texte tapé au clavier à l'écran,
/// suivi du curseur ; le texte d'aide tant qu'il est vide. Pas de champ
/// éditable : il ouvrirait le clavier du système.
class _TvSearchText extends StatelessWidget {
  const _TvSearchText({
    required this.controller,
    required this.placeholder,
    required this.label,
  });

  final TextEditingController controller;
  final String placeholder;
  final String label;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final style = verre.text.body.copyWith(
      fontSize: VerreMetrics.tvSearchFieldFontSize,
      fontWeight: FontWeight.w600,
    );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final text = value.text;
        return Semantics(
          label: label,
          value: text,
          textField: true,
          readOnly: true,
          liveRegion: true,
          child: ExcludeSemantics(
            child: Container(
              height: VerreMetrics.tvSearchFieldHeight,
              padding: const EdgeInsets.symmetric(
                horizontal: VerreMetrics.tvSearchFieldPaddingX,
              ),
              decoration: BoxDecoration(
                color: colors.surface1,
                borderRadius: BorderRadius.circular(verre.radius.full),
              ),
              child: Row(
                children: [
                  VIcon(
                    VIcons.search,
                    size: VerreMetrics.tvSearchFieldFontSize,
                    color: colors.textSecondary,
                  ),
                  SizedBox(width: verre.space.s4),
                  Flexible(
                    child: Text(
                      text.isEmpty ? placeholder : text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.isEmpty
                          ? style.copyWith(color: colors.textTertiary)
                          : style,
                    ),
                  ),
                  if (text.isNotEmpty)
                    Container(
                      width: VerreMetrics.tvSearchCaretWidth,
                      height: VerreMetrics.tvSearchCaretHeight,
                      margin: const EdgeInsetsDirectional.only(
                        start: VerreMetrics.tvSearchCaretWidth,
                      ),
                      color: colors.accent,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
