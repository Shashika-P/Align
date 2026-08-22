import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/haptics.dart';
import '../../core/staircase.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/multi_object.dart';

enum _Mot { marking, moving, choosing, feedback, done }

/// Multiple object tracking. Nothing here is timed — hurrying is not the skill.
class MotView extends StatefulWidget {
  const MotView({
    super.key,
    required this.palette,
    required this.haptics,
    required this.staircase,
    required this.remainingMs,
  });

  final Palette palette;
  final Haptics haptics;
  final Staircase staircase;
  final int Function() remainingMs;

  @override
  State<MotView> createState() => _MotViewState();
}

class _MotViewState extends State<MotView> with SingleTickerProviderStateMixin {
  final MotEngine _engine = MotEngine();
  final Stopwatch _clock = Stopwatch();
  final List<Timer> _timers = [];
  late final Ticker _ticker;

  MotTrial? _trial;
  _Mot _stage = _Mot.marking;
  final Set<int> _chosen = {};
  String _message = S.motIntro;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    })..start();
    _after(500, _next);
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

  void _next() {
    final remaining = widget.remainingMs();
    if (remaining < 9000) {
      setState(() {
        _stage = _Mot.done;
        _trial = null;
        _message = '';
      });
      return;
    }
    final closing = remaining < 20000;
    final level =
        closing ? widget.staircase.closingLevel() : widget.staircase.serve();
    final trial = _engine.next(level, isClosing: closing);

    setState(() {
      _trial = trial;
      _chosen.clear();
      _stage = _Mot.marking;
      _message = closing ? S.motClosing : S.motIntro;
    });
    _clock
      ..reset()
      ..start();

    _after(trial.showTargetsMs, () {
      setState(() {
        _stage = _Mot.moving;
        _message = S.motMove;
      });
    });
    _after(trial.showTargetsMs + trial.moveMs, () {
      setState(() {
        _stage = _Mot.choosing;
        _message = S.motPick;
      });
    });
  }

  void _tapDot(int index) {
    if (_stage != _Mot.choosing) return;
    final trial = _trial!;
    widget.haptics.tick();
    setState(() {
      if (_chosen.contains(index)) {
        _chosen.remove(index);
      } else if (_chosen.length < trial.targetCount) {
        _chosen.add(index);
      }
    });
    if (_chosen.length == trial.targetCount) _submit();
  }

  void _submit() {
    final trial = _trial!;
    final correct = _engine.judge(trial, _chosen);
    if (!trial.isClosing) widget.staircase.record(correct: correct);
    if (correct) widget.haptics.settle();

    setState(() {
      _stage = _Mot.feedback;
      // Name what was held, never what was dropped.
      _message = correct
          ? S.motAll
          : S.fill(S.motSome, {'n': '${_engine.matched(trial, _chosen)}'});
    });
    _after(1300, _next);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final trial = _trial;
    final elapsed = _clock.elapsedMilliseconds;
    final moveMs = trial == null
        ? 0
        : (elapsed - trial.showTargetsMs)
            .clamp(0, trial.moveMs)
            .toInt();

    return Column(
      children: [
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: AnimatedSwitcher(
            duration: kFade,
            child: Text(_message, key: ValueKey(_message), style: t.bodyLarge),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final size = Size(c.maxWidth, c.maxHeight);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) {
                  if (trial == null) return;
                  for (var i = 0; i < trial.dots.length; i++) {
                    final p = trial.dots[i].at(moveMs);
                    final centre =
                        Offset(p.x * size.width, p.y * size.height);
                    if ((d.localPosition - centre).distance <= 34) {
                      _tapDot(i);
                      return;
                    }
                  }
                },
                child: CustomPaint(
                  size: size,
                  painter: _MotPainter(
                    palette: widget.palette,
                    trial: trial,
                    moveMs: moveMs,
                    showMarks: _stage == _Mot.marking ||
                        _stage == _Mot.feedback,
                    chosen: _chosen,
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

class _MotPainter extends CustomPainter {
  _MotPainter({
    required this.palette,
    required this.trial,
    required this.moveMs,
    required this.showMarks,
    required this.chosen,
  });

  final Palette palette;
  final MotTrial? trial;
  final int moveMs;
  final bool showMarks;
  final Set<int> chosen;

  @override
  void paint(Canvas canvas, Size size) {
    final trial = this.trial;
    if (trial == null) return;

    for (var i = 0; i < trial.dots.length; i++) {
      final dot = trial.dots[i];
      final p = dot.at(moveMs);
      final c = Offset(p.x * size.width, p.y * size.height);
      final marked = showMarks && dot.isTarget;
      final picked = chosen.contains(i);

      canvas.drawCircle(
        c,
        13,
        Paint()..color = palette.grid,
      );
      if (marked || picked) {
        canvas.drawCircle(
          c,
          22,
          Paint()
            ..color = palette.accent.withValues(alpha: 0.20)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
        canvas.drawCircle(
          c,
          13,
          picked && !marked
              ? (Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2
                ..color = palette.accent.withValues(alpha: 0.75))
              : (Paint()..color = palette.accent.withValues(alpha: 0.88)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MotPainter old) => true;
}
