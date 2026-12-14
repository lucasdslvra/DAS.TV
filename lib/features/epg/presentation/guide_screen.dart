import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/layout/image_sizing.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_epg_grid.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_settings_group.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../channels/domain/channel.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../channels/presentation/channels_screen.dart';
import '../../player/presentation/live_player_controller.dart';
import '../domain/programme.dart';
import 'default_guide_controller.dart';
import 'default_guide_settings.dart';
import 'epg_providers.dart';
import 'programme_labels.dart';

/// Jours du guide, par rapport à aujourd'hui : la veille, le jour et les
/// 2 jours suivants (RG5).
const List<int> guideDayOffsets = [-1, 0, 1, 2];

/// Écran Guide (US04 ; maquettes PC-06 et MO-06).
///
/// - Jours de la veille à J+2, « Maintenant » ramène sur l'heure courante
///   d'aujourd'hui. Ouverture sur aujourd'hui, à l'heure courante.
/// - PC : contrôle segmenté des jours, chips Favoris, Toutes et groupes
///   comme Direct ; un clic choisit un programme et l'affiche dans le
///   panneau du bas, double-clic, Entrée ou « Regarder » lancent la chaîne.
/// - Mobile : jours en chips, logos seuls ; un tap lance la chaîne.
/// - Chaîne sans guide : « Aucune information de programme » sur la ligne.
///   Aucun guide du tout : écran vide qui renvoie vers Sources.
/// - TV (TV-06, T10) : sans barre du haut ; en haut, l'aperçu du programme
///   focalisé (le focus le choisit), dessous les jours en chips et le
///   filtre des chaînes (dialogue), puis une grille de 2 h et 6 chaînes.
///   Le focus part du programme en cours de la première chaîne ; OK lance
///   la chaîne. Bouton rond « < » à gauche des jours : [onBack].
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({
    super.key,
    required this.onOpenPlayer,
    required this.onManageSources,
    this.topBar,
    this.onBack,
  });

  /// Ouvre le lecteur plein écran sur la chaîne lancée.
  final Future<void> Function() onOpenPlayer;

  /// Écran vide : ouvre Réglages › Sources.
  final VoidCallback onManageSources;

  /// Barre de navigation PC (PC-06).
  final Widget? topBar;

  /// TV : bouton retour (à l'Accueil, comme la touche Retour).
  final VoidCallback? onBack;

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

/// Programme choisi sur PC, avec sa chaîne.
typedef _Selection = ({Channel channel, Programme programme});

class _GuideScreenState extends ConsumerState<GuideScreen> {
  int _dayOffset = 0;
  ChannelFilter _filter = const AllChannels();
  _Selection? _selected;
  final _grid = VEpgGridController();

  /// TV : programme en cours de la première chaîne, focalisé une fois à
  /// l'ouverture.
  final _initialFocus = _InitialCellFocus();

  @override
  void initState() {
    super.initState();
    unawaited(_loadDefaultGuide());
  }

  Future<void> _loadDefaultGuide() async {
    try {
      await ref.read(defaultGuideControllerProvider.notifier).load();
    } on Object catch (error) {
      AppLog.warning('Guide par défaut : état illisible', error: error);
    }
  }

  @override
  void dispose() {
    _grid.dispose();
    _initialFocus.node.dispose();
    super.dispose();
  }

  void _showNow() {
    if (_dayOffset != 0) {
      // Le changement de jour reconstruit la grille, qui s'ouvre sur
      // l'heure courante.
      setState(() => _dayOffset = 0);
    } else {
      _grid.showTime(ref.read(clockProvider)());
    }
  }

