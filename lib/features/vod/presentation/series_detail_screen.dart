import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_episode.dart';
import '../../../core/design/widgets/v_hero.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../channels/presentation/favorite_button.dart';
import '../domain/series_repository.dart';
import 'movie_labels.dart';
import 'resume_labels.dart';
import 'resume_prompt.dart';
import 'series_labels.dart';
import 'vod_providers.dart';

/// Fiche d'une série (US07 ; maquettes PC-10 et MO-10).
///
/// Image de fond, année, nombre de saisons, genre, synopsis ; bouton
/// principal et favori. Saisons en contrôle segmenté (PC) ou en chips
/// (mobile), puis les épisodes de la saison, dans l'ordre, avec la mention
/// « Vu » (RG9) et la barre de progression des épisodes entamés (US08).
///
/// Bouton principal (US08) : « Reprendre S1 · É4 » reprend le dernier
/// épisode regardé s'il est entamé ; sinon « Lecture S1 · É5 » lance le
/// premier épisode pas encore vu. Toucher un épisode entamé de la liste
/// demande où reprendre (« Reprendre à 42:10 » ou « Depuis le début »).
///
/// Série Xtream : détails et épisodes viennent de `get_series_info` à
/// l'ouverture, gardés 7 jours (RG10). Une série disparue ferme la fiche.
class SeriesDetailScreen extends ConsumerStatefulWidget {
  const SeriesDetailScreen({
    super.key,
    required this.seriesId,
    required this.onPlayEpisode,
    required this.onClose,
    this.topBar,
  });

  final int seriesId;

  /// Lance l'épisode d'id donné, à [start] ou depuis le début.
  final void Function(int episodeId, {Duration? start}) onPlayEpisode;
  final VoidCallback onClose;

  /// Barre de navigation PC, avec le bouton retour.
  final Widget? topBar;

