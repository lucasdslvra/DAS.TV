import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/theme/verre_theme_data.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_channel_row.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_search_field.dart';
import '../../../core/design/widgets/v_settings_group.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/name_normalizer.dart';
import '../../epg/presentation/channel_schedule_builder.dart';
import '../../epg/presentation/epg_providers.dart';
import '../../epg/presentation/programme_labels.dart';
import '../../epg/presentation/up_next_list.dart';
import '../../player/presentation/live_player_controller.dart';
import '../../player/presentation/playback_status_view.dart';
import '../../player/presentation/player_providers.dart';
import '../domain/channel.dart';
import 'channels_providers.dart';
import 'favorite_button.dart';

/// Largeur maximale de la colonne des chaînes sur PC (maquette PC-05).
const double _desktopListMaxWidth = 460;

/// Largeur minimale de la colonne des chaînes à côté de l'aperçu (PC-05 :
/// `flex: 1 1 380px`).
const double _desktopListMinWidth = 380;

/// Largeur minimale de l'aperçu (PC-05 : `flex: 999 1 520px`). En dessous,
/// pas d'aperçu : un clic ouvre directement le plein écran.
const double _previewMinWidth = 520;

/// Attente après la dernière frappe avant de lancer la recherche.
const Duration _searchDebounce = Duration(milliseconds: 150);

/// Écran Direct : chaînes groupées par `group-title` (US01 ; maquettes
/// PC-05 et MO-05).
///
/// Chips « Favoris », « Toutes », puis un chip par groupe, dans l'ordre
/// d'apparition dans la playlist, « Sans groupe » en dernier. Programme en
/// cours, heure de fin et progression sous chaque chaîne qui a un guide
/// (US04).
///
/// Recherche (US03) : dès le 2e caractère, sur toutes les chaînes des
/// sources actives quel que soit le chip choisi ; choisir un chip efface la
/// recherche. Favoris : onglet trié par date d'ajout ; le cœur est dans
/// l'aperçu PC et dans le lecteur.
///
/// Lecture (US02) : la liste affichée devient la file de zapping.
/// - Mobile : un tap ouvre le lecteur plein écran.
/// - PC : un clic lance la chaîne dans l'aperçu à droite ; double-clic,
///   Entrée ou « Plein écran » ouvrent le plein écran, d'où l'on revient à
///   l'aperçu sans couper la lecture. Fenêtre trop étroite pour l'aperçu :
///   un clic ouvre le plein écran.
///
/// Hors aperçu, la lecture s'arrête à la fermeture du lecteur.
///
/// Navigation (US14) : barre du haut sur PC ([topBar], PC-05), boutons
/// icône de l'en-tête sur mobile ([headerActions]) ; la barre d'onglets
/// mobile est posée par le shell.
///
/// TV (T10, écart du 13/12/2026, au lieu de TV-05) : deux niveaux.
/// - Niveau 1 ([onOpenGroup]) : barre du haut, puis Favoris, Toutes les
///   chaînes, chaque groupe et « Sans groupe » sur deux colonnes, avec
///   leur nombre de chaînes ; OK ouvre les chaînes du groupe.
/// - Niveau 2 ([onBack]) : chaînes de [initialFilter] comme sur PC, liste
///   et aperçu, sans chips ni recherche (le clavier du système couvrirait
///   l'écran ; la Recherche a son clavier). OK lance la chaîne dans
///   l'aperçu, OK sur la chaîne en cours ouvre le plein écran. Retour, ou
///   le bouton rond « < », revient aux catégories.
class ChannelsScreen extends ConsumerStatefulWidget {
  const ChannelsScreen({
    super.key,
    required this.onAddSource,
    required this.onOpenPlayer,
    this.initialFilter = const AllChannels(),
    this.topBar,
    this.headerActions = const [],
    this.onOpenGroup,
    this.onBack,
  });

  /// TV, niveau 1 : ouvre les chaînes d'un filtre (favoris, toutes, groupe).
  final ValueChanged<ChannelFilter>? onOpenGroup;

