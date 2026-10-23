/// The breathing and reveal pacing. One fixed set: the old buzzing values,
/// 4 s in and 6 s out (about 6 breaths a minute) and the slower reveal. The
/// Mood choice that used to key these was removed (RMV-16).
class Pacing {
  const Pacing._();

  static const int inhaleMs = 4000;
  static const int exhaleMs = 6000;
  static const int cycleMs = inhaleMs + exhaleMs;

  /// How long a Corsi cell stays lit during reveal.
  static const int revealCellMs = 620;

  /// Gap between lit cells during reveal.
  static const int revealGapMs = 240;
}

/// Phases of the protocol. Order is fixed and total is exactly 180 s.
enum Phase { mood, grounding, activation, handoff, done }

/// Phase boundaries, measured from protocol start (after the mood tap).
/// INV-1: these sum to exactly 180 000 ms and are not configurable.
class ProtocolTiming {
  static const int groundingMs = 60000; // 0:00 – 1:00
  static const int activationMs = 90000; // 1:00 – 2:30
  static const int handoffMs = 30000; // 2:30 – 3:00
  static const int totalMs = groundingMs + activationMs + handoffMs;

  /// The closing trial window. The last trial of Phase 2 is deliberately
  /// easier than the peak — see INV-3, peak–end rule.
  static const int closingTrialMs = 15000;

  static const int groundingEndMs = groundingMs;
  static const int activationEndMs = groundingMs + activationMs;
  static const int handoffEndMs = totalMs;

  /// The moment Phase 2 must stop escalating and set up the closing trial.
  static const int closingTrialStartMs = activationEndMs - closingTrialMs;
}

/// What a completed session produced. Held in memory only; the intention is
/// persisted for the duration of the block and then dropped.
class SessionResult {
  const SessionResult({
    required this.startSpan,
    required this.peakSpan,
    required this.trialsAttempted,
    required this.intentionGoal,
    required this.intentionFirstMove,
  });

  final int startSpan;
  final int peakSpan;
  final int trialsAttempted;
  final String intentionGoal;
  final String intentionFirstMove;
}
