import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_tv_pairing.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../sources/presentation/add_source_controller.dart';
import '../../sources/presentation/add_source_screen.dart';
import '../domain/pairing_session.dart';
import 'pairing_controller.dart';

/// Bloc de jumelage d'un écran TV (TV-01, ajout de source ; US09).
///
/// Démarre le serveur à l'affichage ; le provider, libéré à la sortie de
/// l'écran ou quand un autre écran passe devant, l'arrête (RG12). Pendant un ajout lancé par le téléphone, le
/// bloc montre la progression de l'import.
class PairingPanel extends ConsumerStatefulWidget {
  const PairingPanel({super.key});

  @override
  ConsumerState<PairingPanel> createState() => _PairingPanelState();
}

class _PairingPanelState extends ConsumerState<PairingPanel> {
  bool _started = false;

  /// Écran au premier plan. Bienvenue reste sous l'ajout de source
  /// (route enfant) : sans premier plan, le bloc lâche le provider, qui
  /// arrête le serveur (RG12), et le relance au retour.
  bool _current = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.isCurrentOf(context) ?? true;
    if (!_current) {
      _started = false;
      return;
    }
    if (_started) return;
    _started = true;
    final l10n = AppLocalizations.of(context);
    unawaited(ref.read(pairingControllerProvider.notifier).start(l10n));
  }

  void _restart() {
    final l10n = AppLocalizations.of(context);
    unawaited(ref.read(pairingControllerProvider.notifier).start(l10n));
  }

  @override
  Widget build(BuildContext context) {
    if (!_current) {
      return const SizedBox(width: VerreMetrics.pairColumnWidth);
    }
    final l10n = AppLocalizations.of(context);
    final pairing = ref.watch(pairingControllerProvider);
    final addSource = ref.watch(addSourceControllerProvider);

    if (addSource.busy || addSource.phase == AddSourcePhase.done) {
      final controller = ref.read(addSourceControllerProvider.notifier);
      final verre = context.verre;
      return Container(
        width: VerreMetrics.pairColumnWidth,
        padding: const EdgeInsets.all(VerreMetrics.pairColumnPadding),
        decoration: BoxDecoration(
          color: verre.colors.surface1,
          borderRadius: BorderRadius.circular(VerreMetrics.pairRadius),
        ),
        child: ImportProgressPanel(
          state: addSource,
          onCancel: addSource.cancellable ? controller.cancel : null,
          showCancel: true,
        ),
      );
    }

    final ready = pairing.status == PairingStatus.ready;
    final code = pairing.code;
    final (String? status, VTvPairingTone tone) = switch (pairing.status) {
      PairingStatus.starting => (l10n.pairingStarting, VTvPairingTone.neutral),
      PairingStatus.ready when pairing.failure != null => (
        l10n.pairingFailed(pairing.failure!),
        VTvPairingTone.warning,
      ),
      PairingStatus.ready when pairing.networkHint => (
        l10n.pairingNetworkHint,
        VTvPairingTone.warning,
      ),
      PairingStatus.ready when pairing.phoneSeen => (
        l10n.pairingPhoneSeen,
        VTvPairingTone.neutral,
      ),
      PairingStatus.ready ||
      PairingStatus.added => (null, VTvPairingTone.neutral),
      PairingStatus.noNetwork => (
        l10n.pairingNoNetwork,
        VTvPairingTone.warning,
      ),
      PairingStatus.unavailable => (
        l10n.pairingUnavailable,
        VTvPairingTone.warning,
      ),
      PairingStatus.expired => (l10n.pairingExpired, VTvPairingTone.warning),
      PairingStatus.closed => (l10n.pairingClosed, VTvPairingTone.warning),
    };
    final stopped = switch (pairing.status) {
      PairingStatus.noNetwork ||
      PairingStatus.unavailable ||
      PairingStatus.expired ||
      PairingStatus.closed => true,
      _ => false,
    };

    return VTvPairing(
      layout: VTvPairingLayout.column,
      qrData: pairing.qrData,
      qrSemanticLabel: l10n.pairingQrLabel,
      title: l10n.pairingTitle,
      text: l10n.pairingText,
      addressIntro: ready ? l10n.pairingAddressIntro : null,
      address: ready ? pairing.address : null,
      codeIntro: ready ? l10n.pairingCodeIntro : null,
      code: ready && code != null ? formatPairingCode(code) : null,
      codeSemanticLabel: ready && code != null
          ? l10n.pairingCodeLabel(code.split('').join(' '))
          : null,
      status: status,
      statusTone: tone,
      action: stopped
          ? VButton(
              label: l10n.pairingRestart,
              variant: VButtonVariant.plain,
              onPressed: _restart,
            )
          : null,
    );
  }
}

/// Mise en page TV-01 : textes et actions à gauche, bloc de jumelage à
/// droite. Partagée par l'écran Bienvenue et la vue jumelage de l'ajout de
/// source sur TV.
class TvPairingLayout extends StatelessWidget {
  const TvPairingLayout({
    super.key,
    required this.top,
    required this.title,
    required this.text,
    required this.actions,
    this.note,
  });

  /// Logo (Bienvenue) ou bouton retour (ajout).
  final Widget top;
  final String title;
  final String text;
  final List<Widget> actions;

  /// « DAStv ne fournit aucun contenu. »
  final String? note;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final space = verre.space;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: space.tv,
        vertical: VerreMetrics.tvSafeVertical,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          top,
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: FocusTraversalGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: verre.text.tvDisplay.copyWith(
                              color: colors.textPrimary,
                              fontSize: VerreMetrics.tvWelcomeTitleFontSize,
                              height: VerreMetrics.tvWelcomeTitleLineHeight,
                            ),
                          ),
                        ),
                        SizedBox(height: space.s6 + space.s1),
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: VerreMetrics.tvWelcomeTextMaxWidth,
                          ),
                          child: Text(
                            text,
                            style: verre.text.tvBody.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(height: space.s10),
                        for (final (index, action) in actions.indexed) ...[
                          if (index > 0) SizedBox(height: space.s4),
                          action,
                        ],
                        if (note != null) ...[
                          SizedBox(height: space.s4),
                          Text(
                            note!,
                            style: verre.text.tvCaption.copyWith(
                              color: colors.textTertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: VerreMetrics.tvPairingScreenGap),
                FocusTraversalGroup(child: const PairingPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
