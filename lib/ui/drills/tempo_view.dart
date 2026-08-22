import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/haptics.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/tempo_sync.dart';

/// A pulse at the cadence of the thing you are about to do. Tap with it.
///
/// Nothing is scored and nothing gets harder. The parameter is the sport.
class TempoView extends StatefulWidget {
  const TempoView({
    super.key,
    required this.palette,
    required this.haptics,
    required this.elapsedMs,
    required this.durationMs,
    required this.bpm,
  });

  final Palette palette;
  final Haptics haptics;
  final int elapsedMs;
  final int durationMs;
  final int bpm;

  @override
  State<TempoView> createState() => _TempoViewState();
}

class _TempoViewState extends State<TempoView> {
  late final TempoSync _tempo = TempoSync(bpm: widget.bpm);
  int _lastBeat = -1;
  int _lastTapMs = -9999;

  void _pulse() {
    final beat = _tempo.beatIndexAt(widget.elapsedMs);
    if (beat != _lastBeat) {
      _lastBeat = beat;
      widget.haptics.tick();
    }
  }

  void _tap() {
    _tempo.registerTap(widget.elapsedMs);
    setState(() => _lastTapMs = widget.elapsedMs);
  }

  String get _line {
    if (widget.elapsedMs < widget.durationMs - 3000) return S.tempoIntro;
    return switch (_tempo.closingBand()) {
      2 => S.tempoTight,
      1 => S.tempoClose,
      _ => S.tempoLoose,
    };
  }

  @override
  Widget build(BuildContext context) {
    _pulse();
    final t = Theme.of(context).textTheme;
    final phase = _tempo.phaseAt(widget.elapsedMs);
    final sinceTap = widget.elapsedMs - _lastTapMs;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _tap(),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TempoPainter(
                palette: widget.palette,
                phase: phase,
                tapGlow: sinceTap < 260 ? 1 - sinceTap / 260 : 0,
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.72),
            child: AnimatedSwitcher(
              duration: kFade,
              child: Text(_line, key: ValueKey(_line), style: t.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _TempoPainter extends CustomPainter {
  _TempoPainter({
    required this.palette,
    required this.phase,
    required this.tapGlow,
  });

  final Palette palette;

  /// 0 at the beat, approaching 1 just before the next one.
  final double phase;
  final double tapGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height * 0.42);
    final base = math.min(size.width, size.height) * 0.19;

    // A quick swell on the beat, decaying before the next — a pulse, not a
    // breath. Nothing overshoots.
    final swell = math.pow(1 - phase, 2.2).toDouble();
    final r = base * (0.82 + 0.28 * swell);

    canvas.drawCircle(
      centre,
      r * 2.0,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.accent.withValues(alpha: 0.22 * swell),
            palette.accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centre, radius: r * 2.0)),
    );
    canvas.drawCircle(
      centre,
      r,
      Paint()..color = palette.accentDim.withValues(alpha: 0.30 + 0.35 * swell),
    );
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = palette.accent.withValues(alpha: 0.40 + 0.45 * swell),
    );

    if (tapGlow > 0) {
      canvas.drawCircle(
        centre,
        r + 20 * (1 - tapGlow),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = palette.textDim.withValues(alpha: 0.5 * tapGlow),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TempoPainter old) =>
      old.phase != phase || old.tapGlow != tapGlow;
}
