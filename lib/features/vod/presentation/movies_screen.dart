import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/layout/v_tv_row_snap.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_poster.dart';
import '../../../core/design/widgets/v_search_field.dart';
import '../../../core/design/widgets/v_settings_group.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../domain/playback_progress.dart';
import '../domain/vod_repository.dart';
import 'movie_labels.dart';
import 'resume_labels.dart';
import 'resume_rail.dart';
import 'tv_library_header.dart';
import 'vod_providers.dart';

/// Attente après la dernière frappe avant de lancer la recherche, comme
/// dans Direct (US03).
const Duration _searchDebounce = Duration(milliseconds: 150);

/// Films lus par page dans la base (RG11 : un catalogue peut compter des
/// dizaines de milliers de films).
const int moviePageSize = 200;

/// Largeur du champ de recherche sur PC (PC-07).
const double _desktopSearchWidth = 280;

/// Écran Films (US06 ; maquettes PC-07 et MO-07).
///
/// Chips « Ajoutés récemment » (ou « Tous » si le fournisseur ne date pas
/// ses ajouts), « Favoris », puis une par catégorie, dans l'ordre du
/// fournisseur. Filtres Genre et Année, et compteur de titres qui suit le
/// chip et les filtres. Recherche dans le titre dès le 2e caractère, sans
/// accents ni casse, sur tous les films quel que soit le chip.
///
/// La grille d'affiches est paresseuse : les films sont lus par pages de
/// [moviePageSize] et chaque affiche ne se charge qu'à l'affichage (RG11).
/// Un film entamé porte sa barre de reprise.
///
/// Rangée « Reprendre » (US08) au-dessus des chips sur PC (PC-07), sous
/// l'en-tête sur mobile (MO-07), masquée pendant une recherche et sans film
/// entamé. Elle défile avec la grille, comme les chips sur PC.
///
/// Mobile : onglet Vidéothèque (MO-07), grille de 3 colonnes, sous le
/// segment Films / Séries ([librarySwitch]) quand les sources ont aussi
/// des séries (US07).
class MoviesScreen extends ConsumerStatefulWidget {
  const MoviesScreen({
    super.key,
    required this.onOpenMovie,
    required this.onResume,
    this.topBar,
    this.headerActions = const [],
    this.librarySwitch,
  });

  /// Ouvre la fiche du film d'id donné.
  final ValueChanged<int> onOpenMovie;

  /// Reprend un film de la rangée « Reprendre » (US08).
  final ValueChanged<ResumeEntry> onResume;

  /// Barre de navigation PC.
  final Widget? topBar;

  /// Boutons icône de l'en-tête mobile.
  final List<Widget> headerActions;

  /// Segment Films / Séries de l'en-tête mobile, affiché s'il y a des films
  /// et des séries.
  final Widget? librarySwitch;