  /// TV, niveau 2 : revient aux catégories.
  final VoidCallback? onBack;

  final VoidCallback onAddSource;

  /// Chip choisi à l'ouverture : « Toutes », ou « Favoris » depuis le lien
  /// « Tout voir » de l'Accueil.
  final ChannelFilter initialFilter;

  /// Barre de navigation PC, au-dessus de la liste.
  final Widget? topBar;

  /// Boutons icône de l'en-tête mobile, après « Ajouter une source ».
  final List<Widget> headerActions;

  /// Ouvre le lecteur plein écran ; se termine à sa fermeture.
  final Future<void> Function() onOpenPlayer;

  @override
  ConsumerState<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends ConsumerState<ChannelsScreen> {
  late ChannelFilter _filter = widget.initialFilter;
  late final LivePlayerController _player;

  final _search = TextEditingController();
  Timer? _searchTimer;

  /// Recherche en cours, après l'attente de [_searchDebounce].
  String _query = '';

  /// L'aperçu PC est affiché : la lecture y continue après le plein écran.
  bool _previewShown = false;

  /// TV, niveau 2 : première chaîne, focalisée une fois à l'ouverture.
  final _firstRow = FocusNode(debugLabel: 'first channel');
  bool _firstRowFocused = false;

  @override
  void initState() {
    super.initState();
    _player = ref.read(livePlayerProvider.notifier);
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    _firstRow.dispose();
    // Après le démontage : Riverpod refuse une modification pendant le build.
    scheduleMicrotask(() => unawaited(_player.close()));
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

  void _selectChip(ChannelFilter filter) {
    _searchTimer?.cancel();
    _search.clear();
    setState(() {
      _filter = filter;
      _query = '';
    });
  }

  String get _appLanguage => Localizations.localeOf(context).languageCode;

  void _play(List<Channel> channels, int index) {
    unawaited(_player.start(channels, index, appLanguage: _appLanguage));
  }

  Future<void> _openFullscreen(List<Channel> channels, int index) async {
    final current = ref.read(livePlayerProvider).channel;
    if (current?.key != channels[index].key) _play(channels, index);
    await _openPlayerRoute();
  }

  Future<void> _openPlayerRoute() async {
    await widget.onOpenPlayer();
    if (mounted && !_previewShown) await _player.close();
  }

  /// TV : OK sur la chaîne déjà en lecture dans l'aperçu ouvre le plein
  /// écran ; sur une autre, la lance dans l'aperçu.
  void _tvPress(List<Channel> channels, int index) {
    final current = ref.read(livePlayerProvider).channel;
    if (current?.key == channels[index].key) {
      unawaited(_openPlayerRoute());
    } else {
      _play(channels, index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formFactor = FormFactor.of(context);
    if (formFactor == FormFactor.tv) {
      final onBack = widget.onBack;
      if (onBack != null) return _buildTvChannels(context, onBack);
    }
    // TV et PC (demande du 14/12/2026) : les catégories d'abord.
    final onOpenGroup = widget.onOpenGroup;
    if (formFactor != FormFactor.mobile && onOpenGroup != null) {
      _previewShown = false;
      return _Categories(
        topBar: widget.topBar,
        onOpen: onOpenGroup,
        onAddSource: widget.onAddSource,
      );
    }
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = formFactor == FormFactor.mobile;
    final groups = ref.watch(channelGroupsProvider).value ?? const [];

    // Groupe disparu (source désactivée, US11) : retour à « Toutes ».
    var filter = _filter;
    if (filter case GroupChannels(:final group)
        when !groups.contains(group) && groups.isNotEmpty) {
      filter = const AllChannels();
    }
    final filters = <ChannelFilter>[
      const FavoriteChannels(),
      const AllChannels(),
      for (final group in groups) GroupChannels(group),
    ];
    final chips = VChips(
      semanticLabel: l10n.channelsGroups,
      labels: [
        l10n.channelsFavorites,
        l10n.channelsAll,
        for (final group in groups) group ?? l10n.channelsUngrouped,
      ],
      selectedIndex: filters.indexOf(filter),
      onSelected: (index) => _selectChip(filters[index]),
    );
    final search = SearchChannels(_query);
    final shown = search.isActive && widget.onBack == null ? search : filter;
    final searchField = VSearchField(
      label: l10n.channelsSearch,
      placeholder: l10n.channelsSearch,
      clearLabel: l10n.actionClearSearch,
      controller: _search,
      onChanged: _onSearchChanged,
    );
    final addButton = VIconButton(
      icon: VIcons.plus,
      semanticLabel: l10n.actionAddSource,
      variant: VIconButtonVariant.solid,
      size: VIconButtonSize.small,
      onPressed: widget.onAddSource,
    );
    _ChannelList list({required bool preview}) => _ChannelList(
      filter: shown,
      card: !mobile,
      onAddSource: widget.onAddSource,
      onPressed: preview ? _play : _openFullscreen,
      onFullscreen: preview ? _openFullscreen : null,
    );

    if (mobile) {
      _previewShown = false;
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VMobileHeader(
              title: l10n.navLive,
              actions: [addButton, ...widget.headerActions],
              bottom: [searchField, chips],
            ),
            SizedBox(height: verre.space.s2),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: verre.space.s5),
                child: list(preview: false),
              ),
            ),
          ],
        ),
      );
    }

    // PC, niveau 2 (demande du 14/12/2026) : chaînes de la catégorie
    // choisie, sans chips ni recherche, bouton retour rond.
    final onBack = widget.onBack;
    final count = onBack == null
        ? ref.watch(channelCountProvider).value
        : ref.watch(channelsProvider(filter)).value?.length;
    final topBar = widget.topBar;
    final body = SafeArea(
      top: topBar == null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          verre.space.s12,
          verre.space.s10,
          verre.space.s12,
          0,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth;
            final gap = verre.space.s10;
            final preview =
                available >= _desktopListMinWidth + gap + _previewMinWidth;
            _previewShown = preview;
            final listWidth = preview
                ? (available - gap - _previewMinWidth).clamp(
                    _desktopListMinWidth,
                    _desktopListMaxWidth,
                  )
                : _desktopListMaxWidth;
            final column = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (onBack != null) ...[
                      VIconButton(
                        icon: VIcons.left,
                        semanticLabel: l10n.actionBack,
                        variant: VIconButtonVariant.solid,
                        onPressed: onBack,
                      ),
                      SizedBox(width: verre.space.s4),
                    ],
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          onBack == null
                              ? l10n.navLive
                              : channelFilterLabel(l10n, filter),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: verre.text.title2,
                        ),
                      ),
                    ),
                    if (count != null)
                      Text(
                        l10n.channelsCount(count),
                        style: verre.text.footnote.copyWith(
                          color: verre.colors.textTertiary,
                        ),
                      ),
                    SizedBox(width: verre.space.s3),
                    addButton,
                  ],
                ),
                SizedBox(height: verre.space.s4),
                if (onBack == null) ...[
                  searchField,
                  SizedBox(height: verre.space.s4),
                  chips,
                  SizedBox(height: verre.space.s4),
                ],
                Expanded(child: list(preview: preview)),
              ],
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: listWidth),
                  child: column,
                ),
                if (preview) ...[
                  SizedBox(width: gap),
                  Expanded(child: _LivePreview(onFullscreen: _openPlayerRoute)),
                ],
              ],
            );
          },
        ),
      ),
    );
    if (topBar == null) return Scaffold(body: body);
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

  /// TV, niveau 2 : chaînes de [ChannelsScreen.initialFilter], liste de
  /// 640 px et aperçu (PC-05 sans chips ni recherche).
  Widget _buildTvChannels(BuildContext context, VoidCallback onBack) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final filter = widget.initialFilter;
    final count = ref.watch(channelsProvider(filter)).value?.length;
    _previewShown = true;
    if (count == null) return const Scaffold();
    // La première chaîne prend le focus une fois la liste affichée (le
    // bouton retour, premier dans l'ordre de lecture, l'aurait sinon).
    if (!_firstRowFocused && count > 0) {
      _firstRowFocused = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _firstRow.context != null) _firstRow.requestFocus();
      });
    }
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          verre.space.tv,
          VerreMetrics.tvSafeVertical,
          verre.space.tv,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: VerreMetrics.tvChannelListWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      VIconButton(
                        icon: VIcons.left,
                        semanticLabel: l10n.actionBack,
                        variant: VIconButtonVariant.solid,
                        onPressed: onBack,
                      ),
                      SizedBox(width: verre.space.s5),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            channelFilterLabel(l10n, filter),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: verre.text.tvTitle,
                          ),
                        ),
                      ),
                      ...[
                        SizedBox(width: verre.space.s4),
                        Text(
                          l10n.channelsCount(count),
                          style: verre.text.tvCaption.copyWith(
                            color: verre.colors.textTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: verre.space.s6),
                  Expanded(
                    child: _ChannelList(
                      filter: filter,
                      card: true,
                      firstFocusNode: _firstRow,
                      onAddSource: widget.onAddSource,
                      onPressed: _tvPress,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: verre.space.s16),
            Expanded(child: _LivePreview(onFullscreen: _openPlayerRoute)),
          ],
        ),
      ),
    );
  }
}

