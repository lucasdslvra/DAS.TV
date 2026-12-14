import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_poster.dart';
import '../../../core/design/widgets/v_poster_more.dart';
import '../../../core/design/widgets/v_rail.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/series_repository.dart';
import 'movie_labels.dart';
import 'resume_labels.dart';
import 'series_labels.dart';
import 'vod_providers.dart';

/// Rangée « Films ajoutés récemment » de l'Accueil (PC-04, demande du
/// 14/12/2026) : les [homeRecentLimit] derniers films, puis une tuile
/// « Voir plus » qui ouvre l'écran Films sur « Ajoutés récemment ».
///
/// L'écran ne pose la rangée que si [movies] n'est pas vide.
class RecentMoviesRail extends ConsumerWidget {
  const RecentMoviesRail({
    super.key,
    required this.movies,
    required this.onOpenMovie,
    required this.onMore,
  });

  final List<Movie> movies;
  final ValueChanged<int> onOpenMovie;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final movieImage = ref.watch(movieImageProvider);
    final prefetch = ref.watch(movieDetailsPrefetcherProvider);
    final now = ref.watch(movieClockProvider)();
    return _PosterRail(
      title: l10n.homeRecentMovies,
      count: movies.length,
      onMore: onMore,
      posterBuilder: (index, size) {
        final movie = movies[index];
        final isNew = movie.isNewAt(now);
        final progress = movie.progress;
        final resumable = progress != null && progress.isResumable;
        return VPoster(
          title: movie.title,
          image: movieImage(movie),
          size: size,
          badge: isNew ? l10n.movieNew : null,
          progress: resumable ? progress.fraction : null,
          semanticLabel: [
            movie.title,
            ?movieCaption(l10n, movie),
            if (isNew) l10n.movieNew,
            if (resumable) resumeAtLabel(l10n, progress),
          ].join(', '),
          onPressed: () => onOpenMovie(movie.id),
          onIntent: (intent) =>
              prefetch.hint(movie, now: intent == VPosterIntent.press),
        );
      },
    );
  }
}

/// Rangée « Séries ajoutées récemment » de l'Accueil, comme
/// [RecentMoviesRail] ; « Voir plus » ouvre l'écran Séries.
class RecentSeriesRail extends ConsumerWidget {
  const RecentSeriesRail({
    super.key,
    required this.series,
    required this.onOpenSeries,
    required this.onMore,
  });

  final List<TvSeries> series;
  final ValueChanged<int> onOpenSeries;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seriesImage = ref.watch(seriesImageProvider);
    return _PosterRail(
      title: l10n.homeRecentSeries,
      count: series.length,
      onMore: onMore,
      posterBuilder: (index, size) {
        final item = series[index];
        return VPoster(
          title: item.title,
          image: seriesImage(item),
          size: size,
          semanticLabel: [item.title, ?seriesCaption(l10n, item)].join(', '),
          onPressed: () => onOpenSeries(item.id),
        );
      },
    );
  }
}

/// Affiches à la taille du format (`--sm` sur mobile), puis « Voir plus ».
class _PosterRail extends StatelessWidget {
  const _PosterRail({
    required this.title,
    required this.count,
    required this.onMore,
    required this.posterBuilder,
  });

  final String title;
  final int count;
  final VoidCallback onMore;
  final Widget Function(int index, VPosterSize size) posterBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final size = mobile ? VPosterSize.small : VPosterSize.regular;
    return VRail(
      title: title,
      gap: mobile ? null : VerreMetrics.posterRailGap,
      previousLabel: l10n.railPrevious,
      nextLabel: l10n.railNext,
      itemCount: count + 1,
      prototypeItem: VPoster(title: 'A', size: size, onPressed: null),
      itemBuilder: (context, index) => index < count
          ? posterBuilder(index, size)
          : VPosterMore(label: l10n.railSeeMore, size: size, onPressed: onMore),
    );
  }
}
