import 'package:material_ui/material_ui.dart';

import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_player_controls.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/player_service.dart';

/// Message traduit d'un échec de lecture ; jamais le message du moteur, qui
/// peut contenir l'URL (ADR 0002).
String playerFailureMessage(AppLocalizations l10n, PlayerFailureKind kind) =>
    switch (kind) {
      PlayerFailureKind.network => l10n.playerFailureNetwork,
      PlayerFailureKind.unsupported => l10n.playerFailureUnsupported,
      PlayerFailureKind.credentialsMissing =>
        l10n.playerFailureCredentialsMissing,
      PlayerFailureKind.unknown => l10n.playerFailureUnknown,
    };

/// Ce qui s'affiche au centre de la vidéo selon [playback] : indicateur
/// d'attente, ou message d'échec avec « Réessayer » (sauf format non pris
/// en charge ou identifiants manquants, qu'une nouvelle tentative ne
/// changera pas). `null` pendant la
/// lecture.
///
/// [reconnectNotice] : la reconnexion s'annonce ici (aperçu PC) plutôt que
/// par le toast du lecteur.
Widget? playbackStatusView(
  BuildContext context,
  PlaybackState playback, {
  required VoidCallback onRetry,
  bool reconnectNotice = false,
}) {
  final l10n = AppLocalizations.of(context);
  final verre = context.verre;
  switch (playback.status) {
    case PlaybackStatus.failed:
      final kind = playback.failure?.kind ?? PlayerFailureKind.unknown;
      return VPlayerNotice(
        message: playerFailureMessage(l10n, kind),
        action:
            kind == PlayerFailureKind.unsupported ||
                kind == PlayerFailureKind.credentialsMissing
            ? null
            : VButton(
                label: l10n.actionRetry,
                icon: VIcons.refresh,
                size: VButtonSize.small,
                onPressed: onRetry,
              ),
      );
    case PlaybackStatus.reconnecting when reconnectNotice:
      return VPlayerNotice(
        message: l10n.playerReconnecting(
          playback.reconnectAttempt,
          maxReconnectAttempts,
        ),
      );
    case PlaybackStatus.opening ||
        PlaybackStatus.buffering ||
        PlaybackStatus.reconnecting:
      return SizedBox.square(
        dimension: VerreMetrics.iconButtonSizeLg,
        child: CircularProgressIndicator(color: verre.colors.onMedia),
      );
    case PlaybackStatus.idle ||
        PlaybackStatus.playing ||
        PlaybackStatus.paused ||
        PlaybackStatus.ended:
      return null;
  }
}