  @override
  ConsumerState<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends ConsumerState<MoviesScreen> {
  /// Grille TV, ramenée en haut quand la barre prend le focus.
  final _tvGrid = GlobalKey<_MovieGridState>();

  /// « Ajoutés récemment » d'abord, « Tous » s'il n'y a rien de récent.
  MovieQuery _query = const MovieQuery(section: MovieSection.recent);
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

  /// Choisir un chip efface la recherche, comme dans Direct.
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

  Future<void> _chooseGenre(MovieCatalog catalog) async {
    final l10n = AppLocalizations.of(context);
    final choice = await _choose<MovieGenre?>(
      title: l10n.moviesGenre,
      options: [
        (null, l10n.moviesAllGenres),
        for (final genre in catalog.genres)
          (genre, movieGenreLabel(l10n, genre)),
      ],
      current: _query.genre,
    );
    if (choice != null && mounted) {
      setState(() => _query = _query.copyWith(genre: () => choice.$1));
    }
  }

  Future<void> _chooseYear(MovieCatalog catalog) async {
    final l10n = AppLocalizations.of(context);
    final choice = await _choose<int?>(
      title: l10n.moviesYear,
      options: [
        (null, l10n.moviesAllYears),
        for (final year in catalog.years) (year, '$year'),
      ],
      current: _query.year,
    );
    if (choice != null && mounted) {
      setState(() => _query = _query.copyWith(year: () => choice.$1));
    }
  }

  /// Liste de choix dans un dialogue (feuille sur mobile), comme les
  /// Réglages ; `null` si le dialogue est fermé sans choix.
  Future<(T,)?> _choose<T>({
    required String title,
    required List<(T, String)> options,
    required T current,
  }) {
    final l10n = AppLocalizations.of(context);
    return showVDialog<(T,)?>(
      context,
      title: title,
      content: (dialogContext) => VSettingsGroup(
        children: [
          for (final (value, label) in options)
            VSettingsRow.choice(
              label: label,
              selected: value == current,
              onPressed: () => Navigator.of(dialogContext).pop((value,)),
            ),
        ],
      ),
      actions: [VDialogAction(label: l10n.actionCancel, value: null)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final catalog = ref.watch(movieCatalogProvider).value ?? MovieCatalog.empty;

    // Catégorie, genre ou année disparus (source désactivée) : retour au
    // premier chip, filtre retiré.
    // Chips des rubriques, puis ceux des catégories.
    final sectionChips = [
      if (catalog.recentCount > 0) (MovieSection.recent, l10n.moviesRecent),
      (MovieSection.all, l10n.moviesAll),
      (MovieSection.favorites, l10n.moviesFavorites),
    ];
    final sections = [for (final (section, _) in sectionChips) section];
    var query = _query;
    if ((query.section == MovieSection.category &&
            !catalog.categories.contains(query.category)) ||
        (query.section == MovieSection.recent &&
            !sections.contains(MovieSection.recent))) {
      query = query.copyWith(section: MovieSection.all, category: () => null);
    }
    if (query.genre != null && !catalog.genres.contains(query.genre)) {
      query = query.copyWith(genre: () => null);
    }
    if (query.year != null && !catalog.years.contains(query.year)) {
      query = query.copyWith(year: () => null);
    }

    final chipLabels = [
      for (final (_, label) in sectionChips) label,
      for (final category in catalog.categories)
        category ?? l10n.moviesUncategorized,
    ];
    final selectedChip = query.section == MovieSection.category
        ? sections.length + catalog.categories.indexOf(query.category)
        : sections.indexOf(query.section);
    final chips = VChips(
      semanticLabel: l10n.moviesCategories,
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
      label: l10n.moviesSearch,
      placeholder: l10n.moviesSearch,
      clearLabel: l10n.actionClearSearch,
      controller: _search,
      onChanged: _onSearchChanged,
    );
    final genre = query.genre;
    final year = query.year;
    final filters = [
      VButton(
        label: l10n.moviesGenreFilter(
          genre == null ? l10n.moviesAllGenres : movieGenreLabel(l10n, genre),
        ),
        variant: VButtonVariant.plain,
        size: VButtonSize.small,
        trailingIcon: VIcons.down,
        onPressed: catalog.genres.isEmpty ? null : () => _chooseGenre(catalog),
      ),
      VButton(
        label: l10n.moviesYearFilter(
          year == null ? l10n.moviesAllYears : '$year',
        ),
        variant: VButtonVariant.plain,
        size: VButtonSize.small,
        trailingIcon: VIcons.down,
        onPressed: catalog.years.isEmpty ? null : () => _chooseYear(catalog),
      ),
    ];
    final count = ref.watch(movieCountProvider(query)).value;
    final countLabel = Text(
      count == null ? '' : l10n.moviesCount(count),
      style: verre.text.footnote.copyWith(color: verre.colors.textTertiary),
    );
    final countAnnounce = Semantics(
      liveRegion: true,
      label: count == null ? null : l10n.moviesCount(count),
      child: ExcludeSemantics(child: countLabel),
    );
    final resume = query.isSearching
        ? const <ResumeEntry>[]
        : ref.watch(resumeEntriesProvider(ResumeKind.movies)).value ??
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
                if (ref.watch(hasSeriesProvider)) ?widget.librarySwitch,
                searchField,
                FocusTraversalGroup(
                  child: Wrap(
                    spacing: verre.space.s2,
                    runSpacing: verre.space.s2,
                    children: filters,
                  ),
                ),
              ],
            ),
            SizedBox(height: verre.space.s2),
            chips,
            // Un peu d'air entre les chips et la liste (demande du
            // 14/12/2026).
            SizedBox(height: verre.space.s3),
            Expanded(
              child: _MovieGrid(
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
                onOpenMovie: widget.onOpenMovie,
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
              child: _MovieGrid(
                key: _tvGrid,
                query: query,
                mobile: false,
                leading: TvLibraryHeader(
                  chips: chips,
                  filters: filters,
                  resumeRail: resumeRail,
                  title: selectedChip < 0
                      ? l10n.navMovies
                      : chipLabels[selectedChip],
                  count: count == null ? null : l10n.moviesCount(count),
                ),
                padding: EdgeInsets.symmetric(horizontal: verre.space.tv),
                onOpenMovie: widget.onOpenMovie,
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
                child: Text(l10n.navMovies, style: verre.text.title2),
              ),
              SizedBox(width: verre.space.s3),
              countAnnounce,
            ],
          ),
          FocusTraversalGroup(
            child: Wrap(
              spacing: verre.space.s2,
              runSpacing: verre.space.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(width: _desktopSearchWidth, child: searchField),
                ...filters,
              ],
            ),
          ),
        ],
      ),
    );
    final topBar = widget.topBar;
    final body = SafeArea(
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
            child: _MovieGrid(
              query: query,
              mobile: false,
              // Rangée « Reprendre » puis chips, au-dessus de la grille
              // (PC-07) : ils défilent avec elle.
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
              onOpenMovie: widget.onOpenMovie,
            ),
          ),
        ],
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

