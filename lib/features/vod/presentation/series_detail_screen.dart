import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/layout/image_sizing.dart';
import '../../../core/design/layout/v_tv_focus_keeper.dart';
import '../../../core/design/layout/v_tv_initial_focus.dart';
import '../../../core/design/layout/v_tv_row_snap.dart';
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
    final formFactor = FormFactor.of(context);
    final mobile = formFactor == FormFactor.mobile;
    final tv = formFactor == FormFactor.tv;
    final posterImage = ref.watch(posterImageProvider);
    final thumbnail = ref.watch(seriesImageProvider)(series);
    final backdrop = posterImage(series.backdrop, full: true);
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
    // Plus de 4 saisons : des chips qui défilent, aussi sur PC. TV : des
    // chips (TV-10).
    final seasonPicker = seasons.length < 2
        ? null
        : mobile || tv || seasons.length > VSegmented.maxSegments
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
    if (tv) {
      return _TvDetail(
        series: series,
        meta: meta,
        art: art,
        play: play,
        seasonPicker: seasonPicker,
        list: list,
      );
    }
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

/// Fiche série TV (TV-10, T10) : image de fond sous un voile qui fonce à
/// gauche ; en haut, colonne de texte (année, saisons, genre, titre,
/// résumé, Reprendre et favori) ; en dessous, saisons en chips puis les
/// épisodes, qui dépassent du bas de l'écran (écart du 14/12/2026 : la
/// maquette les met à droite). Les saisons se calent en haut quand elles
/// prennent le focus, le hero revient quand Reprendre le reprend ; ↑/↓
/// passent d'une ligne à la suivante (actions, saisons, épisodes). Pas de
/// barre : Retour ramène à la liste.
class _TvDetail extends StatefulWidget {
  const _TvDetail({
    required this.series,
    required this.meta,
    required this.art,
    required this.play,
    required this.seasonPicker,
    required this.list,
  });

  final TvSeries series;
  final List<String> meta;
  final Widget? art;
  final Widget play;
  final Widget? seasonPicker;
  final Widget list;

  @override
  State<_TvDetail> createState() => _TvDetailState();
}

class _TvDetailState extends State<_TvDetail> {
  final _page = FocusNode(
    debugLabel: 'series page',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final series = widget.series;
    final meta = widget.meta;
    final verre = context.verre;
    final onMedia = verre.colors.onMedia;
    final margin = verre.space.tv;
    final height = MediaQuery.sizeOf(context).height;
    final synopsis = series.synopsis;
    final seasonPicker = widget.seasonPicker;
    final hero = SizedBox(
      height: height - VerreMetrics.tvSeriesEpisodesPeek,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          margin,
          VerreMetrics.tvSafeVertical,
          margin,
          VerreMetrics.tvSeriesHeroBottom,
        ),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: SizedBox(
            width: VerreMetrics.tvSeriesColumnWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (meta.isNotEmpty) ...[
                  DefaultTextStyle.merge(
                    style: verre.text.callout.copyWith(
                      fontSize: VerreMetrics.detailMetaFontSizeTv,
                      color: onMedia.withValues(
                        alpha: VerreMetrics.heroOnMediaSecondaryOpacity,
                      ),
                    ),
                    child: Wrap(
                      spacing: VerreMetrics.detailMetaGapTv,
                      runSpacing: VerreMetrics.detailMetaRunGapTv,
                      children: [for (final text in meta) Text(text)],
                    ),
                  ),
                  const SizedBox(height: VerreMetrics.tvSeriesBlockGap),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    series.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: verre.text.tvDisplay.copyWith(color: onMedia),
                  ),
                ),
                if (synopsis != null && synopsis.trim().isNotEmpty) ...[
                  const SizedBox(height: VerreMetrics.tvSeriesBlockGap),
                  Text(
                    synopsis,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: verre.text.tvBody.copyWith(
                      color: onMedia.withValues(
                        alpha: VerreMetrics.heroOnMediaSecondaryOpacity,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: VerreMetrics.tvSeriesBlockGap),
                FocusTraversalGroup(
                  child: Row(
                    children: [
                      Flexible(child: VTvInitialFocus(child: widget.play)),
                      const SizedBox(width: VerreMetrics.heroActionsGapTv),
                      FavoriteButton(
                        channelKey: series.favoriteKey,
                        size: VIconButtonSize.large,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ?widget.art,
          const DecoratedBox(
            decoration: BoxDecoration(gradient: VerreMetrics.tvSeriesScrim),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: VerreMetrics.tvSeriesBottomScrim,
            ),
          ),
          Focus(
            focusNode: _page,
            includeSemantics: false,
            onKeyEvent: (node, event) => keepVerticalFocusIn(_page, event),
            child: ListView(
              padding: const EdgeInsets.only(
                bottom: VerreMetrics.tvSafeVertical,
              ),
              children: [
                VTvRowSnap(child: hero),
                // Un écran réservé : les saisons se calent en haut même
                // avec peu d'épisodes.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: height - 2 * VerreMetrics.tvSafeVertical,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: margin),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (seasonPicker != null) ...[
                          VTvRowSnap(
                            inset: VerreMetrics.tvSafeVertical,
                            child: seasonPicker,
                          ),
                          const SizedBox(height: VerreMetrics.tvSeriesBlockGap),
                        ],
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: VerreMetrics.tvSeriesEpisodeListMaxWidth,
                          ),
                          child: widget.list,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
                // Comme l'image de fond : avant les affiches en attente.
                image: posterImage(episode.thumbnail, priority: true),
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