/// Nom d'un filtre de chaînes : « Favoris », « Toutes les chaînes », le
/// groupe ou « Sans groupe » (Direct TV, T10).
String channelFilterLabel(AppLocalizations l10n, ChannelFilter filter) =>
    switch (filter) {
      FavoriteChannels() => l10n.channelsFavorites,
      AllChannels() || SearchChannels() => l10n.channelsAllChannels,
      GroupChannels(:final group) => group ?? l10n.channelsUngrouped,
    };

/// Direct, niveau 1 sur TV (T10) et sur PC (demande du 14/12/2026) :
/// barre du haut, titre et nombre de chaînes (et « Ajouter une source » sur
/// PC), puis les catégories sur deux colonnes. La grille défile avec ↑ ↓,
/// ← → passent d'une colonne à l'autre. Chaque catégorie est une ligne de
/// la fiche Groupe de réglages (nom, nombre de chaînes, chevron) ; la
/// première prend le focus à l'ouverture.
class _Categories extends ConsumerWidget {
  const _Categories({
    required this.topBar,
    required this.onOpen,
    required this.onAddSource,
  });

  final Widget? topBar;
  final ValueChanged<ChannelFilter> onOpen;
  final VoidCallback onAddSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final groups = ref.watch(channelGroupCountsProvider).value;
    final total = ref.watch(channelCountProvider).value;
    final favorites = ref
        .watch(channelsProvider(const FavoriteChannels()))
        .value
        ?.length;
    final entries = <(ChannelFilter, int?)>[
      (const FavoriteChannels(), favorites),
      (const AllChannels(), total),
      for (final group in groups ?? const <ChannelGroupCount>[])
        (GroupChannels(group.group), group.count),
    ];
    final topBar = this.topBar;
    final margin = tv ? verre.space.tv : verre.space.s12;
    final bottom = tv ? VerreMetrics.tvSafeVertical : verre.space.s12;
    final countText = total == null
        ? null
        : Text(
            l10n.channelsCount(total),
            style: (tv ? verre.text.tvCaption : verre.text.footnote).copyWith(
              color: verre.colors.textTertiary,
            ),
          );
    Widget cell(int index) {
      final (filter, count) = entries[index];
      return DecoratedBox(
        decoration: BoxDecoration(
          color: verre.colors.surface1,
          borderRadius: BorderRadius.circular(
            tv ? VerreMetrics.settingsRowRadiusTv : verre.radius.md,
          ),
        ),
        child: VSettingsRow.link(
          label: channelFilterLabel(l10n, filter),
          value: count?.toString(),
          autofocus: index == 0,
          onPressed: () => onOpen(filter),
        ),
      );
    }

