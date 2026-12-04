import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/player_service.dart';

/// Fabrique d'un lecteur, fournie par `app/` (la présentation n'importe pas
/// `data/`).
typedef PlayerServiceFactory = PlayerService Function();

/// Surface vidéo d'un lecteur, fournie par `app/`.
typedef PlayerVideoViewBuilder = Widget Function(
  BuildContext context,
  PlayerService service,
);

/// Flux de test libres de droits : Big Buck Bunny (CC-BY 3.0, Blender
/// Foundation), en HLS, hébergé par Mux pour les tests de lecteurs. Le même
/// flux est servi en HTTPS et en HTTP en clair (playlist et segments).
abstract final class PrototypeStreams {
  static final Uri hlsHttps = Uri.parse(
    'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
  );
  static final Uri hlsHttp = Uri.parse(
    'http://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
  );
}

/// Prototype de lecture (T03, route `/dev/player`, développement uniquement).
///
/// Vérifie media_kit et le HTTP en clair sur chaque plateforme, derrière
/// [PlayerService]. L'écran au design Verre arrive avec US02.
class PlayerPrototypeScreen extends StatefulWidget {
  const PlayerPrototypeScreen({
    required this.createService,
    required this.buildVideoView,
    super.key,
  });

  final PlayerServiceFactory createService;
  final PlayerVideoViewBuilder buildVideoView;

  @override
  State<PlayerPrototypeScreen> createState() => _PlayerPrototypeScreenState();
}

class _PlayerPrototypeScreenState extends State<PlayerPrototypeScreen> {
  late final PlayerService _service = widget.createService();
  late final List<StreamSubscription<Object?>> _subscriptions;
  Uri _stream = PrototypeStreams.hlsHttps;

  @override
  void initState() {
    super.initState();
    void refresh(Object? _) {
      if (mounted) setState(() {});
    }

    _subscriptions = [
      _service.states.listen(refresh),
      _service.positions.listen(refresh),
    ];
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_service.dispose());
    super.dispose();
  }

  Future<void> _open(Uri url) {
    setState(() => _stream = url);
    return _service.open(PlayableMedia(url: url, isLive: false));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final space = verre.space;
    final state = _service.state;
    final playing =
        state.status == PlaybackStatus.playing ||
        state.status == PlaybackStatus.buffering;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.playerProtoTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.s5),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(verre.radius.lg),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ColoredBox(
                  color: verre.colors.surface1,
                  child: widget.buildVideoView(context, _service),
                ),
              ),
            ),
            SizedBox(height: space.s5),
            FocusTraversalGroup(
              child: Wrap(
                spacing: space.s3,
                runSpacing: space.s3,
                children: [
                  for (final (url, label) in [
                    (PrototypeStreams.hlsHttps, l10n.playerProtoStreamHttps),
                    (PrototypeStreams.hlsHttp, l10n.playerProtoStreamHttp),
                  ])
                    VButton(
                      label: label,
                      variant: url == _stream
                          ? VButtonVariant.primary
                          : VButtonVariant.plain,
                      onPressed: () => _open(url),
                    ),
                ],
              ),
            ),
            SizedBox(height: space.s4),
            FocusTraversalGroup(
              child: Wrap(
                spacing: space.s3,
                runSpacing: space.s3,
                children: [
                  VButton(
                    label: playing ? l10n.actionPause : l10n.playerProtoPlay,
                    variant: VButtonVariant.plain,
                    size: VButtonSize.small,
                    onPressed: () => playing
                        ? _service.pause()
                        : state.status == PlaybackStatus.idle
                        ? _open(_stream)
                        : _service.play(),
                  ),
                  VButton(
                    label: l10n.playerProtoStop,
                    variant: VButtonVariant.plain,
                    size: VButtonSize.small,
                    onPressed: _service.stop,
                  ),
                  VButton(
                    label: l10n.playerProtoForward,
                    variant: VButtonVariant.plain,
                    size: VButtonSize.small,
                    onPressed: () => _service.seek(
                      _service.position + const Duration(seconds: 30),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: space.s5),
            Text(
              l10n.playerProtoStatus(_statusLabel(l10n, state)),
              style: verre.text.body,
            ),
            SizedBox(height: space.s2),
            Text(
              l10n.playerProtoPosition(_formatPosition(_service.position)),
              style: verre.text.body.tabular,
            ),
            if (state.failure case final failure?) ...[
              SizedBox(height: space.s2),
              Text(
                _failureLabel(l10n, failure),
                style: verre.text.body.copyWith(color: verre.colors.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _statusLabel(AppLocalizations l10n, PlaybackState state) =>
    switch (state.status) {
      PlaybackStatus.idle => l10n.playerStatusIdle,
      PlaybackStatus.opening => l10n.playerStatusOpening,
      PlaybackStatus.buffering => l10n.playerStatusBuffering,
      PlaybackStatus.playing => l10n.playerStatusPlaying,
      PlaybackStatus.paused => l10n.playerStatusPaused,
      PlaybackStatus.reconnecting => l10n.playerStatusReconnecting(
        state.reconnectAttempt,
        maxReconnectAttempts,
      ),
      PlaybackStatus.ended => l10n.playerStatusEnded,
      PlaybackStatus.failed => l10n.playerStatusFailed,
    };

String _failureLabel(AppLocalizations l10n, PlayerFailure failure) =>
    switch (failure.kind) {
      PlayerFailureKind.network => l10n.playerFailureNetwork,
      PlayerFailureKind.unsupported => l10n.playerFailureUnsupported,
      PlayerFailureKind.unknown => l10n.playerFailureUnknown,
    };

String _formatPosition(Duration position) {
  final hours = position.inHours;
  final minutes = position.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = position.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}
