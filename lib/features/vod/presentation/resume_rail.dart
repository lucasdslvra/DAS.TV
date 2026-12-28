import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/widgets/v_media_card.dart';
import '../../../core/design/widgets/v_rail.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/playback_progress.dart';
import 'resume_labels.dart';
import 'series_labels.dart';
import 'vod_providers.dart';

/// Rangée « Reprendre » (US08 ; PC-04, PC-07, PC-08, MO-04, MO-07,
/// MO-08) : une carte média par contenu entamé, du plus récent au plus
/// ancien. Toucher une carte reprend la lecture à la position enregistrée
/// (ADR 0029) ; un épisode suivant pas encore entamé part du début, sans
/// barre de reprise.
///
/// [mixed] : films et séries mêlés (Accueil) ; un film y est annoncé
/// « Film », et la méta reste affichée sur mobile (MO-04). Sur les écrans
/// Films et Séries, la méta n'apparaît que sur PC (MO-07, MO-08).
///
/// L'écran ne pose la rangée que si [entries] n'est pas vide.
class ResumeRail extends ConsumerWidget {
  const ResumeRail({
    super.key,
    required this.entries,
    required this.onResume,
    this.mixed = false,
  });

  final List<ResumeEntry> entries;
  final ValueChanged<ResumeEntry> onResume;
  final bool mixed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final showMeta = mixed || !mobile;
    final posterImage = ref.watch(posterImageProvider);
    return VRail(
      title: l10n.resumeTitle,
      previousLabel: l10n.railPrevious,
      nextLabel: l10n.railNext,
      itemCount: entries.length,
      prototypeItem: VMediaCard(
        title: 'A',
        meta: showMeta ? 'A' : null,
        trailing: showMeta ? 'A' : null,
        progress: 0,
        onPressed: null,
      ),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final progress = entry.progress;
        final (title, image) = switch (entry) {
          ResumeMovie(:final movie, :final backdrop) => (
            movie.title,
            posterImage(backdrop) ?? posterImage(movie.poster),
          ),
          ResumeEpisode(:final episode) => (
            episode.seriesTitle,
            posterImage(entry.seriesBackdrop) ??
                posterImage(episode.thumbnail) ??
                posterImage(entry.seriesPoster),
          ),
        };
        final meta = switch (entry) {
          // Mobile : « S1 · É4 » seul (MO-04).
          ResumeEpisode(:final episode) when mobile => episodeCode(
            l10n,
            episode,
          ),
          _ => resumeCardMeta(l10n, entry, mixed: mixed),
        };
        final remaining = resumeRemainingLabel(l10n, progress);
        return VMediaCard(
          title: title,
          image: image,
          progress: entry.isStarted ? progress.fraction : null,
          meta: showMeta ? meta : null,
          trailing: showMeta ? remaining : null,
          semanticLabel: [
            title,
            switch (entry) {
              ResumeEpisode(:final episode) => upNextTitle(l10n, episode),
              ResumeMovie() => l10n.resumeKindMovie,
            },
            if (entry.isStarted) resumeAtLabel(l10n, progress),
            ?remaining,
          ].join(', '),
          onPressed: () => onResume(entry),
        );
      },
    );
  }
}