/// Grille d'affiches d'une requête, lue par pages (RG11).
///
/// Pendant le rechargement (changement en base, autre chip), les affiches
/// déjà lues restent affichées : pas de grille vide d'une image.
class _MovieGrid extends ConsumerStatefulWidget {
  const _MovieGrid({
    super.key,
    required this.query,
    required this.mobile,
    required this.padding,
    required this.onOpenMovie,
    this.leading,
    this.header,
  });

  final MovieQuery query;
  final bool mobile;
  final EdgeInsets padding;
  final ValueChanged<int> onOpenMovie;

  /// En tête de la liste, sur toute la largeur et hors de [padding] :
  /// rangée « Reprendre » (US08), et chips sur PC. Il reste affiché quand la
  /// grille est vide.
  final Widget? leading;

  /// Au-dessus de la grille (compteur mobile).
  final Widget? header;

  @override
  ConsumerState<_MovieGrid> createState() => _MovieGridState();
}

class _MovieGridState extends ConsumerState<_MovieGrid> {
  /// Pages lues, par numéro ; gardées pendant un rechargement.
  final Map<int, List<Movie>> _pages = {};

  /// Pages à jour pour [_generation].
  final Set<int> _fresh = {};
  final Set<int> _loading = {};
  int _generation = 0;
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(covariant _MovieGrid oldWidget) {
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
    final query = widget.query;
    try {
      final movies = await ref
          .read(vodRepositoryProvider)
          .moviesPage(
            query,
            offset: page * moviePageSize,
            limit: moviePageSize,
          );
      if (!mounted || generation != _generation) return;
      setState(() {
        _pages[page] = movies;
        _fresh.add(page);
        _loading.remove(page);
      });
    } on Object catch (error) {
      AppLog.warning('Films illisibles', error: error);
      if (mounted && generation == _generation) _loading.remove(page);
    }
  }

