import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// Motion tokens.
///
/// The original rule was "sinusoidal, never overshoots", which kept the app
/// calm and also kept it lifeless. The distinction that actually matters is
/// **overshoot versus settle**: a bounce says *look at me*, while a fast
/// approach that decelerates hard says *this is real and it has weight*. The
/// second one is what makes an interface feel expensive, and it costs nothing
/// in calm.
///
/// So: nothing in Align crosses its target and comes back. Plenty of things
/// arrive quickly and slow down at the end.
class Motion {
  // --- durations -------------------------------------------------------
  // Grouped by what the movement *is*, not by how long it happens to be, so
  // that retiming a class of interaction is one edit.

  /// A tap acknowledging itself. Below this the eye reads it as instant, and
  /// instant feels broken rather than fast.
  static const tap = Duration(milliseconds: 90);

  /// A control changing state under the finger.
  static const control = Duration(milliseconds: 180);

  /// One element entering or leaving.
  static const element = Duration(milliseconds: 320);

  /// A whole screen changing.
  static const screen = Duration(milliseconds: 480);

  /// A phase of the protocol handing over to the next.
  static const seam = Duration(milliseconds: 800);

  /// Something the app wants the person to actually watch.
  static const held = Duration(milliseconds: 1400);

  /// Atmospheric movement, at the edge of noticeable.
  static const drift = Duration(seconds: 24);

  // --- curves ----------------------------------------------------------

  /// The default. Quick out of the gate, long deceleration, no overshoot.
  /// This is the one that reads as weight.
  static const settle = Cubic(0.16, 0.84, 0.24, 1.0);

  /// For things leaving. Leaving should be slightly quicker than arriving —
  /// waiting for an exit animation is the most common way an app feels slow.
  static const exit = Cubic(0.5, 0.0, 0.75, 0.4);

  /// Breathing and anything else on a biological rhythm.
  static const breathe = Curves.easeInOutSine;

  /// A press going down. Sharp, so the finger feels answered.
  static const press = Cubic(0.3, 0.0, 0.2, 1.0);

  /// Emphasis without bounce: a long, luxurious tail.
  static const emphasise = Cubic(0.05, 0.7, 0.1, 1.0);

  // --- helpers ---------------------------------------------------------

  /// Staggered entrance offset for the nth item in a list.
  ///
  /// Capped, because a stagger that keeps growing turns a nine-item list into
  /// a loading screen.
  static Duration stagger(int index, {int stepMs = 45, int maxMs = 320}) =>
      Duration(milliseconds: math.min(index * stepMs, maxMs));

  /// Interval for the nth item inside a single controller running 0→1.
  static Interval staggerInterval(int index, int count) {
    if (count <= 1) return const Interval(0, 1, curve: settle);
    final step = 0.55 / count;
    final start = (index * step).clamp(0.0, 0.45);
    return Interval(start, (start + 0.55).clamp(0.0, 1.0), curve: settle);
  }

  /// Squash-and-stretch factor for a press, as a scale multiplier.
  ///
  /// Games push this to 0.85 and below. Here it stops at 0.97 — enough that
  /// the finger is answered, not so much that a button looks like it is being
  /// stepped on.
  static double pressScale(double t) => 1.0 - 0.03 * t;

  /// Eased 0→1→0, for a one-shot flash that has to come and go on its own.
  static double pulse(double t) {
    if (t <= 0 || t >= 1) return 0;
    final up = math.min(t / 0.22, 1.0);
    final down = 1 - ((t - 0.22) / 0.78).clamp(0.0, 1.0);
    return math.min(up, down * down);
  }

  /// Reduce-motion equivalents. Everything still *changes*, it just stops
  /// travelling — an interface that freezes on reduce-motion reads as broken,
  /// and the setting is about vestibular comfort, not about wanting less
  /// information.
  static Duration reduced(Duration d) =>
      Duration(milliseconds: (d.inMilliseconds * 0.6).round());
}
