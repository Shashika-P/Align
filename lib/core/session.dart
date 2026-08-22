/// The one choice the user makes. Everything downstream adapts to it.
///
/// See DESIGN_DOC §2: "can't start" arrives in two opposite physiological
/// states and the same warm-up is wrong for both.
enum Mood {
  /// High arousal, scattered. Needs down-regulation: exhale-dominant breathing.
  buzzing,

  /// Low arousal, flat. Needs mild up-regulation: even tempo, warmer accent.
  foggy,
}

extension MoodTiming on Mood {
  /// Inhale duration in milliseconds.
  int get inhaleMs => this == Mood.buzzing ? 4000 : 4500;

  /// Exhale duration in milliseconds. Buzzing is exhale-dominant (4 in / 6 out
  /// ≈ 6 breaths per minute, inside the resonance band).
  int get exhaleMs => this == Mood.buzzing ? 6000 : 4500;

  int get cycleMs => inhaleMs + exhaleMs;

  /// How long a Corsi cell stays lit during reveal.
  int get revealCellMs => this == Mood.buzzing ? 620 : 520;

  /// Gap between lit cells during reveal.
  int get revealGapMs => this == Mood.buzzing ? 240 : 200;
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
    required this.mood,
    required this.startSpan,
    required this.peakSpan,
    required this.trialsAttempted,
    required this.intentionGoal,
    required this.intentionFirstMove,
  });

  final Mood mood;
  final int startSpan;
  final int peakSpan;
  final int trialsAttempted;
  final String intentionGoal;
  final String intentionFirstMove;
}
