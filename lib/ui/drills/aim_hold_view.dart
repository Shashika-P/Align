import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/haptics.dart';
import '../../core/staircase.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../drills/aim_hold.dart';

/// The quiet-eye drill. Commit early, then stop moving.
///
/// Drifting off the target does not fail anything — the hold simply restarts,
/// quietly. The only outcome that exists here is a completed hold.
class AimHoldView extends StatefulWidget {
  const AimHoldView({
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
  State<AimHoldView> createState() => _AimHoldViewState();
}

class _AimHoldViewState extends State<AimHoldView>
    with SingleTickerProviderStateMixin {
  final AimHoldEngine _engine = AimHoldEngine();
  final List<Timer> _timers = [];
  late final Ticker _ticker;

  AimTrial? _trial;
  AimHold? _hold;
  Offset? _finger;
  Size _size = Size.zero;
  int _lastTickMs = 0;
  String _message = S.aimIntro;
  bool _wasReady = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      final now = elapsed.inMilliseconds;
      final dt = _lastTickMs == 0 ? 16 : (now - _lastTickMs).clamp(0, 100);
      _lastTickMs = now;
      final hold = _hold;
      if (hold != null && _size != Size.zero) {
        final f = _finger;
        hold.update(
          f == null ? null : f.dx / _size.width,
          f == null ? null : f.dy / _size.height,
          dt,
        );
        if (hold.state == AimState.ready && !_wasReady) {
          _wasReady = true;
          widget.haptics.tick();
          _message = S.aimReady;
        } else if (hold.state == AimState.drifted && _message != S.aimDrift) {
          _message = S.aimDrift;
        } else if (hold.state == AimState.holding &&
            _message != S.aimHolding &&
            !_wasReady) {
          _message = S.aimHolding;
        }
      }
      setState(() {});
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
    if (remaining < 5000) {
      setState(() {
        _trial = null;
        _hold = null;
        _message = '';
      });
      return;
    }
    final closing = remaining < 14000;
    final level =
        closing ? widget.staircase.closingLevel() : widget.staircase.serve();
    final trial = _engine.next(level, isClosing: closing);
    setState(() {
      _trial = trial;
      _hold = AimHold(trial);
      _finger = null;
      _wasReady = false;
      _message = closing ? S.aimClosing : S.aimIntro;
    });
  }

  void _release() {
    final hold = _hold;
    final trial = _trial;
    if (hold == null || trial == null) return;
    final sent = hold.release();
    setState(() => _finger = null);
    if (!sent) return;

    widget.haptics.settle();
    // The trial is only ever recorded as cleared. A hold that never completed
    // simply has not finished yet, and the clock decides when to move on.
    if (!trial.isClosing) widget.staircase.record(correct: true);
    setState(() => _message = S.aimSent);
    _after(900, _next);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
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
              _size = Size(c.maxWidth, c.maxHeight);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (d) => setState(() => _finger = d.localPosition),
                onPanUpdate: (d) => setState(() => _finger = d.localPosition),
                onPanEnd: (_) => _release(),
                onTapDown: (d) => setState(() => _finger = d.localPosition),
                onTapUp: (_) => _release(),
                child: CustomPaint(
                  size: _size,
                  painter: _AimPainter(
                    palette: widget.palette,
                    trial: _trial,
                    finger: _finger,
                    progress: _hold?.progress ?? 0,
                    ready: _hold?.state == AimState.ready,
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

class _AimPainter extends CustomPainter {
  _AimPainter({
    required this.palette,
    required this.trial,
    required this.finger,
    required this.progress,
    required this.ready,
  });

  final Palette palette;
  final AimTrial? trial;
  final Offset? finger;
  final double progress;
  final bool ready;

  @override
  void paint(Canvas canvas, Size size) {
    final trial = this.trial;
    if (trial == null) return;

    final centre = Offset(
      trial.targetX * size.width,
      trial.targetY * size.height,
    );
    final radius = trial.tolerance * size.width;

    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = palette.grid,
    );
    canvas.drawCircle(centre, 4, Paint()..color = palette.grid);

    // The hold, drawn as a ring closing around the target. It is the only
    // progress bar in the app, and it measures stillness rather than speed.
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius + 10),
        -1.5708,
        6.2832 * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = palette.accent.withValues(alpha: ready ? 0.95 : 0.6),
      );
    }

    if (ready) {
      canvas.drawCircle(
        centre,
        radius + 10,
        Paint()
          ..color = palette.accent.withValues(alpha: 0.16)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }

    final f = finger;
    if (f != null) {
      canvas.drawCircle(
        f,
        16,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = palette.textDim.withValues(alpha: 0.65),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AimPainter old) => true;
}