    // TV : grille à hauteur fixe, les lignes grandissent au focus sans être
    // rognées.
    Widget tvGrid() => GridView.builder(
      clipBehavior: Clip.none,
      padding: EdgeInsets.fromLTRB(margin, 0, margin, bottom),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: VerreMetrics.tvCategoryColumnGap,
        mainAxisSpacing: VerreMetrics.tvCategoryRowGap,
        mainAxisExtent: MediaQuery.textScalerOf(context)
            .scale(VerreMetrics.settingsRowMinHeightTv),
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) => cell(index),
    );

    // PC : deux colonnes ; chaque ligne garde sa hauteur naturelle (texte
    // agrandi, noms longs).
    final pairs = (entries.length + 1) ~/ 2;
    Widget desktopList() => ListView.separated(
      padding: EdgeInsets.fromLTRB(margin, 0, margin, bottom),
      itemCount: pairs,
      separatorBuilder: (_, _) => SizedBox(height: verre.space.s2),
      itemBuilder: (context, row) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: cell(row * 2)),
          SizedBox(width: verre.space.s6),
          Expanded(
            child: row * 2 + 1 < entries.length
                ? cell(row * 2 + 1)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?topBar,
          Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              tv ? VerreMetrics.tvChipsTop : verre.space.s10,
              margin,
              verre.space.s6,
            ),
            child: Row(
              crossAxisAlignment: tv
                  ? CrossAxisAlignment.baseline
                  : CrossAxisAlignment.center,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.navLive,
                      style: tv ? verre.text.tvTitle : verre.text.title2,
                    ),
                  ),
                ),
                ?countText,
                if (!tv) ...[
                  SizedBox(width: verre.space.s3),
                  VIconButton(
                    icon: VIcons.plus,
                    semanticLabel: l10n.actionAddSource,
                    variant: VIconButtonVariant.solid,
                    size: VIconButtonSize.small,
                    onPressed: onAddSource,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: total == 0
                ? VEmptyState(icon: VIcons.live, title: l10n.channelsEmpty)
                : Semantics(
                    container: true,
                    label: l10n.channelsGroups,
                    child: FocusTraversalGroup(
                      child: tv ? tvGrid() : desktopList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Liste paresseuse des chaînes d'un filtre (`ListView.builder`, hauteur
/// de ligne fixée par un prototype : 10 000 lignes défilent sans mesure).
///
/// Pendant le chargement d'un autre filtre (frappe dans la recherche, chip),
/// la liste précédente reste affichée : pas d'écran vide d'une image.
class _ChannelList extends ConsumerStatefulWidget {
  const _ChannelList({
    required this.filter,
    required this.card,
    required this.onAddSource,
    required this.onPressed,
    this.onFullscreen,
    this.firstFocusNode,
  });

  final ChannelFilter filter;
  final bool card;

  /// Nœud de focus de la première chaîne (TV, niveau 2 : elle prend le
  /// focus à l'ouverture).
  final FocusNode? firstFocusNode;
  final VoidCallback onAddSource;

  /// Tap ou clic sur `channels[index]`, la liste affichée.
  final void Function(List<Channel> channels, int index) onPressed;

  /// Double-clic ou Entrée (PC avec aperçu) : plein écran.
  final void Function(List<Channel> channels, int index)? onFullscreen;

  @override
  ConsumerState<_ChannelList> createState() => _ChannelListState();
}

class _ChannelListState extends ConsumerState<_ChannelList> {
  /// Dernière liste reçue, avec son filtre.
  (ChannelFilter, List<Channel>)? _last;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final loaded = ref.watch(channelsProvider(widget.filter)).value;
    if (loaded != null) _last = (widget.filter, loaded);
    final last = _last;
    if (last == null) return const SizedBox.shrink();
    final (filter, channels) = last;
    final card = widget.card;
    final onAddSource = widget.onAddSource;
    final onPressed = widget.onPressed;
    // Nombre de résultats annoncé aux lecteurs d'écran.
    final announce = filter is SearchChannels
        ? Semantics(
            liveRegion: true,
            label: l10n.channelsSearchResults(channels.length),
            child: const SizedBox.shrink(),
          )
        : null;
    if (channels.isEmpty) {
      final empty = switch (filter) {
        SearchChannels(:final query) => VEmptyState(
          icon: VIcons.search,
          title: l10n.channelsNoResultsTitle,
          text: l10n.channelsNoResultsText(query.trim()),
        ),
        FavoriteChannels() => VEmptyState(
          icon: VIcons.heart,
          title: l10n.channelsFavoritesEmptyTitle,
          text: l10n.channelsFavoritesEmptyText,
        ),
        AllChannels() || GroupChannels() => VEmptyState(
          icon: VIcons.live,
          title: l10n.channelsEmpty,
          actions: [
            VButton(
              label: l10n.actionAddSource,
              icon: VIcons.plus,
              block: true,
              onPressed: onAddSource,
            ),
          ],
        ),
      };
      return Stack(
        children: [
          ?announce,
          Positioned.fill(child: empty),
        ],
      );
    }
    final logoImage = ref.watch(channelLogoImageProvider);
    final playingKey = ref.watch(
      livePlayerProvider.select((state) => state.channel?.key),
    );
    final fullscreen = widget.onFullscreen;

    final query = filter is SearchChannels ? filter.query : null;

    Widget row(int index) {
      final channel = channels[index];
      // Partie trouvée par la recherche, en `accent` (comme US16).
      final match = query == null
          ? null
          : findNormalizedMatch(channel.name, query);
      // Programme en cours, heure de fin et progression (US04) ; rien sans
      // guide.
      return ChannelScheduleBuilder(
        guideId: channel.guideId,
        builder: (context, schedule, now) {
          final current = schedule.current;
          return VChannelRow(
            name: channel.name,
            highlight: match == null
                ? null
                : TextRange(start: match.$1, end: match.$2),
            card: card,
            showSeparator: index < channels.length - 1,
            playing: channel.key == playingKey,
            focusNode: index == 0 ? widget.firstFocusNode : null,
            logo: VChannelLogo(
              name: channel.name,
              image: logoImage(channel.logo),
            ),
            subtitle: current?.title,
            endTime: current == null ? null : programmeTime(l10n, current.end),
            progress: current?.progressAt(now),
            onPressed: () => onPressed(channels, index),
            onDoublePressed: fullscreen == null
                ? null
                : () => fullscreen(channels, index),
            onSubmitted: fullscreen == null
                ? null
                : () => fullscreen(channels, index),
          );
        },
      );
    }

    // Avec un guide, chaque ligne réserve la place du programme et de la
    // barre : hauteur fixe, que la chaîne ait un programme ou non.
    final withGuide = ref.watch(hasGuideProvider).value ?? false;

    final listView = FocusTraversalGroup(
      child: ListView.builder(
        key: PageStorageKey(filter),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(
          bottom: verre.space.s8 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: channels.length,
        // Sans image : le prototype ne sert qu'à mesurer la hauteur.
        prototypeItem: VChannelRow(
          name: channels.first.name,
          card: card,
          logo: VChannelLogo(name: channels.first.name),
          subtitle: withGuide ? channels.first.name : null,
          endTime: withGuide ? '00:00' : null,
          progress: withGuide ? 0 : null,
        ),
        itemBuilder: (context, index) => row(index),
      ),
    );
    if (announce == null) return listView;
    return Stack(
      children: [
        announce,
        Positioned.fill(child: listView),
      ],
    );
  }
}

/// Aperçu de la chaîne en lecture, à droite de la liste sur PC (PC-05) :
/// vidéo 16:9 avec badge EN DIRECT, programme en cours (ou nom de la chaîne
/// sans guide), bouton « Plein écran », puis « Ensuite sur … » (US04).
class _LivePreview extends ConsumerWidget {
  const _LivePreview({required this.onFullscreen});

  final Future<void> Function() onFullscreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final state = ref.watch(livePlayerProvider);
    final channel = state.channel;
    final radius = BorderRadius.circular(verre.radius.xl);

    if (channel == null) {
      return Align(
        alignment: Alignment.topCenter,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: verre.colors.surface1,
              borderRadius: radius,
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(verre.space.s6),
                child: Text(
                  l10n.livePreviewEmpty,
                  textAlign: TextAlign.center,
                  style:
                      (FormFactor.of(context) == FormFactor.tv
                              ? verre.text.tvBody
                              : verre.text.body)
                          .copyWith(color: verre.colors.textSecondary),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final service = ref.watch(playerServiceProvider);
    final videoView = ref.watch(playerVideoViewProvider);
    final controller = ref.read(livePlayerProvider.notifier);

    final status = playbackStatusView(
      context,
      state.playback,
      onRetry: controller.retry,
      reconnectNotice: true,
    );

    // Commandes posées sur l'image : thème sombre, comme le lecteur.
    final media = Theme(
      data: buildVerreTheme(Brightness.dark),
      child: Builder(
        builder: (context) {
          final space = context.verre.space;
          return ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: context.verre.colors.bg,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onDoubleTap: onFullscreen,
                    excludeFromSemantics: true,
                    child: videoView(context, service),
                  ),
                  if (status != null) Center(child: status),
                  PositionedDirectional(
                    top: space.s4,
                    start: space.s4,
                    child: VBadge(
                      label: l10n.playerLiveBadge,
                      tone: VBadgeTone.live,
                    ),
                  ),
                  PositionedDirectional(
                    end: space.s4,
                    bottom: space.s4,
                    child: VIconButton(
                      icon: VIcons.expand,
                      semanticLabel: l10n.actionFullscreen,
                      size: VIconButtonSize.large,
                      onPressed: onFullscreen,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: verre.space.s8),
      child: ChannelScheduleBuilder(
        guideId: channel.guideId,
        builder: (context, schedule, now) {
          final current = schedule.current;
          // Sans guide : groupe et nom de la chaîne (avant US04). Avec : la
          // chaîne et les horaires, puis le titre et la description (PC-05).
          final kicker = current == null
              ? channel.group ?? l10n.channelsUngrouped
              : '${channel.name} · ${programmeRange(l10n, current)}';
          final description = current?.description;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(aspectRatio: 16 / 9, child: media),
              SizedBox(height: verre.space.s6),
              Wrap(
                spacing: verre.space.s5,
                runSpacing: verre.space.s4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: VerreMetrics.livePreviewTextMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          kicker,
                          style: verre.text.callout.copyWith(
                            color: verre.colors.textSecondary,
                          ),
                        ),
                        SizedBox(height: verre.space.s2),
                        Semantics(
                          header: true,
                          child: Text(
                            current?.title ?? channel.name,
                            style: verre.text.title1,
                          ),
                        ),
                        if (description != null) ...[
                          SizedBox(height: verre.space.s2),
                          Text(
                            description,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: verre.text.body.copyWith(
                              color: verre.colors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  FocusTraversalGroup(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VButton(
                          label: l10n.actionFullscreen,
                          icon: VIcons.expand,
                          onPressed: onFullscreen,
                        ),
                        SizedBox(width: verre.space.s3),
                        FavoriteButton(
                          channelKey: channel.key,
                          variant: VIconButtonVariant.solid,
                          size: VIconButtonSize.large,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (schedule.upcoming.isNotEmpty) ...[
                SizedBox(height: verre.space.s6),
                UpNextList(
                  channelName: channel.name,
                  programmes: schedule.upcoming.take(2).toList(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
