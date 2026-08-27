import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/haptics.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/cyclic_sigh.dart';

/// Cyclic sighing: full inhale, a second short inhale on top, then a long
/// slow exhale. Nothing is asked of the person except to follow it.
///
/// The second inhale is the part that does the work, so the shape has to make
/// it visible — a small step onto an already-full breath, then the long fall.
class CyclicSighView extends StatefulWidget {
  const CyclicSighView({
    super.key,
    required this.palette,
    required this.haptics,
    required this.elapsedMs,
    required this.reduceMotion,
    this.showIntro = true,
  });

  final Palette palette;
  final Haptics haptics;
  final int elapsedMs;
  final bool reduceMotion;
  final bool showIntro;

  @override
  State<CyclicSighView> createState() => _CyclicSighViewState();
}

class _CyclicSighViewState extends State<CyclicSighView> {
  static const CyclicSigh _sigh = CyclicSigh();
  SighPhase? _lastPhase;

  void _pulseOnPhaseChange() {
    final p = _sigh.phaseAt(widget.elapsedMs);
    if (p == _lastPhase) return;
    _lastPhase = p;
    switch (p) {
      case SighPhase.firstInhale:
        widget.haptics.breathTrough();
      case SighPhase.secondInhale:
        widget.haptics.sighTop();
      case SighPhase.exhale:
        widget.haptics.breathPeak();
      case SighPhase.rest:
        break;
    }
  }

  String _word(SighPhase p) => switch (p) {
    SighPhase.firstInhale => S.sighInOne,
    SighPhase.secondInhale => S.sighInTwo,
    SighPhase.exhale => S.sighOut,
    SighPhase.rest => '',
  };

  @override
  Widget build(BuildContext context) {
    _pulseOnPhaseChange();
    final t = Theme.of(context).textTheme;
    final phase = _sigh.phaseAt(widget.elapsedMs);
    final fullness = _sigh.fullnessAt(widget.elapsedMs);
    final introFading = widget.showIntro && widget.elapsedMs < 4500;

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _SighPainter(
              palette: widget.palette,
              fullness: widget.reduceMotion ? 0.6 : fullness,
              brightness: fullness,
              secondBreath: phase == SighPhase.secondInhale,
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.52),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text(
              _word(phase),
              key: ValueKey(phase),
              style: t.titleLarge?.copyWith(color: widget.palette.textDim),
            ),
          ),
        ),
        if (introFading)
          Align(
            alignment: const Alignment(0, 0.84),
            child: Opacity(
              opacity: (1 - widget.elapsedMs / 4500).clamp(0.0, 1.0),
              child: Text(S.sighIntro, style: t.bodyMedium),
            ),
          ),
      ],
    );
  }
}

class _SighPainter extends CustomPainter {
  _SighPainter({
    required this.palette,
    required this.fullness,
    required this.brightness,
    required this.secondBreath,
  });

  final Palette palette;
  final double fullness;
  final double brightness;
  final bool secondBreath;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.40);
    final maxR = math.min(size.width, size.height) * 0.29;
    final r = maxR * (0.44 + 0.56 * fullness);

    canvas.drawCircle(
      center,
      r * 2.3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.accent.withValues(alpha: 0.26 * (0.4 + 0.6 * brightness)),
            palette.accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r * 2.3)),
    );

    canvas.drawCircle(
      center,
      r,
      Paint()..color = palette.accentDim.withValues(alpha: 0.34 + 0.34 * brightness),
    );

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = secondBreath ? 2.6 : 1.6
        ..color = palette.accent.withValues(alpha: 0.45 + 0.45 * brightness),
    );
  }

  @override
  bool shouldRepaint(covariant _SighPainter old) =>
      old.fullness != fullness || old.secondBreath != secondBreath;
}
