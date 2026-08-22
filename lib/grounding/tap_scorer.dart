import 'dart:math' as math;

import 'breath_pacer.dart';

/// Collects Phase 1 taps and turns them into exactly one number that the user
/// never sees: the starting span for Phase 2.
///
/// UX rule 2: no score. Accuracy exists only to calibrate the next phase.
class TapScorer {
  TapScorer(this._pacer);

  final BreathPacer _pacer;
  final List<int> _errors = [];

  int get tapCount => _errors.length;

  /// Register a tap at [elapsedMs] since Phase 1 start.
  /// Returns the absolute error in ms, for the ripple animation only.
  int registerTap(int elapsedMs) {
    final err = _pacer.errorFromNearestTarget(elapsedMs);
    _errors.add(err);
    return err.abs();
  }

  /// Mean absolute error, ms. 0 if no taps.
  double get meanAbsError {
    if (_errors.isEmpty) return 0;
    return _errors.map((e) => e.abs()).reduce((a, b) => a + b) / _errors.length;
  }

  /// Standard deviation of signed error, ms. Variance matters more than offset:
  /// a user who is consistently 200 ms early is tracking fine.
  double get jitter {
    if (_errors.length < 2) return 0;
    final mean = _errors.reduce((a, b) => a + b) / _errors.length;
    final varSum = _errors
        .map((e) => (e - mean) * (e - mean))
        .reduce((a, b) => a + b);
    return math.sqrt(varSum / (_errors.length - 1));
  }

  /// The only output. Steady tracking starts at span 4; scattered or barely
  /// engaged starts at 3. Never higher than 4 — Phase 2 climbs on its own.
  int startingSpan() {
    if (tapCount < 4) return 3; // barely participated; start gentle
    if (jitter <= 420 && meanAbsError <= 500) return 4;
    return 3;
  }
}
