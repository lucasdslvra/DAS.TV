import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/layout/v_tv_row_snap.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_poster.dart';
import '../../../core/design/widgets/v_search_field.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../domain/playback_progress.dart';
import '../domain/series_repository.dart';
import 'movies_screen.dart';
import 'resume_rail.dart';
import 'series_labels.dart';
import 'tv_library_header.dart';
import 'vod_providers.dart';

/// Attente après la dernière frappe avant de lancer la recherche, comme
/// dans Films.
const Duration _searchDebounce = Duration(milliseconds: 150);

/// Séries lues par page dans la base, comme les films.
const int seriesPageSize = 200;

/// Largeur du champ de recherche sur PC (PC-08).
const double _desktopSearchWidth = 280;

/// Écran Séries (US07 ; maquettes PC-08 et MO-08).
///
/// Chips « Ajoutés récemment » (s'il y en a), « Toutes », « Favoris », puis
/// une par catégorie, dans l'ordre du fournisseur ; compteur de séries.
/// Recherche dans le titre dès le 2e caractère, sur toutes les séries.
/// Grille d'affiches paresseuse, lue par pages de [seriesPageSize].
///
/// Rangée « Reprendre » (US08) : l'épisode entamé le plus récent de chaque
/// série, au-dessus des chips sur PC (PC-08), sous l'en-tête sur mobile
/// (MO-08) ; masquée pendant une recherche et sans épisode entamé. Elle
/// défile avec la grille, comme les chips sur PC.
///
/// Mobile : onglet Vidéothèque, sous le segment Films / Séries
/// ([librarySwitch]).
class SeriesScreen extends ConsumerStatefulWidget {
  const SeriesScreen({
    super.key,
    required this.onOpenSeries,
    required this.onResume,
    this.topBar,
    this.headerActions = const [],
    this.librarySwitch,
  });

  /// Ouvre la fiche de la série d'id donné.
  final ValueChanged<int> onOpenSeries;

  /// Reprend un épisode de la rangée « Reprendre » (US08).
  final ValueChanged<ResumeEntry> onResume;

  /// Barre de navigation PC.
  final Widget? topBar;

  /// Boutons icône de l'en-tête mobile.
  final List<Widget> headerActions;

  /// Segment Films / Séries de l'en-tête mobile (MO-08), affiché s'il y a
  /// des films et des séries.
  final Widget? librarySwitch;

  @override
  ConsumerState<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends ConsumerState<SeriesScreen> {
  /// Grille TV, ramenée en haut quand la barre prend le focus.
  final _tvGrid = GlobalKey<_SeriesGridState>();

  SeriesQuery _query = const SeriesQuery(section: MovieSection.recent);
  final _search = TextEditingController();
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    _searchTimer?.cancel();
    if (text.isEmpty) {
      setState(() => _query = _query.copyWith(search: ''));
      return;
    }
    _searchTimer = Timer(_searchDebounce, () {
      if (mounted) setState(() => _query = _query.copyWith(search: text));
    });
  }

  /// Choisir un chip efface la recherche, comme dans Films.
  void _selectSection(MovieSection section, {String? category}) {
    _searchTimer?.cancel();
    _search.clear();
    setState(
      () => _query = _query.copyWith(
        section: section,
        category: () => category,
        search: '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final catalog =
        ref.watch(seriesCatalogProvider).value ?? SeriesCatalog.empty;

    final sectionChips = [
      if (catalog.recentCount > 0) (MovieSection.recent, l10n.moviesRecent),
      (MovieSection.all, l10n.seriesAll),
      (MovieSection.favorites, l10n.moviesFavorites),
      if (catalog.watchedCount > 0) (MovieSection.watched, l10n.seriesWatched),
    ];
    final sections = [for (final (section, _) in sectionChips) section];
    // Catégorie disparue (source désactivée), rien de récent ni de vu :
    // retour à « Toutes ».
    var query = _query;
    if ((query.section == MovieSection.category &&
            !catalog.categories.contains(query.category)) ||
        (query.section != MovieSection.category &&
            !sections.contains(query.section))) {
      query = query.copyWith(section: MovieSection.all, category: () => null);
    }
    final selectedChip = query.section == MovieSection.category
        ? sections.length + catalog.categories.indexOf(query.category)
        : sections.indexOf(query.section);
    final chipLabels = [
      for (final (_, label) in sectionChips) label,
      for (final category in catalog.categories)
        category ?? l10n.moviesUncategorized,
    ];
    final chips = VChips(
      semanticLabel: l10n.seriesCategories,
      labels: chipLabels,
      selectedIndex: selectedChip,
      onSelected: (index) => index < sections.length
          ? _selectSection(sections[index])
          : _selectSection(
              MovieSection.category,
              category: catalog.categories[index - sections.length],
            ),
      padding: mobile
          ? EdgeInsets.symmetric(horizontal: verre.space.s5)
          : EdgeInsets.zero,
    );
    final searchField = VSearchField(
      label: l10n.seriesSearch,
      placeholder: l10n.seriesSearch,
      clearLabel: l10n.actionClearSearch,
      controller: _search,
      onChanged: _onSearchChanged,
    );
    final count = ref.watch(seriesCountProvider(query)).value;
    final countAnnounce = Semantics(
      liveRegion: true,
      label: count == null ? null : l10n.seriesCount(count),
      child: ExcludeSemantics(
        child: Text(
          count == null ? '' : l10n.seriesCount(count),
          style: verre.text.footnote.copyWith(color: verre.colors.textTertiary),
        ),
      ),
    );
    final resume = query.isSearching
        ? const <ResumeEntry>[]
        : ref.watch(resumeEntriesProvider(ResumeKind.series)).value ??
              const <ResumeEntry>[];
    final resumeRail = resume.isEmpty
        ? null
        : ResumeRail(entries: resume, onResume: widget.onResume);

    if (mobile) {
      final bottom = MediaQuery.paddingOf(context).bottom;
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VMobileHeader(
              title: l10n.navLibrary,
              actions: widget.headerActions,
              bottom: [
                if (ref.watch(hasMoviesProvider)) ?widget.librarySwitch,
                searchField,
              ],
            ),
            SizedBox(height: verre.space.s2),
            chips,
            // Un peu d'air entre les chips et la liste (demande du
            // 14/12/2026).
            SizedBox(height: verre.space.s3),
            Expanded(
              child: _SeriesGrid(
                query: query,
                mobile: true,
                padding: EdgeInsets.fromLTRB(
                  verre.space.s5,
                  verre.space.s3,
                  verre.space.s5,
                  verre.space.s8 + bottom,
                ),
                leading: resumeRail == null
                    ? null
                    : Padding(
                        padding: EdgeInsets.only(top: verre.space.s4),
                        child: resumeRail,
                      ),
                header: countAnnounce,
                onOpenSeries: widget.onOpenSeries,
              ),
            ),
          ],
        ),
      );
    }

