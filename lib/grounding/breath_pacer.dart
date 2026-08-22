import 'dart:math' as math;

import '../core/session.dart';

/// Computes the breath curve for Phase 1.
///
/// The curve is a raised cosine — sinusoidal in, sinusoidal out, no overshoot,
/// no discontinuity at the turning points. UX rule 5: nothing bounces.
///
/// Output is 0.0 at the bottom of the exhale and 1.0 at the top of the inhale.
class BreathPacer {
  /// [windowMs] is how long this breathing slot runs. It defaults to the
  /// original 60-second Phase 1, but protocols now declare their own slot
  /// lengths, and the tap targets have to stop when the slot does.
  BreathPacer(this.mood, {int? windowMs})
    : windowMs = windowMs ?? ProtocolTiming.groundingMs;

  final Mood mood;
  final int windowMs;

  int get cycleMs => mood.cycleMs;

  /// Number of complete breath cycles inside this slot.
  int get cycleCount => windowMs ~/ cycleMs;

  /// 0.0 → 1.0 breath fullness at [elapsedMs] since Phase 1 start.
  double valueAt(int elapsedMs) {
    if (elapsedMs < 0) return 0;
    final t = elapsedMs % cycleMs;
    if (t < mood.inhaleMs) {
      final p = t / mood.inhaleMs;
      return 0.5 - 0.5 * math.cos(math.pi * p); // 0 → 1
    }
    final p = (t - mood.inhaleMs) / mood.exhaleMs;
    return 0.5 + 0.5 * math.cos(math.pi * p); // 1 → 0
  }

  /// True while the breath is filling.
  bool isInhaling(int elapsedMs) => (elapsedMs % cycleMs) < mood.inhaleMs;

  /// Every moment the user is meant to tap: the top of each inhale and the
  /// bottom of each exhale. Twelve taps across six cycles.
  List<int> tapTargets() {
    final targets = <int>[];
    for (var i = 0; i < cycleCount; i++) {
      final base = i * cycleMs;
      targets.add(base + mood.inhaleMs); // peak
      final trough = base + cycleMs;
      if (trough <= windowMs) targets.add(trough);
    }
    targets.removeWhere((t) => t > windowMs);
    return targets;
  }

  /// Milliseconds to the nearest tap target — signed, negative means early.
  int errorFromNearestTarget(int tapMs) {
    final targets = tapTargets();
    var best = tapMs - targets.first;
    for (final t in targets) {
      final e = tapMs - t;
      if (e.abs() < best.abs()) best = e;
    }
    return best;
  }
}
