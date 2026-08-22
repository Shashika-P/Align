import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/haptics.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../grounding/breath_pacer.dart';
import '../grounding/tap_scorer.dart';

/// Phase 1. Near-black screen, one circle, twelve taps.
///
/// Tracking one slow predictable object is soft fascination — it occupies
/// attention without spending directed attention, which is the resource about
/// to be needed. The tap is not decoration: pure breathing instruction is easy
/// to disengage from while thinking about something else, and a light motor
/// commitment every five seconds keeps the person in the room.
class GroundingView extends StatefulWidget {
  const GroundingView({
    super.key,
    required this.palette,
    required this.pacer,
    required this.scorer,
    required this.haptics,
    required this.reduceMotion,
    required this.elapsedMs,
    required this.seam,
  });

  final Palette palette;
  final BreathPacer pacer;
  final TapScorer scorer;
  final Haptics haptics;
  final bool reduceMotion;
  final int elapsedMs;
  final double seam;

  @override
  State<GroundingView> createState() => _GroundingViewState();
}

class _GroundingViewState extends State<GroundingView> {
  final List<_Ripple> _ripples = [];
  bool _wasInhaling = true;
  int _lastPulseCycle = -1;

  void _handleTap() {
    final err = widget.scorer.registerTap(widget.elapsedMs);
    widget.haptics.tick();
    setState(() {
      _ripples.add(_Ripple(bornMs: widget.elapsedMs, accuracy: err));
      _ripples.removeWhere((r) => widget.elapsedMs - r.bornMs > 900);
    });
  }

  void _pulseIfTurning() {
    final inhaling = widget.pacer.isInhaling(widget.elapsedMs);
    final cycle = widget.elapsedMs ~/ widget.pacer.cycleMs;
    final marker = cycle * 2 + (inhaling ? 0 : 1);
    if (inhaling != _wasInhaling && marker != _lastPulseCycle) {
      _lastPulseCycle = marker;
      if (inhaling) {
        widget.haptics.breathTrough();
      } else {
        widget.haptics.breathPeak();
      }
    }
    _wasInhaling = inhaling;
  }

  @override
  Widget build(BuildContext context) {
    _pulseIfTurning();
    final v = widget.pacer.valueAt(widget.elapsedMs);
    // The hint fades out after the first two cycles. By then it is noise.
    final hintOpacity = widget.elapsedMs < widget.pacer.cycleMs * 2
        ? 1.0
        : math.max(
            0.0,
            1.0 - (widget.elapsedMs - widget.pacer.cycleMs * 2) / 2000,
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _handleTap(),
      child: Opacity(
        opacity: widget.seam,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: BreathPainter(
                  value: v,
                  palette: widget.palette,
                  reduceMotion: widget.reduceMotion,
                  ripples: _ripples
                      .map((r) => (widget.elapsedMs - r.bornMs) / 900)
                      .where((p) => p >= 0 && p <= 1)
                      .toList(),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.82),
              child: Opacity(
                opacity: hintOpacity * 0.9,
                child: Text(
                  S.groundingHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ripple {
  _Ripple({required this.bornMs, required this.accuracy});
  final int bornMs;
  final int accuracy;
}

/// The breath circle. Raised cosine radius, soft radial glow, no hard edge.
/// With reduce-motion on, the radius holds still and the same tempo is carried
/// by brightness alone — the protocol is unchanged.
class BreathPainter extends CustomPainter {
  BreathPainter({
    required this.value,
    required this.palette,
    required this.reduceMotion,
    required this.ripples,
  });

  final double value;
  final Palette palette;
  final bool reduceMotion;
  final List<double> ripples;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.44);
    final maxR = math.min(size.width, size.height) * 0.30;
    final minR = maxR * 0.42;
    final r = reduceMotion ? (minR + maxR) / 2 : minR + (maxR - minR) * value;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.accent.withValues(alpha: 0.28 * (0.45 + 0.55 * value)),
          palette.accent.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r * 2.4));
    canvas.drawCircle(center, r * 2.4, glow);

    final fill = Paint()
      ..color = palette.accentDim.withValues(alpha: 0.35 + 0.35 * value);
    canvas.drawCircle(center, r, fill);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = palette.accent.withValues(alpha: 0.5 + 0.4 * value);
    canvas.drawCircle(center, r, ring);

    for (final p in ripples) {
      final rp = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = palette.accent.withValues(alpha: 0.35 * (1 - p));
      canvas.drawCircle(center, r + 26 * p, rp);
    }
  }

  @override
  bool shouldRepaint(covariant BreathPainter old) =>
      old.value != value || old.ripples.length != ripples.length;
}