    if (FormFactor.of(context) == FormFactor.tv) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.topBar case final topBar?)
              Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onFocusChange: (focused) {
                  if (focused) _tvGrid.currentState?.scrollToTop();
                },
                child: topBar,
              ),
            Expanded(
              child: _SeriesGrid(
                key: _tvGrid,
                query: query,
                mobile: false,
                leading: TvLibraryHeader(
                  chips: chips,
                  resumeRail: resumeRail,
                  title: selectedChip < 0
                      ? l10n.navSeries
                      : chipLabels[selectedChip],
                  count: count == null ? null : l10n.seriesCount(count),
                ),
                padding: EdgeInsets.symmetric(horizontal: verre.space.tv),
                onOpenSeries: widget.onOpenSeries,
              ),
            ),
          ],
        ),
      );
    }

    final margin = verre.space.s12;
    final header = Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: verre.space.s4,
        runSpacing: verre.space.s4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.navSeries, style: verre.text.title2),
              ),
              SizedBox(width: verre.space.s3),
              countAnnounce,
            ],
          ),
          FocusTraversalGroup(
            child: SizedBox(width: _desktopSearchWidth, child: searchField),
          ),
        ],
      ),
    );
    final topBar = widget.topBar;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?topBar,
          Expanded(
            child: SafeArea(
              top: topBar == null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: verre.space.s10),
                  header,
                  // Écart avec la grille qui défile : les affiches ne passent pas
                  // collées sous le titre.
                  SizedBox(height: verre.space.s4),
                  Expanded(
                    child: _SeriesGrid(
                      query: query,
                      mobile: false,
                      // Rangée « Reprendre » puis chips, au-dessus de la
                      // grille (PC-08) : ils défilent avec elle.
                      leading: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: verre.space.s4),
                          if (resumeRail != null) ...[
                            resumeRail,
                            SizedBox(height: verre.space.s8),
                          ],
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: margin),
                            child: chips,
                          ),
                        ],
                      ),
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        verre.space.s5,
                        margin,
                        verre.space.s16,
                      ),
                      onOpenSeries: widget.onOpenSeries,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Grille d'affiches d'une requête, lue par pages. Pendant un
/// rechargement, les affiches déjà lues restent affichées.
class _SeriesGrid extends ConsumerStatefulWidget {
  const _SeriesGrid({
    super.key,
    required this.query,
    required this.mobile,
    required this.padding,
    required this.onOpenSeries,
    this.leading,
    this.header,
  });

  final SeriesQuery query;
  final bool mobile;
  final EdgeInsets padding;
  final ValueChanged<int> onOpenSeries;

  /// En tête de la liste, sur toute la largeur et hors de [padding] :
  /// rangée « Reprendre » (US08), et chips sur PC. Il reste affiché quand la
  /// grille est vide.
  final Widget? leading;
  final Widget? header;

  @override
  ConsumerState<_SeriesGrid> createState() => _SeriesGridState();
}