  @override
  ConsumerState<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends ConsumerState<SeriesDetailScreen> {
  bool _closing = false;
  bool _refreshStarted = false;
  bool _refreshing = false;

  /// Saison choisie ; `null` : celle du prochain épisode à voir.
  int? _season;

  void _closeOnce() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onClose();
    });
  }

  /// Épisode de la liste : un épisode entamé demande d'abord où reprendre.
  Future<void> _playOrAsk(Episode episode) async {
    final progress = episode.progress;
    if (progress == null || !progress.isResumable) {
      widget.onPlayEpisode(episode.id);
      return;
    }
    final choice = await showResumePrompt(context, progress);
    if (choice == null || !mounted) return;
    widget.onPlayEpisode(episode.id, start: startOf(choice, progress));
  }

  /// Détails et épisodes chez le fournisseur, une fois par ouverture
  /// (RG10).
  void _refresh(TvSeries series) {
    if (_refreshStarted) return;
    _refreshStarted = true;
    _refreshing = series.fromXtream;
    scheduleMicrotask(() async {
      await ref.read(seriesDetailsRepositoryProvider).refresh(series);
      if (mounted) setState(() => _refreshing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final seriesValue = ref.watch(seriesProvider(widget.seriesId));
    final series = seriesValue.value;
    if (series == null) {
      if (seriesValue.hasValue || seriesValue.hasError) _closeOnce();
      return const Scaffold();
    }
    _refresh(series);
    final l10n = AppLocalizations.of(context);
    final episodes =
        ref.watch(episodesProvider(widget.seriesId)).value ?? const [];
    final seasons = episodes.seasons;
    final next = episodes.resumeTarget;
    final season = seasons.contains(_season)
        ? _season!
        : next?.season ?? (seasons.isEmpty ? 1 : seasons.first);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final posterImage = ref.watch(posterImageProvider);
    final thumbnail = ref.watch(seriesImageProvider)(series);
    final backdrop = posterImage(series.backdrop, full: true);
    final fadeDuration = context.verre.effects.durationFocus;
    Widget layer(ImageProvider image, {bool fadeIn = false}) => Image(
      image: image,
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
    final seasonCount = seasons.isEmpty ? series.seasonCount : seasons.length;
    final meta = [
      if (series.year case final year?) '$year',
      if (seasonCount > 0) l10n.seriesSeasons(seasonCount),
      if (series.genre?.trim() case final genre? when genre.isNotEmpty) genre,
    ];
    final resume = next?.progress;
    final play = VButton(
      label: next == null
          ? l10n.actionPlay
          : next.isResumable
          ? l10n.seriesResumeEpisode(episodeCode(l10n, next))
          : l10n.seriesPlayEpisode(episodeCode(l10n, next)),
      icon: VIcons.play,
      autofocus: !mobile,
      block: mobile,
      onPressed: next == null
          ? null
          : () => widget.onPlayEpisode(
              next.id,
              start: next.isResumable ? resume?.position : null,
            ),
    );
    final seasonEpisodes = episodes.ofSeason(season);
    final seen = seasonEpisodes.where((e) => e.seen).length;
    // Plus de 4 saisons : des chips qui défilent, aussi sur PC.
    final seasonPicker = seasons.length < 2
        ? null
        : mobile || seasons.length > VSegmented.maxSegments
        ? VChips(
            semanticLabel: l10n.seriesSeasonPicker,
            labels: [for (final s in seasons) l10n.seriesSeason(s)],
            selectedIndex: seasons.indexOf(season),
            onSelected: (index) => setState(() => _season = seasons[index]),
          )
        : VSegmented(
            semanticLabel: l10n.seriesSeasonPicker,
            expand: false,
            labels: [for (final s in seasons) l10n.seriesSeason(s)],
            selectedIndex: seasons.indexOf(season),
            onSelected: (index) => setState(() => _season = seasons[index]),
          );
    final list = _EpisodeList(
      episodes: seasonEpisodes,
      compact: mobile,
      loading: _refreshing && episodes.isEmpty,
      onPlay: (episode) => unawaited(_playOrAsk(episode)),
    );
    final summary = seasonEpisodes.isEmpty
        ? null
        : [
            l10n.seriesEpisodes(seasonEpisodes.length),
            if (seen > 0) l10n.seriesSeenCount(seen),
          ].join(' · ');
    return mobile
        ? _MobileDetail(
            series: series,
            meta: meta,
            art: art,
            play: play,
            seasonPicker: seasonPicker,
            list: list,
            onClose: widget.onClose,
          )
        : _DesktopDetail(
            series: series,
            meta: meta,
            art: art,
            play: play,
            seasonPicker: seasonPicker,
            summary: summary,
            list: list,
            topBar: widget.topBar,
          );
  }
}

class _DesktopDetail extends StatelessWidget {
  const _DesktopDetail({
    required this.series,
    required this.meta,
    required this.art,
    required this.play,
    required this.seasonPicker,
    required this.summary,
    required this.list,
    required this.topBar,
  });

  final TvSeries series;
  final List<String> meta;
  final Widget? art;
  final Widget play;
  final Widget? seasonPicker;
  final String? summary;
  final Widget list;
  final Widget? topBar;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final margin = FormFactor.of(context).pageMargin(verre.space);
    final summary = this.summary;
    return Scaffold(
      body: FocusTraversalGroup(
        child: ListView(
          padding: EdgeInsets.only(bottom: verre.space.s12),
          children: [
            VHero(
              title: series.title,
              meta: [for (final text in meta) Text(text)],
              description: series.synopsis,
              art: art,
              topBar: topBar,
              contentMaxWidth: VerreMetrics.detailHeroMaxWidth,
              actions: [
                play,
                FavoriteButton(
                  channelKey: series.favoriteKey,
                  size: VIconButtonSize.large,
                ),
              ],
            ),
            SizedBox(height: verre.space.s2),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: margin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (seasonPicker != null || summary != null) ...[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: verre.space.s4,
                      runSpacing: verre.space.s4,
                      children: [
                        ?seasonPicker,
                        if (summary != null)
                          Text(
                            summary,
                            style: verre.text.footnote.copyWith(
                              color: verre.colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: verre.space.s5),
                  ],
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: VerreMetrics.episodeListMaxWidth,
                      ),
                      child: list,
                    ),
                  ),
                ],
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
    required this.series,
    required this.meta,
    required this.art,
    required this.play,
    required this.seasonPicker,
    required this.list,
    required this.onClose,
  });

  final TvSeries series;
  final List<String> meta;
  final Widget? art;
  final Widget play;
  final Widget? seasonPicker;
  final Widget list;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final colors = verre.colors;
    final margin = verre.space.s5;
    final padding = MediaQuery.paddingOf(context);
    final synopsis = series.synopsis;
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
            child: Text(series.title, style: verre.text.title1),
          ),
          if (meta.isNotEmpty) ...[
            SizedBox(height: verre.space.s3),
            Text(
              meta.join(' · '),
              style: verre.text.footnote.copyWith(color: colors.textSecondary),
            ),
          ],
          if (synopsis != null) ...[
            SizedBox(height: verre.space.s3),
            Text(
              synopsis,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: verre.text.body.copyWith(
                fontSize: VerreMetrics.detailBodyFontSizeMobile,
                height: VerreMetrics.detailBodyLineHeightMobile,
                color: colors.textSecondary,
              ),
            ),
          ],
          SizedBox(height: verre.space.s4),
          FocusTraversalGroup(child: play),
        ],
      ),
    );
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
              if (seasonPicker case final picker?) ...[
                SizedBox(height: verre.space.s2),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: picker,
                ),
              ],
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: list,
              ),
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
          Positioned(
            right: VerreMetrics.detailButtonInsetMobile,
            top: padding.top + VerreMetrics.detailButtonInsetMobile,
            child: FavoriteButton(
              channelKey: series.favoriteKey,
              size: VIconButtonSize.small,
            ),
          ),
        ],
      ),
    );
  }
}

