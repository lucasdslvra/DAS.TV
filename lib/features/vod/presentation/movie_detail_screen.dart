import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/layout/image_sizing.dart';
import '../../../core/design/layout/v_tv_initial_focus.dart';
import '../../../core/design/layout/v_tv_row_snap.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_hero.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_poster.dart';
import '../../../core/design/widgets/v_rail.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../channels/presentation/favorite_button.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/playback_progress.dart';
import '../domain/vod_repository.dart';
import 'movie_labels.dart';
import 'resume_labels.dart';
import 'resume_prompt.dart';
import 'vod_providers.dart';

/// Fiche d'un film (US06 ; maquettes PC-09 et MO-09).
///
/// Image de fond, année, durée, genre, qualité (4K, FHD, HD…), note, badge
/// « Nouveau », synopsis ; Lecture, Bande-annonce (YouTube, si le
/// fournisseur la donne) et favori. Les détails (synopsis, casting,
/// réalisation) viennent de `get_vod_info` pour Xtream, gardés 7 jours
/// (RG10) ; pour M3U, la fiche montre ce que la playlist donne.
///
/// Film entamé (US08) : sur PC, l'avancement sous la description, puis
/// « Reprendre à 42:10 » et « Depuis le début » (PC-09) ; sur mobile,
/// Lecture ouvre la feuille « Reprendre la lecture ? » (MO-09). Un film
/// disparu (source supprimée ou désactivée, rafraîchissement) ferme la
/// fiche.
class MovieDetailScreen extends ConsumerStatefulWidget {
  const MovieDetailScreen({
    super.key,
    required this.movieId,
    required this.onPlay,
    required this.onOpenMovie,
    required this.onClose,
    this.topBar,
  });

  final int movieId;

  /// Lance le film d'id donné, à [start] ou depuis le début.
  final void Function(int id, {Duration? start}) onPlay;

  /// Ouvre la fiche d'un autre film (« Dans la même catégorie »).
  final ValueChanged<int> onOpenMovie;
  final VoidCallback onClose;

  /// Barre de navigation PC, avec le bouton retour.
  final Widget? topBar;

