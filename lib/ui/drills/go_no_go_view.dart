import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/haptics.dart';
import '../../core/staircase.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/go_no_go.dart';

/// Go on the filled circle, hold on the hollow one — and ignore the flicker
/// that means nothing.
class GoNoGoView extends StatefulWidget {
  const GoNoGoView({
    super.key,
    required this.palette,
    required this.haptics,
    required this.staircase,
    required this.median,
    required this.remainingMs,
    this.feints = false,
  });

  final Palette palette;
  final Haptics haptics;
  final Staircase staircase;
  final PersonalMedian median;
  final int Function() remainingMs;
  final bool feints;

  @override
  State<GoNoGoView> createState() => _GoNoGoViewState();
}

class _GoNoGoViewState extends State<GoNoGoView>
    with SingleTickerProviderStateMixin {
  late final GoNoGoEngine _engine = GoNoGoEngine(feints: widget.feints);
  final Stopwatch _clock = Stopwatch();
  final List<Timer> _timers = [];
  late final Ticker _ticker;

  GoNoGoTrial? _trial;
  bool _open = false;
  String _message = S.goNoGoIntro;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (!mounted) return;
      setState(() {});
      final trial = _trial;
      if (_open && trial != null && _clock.elapsedMilliseconds > trial.deadlineMs + 250) {
        _resolve(null);
      }
    })..start();
    _after(650, _next);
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
    if (remaining < 3500) {
      setState(() {
        _trial = null;
        _open = false;
        _message = '';
      });
      return;
    }
    final closing = remaining < 12000;
    final level =
        closing ? widget.staircase.closingLevel() : widget.staircase.serve();
    setState(() {
      _trial = _engine.next(level, isClosing: closing);
      _open = true;
      _message = closing ? S.goNoGoClosing : S.goNoGoIntro;
    });
    _clock
      ..reset()
      ..start();
  }

  void _resolve(int? tapMs) {
    final trial = _trial;
    if (!_open || trial == null) return;
    _open = false;
    final outcome = _engine.judge(trial, tapMs);
    final correct = GoNoGoEngine.isCorrect(outcome);

    if (!trial.isClosing) widget.staircase.record(correct: correct);

    final rt = GoNoGoEngine.reactionMs(trial, tapMs, outcome);
    if (rt != null) widget.median.add(rt);
    if (correct) widget.haptics.settle();

    setState(() {
      _message = switch (outcome) {
        GoNoGoOutcome.went => S.goNoGoWent,
        GoNoGoOutcome.held => S.goNoGoHeld,
        GoNoGoOutcome.wentOnHold => S.goNoGoWentOnHold,
        GoNoGoOutcome.stayedOnGo => S.goNoGoStayed,
      };
    });
    _after(1000, _next);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final trial = _trial;
    final ms = _clock.elapsedMilliseconds;

    final showing = trial != null &&
        _open &&
        ms >= trial.cueDelayMs &&
        ms <= trial.deadlineMs;
    final feinting = trial != null &&
        _open &&
        trial.hasFeint &&
        ms >= trial.feintAtMs &&
        ms < trial.feintAtMs + 140;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _resolve(_clock.elapsedMilliseconds),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 200,
            child: CustomPaint(
              size: const Size(double.infinity, 200),
              painter: _SignalPainter(
                palette: widget.palette,
                filled: showing && trial.isGo,
                hollow: showing && !trial.isGo,
                feint: feinting,
              ),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 44,
            child: AnimatedSwitcher(
              duration: kFade,
              child: Text(
                _message,
                key: ValueKey(_message),
                textAlign: TextAlign.center,
                style: t.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalPainter extends CustomPainter {
  _SignalPainter({
    required this.palette,
    required this.filled,
    required this.hollow,
    required this.feint,
  });

  final Palette palette;
  final bool filled;
  final bool hollow;
  final bool feint;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    const r = 58.0;

    if (feint) {
      canvas.drawCircle(
        c,
        r * 0.5,
        Paint()..color = palette.grid.withValues(alpha: 0.85),
      );
      return;
    }
    if (!filled && !hollow) {
      canvas.drawCircle(c, 4, Paint()..color = palette.grid);
      return;
    }

    canvas.drawCircle(
      c,
      r * 1.6,
      Paint()
        ..color = palette.accent.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
    canvas.drawCircle(
      c,
      r,
      filled
          ? (Paint()..color = palette.accent.withValues(alpha: 0.9))
          : (Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = palette.accent.withValues(alpha: 0.85)),
    );
  }

  @override
  bool shouldRepaint(covariant _SignalPainter old) =>
      old.filled != filled || old.hollow != hollow || old.feint != feint;
}