/// Épisodes de la saison choisie, dans l'ordre (fiche Episode).
class _EpisodeList extends ConsumerWidget {
  const _EpisodeList({
    required this.episodes,
    required this.compact,
    required this.loading,
    required this.onPlay,
  });

  final List<Episode> episodes;
  final bool compact;

  /// `get_series_info` en cours, aucun épisode encore connu.
  final bool loading;
  final ValueChanged<Episode> onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    if (episodes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: verre.space.s5),
        child: Text(
          loading ? l10n.seriesLoadingEpisodes : l10n.seriesNoEpisodes,
          style: verre.text.body.copyWith(color: verre.colors.textSecondary),
        ),
      );
    }
    final posterImage = ref.watch(posterImageProvider);
    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, episode) in episodes.indexed)
            if (episode.isResumable ? episode.progress : null case final resume)
              VEpisode(
                title: episodeLabel(l10n, episode),
                meta: switch (episode.duration) {
                  final duration? => movieDuration(l10n, duration),
                  null => null,
                },
                description: episode.synopsis,
                image: posterImage(episode.thumbnail),
                // Entamé : son avancement (US08) ; vu : barre pleine.
                progress: resume != null
                    ? resume.fraction
                    : episode.seen
                    ? 1
                    : null,
                seenLabel: episode.seen ? l10n.episodeSeen : null,
                semanticLabel: resume == null
                    ? null
                    : [
                        episodeLabel(l10n, episode),
                        if (episode.duration case final duration?)
                          movieDuration(l10n, duration),
                        resumeAtLabel(l10n, resume),
                      ].join(', '),
                compact: compact,
                divider: index < episodes.length - 1,
                onPressed: () => onPlay(episode),
              ),
        ],
      ),
    );
  }
}