  @override
  ConsumerState<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends ConsumerState<MovieDetailScreen> {
  bool _closing = false;

  void _closeOnce() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onClose();
    });
  }

  /// Lecture sur mobile : un film entamé demande d'abord où reprendre.
  Future<void> _playOrAsk(Movie movie, PlaybackPosition? progress) async {
    if (progress == null || !progress.isResumable) {
      widget.onPlay(movie.id);
      return;
    }
    final choice = await showResumePrompt(context, progress);
    if (choice == null || !mounted) return;
    widget.onPlay(movie.id, start: startOf(choice, progress));
  }

  Future<void> _openTrailer(Uri url) async {
    final l10n = AppLocalizations.of(context);
    final opened = await ref.read(urlOpenerProvider)(url);
    if (!opened && mounted) {
      showVToast(context, message: l10n.movieTrailerFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final movieValue = ref.watch(movieProvider(widget.movieId));
    final movie = movieValue.value;
    if (movie == null) {
      if (movieValue.hasValue || movieValue.hasError) _closeOnce();
      return const Scaffold();
    }
    final details = ref.watch(movieDetailsProvider(widget.movieId)).value;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final info = _MovieInfo.of(
      AppLocalizations.of(context),
      movie,
      details,
      now: ref.watch(movieClockProvider)(),
    );
    final trailer = trailerUrl(details?.trailer);
    final posterImage = ref.watch(posterImageProvider);
    // L'affiche de la grille, déjà en cache, s'affiche aussitôt ; l'image de
    // fond des détails apparaît par-dessus une fois chargée.
    final thumbnail = ref.watch(movieImageProvider)(movie);
    final backdrop = posterImage(details?.backdrop, full: true);
    final fadeDuration = context.verre.effects.durationFocus;
    // Décodées à la taille de l'écran (ADR 0034).
    final cacheWidth = screenImageCacheWidth(context);
    Widget layer(ImageProvider image, {bool fadeIn = false}) => Image(
      image: ResizeImage.resizeIfNeeded(cacheWidth, null, image),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      gaplessPlayback: true,
      frameBuilder: !fadeIn
          ? null
          : (context, child, frame, synchronous) => synchronous
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: fadeDuration,
                    child: child,
                  ),
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
    final art = thumbnail == null && backdrop == null
        ? null
        : Stack(
            fit: StackFit.expand,
            children: [
              if (thumbnail != null) layer(thumbnail),
              if (backdrop != null) layer(backdrop, fadeIn: true),
            ],
          );
    final related = ref.watch(sameCategoryProvider(widget.movieId)).value;
    final progress = ref.watch(playbackPositionProvider(movie.key)).value;
    final resumable = progress != null && progress.isResumable
        ? progress
        : null;
    return mobile
        ? _MobileDetail(
            movie: movie,
            info: info,
            art: art,
            trailer: trailer,
            related: related ?? const [],
            onPlay: () => unawaited(_playOrAsk(movie, progress)),
            onTrailer: (url) => unawaited(_openTrailer(url)),
            onOpenMovie: widget.onOpenMovie,
            onClose: widget.onClose,
          )
        : _DesktopDetail(
            movie: movie,
            info: info,
            art: art,
            trailer: trailer,
            related: related ?? const [],
            topBar: widget.topBar,
            progress: resumable,
            onPlay: () => widget.onPlay(movie.id),
            onResume: (start) => widget.onPlay(movie.id, start: start),
            onTrailer: (url) => unawaited(_openTrailer(url)),
            onOpenMovie: widget.onOpenMovie,
          );
  }
}

/// Ce que la fiche affiche, film et détails réunis.
final class _MovieInfo {
  const _MovieInfo({
    required this.meta,
    required this.quality,
    required this.rating,
    required this.isNew,
    required this.synopsis,
    required this.credits,
    required this.facts,
  });

  factory _MovieInfo.of(
    AppLocalizations l10n,
    Movie movie,
    MovieDetails? details, {
    required DateTime now,
  }) {
    final year = movie.year ?? details?.year;
    final duration = movie.duration ?? details?.duration;
    final rating = movie.rating ?? details?.rating;
    final genres = [
      for (final genre in movie.genres) movieGenreLabel(l10n, genre),
    ];
    final genre = genres.isNotEmpty ? genres.join(', ') : _text(details?.genre);
    String? firstGenre() => genres.isNotEmpty ? genres.first : genre;
    final credits = [
      if (_text(details?.director) case final director?)
        (l10n.movieDirector, director),
      if (_text(details?.cast) case final cast?) (l10n.movieCast, cast),
    ];
    return _MovieInfo(
      meta: [
        if (year != null) '$year',
        if (duration != null) movieDuration(l10n, duration),
        ?firstGenre(),
      ],
      quality: (movie.quality ?? details?.quality)?.label,
      rating: rating != null && rating > 0 ? movieRating(l10n, rating) : null,
      isNew: movie.isNewAt(now),
      synopsis: _text(details?.synopsis),
      credits: credits,
      facts: [
        ...credits,
        if (genre != null) (l10n.movieGenre, genre),
        if (_text(movie.sourceName) case final source?)
          (l10n.movieSource, source),
      ],
    );
  }

  /// Année, durée, genre.
  final List<String> meta;

  /// Badge 4K, FHD, HD, SD.
  final String? quality;

  /// « Note 7,4 ».
  final String? rating;
  final bool isNew;
  final String? synopsis;

  /// Réalisation, Avec (bas de la fiche TV, TV-09).
  final List<(String, String)> credits;

  /// Réalisation, Avec, Genre, Source.
  final List<(String, String)> facts;

  static String? _text(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}

/// Ligne `.v-detail-meta` : année, durée, genre, badges, note.
List<Widget> _metaWidgets(AppLocalizations l10n, _MovieInfo info) => [
  for (final text in info.meta) Text(text),
  if (info.quality case final quality?)
    VBadge(label: quality, tone: VBadgeTone.outline),
  if (info.rating case final rating?) Text(rating),
  if (info.isNew) VBadge(label: l10n.movieNew),
];

class _DesktopDetail extends StatelessWidget {
  const _DesktopDetail({
    required this.movie,
    required this.info,
    required this.art,
    required this.trailer,
    required this.related,
    required this.topBar,
    required this.progress,
    required this.onPlay,
    required this.onResume,
    required this.onTrailer,
    required this.onOpenMovie,
  });

  final Movie movie;
  final _MovieInfo info;
  final Widget? art;
  final Uri? trailer;
  final List<Movie> related;
  final Widget? topBar;

  /// Position d'un film entamé ; `null` : Lecture seule.
  final PlaybackPosition? progress;
  final VoidCallback onPlay;
  final ValueChanged<Duration> onResume;
  final ValueChanged<Uri> onTrailer;
  final ValueChanged<int> onOpenMovie;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final formFactor = FormFactor.of(context);
    final tv = formFactor == FormFactor.tv;
    final margin = formFactor.pageMargin(verre.space);
    final trailer = this.trailer;
    final progress = this.progress;
    final hero = VHero(
      title: movie.title,
      meta: _metaWidgets(l10n, info),
      description: info.synopsis,
      progress: progress?.fraction,
      progressLabel: progress == null
          ? null
          : resumeProgressLabel(l10n, progress),
      art: art,
      // TV-09 : pas de barre, Retour ramène à la liste.
      topBar: tv ? null : topBar,
      contentMaxWidth: VerreMetrics.detailHeroMaxWidth,
      contentBottom: tv ? VerreMetrics.tvMovieHeroContentBottom : null,
      fadeHeight: tv ? VerreMetrics.tvMovieHeroFadeHeight : null,
      actions: [
        // Données arrivées après la première image : sur TV, l'autofocus
        // seul ne prend pas la main au gardien de focus (T10).
        VTvInitialFocus(
          enabled: tv,
          child: progress == null
              ? VButton(
                  label: l10n.actionPlay,
                  icon: VIcons.play,
                  autofocus: true,
                  onPressed: onPlay,
                )
              : VButton(
                  label: resumeAtLabel(l10n, progress),
                  icon: VIcons.play,
                  autofocus: true,
                  onPressed: () => onResume(progress.position),
                ),
        ),
        if (progress != null) ...[
          VButton(
            label: l10n.resumeFromStart,
            variant: VButtonVariant.glass,
            onPressed: onPlay,
          ),
        ],
        if (trailer != null)
          VButton(
            label: l10n.movieTrailer,
            variant: VButtonVariant.glass,
            onPressed: () => onTrailer(trailer),
          ),
        FavoriteButton(channelKey: movie.key, size: VIconButtonSize.large),
      ],
    );
    if (tv) {
      return _TvDetail(
        hero: hero,
        info: info,
        related: related,
        onOpenMovie: onOpenMovie,
      );
    }
    final about = _About(info: info);
    return Scaffold(
      body: FocusTraversalGroup(
        child: ListView(
          padding: EdgeInsets.only(bottom: verre.space.s12),
          children: [
            hero,
            if (about.hasContent) ...[
              SizedBox(height: verre.space.s10),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: about,
              ),
            ],
            if (related.isNotEmpty) ...[
              SizedBox(height: verre.space.s10),
              _RelatedRail(movies: related, onOpenMovie: onOpenMovie),
            ],
          ],
        ),
      ),
    );
  }
}

