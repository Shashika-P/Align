import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';

/// The background the whole app sits on.
///
/// Align was a flat near-black rectangle for three versions, and flat
/// near-black reads as *unfinished* rather than as *calm*. What it needed was
/// depth, and depth here is three cheap layers:
///
///   1. **Aurora** — two or three very large, very soft radial washes drifting
///      on slow Lissajous paths. They never resolve into shapes and they never
///      move fast enough to notice directly; what the eye gets is a surface
///      that is not dead.
///   2. **Grain** — a 96×96 tile of noise, generated once and repeated, at
///      about 3% opacity. This is the single highest-value-per-byte thing in
///      the whole visual pass. Flat dark gradients band badly on OLED panels,
///      and a little noise both hides the banding and reads as film stock
///      rather than as a PNG.
///   3. **Vignette** — a soft darkening at the corners, so the centre of the
///      screen is where the eye goes without anything having to be brighter.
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
  ui.Image? _grain;
  double _energy = 0;

  @override
  void initState() {
    super.initState();
    _energy = widget.energy;
    _drift = AnimationController(vsync: this, duration: Motion.drift);
    if (!widget.reduceMotion) _drift.repeat();
    _GrainTexture.instance().then((img) {
      if (mounted) setState(() => _grain = img);
    });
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
                grain: _grain,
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
    required this.grain,
  });

  final Palette palette;
  final double t;
  final double energy;
  final ui.Image? grain;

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
        Offset(0.28 + 0.16 * math.sin(tau * t), 0.24 + 0.10 * math.cos(tau * t * 0.8)),
        palette.accent,
        0.10 + 0.05 * energy,
        0.9,
      ),
      (
        Offset(0.76 + 0.12 * math.cos(tau * t * 0.63), 0.62 + 0.14 * math.sin(tau * t * 0.51)),
        palette.aurora,
        0.09 + 0.06 * energy,
        1.1,
      ),
      (
        Offset(0.44 + 0.18 * math.sin(tau * t * 0.37 + 1.4), 0.92 + 0.06 * math.cos(tau * t * 0.44)),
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

    // Vignette. The eye goes to the middle without the middle getting brighter.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.95,
          colors: [
            const Color(0x00000000),
            Colors.black.withValues(alpha: 0.34),
          ],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );

    // Grain, drifting a pixel or two per second so it never looks like a
    // static overlay sitting on top of moving light.
    final g = grain;
    if (g != null) {
      final dx = (t * 37) % 96;
      final dy = (t * 53) % 96;
      final matrix = Matrix4.translationValues(-dx, -dy, 0).storage;
      // The opacity has to go on a layer, not on the paint: a Paint's colour is
      // ignored once it carries a shader, so `..color = white.withAlpha(0.03)`
      // beside `..shader =` would have drawn grain at full strength.
      canvas.saveLayer(
        rect,
        Paint()
          ..blendMode = BlendMode.overlay
          ..color = Colors.white.withValues(alpha: 0.032),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ImageShader(g, TileMode.repeated, TileMode.repeated, matrix),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter old) =>
      old.t != t || old.energy != energy || old.grain != grain ||
      old.palette != palette;
}

/// A 96×96 tile of monochrome noise, built once for the life of the process.
///
/// Deterministic seed, so the texture is identical on every device and every
/// launch — grain that changes between runs is grain someone will eventually
/// see change.
class _GrainTexture {
  static Future<ui.Image>? _future;

  static Future<ui.Image> instance() => _future ??= _build();

  static Future<ui.Image> _build() {
    const size = 96;
    final rng = math.Random(20260827);
    final pixels = Uint8List(size * size * 4);
    for (var i = 0; i < size * size; i++) {
      // Triangular distribution: mostly mid-grey, occasional speck. Uniform
      // noise looks like television static; this looks like film.
      final v = ((rng.nextDouble() + rng.nextDouble()) * 0.5 * 255).round();
      final o = i * 4;
      pixels[o] = v;
      pixels[o + 1] = v;
      pixels[o + 2] = v;
      pixels[o + 3] = 255;
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      pixels,
      size,
      size,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}
