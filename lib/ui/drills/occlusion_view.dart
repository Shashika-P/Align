import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/haptics.dart';
import '../../core/staircase.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/occlusion.dart';

/// The cricket drill, in its correct form.
///
/// The ball is released, travels, and disappears behind an occluder. You tap
/// where and when it arrives. At higher levels the occluder takes the ball
/// *before it pitches*, so the bounce has to be predicted too — which is the
/// behaviour that separates elite batters from club players.
class OcclusionView extends StatefulWidget {
  const OcclusionView({
    super.key,
    required this.palette,
    required this.haptics,
    required this.staircase,
    required this.remainingMs,
    this.bounce = true,
  });

  final Palette palette;
  final Haptics haptics;
  final Staircase staircase;
  final int Function() remainingMs;
  final bool bounce;

  @override
  State<OcclusionView> createState() => _OcclusionViewState();
}

class _OcclusionViewState extends State<OcclusionView>
    with SingleTickerProviderStateMixin {
  late final OcclusionEngine _engine = OcclusionEngine(hasBounce: widget.bounce);
  final Stopwatch _flight = Stopwatch();
  final List<Timer> _timers = [];
  late final Ticker _ticker;

  OcclusionTrial? _trial;
  String _message = S.occlusionIntro;
  bool _accepting = false;
  double? _tapX;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    })..start();
    _after(700, _nextTrial);
  }

  @override
  void dispose() {
    _ticker.dispose();
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  void _after(int ms, VoidCallback fn) {
    final t = Timer(Duration(milliseconds: ms), () {
      if (mounted) fn();
    });
    _timers.add(t);
  }

  void _nextTrial() {
    final remaining = widget.remainingMs();
    if (remaining < 3500) {
      setState(() {
        _trial = null;
        _message = '';
      });
      return;
    }

    // INV-3: the last trial of the drill is deliberately easier than the peak,
    // so the person leaves it having just done something well.
    final closing = remaining < 13000;
    final level = closing
        ? widget.staircase.closingLevel()
        : widget.staircase.serve();

    setState(() {
      _trial = _engine.next(level, isClosing: closing);
      _tapX = null;
      _message = closing ? S.occlusionClosing : S.occlusionIntro;
      _accepting = true;
    });
    _flight
      ..reset()
      ..start();
    _after(900, () {
      if (mounted && _accepting) setState(() => _message = S.occlusionPredict);
    });
    // A tap can come late; give it a full flight's grace before moving on.
    _after(_trial!.flightMs + 1400, () {
      if (_accepting) _giveUp();
    });
  }

  void _giveUp() {
    _accepting = false;
    setState(() => _message = S.occlusionAgain);
    _after(900, _nextTrial);
  }

  void _onTap(Offset local, Size size) {
    final trial = _trial;
    if (!_accepting || trial == null) return;
    _accepting = false;
    _flight.stop();

    final x = (local.dx / size.width).clamp(0.0, 1.0);
    final j = _engine.judge(trial, _flight.elapsedMilliseconds, x);
    widget.haptics.tick();

    if (!trial.isClosing) {
      widget.staircase.record(correct: j.correct);
    }

    setState(() {
      _tapX = x;
      // Good trials get named. Near misses get the half that was right —
      // never the half that was not, and never a number.
      if (j.correct) {
        widget.haptics.settle();
        _message = S.occlusionGood;
      } else if (j.lateralOk) {
        _message = S.occlusionLineRight;
      } else if (j.timingOk) {
        _message = S.occlusionTimingRight;
      } else {
        _message = S.occlusionAgain;
      }
    });
    _after(1100, _nextTrial);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: AnimatedSwitcher(
            duration: kFade,
            child: Text(
              _message,
              key: ValueKey(_message),
              style: t.bodyLarge,
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final size = Size(c.maxWidth, c.maxHeight);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _onTap(d.localPosition, size),
                child: CustomPaint(
                  size: size,
                  painter: _PitchPainter(
                    palette: widget.palette,
                    trial: _trial,
                    elapsedMs: _flight.elapsedMilliseconds,
                    tapX: _tapX,
                    revealed: !_accepting,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PitchPainter extends CustomPainter {
  _PitchPainter({
    required this.palette,
    required this.trial,
    required this.elapsedMs,
    required this.tapX,
    required this.revealed,
  });

  final Palette palette;
  final OcclusionTrial? trial;
  final int elapsedMs;
  final double? tapX;
  final bool revealed;

  @override
  void paint(Canvas canvas, Size size) {
    final arrivalY = size.height * 0.90;

    // The arrival line. The only fixed landmark on screen.
    canvas.drawLine(
      Offset(size.width * 0.06, arrivalY),
      Offset(size.width * 0.94, arrivalY),
      Paint()
        ..strokeWidth = 1.4
        ..color = palette.grid,
    );

    final trial = this.trial;
    if (trial == null) return;

    // The pitch mark, so the bounce has somewhere to belong.
    if (trial.hasBounce) {
      final by = OcclusionTrial.bounceY * arrivalY;
      canvas.drawLine(
        Offset(size.width * 0.24, by),
        Offset(size.width * 0.76, by),
        Paint()
          ..strokeWidth = 1
          ..color = palette.grid.withValues(alpha: 0.7),
      );
    }

    final visibleUntil = trial.visibleMs;
    final showBall = elapsedMs <= visibleUntil;

    // Where the ball goes dark.
    final occY = trial.positionAt(visibleUntil).y * arrivalY;
    canvas.drawRect(
      Rect.fromLTRB(0, occY, size.width, arrivalY),
      Paint()..color = palette.background.withValues(alpha: 0.0),
    );
    canvas.drawLine(
      Offset(0, occY),
      Offset(size.width, occY),
      Paint()
        ..strokeWidth = 0.8
        ..color = palette.grid.withValues(alpha: 0.55),
    );

    if (showBall) {
      final p = trial.positionAt(elapsedMs);
      final c = Offset(p.x * size.width, p.y * arrivalY);
      canvas.drawCircle(
        c,
        14,
        Paint()
          ..color = palette.accent.withValues(alpha: 0.24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
      canvas.drawCircle(c, 7, Paint()..color = palette.accent);
    }

    if (tapX != null) {
      canvas.drawCircle(
        Offset(tapX! * size.width, arrivalY),
        9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = palette.textDim.withValues(alpha: 0.8),
      );
    }

    // After the answer, show where it actually finished. Quietly, and in the
    // same colour as everything else — this is information, not a verdict.
    if (revealed) {
      canvas.drawCircle(
        Offset(trial.arriveX * size.width, arrivalY),
        7,
        Paint()..color = palette.accent.withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PitchPainter old) => true;
}
