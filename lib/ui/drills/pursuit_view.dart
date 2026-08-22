import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/pursuit_head.dart';

/// Head–target coupling, measured with the gyroscope.
///
/// Hold the phone up and keep it pointed at the ball by turning your head and
/// shoulders. That is the other half of what elite batters do, and it is the
/// one thing in this app that a phone can measure directly rather than
/// simulate.
///
/// Where the gyroscope is missing or silent, this degrades to keeping a finger
/// on the ball. That is a weaker drill, and it is better than one that
/// silently does nothing on a third of Android devices.
class PursuitView extends StatefulWidget {
  const PursuitView({
    super.key,
    required this.palette,
    required this.elapsedMs,
    required this.durationMs,
    this.preferGyro = true,
  });

  final Palette palette;
  final int elapsedMs;
  final int durationMs;
  final bool preferGyro;

  @override
  State<PursuitView> createState() => _PursuitViewState();
}

class _PursuitViewState extends State<PursuitView>
    with SingleTickerProviderStateMixin {
  final PursuitEngine _engine = PursuitEngine();
  final HeadAim _aim = HeadAim();
  StreamSubscription<GyroscopeEvent>? _gyro;
  late final Ticker _ticker;

  bool _usingGyro = false;
  int _lastFrameMs = 0;

  @override
  void initState() {
    super.initState();
    if (widget.preferGyro) _tryGyro();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      final now = elapsed.inMilliseconds;
      _lastFrameMs = now;
      _engine.sample(widget.elapsedMs, _aim.x, _aim.y);
      setState(() {});
    })..start();
  }

  void _tryGyro() {
    try {
      _gyro = gyroscopeEventStream().listen(
        (e) {
          if (!_usingGyro) setState(() => _usingGyro = true);
          // z is yaw about the screen normal for a phone held upright; x is
          // pitch. Rates arrive in rad/s.
          _aim.integrate(e.z, e.x, 1 / 60);
        },
        onError: (_) => _usingGyro = false,
        cancelOnError: true,
      );
    } catch (_) {
      _usingGyro = false;
    }
  }

  @override
  void dispose() {
    _gyro?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  String get _closingLine {
    final f = _engine.holdFraction;
    if (f >= 0.55) return S.pursuitHeld;
    if (f >= 0.30) return S.pursuitMost;
    return S.pursuitSettles;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final nearEnd = widget.elapsedMs > widget.durationMs - 3000;
    final intro = _usingGyro ? S.pursuitIntroGyro : S.pursuitIntroTouch;

    return Column(
      children: [
        SizedBox(
          height: 62,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Center(
              child: AnimatedSwitcher(
                duration: kFade,
                child: Text(
                  nearEnd ? _closingLine : intro,
                  key: ValueKey(nearEnd),
                  textAlign: TextAlign.center,
                  style: t.bodyMedium,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final size = Size(c.maxWidth, c.maxHeight);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: _usingGyro
                    ? null
                    : (d) => _aim.set(
                        d.localPosition.dx / size.width,
                        d.localPosition.dy / size.height,
                      ),
                child: CustomPaint(
                  size: size,
                  painter: _PursuitPainter(
                    palette: widget.palette,
                    target: _engine.targetAt(widget.elapsedMs),
                    aimX: _aim.x,
                    aimY: _aim.y,
                    onTarget: _engine.holdFraction > 0 &&
                        _distanceOk(),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool _distanceOk() {
    final target = _engine.targetAt(widget.elapsedMs);
    final dx = _aim.x - target.x;
    final dy = _aim.y - target.y;
    return dx * dx + dy * dy <= _engine.tolerance * _engine.tolerance;
  }

  int get lastFrameMs => _lastFrameMs;
}

class _PursuitPainter extends CustomPainter {
  _PursuitPainter({
    required this.palette,
    required this.target,
    required this.aimX,
    required this.aimY,
    required this.onTarget,
  });

  final Palette palette;
  final dynamic target;
  final double aimX;
  final double aimY;
  final bool onTarget;

  @override
  void paint(Canvas canvas, Size size) {
    final tc = Offset(
      (target.x as double) * size.width,
      (target.y as double) * size.height,
    );
    final ac = Offset(aimX * size.width, aimY * size.height);

    canvas.drawCircle(
      tc,
      30,
      Paint()
        ..color = palette.accent.withValues(alpha: onTarget ? 0.22 : 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.drawCircle(tc, 11, Paint()..color = palette.accent);

    canvas.drawCircle(
      ac,
      22,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = onTarget ? 2.2 : 1.2
        ..color = palette.textDim.withValues(alpha: onTarget ? 0.9 : 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant _PursuitPainter old) => true;
}