  Movie? _movieAt(int index) {
    final page = index ~/ moviePageSize;
    if (!_fresh.contains(page)) {
      // Après la construction : pas de setState pendant le build.
      scheduleMicrotask(() {
        if (mounted) unawaited(_load(page));
      });
    }
    final movies = _pages[page];
    final offset = index % moviePageSize;
    return movies != null && offset < movies.length ? movies[offset] : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    // Chaque changement en base (import, favori, détails) relit les pages.
    ref.listen(movieCountProvider(widget.query), (previous, next) {
      if (previous?.value != null) setState(_invalidate);
    });
    final count = ref.watch(movieCountProvider(widget.query)).value;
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
    final now = ref.watch(movieClockProvider)();
    final mobile = widget.mobile;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final captionExtent = VPoster.captionExtent(context);
    final gridDelegate = mobile
        ? const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: VerreMetrics.posterGridColumnsMobile,
            mainAxisSpacing: VerreMetrics.posterGridRowGapMobile,
            crossAxisSpacing: VerreMetrics.posterGridColumnGapMobile,
            childAspectRatio: VerreMetrics.posterAspectRatio,
          )
        : MoviePosterGridDelegate(
            captionExtent: captionExtent,
            tileWidth: tv ? FormFactor.tv.posterWidth : null,
          );
    final padding = tv
        ? tvGridPadding(context, widget.padding, captionExtent)
        : widget.padding;
    final movieImage = ref.watch(movieImageProvider);
    final prefetch = ref.watch(movieDetailsPrefetcherProvider);
    return FocusTraversalGroup(
      child: CustomScrollView(
        // Un écran d'avance : les affiches suivantes se chargent avant
        // d'y arriver.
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
                  gridDelegate: gridDelegate,
                  itemCount: count,
                  itemBuilder: (context, index) {
                    final movie = _movieAt(index);
                    if (movie == null) {
                      return const _PosterPlaceholder();
                    }
                    final isNew = movie.isNewAt(now);
                    final progress = movie.progress;
                    final poster = VPoster(
                      title: movie.title,
                      image: movieImage(movie),
                      fluid: true,
                      size: mobile ? VPosterSize.small : VPosterSize.regular,
                      caption: !mobile,
                      subtitle: mobile ? null : movieCaption(l10n, movie),
                      badge: isNew ? l10n.movieNew : null,
                      // Barre de reprise d'un film entamé (PC-07, US08).
                      progress: progress != null && progress.isResumable
                          ? progress.fraction
                          : null,
                      semanticLabel: [
                        movie.title,
                        ?movieCaption(l10n, movie),
                        if (isNew) l10n.movieNew,
                        if (progress != null && progress.isResumable)
                          resumeAtLabel(l10n, progress),
                      ].join(', '),
                      onPressed: () => widget.onOpenMovie(movie.id),
                      onIntent: (intent) => prefetch.hint(
                        movie,
                        now: intent == VPosterIntent.press,
                      ),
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
    final (title, text) = query.isSearching
        ? (
            l10n.moviesNoResultsTitle,
            l10n.moviesNoResultsText(query.search.trim()),
          )
        : query.genre != null || query.year != null
        ? (l10n.moviesNoMatchTitle, l10n.moviesNoMatchText)
        : query.section == MovieSection.favorites
        ? (l10n.moviesNoFavoritesTitle, l10n.moviesNoFavoritesText)
        : (l10n.moviesNoMatchTitle, null);
    return Padding(
      padding: widget.padding,
      child: VEmptyState(
        icon: query.section == MovieSection.favorites && !query.isSearching
            ? VIcons.heart
            : VIcons.film,
        title: title,
        text: text,
      ),
    );
  }
}

/// Grille PC : colonnes de 150 px au moins (`minmax(150px, 1fr)`, PC-07),
/// hauteur de l'affiche 2:3 plus sa légende ([VPoster.captionExtent]).
/// Aussi celle de la Recherche, chip Films.
///
/// TV ([tileWidth], TV-07, T10) : affiches de largeur fixe (220 px), autant
/// de colonnes que la largeur en permet avec 28 px d'écart au moins ;
/// l'écart restant se répartit entre elles.
class MoviePosterGridDelegate extends SliverGridDelegate {
  const MoviePosterGridDelegate({required this.captionExtent, this.tileWidth});

  final double captionExtent;

  /// Largeur fixe des affiches (TV) ; `null` : colonnes souples (PC).
  final double? tileWidth;

  /// Hauteur d'une affiche de [width] px et de sa légende.
  static double tileHeightFor(double width, double captionExtent) =>
      width / VerreMetrics.posterAspectRatio + captionExtent;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final width = constraints.crossAxisExtent;
    final fixed = this.tileWidth;
    if (fixed != null) {
      const minGap = VerreMetrics.tvPosterGridMinGap;
      final columns = math.max(
        1,
        ((width + minGap) / (fixed + minGap)).floor(),
      );
      final gap = columns > 1 ? (width - columns * fixed) / (columns - 1) : 0.0;
      final tileHeight = tileHeightFor(fixed, captionExtent);
      return SliverGridRegularTileLayout(
        crossAxisCount: columns,
        mainAxisStride: tileHeight + VerreMetrics.tvPosterGridRowGap,
        crossAxisStride: fixed + gap,
        childMainAxisExtent: tileHeight,
        childCrossAxisExtent: fixed,
        reverseCrossAxis: false,
      );
    }
    const gap = VerreMetrics.posterGridColumnGap;
    final columns = math.max(
      1,
      ((width + gap) / (VerreMetrics.posterGridMinWidth + gap)).floor(),
    );
    final tileWidth = (width - gap * (columns - 1)) / columns;
    final tileHeight =
        tileWidth / VerreMetrics.posterAspectRatio + captionExtent;
    return SliverGridRegularTileLayout(
      crossAxisCount: columns,
      mainAxisStride: tileHeight + VerreMetrics.posterGridRowGap,
      crossAxisStride: tileWidth + gap,
      childMainAxisExtent: tileHeight,
      childCrossAxisExtent: tileWidth,
      reverseCrossAxis: false,
    );
  }

  @override
  bool shouldRelayout(covariant MoviePosterGridDelegate oldDelegate) =>
      oldDelegate.captionExtent != captionExtent ||
      oldDelegate.tileWidth != tileWidth;
}

/// Marges de la grille TV : [padding], et en bas de quoi caler la dernière
/// ligne d'affiches sous la marge de sécurité, comme les autres (T10).
EdgeInsets tvGridPadding(
  BuildContext context,
  EdgeInsets padding,
  double captionExtent,
) {
  final row = MoviePosterGridDelegate.tileHeightFor(
    FormFactor.tv.posterWidth!,
    captionExtent,
  );
  final reserve =
      MediaQuery.sizeOf(context).height - VerreMetrics.tvSafeVertical - row;
  return padding.copyWith(bottom: math.max(padding.bottom, reserve));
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
