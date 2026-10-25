import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/haptics.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';

/// A widget that answers the finger.
///
/// The cheapest possible upgrade to how an app feels, and the one most often
/// skipped: something under the thumb should move *while* it is under the
/// thumb, not after it lifts. Three per cent of scale and a border that warms
/// is enough. Games go to fifteen per cent; this is not a game.
class Press extends StatefulWidget {
  const Press({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.03,
    this.enabled = true,
    this.primary = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final double scale;
  final bool enabled;

  /// Primary actions get a slightly heavier answer than chips and rows.
  final bool primary;

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.tap,
    reverseDuration: Motion.control,
  );

  /// True while keyboard or switch focus is on this control (NFR-ACC-02).
  bool _focused = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Focus and Enter / Space come from the framework; the ring is drawn only
    // while the highlight is wanted (keyboard or switch access, not a touch).
    return FocusableActionDetector(
      enabled: widget.enabled,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.enabled
            ? (_) {
                // On the way down, not on the way up. A control that confirms
                // itself after the finger lifts feels like it is thinking.
                widget.primary ? Haptics.tapPrimary() : Haptics.tap();
                _c.forward();
              }
            : null,
        onTapUp: widget.enabled
            ? (_) {
                _c.reverse();
                widget.onTap();
              }
            : null,
        onTapCancel: () => _c.reverse(),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) => Transform.scale(
            scale: 1 - widget.scale * Motion.press.transform(_c.value),
            child: child,
          ),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              if (_focused)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: const ValueKey('press.focusRing'),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Radii.card),
                        border: Border.all(
                          color: Palette.neutral.accent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One expanding ring, fading as it grows. Fires and forgets.
///
/// This is the app's only "reward" visual and it is deliberately weightless:
/// no burst, no confetti, no colour it does not already use. A warm-up that
/// celebrates itself is competing with the thing it is supposed to be a door
/// to — see `docs/GAME_LAYER.md`.
class PulseRing extends StatelessWidget {
  const PulseRing({
    super.key,
    required this.progress,
    required this.colour,
    this.radius = 40,
    this.spread = 34,
    this.width = 1.6,
  });

  /// 0 → 1. Anything outside that draws nothing.
  final double progress;
  final Color colour;
  final double radius;
  final double spread;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _RingPainter(progress, colour, radius, spread, width),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.p, this.colour, this.radius, this.spread, this.width);
  final double p;
  final Color colour;
  final double radius;
  final double spread;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0 || p >= 1) return;
    final eased = Motion.settle.transform(p);
    canvas.drawCircle(
      size.center(Offset.zero),
      radius + spread * eased,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * (1 - eased * 0.6)
        ..color = colour.withValues(alpha: 0.45 * (1 - eased)),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.p != p;
}

/// A handful of soft motes that drift outward and fade.
///
/// Used exactly twice in the app: when a protocol is committed, and when a
/// block ends. Rare enough that it still means something.
class Motes extends StatelessWidget {
  const Motes({
    super.key,
    required this.progress,
    required this.colour,
    this.count = 14,
    this.spread = 120,
    this.seed = 7,
  });

  final double progress;
  final Color colour;
  final int count;
  final double spread;
  final int seed;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          painter: _MotesPainter(progress, colour, count, spread, seed),
          size: Size.infinite,
        ),
      );
}

class _MotesPainter extends CustomPainter {
  _MotesPainter(this.p, this.colour, this.count, this.spread, this.seed);
  final double p;
  final Color colour;
  final int count;
  final double spread;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0 || p >= 1) return;
    final rng = math.Random(seed);
    final centre = size.center(Offset.zero);
    final eased = Motion.settle.transform(p);

    for (var i = 0; i < count; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final reach = spread * (0.45 + rng.nextDouble() * 0.55);
      final delay = rng.nextDouble() * 0.25;
      final local = ((p - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final le = Motion.settle.transform(local);

      final d = reach * le;
      // A little upward bias, so they rise rather than merely scatter.
      final pos = centre +
          Offset(math.cos(angle) * d, math.sin(angle) * d - 18 * le * le);
      final r = (2.4 - 1.6 * le) * (0.6 + rng.nextDouble() * 0.8);

      canvas.drawCircle(
        pos,
        math.max(r, 0.3),
        Paint()..color = colour.withValues(alpha: 0.5 * (1 - eased)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MotesPainter old) => old.p != p;
}

/// Text that arrives rather than appears: a short rise with a fade, on the
/// settle curve.
///
/// Every headline in the app uses this. It is the difference between copy that
/// looks typed into a mockup and copy that looks like it was placed.
class Arrive extends StatefulWidget {
  const Arrive({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 14,
    this.reduceMotion = false,
  });

  final Widget child;
  final Duration delay;
  final double offset;
  final bool reduceMotion;

  @override
  State<Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<Arrive> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration:
        widget.reduceMotion ? Motion.reduced(Motion.element) : Motion.element,
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = Motion.settle.transform(_c.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset:
                Offset(0, widget.reduceMotion ? 0 : widget.offset * (1 - v)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// A soft glow behind a widget, for the one element on screen that matters.
class Halo extends StatelessWidget {
  const Halo({
    super.key,
    required this.child,
    required this.colour,
    this.intensity = 0.22,
    this.blur = 28,
  });

  final Widget child;
  final Color colour;
  final double intensity;
  final double blur;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colour.withValues(alpha: intensity),
              blurRadius: blur,
              spreadRadius: blur * 0.18,
            ),
          ],
        ),
        child: child,
      );
}

/// A hairline that separates without drawing a line anybody notices.
class Hairline extends StatelessWidget {
  const Hairline({super.key, required this.palette, this.inset = 0});
  final Palette palette;
  final double inset;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: SizedBox(
          height: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  palette.grid.withValues(alpha: 0),
                  palette.grid,
                  palette.grid.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      );
}
