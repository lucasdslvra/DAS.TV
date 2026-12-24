import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../core/design/theme/verre_context.dart';
import 'media_kit_engine.dart';
import 'player_engine.dart';
import 'player_stats.dart';
import 'tv_player_service.dart';

/// Surface vidéo de la version d'essai TV (T12, ADR 0035) : trou percé dans
/// l'app pour ExoPlayer, surface media_kit quand mpv a pris le relais.
///
/// Touche Menu de la télécommande : mesures d'ExoPlayer, puis la même
/// chaîne et les mesures avec mpv, puis retour à ExoPlayer sans mesures.
class TvVideoView extends StatefulWidget {
  const TvVideoView({required this.service, super.key});

  final TvPlayerService service;

  @override
  State<TvVideoView> createState() => _TvVideoViewState();
}

class _TvVideoViewState extends State<TvVideoView> {
  /// Vues montées ; la dernière (plein écran au-dessus de l'aperçu) place
  /// la vidéo et répond à la touche Menu.
  static final List<_TvVideoViewState> _views = [];

  Timer? _timer;
  PlayerStats? _stats;

  /// Dernière place du trou de cette vue.
  Rect? _rect;

  bool get _onTop => identical(_views.last, this);

  @override
  void initState() {
    super.initState();
    _views.add(this);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _views.remove(this);
    // Fermeture du plein écran : la vidéo revient dans l'aperçu.
    if (_views.isNotEmpty) _views.last._place();
    _timer?.cancel();
    super.dispose();
  }

  void _place() {
    final rect = _rect;
    if (rect != null && _onTop) unawaited(widget.service.exo.setRect(rect));
  }

  bool _onKey(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.contextMenu || !_onTop) {
      return false;
    }
    if (event is KeyDownEvent) _nextMode();
    return true;
  }

  void _nextMode() {
    final engine = widget.service.engine;
    if (_timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
      unawaited(_refresh());
    } else if (!engine.forceSecondary) {
      unawaited(engine.setForceSecondary(true));
    } else {
      unawaited(engine.setForceSecondary(false));
      _timer?.cancel();
      setState(() {
        _timer = null;
        _stats = null;
      });
    }
  }

  Future<void> _refresh() async {
    final stats = await widget.service.stats();
    if (mounted && _timer != null) setState(() => _stats = stats);
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    return Stack(
      fit: StackFit.expand,
      children: [
        ValueListenableBuilder<PlayerEngine>(
          valueListenable: widget.service.engine.active,
          builder: (context, active, _) => switch (active) {
            final MediaKitEngine mpv => Video(
              controller: mpv.videoController,
              controls: NoVideoControls,
              wakelock: false,
            ),
            _ => VideoHole(
              onRect: (rect) {
                _rect = rect;
                _place();
              },
            ),
          },
        ),
        if (stats != null) _StatsBanner(stats: stats),
      ],
    );
  }
}

/// Mesures en haut de l'image. Texte d'essai, non traduit.
class _StatsBanner extends StatelessWidget {
  const _StatsBanner({required this.stats});

  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final fps = stats.fps;
    final buffer = stats.buffer;
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        margin: EdgeInsets.all(verre.space.s6),
        padding: EdgeInsets.all(verre.space.s4),
        color: verre.colors.bg,
        child: Text(
          [
            stats.engine,
            stats.decoder ?? 'décodeur inconnu',
            if (stats.width != null) '${stats.width}×${stats.height}',
            if (fps != null) '${fps.toStringAsFixed(0)} i/s',
            '${stats.dropped ?? '?'} images perdues',
            if (buffer != null) 'tampon ${buffer.inSeconds} s',
            if (stats.memoryMb != null) '${stats.memoryMb} Mo',
          ].join(' · '),
          style: verre.text.body.copyWith(color: verre.colors.textPrimary),
        ),
      ),
    );
  }
}

/// Zone transparente percée dans l'app, sous laquelle Android affiche la
/// vidéo. [onRect] donne sa place, en pixels de l'écran, quand elle change.
class VideoHole extends LeafRenderObjectWidget {
  const VideoHole({required this.onRect, super.key});

  final ValueChanged<Rect> onRect;

  @override
  RenderVideoHole createRenderObject(BuildContext context) =>
      RenderVideoHole(View.of(context).devicePixelRatio, onRect);

  @override
  void updateRenderObject(BuildContext context, RenderVideoHole renderObject) =>
      renderObject
        ..devicePixelRatio = View.of(context).devicePixelRatio
        ..onRect = onRect;
}

class RenderVideoHole extends RenderBox {
  RenderVideoHole(this.devicePixelRatio, this.onRect);

  double devicePixelRatio;
  ValueChanged<Rect> onRect;
  Rect? _sent;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _sent = null;
    _watch();
  }

  /// Après chaque image de l'app, sans en demander : un défilement déplace
  /// la vidéo sans la repeindre.
  void _watch() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!attached) return;
      if (hasSize && !size.isEmpty) {
        final box = MatrixUtils.transformRect(
          getTransformTo(null),
          Offset.zero & size,
        );
        final rect = Rect.fromLTRB(
          box.left * devicePixelRatio,
          box.top * devicePixelRatio,
          box.right * devicePixelRatio,
          box.bottom * devicePixelRatio,
        );
        if (rect != _sent) {
          _sent = rect;
          onRect(rect);
        }
      }
      _watch();
    });
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // Jamais gardé dans une image intermédiaire : le trou s'y perdrait.
    context.setWillChangeHint();
    context.canvas.drawRect(
      offset & size,
      Paint()..blendMode = BlendMode.clear,
    );
  }
}
