import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_options_panel.dart';
import '../../../core/design/widgets/v_source_card.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/source.dart';
import 'add_source_screen.dart' show importSummary;
import 'source_labels.dart';
import 'source_refresh_controller.dart';
import 'sources_providers.dart';

/// Largeur maximale de la colonne sur PC (PC-03).
const double _maxWidth = 920;

/// Écran Sources (US11 ; maquettes PC-03 et MO-03).
///
/// Chaque source montre son type, son nombre de chaînes, sa dernière mise à
/// jour et son état : à jour, mise à jour en cours (barre de progression),
/// erreur (ce qui s'est passé et « Réessayer ») ou désactivée. Une source
/// Xtream montre aussi ses connexions max et la date d'expiration du compte,
/// en badge `warning` à moins de 7 jours (US05).
/// L'interrupteur l'active ou la désactive sur-le-champ.
///
/// - PC : bouton Rafraîchir, interrupteur et bouton « Plus » (Modifier,
///   Supprimer) sur chaque ligne.
/// - Mobile : interrupteur seul ; balayer une ligne vers la gauche montre
///   Rafraîchir, Modifier et Supprimer (aussi proposés comme actions
///   d'accessibilité).
///
/// Supprimer demande confirmation. La dernière source supprimée, le routeur
/// ramène à l'écran Bienvenue (ADR 0018).
class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({
    super.key,
    required this.onAddSource,
    required this.onEditSource,
    required this.onClose,
    this.topBar,
    this.clock = DateTime.now,
  });

  final VoidCallback onAddSource;
  final ValueChanged<int> onEditSource;

  /// Retour aux Réglages : bouton « Réglages » (MO-03), bouton rond
  /// « Retour » à gauche du titre sur PC.
  final VoidCallback onClose;

  /// Barre du haut PC (navigation principale).
  final Widget? topBar;

  /// Heure courante, pour « Mise à jour il y a 3 h » (remplacée en test).
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final sources = ref.watch(sourcesProvider).value ?? const <Source>[];
    final activity = ref.watch(sourceRefreshControllerProvider);
    final actions = _SourceActions(context, ref, onEditSource);
    final now = clock();

    final list = <Widget>[
      for (final source in sources)
        _SourceRow(
          key: ValueKey(source.id),
          source: source,
          activity: activity[source.id],
          now: now,
          actions: actions,
        ),
    ];

    final note = Text(
      mobile ? l10n.sourcesSwipeHint : l10n.sourcesNote,
      style: verre.text.footnote.copyWith(color: verre.colors.textTertiary),
    );

    if (mobile) {
      final bottom = MediaQuery.paddingOf(context).bottom;
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VMobileHeader.navbar(
              leading: VIconButton(
                icon: VIcons.left,
                semanticLabel: l10n.actionBack,
                variant: VIconButtonVariant.solid,
                size: VIconButtonSize.small,
                onPressed: onClose,
              ),
              trailing: VIconButton(
                icon: VIcons.plus,
                semanticLabel: l10n.addSourceTitle,
                variant: VIconButtonVariant.solid,
                size: VIconButtonSize.small,
                onPressed: onAddSource,
              ),
            ),
            Expanded(
              child: FocusTraversalGroup(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    verre.space.s5,
                    verre.space.s2,
                    verre.space.s5,
                    verre.space.s8 + bottom,
                  ),
                  children: [
                    Semantics(
                      header: true,
                      child: Text(l10n.sourcesTitle, style: verre.text.title1),
                    ),
                    SizedBox(height: verre.space.s5),
                    for (final row in list) ...[
                      row,
                      SizedBox(height: verre.space.s3),
                    ],
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: verre.space.s1),
                      child: note,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?topBar,
          Expanded(
            child: FocusTraversalGroup(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  verre.space.s6,
                  verre.space.s12,
                  verre.space.s6,
                  verre.space.s16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.end,
                          spacing: verre.space.s4,
                          runSpacing: verre.space.s4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Retour aux Réglages, à la place du fil
                                // d'Ariane de PC-03 (décision US15).
                                VIconButton(
                                  icon: VIcons.left,
                                  semanticLabel: l10n.actionBack,
                                  variant: VIconButtonVariant.solid,
                                  onPressed: onClose,
                                ),
                                SizedBox(width: verre.space.s4),
                                Flexible(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      l10n.sourcesTitle,
                                      style: verre.text.title1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            VButton(
                              label: l10n.addSourceTitle,
                              icon: VIcons.plus,
                              size: VButtonSize.small,
                              onPressed: onAddSource,
                            ),
                          ],
                        ),
                        SizedBox(height: verre.space.s6),
                        for (final row in list) ...[
                          row,
                          SizedBox(height: verre.space.s3),
                        ],
                        SizedBox(height: verre.space.s3),
                        note,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Actions sur une source, partagées par les lignes PC et mobile.
final class _SourceActions {
  const _SourceActions(this.context, this.ref, this.onEditSource);

  final BuildContext context;
  final WidgetRef ref;
  final ValueChanged<int> onEditSource;

  AppLocalizations get _l10n => AppLocalizations.of(context);

  Future<void> setActive(Source source, bool active) =>
      ref.read(sourceRepositoryProvider).setActive(source.id, active: active);

  /// Rafraîchit et résume l'import dans un toast ; l'erreur, elle, reste
  /// affichée sur la ligne.
  Future<void> refresh(Source source) async {
    final l10n = _l10n;
    final outcome = await ref
        .read(sourceRefreshControllerProvider.notifier)
        .refresh(source, untitledName: l10n.channelUntitled('{n}'));
    if (!context.mounted) return;
    if (outcome case RefreshSucceeded(:final sourceName, :final report)) {
      showVToast(context, message: importSummary(l10n, sourceName, report));
    }
  }

  void edit(Source source) => onEditSource(source.id);

  Future<void> delete(Source source) async {
    final l10n = _l10n;
    final confirmed = await showVDialog<bool>(
      context,
      title: l10n.sourceDeleteTitle(source.name),
      text: l10n.sourceDeleteText(source.channelCount),
      actions: [
        VDialogAction(
          label: l10n.sourceDeleteConfirm,
          value: true,
          variant: VButtonVariant.danger,
        ),
        VDialogAction(label: l10n.actionCancel, value: false, autofocus: true),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    ref.read(sourceRefreshControllerProvider.notifier).forget(source.id);
    await ref.read(sourceRepositoryProvider).delete(source.id);
    if (!context.mounted) return;
    showVToast(context, message: l10n.sourceDeleted(source.name));
  }
}

/// Ligne d'une source : PC (PC-03) ou mobile (MO-03, balayage).
class _SourceRow extends StatelessWidget {
  const _SourceRow({
    super.key,
    required this.source,
    required this.activity,
    required this.now,
    required this.actions,
  });

  final Source source;
  final SourceActivity? activity;
  final DateTime now;
  final _SourceActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final locale = Localizations.localeOf(context).toString();
    final activity = this.activity;
    final refreshing = activity is SourceRefreshing;
    final failure = activity is SourceFailed ? activity.error : null;

    final account = xtreamAccountBadge(l10n, source, now, locale);
    final meta = <String>[
      if (!(mobile && failure != null)) sourceSummary(l10n, source),
      // Compte Xtream (US05) : connexions max, expiration lointaine.
      if (!(mobile && failure != null))
        ...xtreamAccountMeta(l10n, source, now, locale),
      // Guide de la source (US04, PC-03) : fichier de l'appareil ou
      // fournisseur ; le guide public est en attente (T08).
      if (!mobile && source.localGuideName != null)
        l10n.sourceGuideLocal
      else if (!mobile && source.hasGuide)
        l10n.sourceGuideProvider
      else if (!mobile && source.usesDefaultGuide)
        l10n.sourceGuideDefault,
      if (!source.active)
        l10n.sourceStatusDisabled
      else if (!mobile && failure == null && !refreshing)
        sourceUpdatedLabel(l10n, source, now),
    ];

    // Un seul badge : erreur, puis guide local illisible (US04), puis
    // compte Xtream (expiration proche, expiré, suspendu), puis « À jour »
    // (décision US05).
    final Widget? status;
    if (failure != null) {
      status = VBadge(
        label: sourceErrorLabel(l10n, failure),
        tone: VBadgeTone.danger,
      );
    } else if (activity is SourceGuideFailed) {
      status = VBadge(
        label: l10n.sourceGuideUnreadable,
        tone: VBadgeTone.danger,
      );
    } else if (account != null) {
      status = VBadge(label: account.label, tone: account.tone);
    } else if (source.active && !refreshing && isSourceUpToDate(source, now)) {
      status = VBadge(
        label: l10n.sourceStatusUpToDate,
        tone: VBadgeTone.success,
      );
    } else {
      status = null;
    }

    final retry = VButton(
      label: l10n.actionRetry,
      variant: VButtonVariant.plain,
      size: VButtonSize.small,
      onPressed: () => actions.refresh(source),
    );

    final Widget? trailing;
    if (failure != null) {
      trailing = retry;
    } else if (!mobile && source.active && !refreshing) {
      trailing = VIconButton(
        icon: VIcons.refresh,
        semanticLabel: l10n.sourceRefreshLabel(source.name),
        variant: VIconButtonVariant.solid,
        size: VIconButtonSize.small,
        onPressed: () => actions.refresh(source),
      );
    } else {
      trailing = null;
    }

    // Mobile, en erreur : « Réessayer » à la place de l'interrupteur (MO-03).
    final showToggle = !(mobile && failure != null);
    final progress = activity is SourceRefreshing ? activity.progress : null;

    Widget card(VoidCallback? onMore) => VSourceCard.row(
      icon: sourceIcon(source),
      title: source.name,
      meta: meta,
      status: status,
      trailing: trailing,
      active: source.active,
      onActiveChanged: showToggle
          ? (value) => actions.setActive(source, value)
          : null,
      activeLabel: l10n.sourceActiveLabel(source.name),
      onMore: onMore,
      moreLabel: l10n.sourceOptionsLabel(source.name),
      progress: progress,
      progressLabel: activity is SourceRefreshing && activity.guide
          ? l10n.sourceStatusUpdatingGuide
          : l10n.sourceStatusUpdating,
      progressValueLabel: progress == null
          ? null
          : NumberFormat.percentPattern(locale).format(progress),
    );

    if (!mobile) {
      return _MenuAnchor(source: source, actions: actions, builder: card);
    }
    return _SwipeActions(
      actions: [
        if (source.active && !refreshing)
          _SwipeAction(
            label: l10n.sourceActionRefresh,
            onPressed: () => actions.refresh(source),
          ),
        _SwipeAction(
          label: l10n.sourceActionEdit,
          onPressed: () => actions.edit(source),
        ),
        _SwipeAction(
          label: l10n.sourceActionDelete,
          destructive: true,
          onPressed: () => actions.delete(source),
        ),
      ],
      child: card(null),
    );
  }
}

/// Menu du bouton « Plus » (PC) : Modifier, Supprimer, dans le panneau
/// d'options en verre, sous le bouton.
class _MenuAnchor extends StatefulWidget {
  const _MenuAnchor({
    required this.source,
    required this.actions,
    required this.builder,
  });

  final Source source;
  final _SourceActions actions;

  /// Construit la ligne ; `open` ouvre le menu (bouton « Plus »).
  final Widget Function(VoidCallback open) builder;

  @override
  State<_MenuAnchor> createState() => _MenuAnchorState();
}

class _MenuAnchorState extends State<_MenuAnchor> {
  final _controller = MenuController();

  void _open() => _controller.open();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.verre.colors;
    final clear = WidgetStatePropertyAll(colors.bg.withValues(alpha: 0));
    return MenuAnchor(
      controller: _controller,
      alignmentOffset: Offset(0, context.verre.space.s2),
      style: MenuStyle(
        backgroundColor: clear,
        shadowColor: clear,
        surfaceTintColor: clear,
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        alignment: AlignmentDirectional.bottomEnd,
      ),
      menuChildren: [
        VOptionsPanel.menu(
          title: widget.source.name,
          options: [l10n.sourceActionEdit, l10n.sourceActionDelete],
          destructive: const {1},
          onSelected: (index) {
            _controller.close();
            switch (index) {
              case 0:
                widget.actions.edit(widget.source);
              case 1:
                widget.actions.delete(widget.source);
            }
          },
        ),
      ],
      child: widget.builder(_open),
    );
  }
}

/// Action révélée par le balayage d'une ligne (mobile).
final class _SwipeAction {
  const _SwipeAction({
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool destructive;
}

/// Balayer vers la gauche fait glisser la ligne et montre ses actions
/// (MO-03). Elles sont aussi déclarées en actions d'accessibilité, pour
/// les lecteurs d'écran et le clavier.
class _SwipeActions extends StatefulWidget {
  const _SwipeActions({required this.actions, required this.child});

  final List<_SwipeAction> actions;
  final Widget child;

  @override
  State<_SwipeActions> createState() => _SwipeActionsState();
}

class _SwipeActionsState extends State<_SwipeActions> {
  final _actionsKey = GlobalKey();
  double _offset = 0;
  bool _dragging = false;

  double get _extent {
    final box = _actionsKey.currentContext?.findRenderObject() as RenderBox?;
    return box?.hasSize == true ? box!.size.width + context.verre.space.s3 : 0;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragging = true;
      _offset = (_offset + details.primaryDelta!).clamp(-_extent, 0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final open = velocity < 0 || (velocity == 0 && _offset < -_extent / 2);
    setState(() {
      _dragging = false;
      _offset = open ? -_extent : 0;
    });
  }

  void _close() => setState(() => _offset = 0);

  void _run(_SwipeAction action) {
    _close();
    action.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final open = _offset < 0;
    // Actions cachées ligne fermée : une ligne désactivée est translucide.
    final revealed = open || _dragging;
    return Semantics(
      customSemanticsActions: {
        for (final action in widget.actions)
          CustomSemanticsAction(label: action.label): () => _run(action),
      },
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                // Hors de l'ordre de focus tant que la ligne est fermée.
                child: ExcludeFocus(
                  excluding: !open,
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: revealed ? 1 : 0,
                      child: Row(
                        key: _actionsKey,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (index, action)
                              in widget.actions.indexed) ...[
                            if (index > 0) SizedBox(width: verre.space.s2),
                            VButton(
                              label: action.label,
                              variant: action.destructive
                                  ? VButtonVariant.danger
                                  : VButtonVariant.plain,
                              size: VButtonSize.small,
                              onPressed: () => _run(action),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: _onDragEnd,
              onTap: open ? _close : null,
              child: AnimatedContainer(
                duration: _dragging
                    ? Duration.zero
                    : verre.effects.durationFocus,
                curve: Curves.easeOut,
                transform: Matrix4.translationValues(_offset, 0, 0),
                child: AbsorbPointer(absorbing: open, child: widget.child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
