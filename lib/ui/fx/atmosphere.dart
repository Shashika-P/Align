import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';

/// The background the whole app sits on.
///
/// Align was a flat near-black rectangle for three versions, and flat
/// near-black reads as *unfinished* rather than as *calm*. What it needed was
/// depth, and depth here is one cheap layer:
///
///   **Aurora** — two or three very large, very soft radial washes drifting
///   on slow Lissajous paths. They never resolve into shapes and they never
///   move fast enough to notice directly; what the eye gets is a surface
///   that is not dead.
///
/// Grain and the corner vignette were removed in WP7 (FR-VIS-03; the vignette
/// showed no measurable benefit and only darkened the corners). Grain also
/// needed an offscreen `saveLayer` on every frame.
///
/// All of it is a single `CustomPaint` behind the content, repainting off one
/// controller. With reduce-motion on, the drift stops and the layers hold
/// still: the depth is not the part that causes discomfort, the travel is.
class Atmosphere extends StatefulWidget {
  const Atmosphere({
    super.key,
    required this.palette,
    required this.child,
    this.energy = 0.0,
    this.reduceMotion = false,
  });

  final Palette palette;
  final Widget child;

  /// 0 for the quiet phases, 1 for the loud ones. Moves brightness and drift
  /// speed a little, so the screen has a different *temperature* during the
  /// lights-out drill than during the breathing without anything switching.
  final double energy;

  final bool reduceMotion;

  @override
  State<Atmosphere> createState() => _AtmosphereState();
}

class _AtmosphereState extends State<Atmosphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift;
  double _energy = 0;

  @override
  void initState() {
    super.initState();
    _energy = widget.energy;
    _drift = AnimationController(vsync: this, duration: Motion.drift);
    if (!widget.reduceMotion) _drift.repeat();
  }

  @override
  void didUpdateWidget(Atmosphere old) {
    super.didUpdateWidget(old);
    if (widget.reduceMotion != old.reduceMotion) {
      widget.reduceMotion ? _drift.stop() : _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Energy is eased toward its target rather than snapped, so a phase change
    // warms the room instead of flicking a switch.
    _energy += (widget.energy - _energy) * 0.06;

    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _drift,
            builder: (context, _) => CustomPaint(
              painter: _AtmospherePainter(
                palette: widget.palette,
                t: _drift.value,
                energy: _energy,
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  _AtmospherePainter({
    required this.palette,
    required this.t,
    required this.energy,
  });

  final Palette palette;
  final double t;
  final double energy;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Base: a very slight vertical lift, so the screen is not one flat value.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.backgroundLift, palette.background],
        ).createShader(rect),
    );

    // Aurora. Three washes, each on its own slow orbit and its own period, so
    // the pattern never repeats inside a session.
    const tau = 2 * math.pi;
    final blobs = [
      (
        Offset(
          0.28 + 0.16 * math.sin(tau * t),
          0.24 + 0.10 * math.cos(tau * t * 0.8),
        ),
        palette.accent,
        0.10 + 0.05 * energy,
        0.9,
      ),
      (
        Offset(
          0.76 + 0.12 * math.cos(tau * t * 0.63),
          0.62 + 0.14 * math.sin(tau * t * 0.51),
        ),
        palette.aurora,
        0.09 + 0.06 * energy,
        1.1,
      ),
      (
        Offset(
          0.44 + 0.18 * math.sin(tau * t * 0.37 + 1.4),
          0.92 + 0.06 * math.cos(tau * t * 0.44),
        ),
        palette.accentDim,
        0.13,
        1.3,
      ),
    ];

    for (final (pos, colour, alpha, scale) in blobs) {
      final centre = Offset(pos.dx * size.width, pos.dy * size.height);
      final radius = size.shortestSide * scale;
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              colour.withValues(alpha: alpha),
              colour.withValues(alpha: 0),
            ],
            stops: const [0.0, 1.0],
          ).createShader(Rect.fromCircle(center: centre, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter old) =>
      old.t != t || old.energy != energy || old.palette != palette;
}
