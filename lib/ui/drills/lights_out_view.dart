import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/haptics.dart';
import '../../core/staircase.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/lights_out.dart';

/// The F1 start.
///
/// Five lights, then a gap of 0.2–3.0 s that cannot be timed, then out.
/// Reaction time is shown — hiding it would be absurd and it is genuinely
/// motivating — but INV-6 holds: it is compared to this person's own recent
/// median and to nothing else. No grid average, no percentile, no other human.
class LightsOutView extends StatefulWidget {
  const LightsOutView({
    super.key,
    required this.palette,
    required this.haptics,
    required this.median,
    required this.remainingMs,
    required this.onPremature,
    this.trials = 5,
  });

  final Palette palette;
  final Haptics haptics;
  final PersonalMedian median;
  final int Function() remainingMs;
  final VoidCallback onPremature;
  final int trials;

  @override
  State<LightsOutView> createState() => _LightsOutViewState();
}

class _LightsOutViewState extends State<LightsOutView>
    with SingleTickerProviderStateMixin {
  final LightsOutEngine _engine = LightsOutEngine();
  final Stopwatch _trialClock = Stopwatch();
  late final Ticker _ticker;
  final List<Timer> _timers = [];

  int _done = 0;
  bool _awaitingTap = false;
  bool _announcedOut = false;
  int _lastLit = 0;
  String _message = S.lightsIntro;
  int? _lastRt;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (!mounted) return;
      // Fire the start signal exactly once per trial, from the tick that first
      // crosses lights-out rather than from a timer that could drift past it.
      final ms = _trialClock.elapsedMilliseconds;
      if (_awaitingTap && !_announcedOut && _engine.isOut(ms)) {
        _announcedOut = true;
        widget.haptics.lightsOut();
      }
      // Each light gets its own mark as it comes on, so the sequence is felt
      // and not only seen. Detected here rather than in build(), because build
      // must not have side effects.
      final lit = _awaitingTap && !_engine.isOut(ms) ? _engine.litCount(ms) : 0;
      if (lit != _lastLit) {
        if (lit > _lastLit) widget.haptics.tick();
        _lastLit = lit;
      }
      setState(() {});
      if (_awaitingTap &&
          _engine.isOut(_trialClock.elapsedMilliseconds) &&
          _trialClock.elapsedMilliseconds - _engine.lightsOutAtMs > 2500) {
        _resolve(_engine.timeout());
      }
    })..start();
    _after(600, _startTrial);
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

  void _startTrial() {
    if (_done >= widget.trials || widget.remainingMs() < 6000) {
      setState(() {
        _awaitingTap = false;
        _message = '';
      });
      return;
    }
    _engine.startTrial();
    _trialClock
      ..reset()
      ..start();
    setState(() {
      _awaitingTap = true;
      _announcedOut = false;
      _lastLit = 0;
      _message = S.lightsIntro;
      _lastRt = null;
    });
  }

  void _onTap() {
    if (!_awaitingTap) return;
    _resolve(_engine.registerTap(_trialClock.elapsedMilliseconds));
  }

  void _resolve(LightsResult result) {
    _trialClock.stop();
    _awaitingTap = false;

    switch (result.verdict) {
      case LightsVerdict.early:
        widget.onPremature();
        setState(() => _message = S.lightsEarly);
      case LightsVerdict.guess:
        // Under 100 ms is not a reaction. Formula 1 calls it a jump start for
        // the same reason: the nervous system cannot deliver one that fast.
        widget.onPremature();
        setState(() => _message = S.lightsGuess);
      case LightsVerdict.missed:
        setState(() => _message = S.lightsMissed);
      case LightsVerdict.responded:
        widget.haptics.settle();
        final rt = result.reactionMs!;
        final beat = LightsOutEngine.beatOwnMedian(rt, widget.median.median);
        widget.median.add(rt);
        _done++;
        setState(() {
          _lastRt = rt;
          // Comment on the good ones; acknowledge the rest without describing
          // them. That asymmetry is not manners — feedback after good trials
          // improved both self-efficacy and learning in the OPTIMAL work.
          _message = beat == true ? S.lightsQuickForYou : S.lightsGood;
        });
    }
    _after(1300, _startTrial);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final elapsed = _trialClock.elapsedMilliseconds;
    final lit = _awaitingTap ? _engine.litCount(elapsed) : 0;
    final out = _awaitingTap && _engine.isOut(elapsed);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _onTap(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 90,
            child: CustomPaint(
              size: const Size(double.infinity, 90),
              painter: _LightsPainter(
                palette: widget.palette,
                lit: lit,
                allOut: out,
                total: _engine.lightCount,
              ),
            ),
          ),
          const SizedBox(height: 40),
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
          const SizedBox(height: 8),
          SizedBox(
            height: 46,
            child: _lastRt == null
                ? null
                : Text(
                    '$_lastRt ${S.lightsUnit}',
                    style: t.displaySmall?.copyWith(
                      color: widget.palette.accent,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LightsPainter extends CustomPainter {
  _LightsPainter({
    required this.palette,
    required this.lit,
    required this.allOut,
    required this.total,
  });

  final Palette palette;
  final int lit;
  final bool allOut;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.28;
    final gap = r * 2.9;
    final startX = size.width / 2 - gap * (total - 1) / 2;
    final y = size.height / 2;

    for (var i = 0; i < total; i++) {
      final c = Offset(startX + gap * i, y);
      final on = !allOut && i < lit;

      canvas.drawCircle(
        c,
        r,
        Paint()..color = palette.grid,
      );
      if (on) {
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = palette.accent.withValues(alpha: 0.30)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
        );
        canvas.drawCircle(
          c,
          r * 0.86,
          Paint()..color = palette.accent.withValues(alpha: 0.9),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LightsPainter old) =>
      old.lit != lit || old.allOut != allOut;
}
