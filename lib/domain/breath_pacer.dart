/// The pace for the optional breathing offer (FR-OPN-05).
///
/// A raised cosine: smooth in and out, no overshoot, no jump at the turning
/// points. It only gives the shape to follow. Nothing is measured from the
/// person, so there is nothing to score. Pure Dart; the screen draws it.
library;

import 'dart:math' as math;

class BreathPacer {
  const BreathPacer();

  /// 4 s in and 6 s out, about six breaths a minute. The longer out-breath is
  /// the design, not a claim about what it does.
  static const int inhaleMs = 4000;
  static const int exhaleMs = 6000;

  int get cycleMs => inhaleMs + exhaleMs;

  /// 0.0 at the bottom of the out-breath, 1.0 at the top of the in-breath.
  double valueAt(int elapsedMs) {
    if (elapsedMs < 0) return 0;
    final t = elapsedMs % cycleMs;
    if (t < inhaleMs) {
      return 0.5 - 0.5 * math.cos(math.pi * t / inhaleMs);
    }
    return 0.5 + 0.5 * math.cos(math.pi * (t - inhaleMs) / exhaleMs);
  }

  /// Which turn of the pace [elapsedMs] falls in: 0 is the first in-breath,
  /// 1 the first out-breath, 2 the second in-breath, and so on. The offer
  /// cues each phase once, when its index first appears.
  int phaseIndexAt(int elapsedMs) {
    if (elapsedMs < 0) return 0;
    return elapsedMs ~/ cycleMs * 2 + (elapsedMs % cycleMs < inhaleMs ? 0 : 1);
  }

  /// Even phases are in-breaths.
  static bool isInhalePhase(int index) => index.isEven;

  /// True while the breath is filling.
  bool isInhaling(int elapsedMs) => elapsedMs % cycleMs < inhaleMs;
}