class _SeriesGridState extends ConsumerState<_SeriesGrid> {
  final Map<int, List<TvSeries>> _pages = {};
  final Set<int> _fresh = {};
  final Set<int> _loading = {};
  int _generation = 0;
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(covariant _SeriesGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _pages.clear();
      _invalidate();
      if (_scroll.hasClients) _scroll.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// TV : la barre du haut prend le focus, la page revient en haut ; les
  /// chips sortis par le haut ne restent pas focalisables sous la barre.
  void scrollToTop() {
    // Sans animation : les chips quittent tout de suite la zone de la
    // barre, avant la touche suivante.
    if (_scroll.hasClients && _scroll.offset != 0) _scroll.jumpTo(0);
  }

  void _invalidate() {
    _generation++;
    _fresh.clear();
    _loading.clear();
  }

  Future<void> _load(int page) async {
    if (_loading.contains(page) || _fresh.contains(page)) return;
    _loading.add(page);
    final generation = _generation;
    try {
      final series = await ref
          .read(seriesRepositoryProvider)
          .seriesPage(
            widget.query,
            offset: page * seriesPageSize,
            limit: seriesPageSize,
          );
      if (!mounted || generation != _generation) return;
      setState(() {
        _pages[page] = series;
        _fresh.add(page);
        _loading.remove(page);
      });
    } on Object catch (error) {
      AppLog.warning('Séries illisibles', error: error);
      if (mounted && generation == _generation) _loading.remove(page);
    }
  }

  TvSeries? _seriesAt(int index) {
    final page = index ~/ seriesPageSize;
    if (!_fresh.contains(page)) {
      scheduleMicrotask(() {
        if (mounted) unawaited(_load(page));
      });
    }
    final series = _pages[page];
    final offset = index % seriesPageSize;
    return series != null && offset < series.length ? series[offset] : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    ref.listen(seriesCountProvider(widget.query), (previous, next) {
      if (previous?.value != null) setState(_invalidate);
    });
    final count = ref.watch(seriesCountProvider(widget.query)).value;
    final leading = widget.leading;
    if (count == null || count == 0) {
      return CustomScrollView(
        controller: _scroll,
        slivers: [
          if (leading != null) SliverToBoxAdapter(child: leading),
          if (count == 0)
            SliverFillRemaining(hasScrollBody: false, child: _empty(l10n)),
        ],
      );
    }
    final mobile = widget.mobile;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final captionExtent = VPoster.captionExtent(context);
    final padding = tv
        ? tvGridPadding(context, widget.padding, captionExtent)
        : widget.padding;
    final seriesImage = ref.watch(seriesImageProvider);
    return FocusTraversalGroup(
      child: CustomScrollView(
        scrollCacheExtent: const ScrollCacheExtent.viewport(1),
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (leading != null) SliverToBoxAdapter(child: leading),
          SliverPadding(
            padding: padding,
            sliver: SliverMainAxisGroup(
              slivers: [
                if (widget.header case final header?)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: verre.space.s3),
                      child: header,
                    ),
                  ),
                SliverGrid.builder(
                  gridDelegate: mobile
                      ? const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: VerreMetrics.posterGridColumnsMobile,
                          mainAxisSpacing: VerreMetrics.posterGridRowGapMobile,
                          crossAxisSpacing:
                              VerreMetrics.posterGridColumnGapMobile,
                          childAspectRatio: VerreMetrics.posterAspectRatio,
                        )
                      : MoviePosterGridDelegate(
                          captionExtent: captionExtent,
                          tileWidth: tv ? FormFactor.tv.posterWidth : null,
                        ),
                  itemCount: count,
                  itemBuilder: (context, index) {
                    final series = _seriesAt(index);
                    if (series == null) return const _PosterPlaceholder();
                    final caption = seriesCaption(l10n, series);
                    final poster = VPoster(
                      title: series.title,
                      image: seriesImage(series),
                      fluid: true,
                      size: mobile ? VPosterSize.small : VPosterSize.regular,
                      caption: !mobile,
                      subtitle: mobile ? null : caption,
                      semanticLabel: [series.title, ?caption].join(', '),
                      onPressed: () => widget.onOpenSeries(series.id),
                    );
                    // TV : la ligne se cale sous la marge de sécurité.
                    return tv
                        ? VTvRowSnap(
                            inset: VerreMetrics.tvSafeVertical,
                            child: poster,
                          )
                        : poster;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(AppLocalizations l10n) {
    final query = widget.query;
    final favorites =
        query.section == MovieSection.favorites && !query.isSearching;
    final (title, text) = query.isSearching
        ? (
            l10n.seriesNoResultsTitle,
            l10n.moviesNoResultsText(query.search.trim()),
          )
        : favorites
        ? (l10n.seriesNoFavoritesTitle, l10n.seriesNoFavoritesText)
        : (l10n.seriesNoMatchTitle, null);
    return Padding(
      padding: widget.padding,
      child: VEmptyState(
        icon: favorites ? VIcons.heart : VIcons.film,
        title: title,
        text: text,
      ),
    );
  }
}

/// Case d'une affiche pas encore lue.
class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Align(
      alignment: Alignment.topCenter,
      child: AspectRatio(
        aspectRatio: VerreMetrics.posterAspectRatio,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: verre.colors.surface1,
            borderRadius: BorderRadius.circular(verre.radius.md),
          ),
        ),
      ),
    );
  }
}