/// Fiche film TV (TV-09, T10) : hero sur tout l'écran (texte à 150 px du
/// bas), réalisation et distribution en bas ; « Dans la même catégorie »
/// sous le pli, atteinte par ↓, chaque bloc calé quand il prend le focus.
class _TvDetail extends StatelessWidget {
  const _TvDetail({
    required this.hero,
    required this.info,
    required this.related,
    required this.onOpenMovie,
  });

  final Widget hero;
  final _MovieInfo info;
  final List<Movie> related;
  final ValueChanged<int> onOpenMovie;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final height = MediaQuery.sizeOf(context).height;
    final credits = info.credits;
    final onMedia = verre.colors.onMedia;
    return Scaffold(
      body: FocusTraversalGroup(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            VTvRowSnap(
              child: SizedBox(
                height: height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    hero,
                    if (credits.isNotEmpty)
                      Positioned(
                        left: verre.space.tv,
                        right: verre.space.tv,
                        bottom: VerreMetrics.tvMovieCreditsBottom,
                        child: Wrap(
                          spacing: VerreMetrics.tvMovieCreditsGap,
                          runSpacing: verre.space.s2,
                          children: [
                            for (final (label, value) in credits)
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '$label  ',
                                      style: TextStyle(
                                        color: onMedia.withValues(
                                          alpha: VerreMetrics
                                              .tvMovieCreditsLabelOpacity,
                                        ),
                                      ),
                                    ),
                                    TextSpan(text: value),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: verre.text.tvCaption.copyWith(
                                  color: onMedia,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (related.isNotEmpty)
              // Un écran réservé : la rangée se cale en haut comme ailleurs.
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: height - 2 * VerreMetrics.tvSafeVertical,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: VTvRowSnap(
                    inset: VerreMetrics.tvSafeVertical,
                    child: _RelatedRail(
                      movies: related,
                      onOpenMovie: onOpenMovie,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileDetail extends StatelessWidget {
  const _MobileDetail({
    required this.movie,
    required this.info,
    required this.art,
    required this.trailer,
    required this.related,
    required this.onPlay,
    required this.onTrailer,
    required this.onOpenMovie,
    required this.onClose,
  });

  final Movie movie;
  final _MovieInfo info;
  final Widget? art;
  final Uri? trailer;
  final List<Movie> related;
  final VoidCallback onPlay;
  final ValueChanged<Uri> onTrailer;
  final ValueChanged<int> onOpenMovie;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final colors = verre.colors;
    final margin = verre.space.s5;
    final padding = MediaQuery.paddingOf(context);
    final trailer = this.trailer;
    final synopsis = info.synopsis;
    final header = SizedBox(
      height: VerreMetrics.detailArtHeightMobile,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: colors.surface1,
            child: art ?? const SizedBox.shrink(),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: VerreMetrics.detailFadeHeightMobile,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors.bg.withValues(alpha: 0), colors.bg],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(movie.title, style: verre.text.title1),
          ),
          SizedBox(height: verre.space.s3),
          DefaultTextStyle.merge(
            style: verre.text.footnote.copyWith(color: colors.textSecondary),
            child: Wrap(
              spacing: verre.space.s3,
              runSpacing: verre.space.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: _metaWidgets(l10n, info),
            ),
          ),
          if (synopsis != null) ...[
            SizedBox(height: verre.space.s3),
            Text(
              synopsis,
              style: verre.text.body.copyWith(
                fontSize: VerreMetrics.detailBodyFontSizeMobile,
                height: VerreMetrics.detailBodyLineHeightMobile,
                color: colors.textSecondary,
              ),
            ),
          ],
          SizedBox(height: verre.space.s5),
          FocusTraversalGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VButton(
                  label: l10n.actionPlay,
                  icon: VIcons.play,
                  block: true,
                  onPressed: onPlay,
                ),
                SizedBox(height: verre.space.s3),
                Row(
                  children: [
                    if (trailer != null) ...[
                      Expanded(
                        child: VButton(
                          label: l10n.movieTrailer,
                          variant: VButtonVariant.plain,
                          block: true,
                          onPressed: () => onTrailer(trailer),
                        ),
                      ),
                      SizedBox(width: verre.space.s3),
                    ] else
                      const Spacer(),
                    FavoriteButton(
                      channelKey: movie.key,
                      variant: VIconButtonVariant.solid,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final about = _About(info: info, synopsis: false);
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.only(bottom: verre.space.s10 + padding.bottom),
            children: [
              header,
              Transform.translate(
                offset: const Offset(0, -VerreMetrics.detailOverlapMobile),
                child: content,
              ),
              if (about.hasContent) ...[
                SizedBox(height: verre.space.s4),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: about,
                ),
              ],
              if (related.isNotEmpty) ...[
                SizedBox(height: verre.space.s8),
                _RelatedRail(movies: related, onOpenMovie: onOpenMovie),
              ],
            ],
          ),
          Positioned(
            left: VerreMetrics.detailButtonInsetMobile,
            top: padding.top + VerreMetrics.detailButtonInsetMobile,
            child: VIconButton(
              icon: VIcons.left,
              semanticLabel: l10n.actionBack,
              size: VIconButtonSize.small,
              onPressed: onClose,
            ),
          ),
        ],
      ),
    );
  }
}

/// « À propos » : synopsis et tableau clé / valeur (`.v-kv`, PC-09). Sur
/// mobile le synopsis est déjà sous le titre : seul le tableau reste.
class _About extends StatelessWidget {
  const _About({required this.info, this.synopsis = true});

  final _MovieInfo info;
  final bool synopsis;

  bool get hasContent =>
      info.facts.isNotEmpty || (synopsis && info.synopsis != null);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final colors = verre.colors;
    final text = synopsis ? info.synopsis : null;
    final summary = text == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.movieAbout, style: verre.text.title3),
              ),
              SizedBox(height: verre.space.s3),
              Text(
                text,
                style: verre.text.body.copyWith(color: colors.textSecondary),
              ),
            ],
          );
    final facts = info.facts.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, (key, value)) in info.facts.indexed) ...[
                if (index > 0)
                  const SizedBox(height: VerreMetrics.detailKvRowGap),
                MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: VerreMetrics.detailKeyWidth,
                        child: Text(
                          key,
                          style: verre.text.body.copyWith(
                            fontSize: VerreMetrics.detailKvFontSize,
                            color: colors.textTertiary,
                          ),
                        ),
                      ),
                      const SizedBox(width: VerreMetrics.detailKvColumnGap),
                      Expanded(
                        child: Text(
                          value,
                          style: verre.text.body.copyWith(
                            fontSize: VerreMetrics.detailKvFontSize,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
    if (summary == null) return facts ?? const SizedBox.shrink();
    if (facts == null) return summary;
    return LayoutBuilder(
      builder: (context, constraints) {
        const side =
            VerreMetrics.detailAboutMinWidth +
            VerreMetrics.detailColumnsGap +
            VerreMetrics.detailKvMinWidth;
        if (constraints.maxWidth < side) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              summary,
              SizedBox(height: verre.space.s6),
              facts,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: VerreMetrics.detailAboutMinWidth.round(),
              child: summary,
            ),
            const SizedBox(width: VerreMetrics.detailColumnsGap),
            Expanded(flex: VerreMetrics.detailKvMinWidth.round(), child: facts),
          ],
        );
      },
    );
  }
}

/// « Dans la même catégorie » : rangée d'affiches (`v-rail--tight`).
class _RelatedRail extends ConsumerWidget {
  const _RelatedRail({required this.movies, required this.onOpenMovie});

  final List<Movie> movies;
  final ValueChanged<int> onOpenMovie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final size = mobile ? VPosterSize.small : VPosterSize.regular;
    final movieImage = ref.watch(movieImageProvider);
    final prefetch = ref.watch(movieDetailsPrefetcherProvider);
    return VRail(
      title: l10n.movieSameCategory,
      itemCount: movies.length,
      gap: mobile ? null : VerreMetrics.posterRailGap,
      previousLabel: l10n.railPrevious,
      nextLabel: l10n.railNext,
      prototypeItem: VPoster(title: '', onPressed: null, size: size),
      itemBuilder: (context, index) {
        final movie = movies[index];
        return VPoster(
          title: movie.title,
          image: movieImage(movie),
          size: size,
          semanticLabel: [movie.title, ?movieCaption(l10n, movie)].join(', '),
          onPressed: () => onOpenMovie(movie.id),
          onIntent: (intent) =>
              prefetch.hint(movie, now: intent == VPosterIntent.press),
        );
      },
    );
  }
}
