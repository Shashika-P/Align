import 'dart:math';

enum GoNoGoOutcome {
  /// Went on a go signal.
  went,

  /// Held on a no-go signal. The harder of the two, and the one that matters.
  held,

  /// Went on a no-go signal.
  wentOnHold,

  /// Did not go on a go signal.
  stayedOnGo,
}

class GoNoGoTrial {
  const GoNoGoTrial({
    required this.isGo,
    required this.cueDelayMs,
    required this.stimulusMs,
    required this.hasFeint,
    required this.feintAtMs,
    required this.level,
    required this.isClosing,
  });

  /// True when the correct answer is to move.
  final bool isGo;

  /// Blank time before the signal. Randomised so nothing can be timed.
  final int cueDelayMs;

  /// How long the signal stays on screen. The staircase shortens it.
  final int stimulusMs;

  /// A flicker before the real signal, which means nothing and must be
  /// ignored. This is what turns a reaction task into an inhibition task, and
  /// an inhibition task is what a fight, a return of serve, or a goalkeeper's
  /// afternoon actually is.
  final bool hasFeint;
  final int feintAtMs;

  final int level;
  final bool isClosing;

  int get deadlineMs => cueDelayMs + stimulusMs;
}

/// Choice reaction with a withhold condition.
///
/// Simple reaction (the lights-out drill) has no decision in it — the action is
/// pre-selected, which is why a racing start can beat 200 ms. Adding a decision
/// costs real time: choice reaction runs meaningfully slower than simple
/// reaction for the same person, and the gap is the decision itself.
///
/// So this drill is not "lights out but harder". It is a different system being
/// warmed up, and it belongs in the sports where the wrong move is more
/// expensive than a slow one.
class GoNoGoEngine {
  GoNoGoEngine({Random? random, this.feints = false})
    : _random = random ?? Random();

  final Random _random;

  /// Combat sports and racket sports get feints. A sprint start does not.
  final bool feints;

  static const int minLevel = 1;
  static const int maxLevel = 6;

  /// How long the signal stays up. Shortens with level.
  int stimulusMsFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 950 - (l - 1) * 110; // 950 → 400
  }

  /// The share of trials that ask you to hold. Rises with level, because
  /// holding is only hard when going is the habit.
  double noGoShareFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 0.22 + (l - 1) * 0.035; // 0.22 → 0.40
  }

  GoNoGoTrial next(int level, {bool isClosing = false}) {
    final l = level.clamp(minLevel, maxLevel);
    // The closing trial is a plain go — something to do, not something to
    // resist. INV-3: end on a win.
    final isGo = isClosing || _random.nextDouble() >= noGoShareFor(l);
    final cue = 600 + _random.nextInt(1600);
    final hasFeint = feints && !isClosing && _random.nextDouble() < 0.35;
    return GoNoGoTrial(
      isGo: isGo,
      cueDelayMs: cue,
      stimulusMs: stimulusMsFor(l),
      hasFeint: hasFeint,
      feintAtMs: hasFeint ? (cue * (0.35 + _random.nextDouble() * 0.3)).round() : 0,
      level: l,
      isClosing: isClosing,
    );
  }

  /// A tap at [tapMs] from the start of the trial, or null if none came.
  GoNoGoOutcome judge(GoNoGoTrial trial, int? tapMs) {
    if (tapMs == null) {
      return trial.isGo ? GoNoGoOutcome.stayedOnGo : GoNoGoOutcome.held;
    }
    if (!trial.isGo) return GoNoGoOutcome.wentOnHold;
    if (tapMs < trial.cueDelayMs) return GoNoGoOutcome.wentOnHold;
    return tapMs <= trial.deadlineMs
        ? GoNoGoOutcome.went
        : GoNoGoOutcome.stayedOnGo;
  }

  static bool isCorrect(GoNoGoOutcome o) =>
      o == GoNoGoOutcome.went || o == GoNoGoOutcome.held;

  /// Reaction time on a successful go, for the personal median. Withholding
  /// produces no number, which is correct: there is nothing to time.
  static int? reactionMs(GoNoGoTrial trial, int? tapMs, GoNoGoOutcome o) {
    if (o != GoNoGoOutcome.went || tapMs == null) return null;
    return tapMs - trial.cueDelayMs;
  }
}