  Future<void> _play(List<Channel> channels, Channel channel) async {
    final index = channels.indexWhere((c) => c.key == channel.key);
    if (index < 0) return;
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
    final formFactor = FormFactor.of(context);
    final mobile = formFactor == FormFactor.mobile;
    final tv = formFactor == FormFactor.tv;
    final now = ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();
    final today = localDay(now.toUtc());
    final days = [
      for (final offset in guideDayOffsets)
        DateTime(today.year, today.month, today.day + offset),
    ];
    final dayIndex = guideDayOffsets.indexOf(_dayOffset);
    final dayStart = days[dayIndex];
    final dayEnd = DateTime(dayStart.year, dayStart.month, dayStart.day + 1);
    final dayLabels = [for (final day in days) guideDayLabel(l10n, day, now)];

    void selectDay(int index) => setState(() {
      _dayOffset = guideDayOffsets[index];
      _selected = null;
    });

    final nowButton = VButton(
      label: l10n.guideNow,
      variant: VButtonVariant.plain,
      size: VButtonSize.small,
      onPressed: _showNow,
    );

    final hasGuide = ref.watch(hasGuideProvider).value;
    final channels = mobile
        ? ref.watch(channelsProvider(const AllChannels())).value
        : ref.watch(channelsProvider(_filter)).value;

    Widget content;
    if (hasGuide == false) {
      // Guide par défaut (ADR 0026) : proposé ici tant qu'il est éteint ;
      // allumé, son état (mise à jour, Wi-Fi) en note.
      final defaultGuide = ref.watch(defaultGuideControllerProvider);
      final offerDefault = defaultGuide.loaded && !defaultGuide.status.enabled;
      content = VEmptyState(
        icon: VIcons.guide,
        title: l10n.guideEmptyTitle,
        text: l10n.guideEmptyText,
        note: defaultGuide.status.enabled
            ? defaultGuideStatusLabel(l10n, defaultGuide, now)
            : null,
        actions: [
          if (offerDefault)
            VButton(
              label: l10n.guideEnableDefault,
              onPressed: () =>
                  ref.read(defaultGuideControllerProvider.notifier).enable(),
            ),
          VButton(
            label: l10n.guideManageSources,
            variant: VButtonVariant.plain,
            onPressed: widget.onManageSources,
          ),
        ],
      );
    } else if (channels == null || hasGuide == null) {
      content = const SizedBox.shrink();
    } else {
      final logoImage = ref.watch(channelLogoImageProvider);
      final list = channels;
      // Même heure de la journée que maintenant, sur le jour choisi.
      final initial = dayStart.add(
        now.difference(DateTime(now.year, now.month, now.day)),
      );
      content = VEpgGrid(
        key: ValueKey((dayStart, _filter)),
        start: dayStart,
        end: dayEnd,
        now: now,
        initialTime: initial,
        controller: _grid,
        visibleRows: tv ? VerreMetrics.tvGuideVisibleRows : null,
        rowCount: list.length,
        timeLabel: (time) => programmeTime(l10n, time.toUtc()),
        channelBuilder: (context, index) {
          final channel = list[index];
          return VEpgChannel(
            name: channel.name,
            logo: VChannelLogo(
              name: channel.name,
              image: logoImage(channel.logo),
              size: VChannelLogoSize.extraSmall,
            ),
          );
        },
        rowBuilder: (context, index) {
          final channel = list[index];
          return _GuideRow(
            channel: channel,
            from: dayStart.toUtc(),
            to: dayEnd.toUtc(),
            now: now,
            selected: _selected?.channel.key == channel.key
                ? _selected?.programme
                : null,
            onPressed: (programme) {
              if (mobile || tv) {
                unawaited(_play(list, channel));
              } else {
                setState(
                  () => _selected = (channel: channel, programme: programme),
                );
              }
            },
            onPlay: mobile || tv ? null : () => unawaited(_play(list, channel)),
            // TV : l'aperçu suit le focus (TV-06).
            onFocused: tv
                ? (programme) => setState(
                    () => _selected = (channel: channel, programme: programme),
                  )
                : null,
            initialFocus: tv && index == 0 && dayIndex == 1
                ? _initialFocus
                : null,
          );
        },
      );
    }

    if (mobile) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VMobileHeader(
              title: l10n.navGuide,
              actions: [if (hasGuide ?? false) nowButton],
              bottom: [
                if (hasGuide ?? false)
                  VChips(
                    semanticLabel: l10n.guideDay,
                    labels: dayLabels,
                    selectedIndex: dayIndex,
                    onSelected: selectDay,
                  ),
              ],
            ),
            SizedBox(height: verre.space.s3),
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: verre.space.s3),
                child: content,
              ),
            ),
          ],
        ),
      );
    }

    if (tv) {
      return _buildTv(
        context,
        content: content,
        hasGuide: hasGuide ?? false,
        dayLabels: dayLabels,
        dayIndex: dayIndex,
        onSelectDay: selectDay,
        channelCount: channels?.length,
      );
    }

    final groups = ref.watch(channelGroupsProvider).value ?? const [];
    var filter = _filter;
    if (filter case GroupChannels(:final group) when !groups.contains(group)) {
      filter = const AllChannels();
    }
    final filters = <ChannelFilter>[
      const FavoriteChannels(),
      const AllChannels(),
      for (final group in groups) GroupChannels(group),
    ];
    final selected = _selected;
    final topBar = widget.topBar;
    final body = Padding(
      padding: EdgeInsets.fromLTRB(
        verre.space.s12,
        verre.space.s10,
        verre.space.s12,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: verre.space.s4,
            runSpacing: verre.space.s4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.guideTitle, style: verre.text.title2),
              ),
              if (hasGuide ?? false)
                Wrap(
                  spacing: verre.space.s3,
                  runSpacing: verre.space.s3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    VSegmented(
                      semanticLabel: l10n.guideDay,
                      labels: dayLabels,
                      selectedIndex: dayIndex,
                      expand: false,
                      onSelected: selectDay,
                    ),
                    nowButton,
                  ],
                ),
            ],
          ),
          if (hasGuide ?? false) ...[
            SizedBox(height: verre.space.s5),
            VChips(
              semanticLabel: l10n.channelsGroups,
              labels: [
                l10n.channelsFavorites,
                l10n.channelsAll,
                for (final group in groups) group ?? l10n.channelsUngrouped,
              ],
              selectedIndex: filters.indexOf(filter),
              onSelected: (index) => setState(() {
                _filter = filters[index];
                _selected = null;
              }),
            ),
          ],
          SizedBox(height: verre.space.s5),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: content),
                if (selected != null && channels != null)
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: verre.space.s8,
                    child: _SelectionDetails(
                      selection: selected,
                      onWatch: () =>
                          unawaited(_play(channels, selected.channel)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (topBar == null) return Scaffold(body: SafeArea(child: body));
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          topBar,
          Expanded(child: body),
        ],
      ),
    );
  }

  /// Choisit le filtre des chaînes (TV) dans un dialogue.
  Future<void> _chooseFilter(List<ChannelFilter> filters) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showVDialog<ChannelFilter?>(
      context,
      title: l10n.guideChannelsFilter,
      content: (dialogContext) => VSettingsGroup(
        children: [
          for (final filter in filters)
            VSettingsRow.choice(
              label: channelFilterLabel(l10n, filter),
              selected: filter == _filter,
              onPressed: () => Navigator.of(dialogContext).pop(filter),
            ),
        ],
      ),
      actions: [VDialogAction(label: l10n.actionCancel, value: null)],
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _filter = chosen;
      _selected = null;
    });
  }

  /// Mise en page TV (TV-06).
  Widget _buildTv(
    BuildContext context, {
    required Widget content,
    required bool hasGuide,
    required List<String> dayLabels,
    required int dayIndex,
    required ValueChanged<int> onSelectDay,
    required int? channelCount,
  }) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final groups = ref.watch(channelGroupsProvider).value ?? const [];
    final filters = <ChannelFilter>[
      const FavoriteChannels(),
      const AllChannels(),
      for (final group in groups) GroupChannels(group),
    ];
    final selected = _selected;
    final onBack = widget.onBack;
    final back = onBack == null
        ? null
        : VIconButton(
            icon: VIcons.left,
            semanticLabel: l10n.actionBack,
            variant: VIconButtonVariant.solid,
            size: VIconButtonSize.small,
            onPressed: onBack,
          );
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: verre.space.tv,
          vertical: VerreMetrics.tvSafeVertical,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!hasGuide && back != null)
              Align(alignment: AlignmentDirectional.centerStart, child: back),
            if (hasGuide) ...[
              SizedBox(
                height: VerreMetrics.tvGuidePreviewHeight,
                child: selected == null
                    ? null
                    : _TvGuidePreview(selection: selected),
              ),
              const SizedBox(height: VerreMetrics.tvGuideBlockGap),
              Row(
                children: [
                  if (back != null) ...[back, SizedBox(width: verre.space.s6)],
                  Expanded(
                    child: VChips(
                      semanticLabel: l10n.guideDay,
                      labels: dayLabels,
                      selectedIndex: dayIndex,
                      onSelected: onSelectDay,
                    ),
                  ),
                  SizedBox(width: verre.space.s6),
                  VButton(
                    label: [
                      channelFilterLabel(l10n, _filter),
                      if (channelCount != null)
                        l10n.channelsCount(channelCount),
                    ].join(' · '),
                    variant: VButtonVariant.glass,
                    size: VButtonSize.small,
                    onPressed: () => unawaited(_chooseFilter(filters)),
                  ),
                ],
              ),
              const SizedBox(height: VerreMetrics.tvGuideBlockGap),
            ],
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

