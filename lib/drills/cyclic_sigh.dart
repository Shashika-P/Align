import 'dart:math' as math;

enum SighPhase { firstInhale, secondInhale, exhale, rest }

/// Cyclic sighing: a full inhale through the nose, a second short inhale on
/// top of it, then a long slow exhale.
///
/// This is the highest evidence-per-second thing a phone can offer. In a
/// randomised trial of 108 people doing five minutes a day for 28 days,
/// exhale-focused cyclic sighing produced greater improvement in mood and a
/// greater reduction in respiratory rate than mindfulness meditation — and it
/// was the strongest of the three breathwork conditions tested.
///
/// It is the whole of the Reset branch, and the opening of the exam-morning
/// and pressure protocols.
class CyclicSigh {
  const CyclicSigh({
    this.firstInhaleMs = 1600,
    this.secondInhaleMs = 800,
    this.exhaleMs = 6000,
    this.restMs = 600,
  });

  final int firstInhaleMs;
  final int secondInhaleMs;
  final int exhaleMs;
  final int restMs;

  int get cycleMs => firstInhaleMs + secondInhaleMs + exhaleMs + restMs;

  /// How many complete cycles fit in [ms].
  int cyclesIn(int ms) => ms ~/ cycleMs;

  int cycleIndexAt(int elapsedMs) => elapsedMs ~/ cycleMs;

  SighPhase phaseAt(int elapsedMs) {
    final t = elapsedMs % cycleMs;
    if (t < firstInhaleMs) return SighPhase.firstInhale;
    if (t < firstInhaleMs + secondInhaleMs) return SighPhase.secondInhale;
    if (t < firstInhaleMs + secondInhaleMs + exhaleMs) return SighPhase.exhale;
    return SighPhase.rest;
  }

  /// 0.0 → 1.0 lung fullness. The second inhale is the small step on top of a
  /// nearly full breath — that step is the part that does the work, so it has
  /// to be visible.
  double fullnessAt(int elapsedMs) {
    final t = elapsedMs % cycleMs;
    if (t < firstInhaleMs) {
      final p = t / firstInhaleMs;
      return 0.82 * (0.5 - 0.5 * math.cos(math.pi * p));
    }
    if (t < firstInhaleMs + secondInhaleMs) {
      final p = (t - firstInhaleMs) / secondInhaleMs;
      return 0.82 + 0.18 * (0.5 - 0.5 * math.cos(math.pi * p));
    }
    if (t < firstInhaleMs + secondInhaleMs + exhaleMs) {
      final p = (t - firstInhaleMs - secondInhaleMs) / exhaleMs;
      // Slow, long, and slightly front-loaded — the sigh, not a deflation.
      return 1.0 * math.pow(1 - p, 1.35).toDouble();
    }
    return 0.0;
  }

  /// Progress through the current phase, for the on-screen word.
  double phaseProgressAt(int elapsedMs) {
    final t = elapsedMs % cycleMs;
    return switch (phaseAt(elapsedMs)) {
      SighPhase.firstInhale => t / firstInhaleMs,
      SighPhase.secondInhale => (t - firstInhaleMs) / secondInhaleMs,
      SighPhase.exhale => (t - firstInhaleMs - secondInhaleMs) / exhaleMs,
      SighPhase.rest =>
        (t - firstInhaleMs - secondInhaleMs - exhaleMs) / restMs,
    };
  }
}

/// Whether to offer the Reset.
///
/// This never produces a number the user sees, and the app never tells anyone
/// they are stressed. It is a guess; it can be wrong; and "your stress: HIGH"
/// is both a health claim and a reliable way to make somebody more stressed.
/// All it does is decide whether to put one extra door on screen.
class ResetSignal {
  const ResetSignal({
    this.breathJitterMs,
    this.reactionCv,
    this.prematureCount = 0,
    this.selfReported = false,
  });

  /// Standard deviation of breath-tap error, from `TapScorer`.
  final double? breathJitterMs;

  /// Coefficient of variation of reaction time. Intra-individual variability
  /// rises with arousal and attention lapses, which makes it a better signal
  /// than raw speed.
  final double? reactionCv;

  /// Taps before the go signal, or under the 100 ms floor.
  final int prematureCount;

  /// The third answer on the opening question.
  final bool selfReported;

  /// How many independent signals point the same way.
  int get score {
    var n = 0;
    if (selfReported) n += 2;
    if ((breathJitterMs ?? 0) > 700) n++;
    if ((reactionCv ?? 0) > 0.28) n++;
    if (prematureCount >= 2) n++;
    return n;
  }

  /// One signal is noise. Two agreeing signals earn a door, never a diagnosis.
  bool get shouldOfferReset => score >= 2;
}
