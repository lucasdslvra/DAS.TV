import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_epg_grid.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../channels/domain/channel.dart';
import '../../channels/presentation/channels_providers.dart';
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
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({
    super.key,
    required this.onOpenPlayer,
    required this.onManageSources,
    this.topBar,
  });

  /// Ouvre le lecteur plein écran sur la chaîne lancée.
  final Future<void> Function() onOpenPlayer;

  /// Écran vide : ouvre Réglages › Sources.
  final VoidCallback onManageSources;

  /// Barre de navigation PC (PC-06).
  final Widget? topBar;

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
    final mobile = FormFactor.of(context) == FormFactor.mobile;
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
              if (mobile) {
                unawaited(_play(list, channel));
              } else {
                setState(
                  () => _selected = (channel: channel, programme: programme),
                );
              }
            },
            onPlay: mobile ? null : () => unawaited(_play(list, channel)),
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
  });

  final Channel channel;
  final DateTime from;
  final DateTime to;
  final DateTime now;
  final Programme? selected;
  final ValueChanged<Programme> onPressed;

  /// Double-clic ou Entrée (PC) : lance la chaîne.
  final VoidCallback? onPlay;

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