/// Focus initial du Guide TV : donné une seule fois, au programme en cours
/// de la première chaîne, dès qu'il est affiché. Le nœud reste attaché à ce
/// programme ensuite, pour ne pas perdre le focus au rendu suivant.
class _InitialCellFocus {
  final node = FocusNode(debugLabel: 'guide initial cell');
  Programme? target;
  bool _requested = false;

  /// Programme qui porte [node] parmi [programmes] (le premier pas encore
  /// fini, choisi une fois) ; demande le focus après l'image en cours.
  Programme? targetIn(List<Programme> programmes, DateTime now) {
    target ??= programmes.where((p) => !p.isPastAt(now)).firstOrNull;
    if (target != null && !_requested) {
      _requested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (node.context != null) node.requestFocus();
      });
    }
    return target;
  }
}

/// Aperçu du programme focalisé (TV-06) : badge et horaires, titre,
/// description, aide « OK pour regarder », image du programme (logo de la
/// chaîne à défaut) à droite.
class _TvGuidePreview extends ConsumerWidget {
  const _TvGuidePreview({required this.selection});

  final _Selection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final colors = verre.colors;
    final logoImage = ref.watch(channelLogoImageProvider);
    final now = ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();
    final (:channel, :programme) = selection;
    final image = logoImage(programme.image);
    final description = programme.description;
    return Semantics(
      container: true,
      liveRegion: true,
      label: l10n.guideSelectedProgramme,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (programme.isLiveAt(now)) ...[
                      VBadge(
                        label: l10n.playerLiveBadge,
                        tone: VBadgeTone.live,
                      ),
                      SizedBox(width: verre.space.s4),
                    ],
                    Flexible(
                      child: Text(
                        [
                          channel.name,
                          programmeRange(l10n, programme),
                          ?programme.category,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: verre.text.tvCaption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: verre.space.s3),
                Text(
                  programme.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: verre.text.tvDisplay.copyWith(
                    fontSize: VerreMetrics.tvGuideTitleFontSize,
                    height: VerreMetrics.tvGuideTitleLineHeight,
                  ),
                ),
                if (description != null) ...[
                  SizedBox(height: verre.space.s3),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: VerreMetrics.tvGuideTextMaxWidth,
                    ),
                    child: Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: verre.text.tvBody.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: verre.space.s3),
                Text(
                  l10n.guideTvHint,
                  style: verre.text.tvCaption.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: VerreMetrics.tvGuidePreviewGap),
          SizedBox(
            width: VerreMetrics.tvGuidePreviewImageWidth,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                VerreMetrics.tvGuidePreviewImageRadius,
              ),
              child: ColoredBox(
                color: colors.surface1,
                child: image == null
                    ? Center(
                        child: VChannelLogo(
                          name: channel.name,
                          image: logoImage(channel.logo),
                        ),
                      )
                    : Image(
                        // Décodée à la taille affichée (ADR 0034).
                        image: ResizeImage.resizeIfNeeded(
                          imageCacheWidth(
                            context,
                            VerreMetrics.tvGuidePreviewImageWidth,
                          ),
                          null,
                          image,
                        ),
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Programmes d'une chaîne sur la journée affichée.
class _GuideRow extends ConsumerWidget {
  const _GuideRow({
    required this.channel,
    required this.from,
    required this.to,
    required this.now,
    required this.selected,
    required this.onPressed,
    required this.onPlay,
    this.onFocused,
    this.initialFocus,
  });

  final Channel channel;
  final DateTime from;
  final DateTime to;
  final DateTime now;
  final Programme? selected;
  final ValueChanged<Programme> onPressed;

  /// Double-clic ou Entrée (PC) : lance la chaîne.
  final VoidCallback? onPlay;

  /// TV : un programme prend le focus.
  final ValueChanged<Programme>? onFocused;

  /// TV, première chaîne : son programme en cours prend le focus.
  final _InitialCellFocus? initialFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final guideId = channel.guideId;
    final programmes = guideId == null
        ? const <Programme>[]
        : ref
                  .watch(
                    guideDayProvider((guideId: guideId, from: from, to: to)),
                  )
                  .value ??
              const <Programme>[];
    final initialFocus = this.initialFocus;
    final onFocused = this.onFocused;
    // Programme qui reçoit le focus initial : celui en cours, sinon le
    // premier à venir.
    final initialProgramme = initialFocus?.targetIn(programmes, now);
    return VEpgRow(
      emptyLabel: mobile
          ? l10n.guideNoInformationShort
          : l10n.guideNoInformation,
      cells: [
        for (final programme in programmes)
          VEpgCell(
            start: programme.start.toLocal(),
            end: programme.end.toLocal(),
            title: programme.title,
            time: programmeRange(l10n, programme),
            compactTime: programmeTime(l10n, programme.start),
            state: programme.isPastAt(now)
                ? VEpgCellState.past
                : programme.isLiveAt(now)
                ? VEpgCellState.now
                : VEpgCellState.upcoming,
            selected: programme == selected,
            semanticLabel: l10n.guideCellSemantics(
              programme.title,
              channel.name,
              programmeRange(l10n, programme),
            ),
            onPressed: () => onPressed(programme),
            onDoublePressed: onPlay,
            onSubmitted: onPlay,
            onFocused: onFocused == null ? null : () => onFocused(programme),
            focusNode: programme == initialProgramme
                ? initialFocus!.node
                : null,
          ),
      ],
    );
  }
}

/// Panneau du programme choisi (PC-06).
class _SelectionDetails extends ConsumerWidget {
  const _SelectionDetails({required this.selection, required this.onWatch});

  final _Selection selection;
  final VoidCallback onWatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final logoImage = ref.watch(channelLogoImageProvider);
    final (:channel, :programme) = selection;
    return VEpgDetails(
      logo: VChannelLogo(name: channel.name, image: logoImage(channel.logo)),
      kicker: [
        channel.name,
        programmeRange(l10n, programme),
        ?programme.category,
      ].join(' · '),
      title: programme.title,
      description: programme.description,
      action: VButton(
        label: l10n.guideWatch,
        icon: VIcons.play,
        size: VButtonSize.small,
        onPressed: onWatch,
      ),
    );
  }
}
