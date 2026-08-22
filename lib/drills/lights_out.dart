import 'dart:math';

/// What happened on one start.
enum LightsVerdict {
  /// Tapped before the lights went out.
  early,

  /// Faster than the nervous system can actually deliver — an anticipation,
  /// not a response. Formula 1 uses exactly this threshold for a jump start,
  /// because a genuine visual reaction cannot beat roughly 100 ms.
  guess,

  /// A real response.
  responded,

  /// The lights went out and nothing came.
  missed,
}

class LightsResult {
  const LightsResult({required this.verdict, this.reactionMs});

  final LightsVerdict verdict;

  /// Milliseconds from lights-out to the tap. Null unless [verdict] is
  /// [LightsVerdict.responded].
  final int? reactionMs;

  bool get counts => verdict == LightsVerdict.responded;
}

/// The F1 start.
///
/// Five lights come on about a second apart, then all of them go out at a
/// **random moment between 0.2 and 3.0 seconds** — the real regulation timing.
/// The randomness is the whole drill: a fixed delay is a rhythm to be timed,
/// and timing it is not reacting.
///
/// For scale, and for the explanation screen only (INV-6 forbids showing any
/// of this beside a person's own result): the F1 grid averages around 200 ms,
/// the best drivers 150–200 ms, and a typical adult's simple visual reaction
/// is about 250 ms.
class LightsOutEngine {
  LightsOutEngine({
    Random? random,
    this.lightCount = 5,
    this.lightIntervalMs = 900,
    this.minHoldMs = 200,
    this.maxHoldMs = 3000,
    this.armingMs = 700,
  }) : _random = random ?? Random();

  final Random _random;
  final int lightCount;
  final int lightIntervalMs;

  /// The regulation window. Widening it with practice is the only thing that
  /// gets "harder" here — reaction time itself is measured, never titrated.
  final int minHoldMs;
  final int maxHoldMs;
  final int armingMs;

  int _lightsOutAtMs = 0;
  bool _resolved = false;

  /// When the lights go out, measured from the start of this trial.
  int get lightsOutAtMs => _lightsOutAtMs;

  /// The full length of a trial before any response.
  int get trialLengthMs => _lightsOutAtMs + 2500;

  /// Begin a trial. Returns the moment the lights will go out, so a test can
  /// drive it deterministically.
  int startTrial() {
    _resolved = false;
    final hold = minHoldMs + _random.nextInt(maxHoldMs - minHoldMs + 1);
    _lightsOutAtMs = armingMs + lightCount * lightIntervalMs + hold;
    return _lightsOutAtMs;
  }

  /// How many lights are lit at [elapsedMs] within the trial.
  int litCount(int elapsedMs) {
    if (elapsedMs >= _lightsOutAtMs) return 0;
    if (elapsedMs < armingMs) return 0;
    final n = ((elapsedMs - armingMs) ~/ lightIntervalMs) + 1;
    return n.clamp(0, lightCount);
  }

  bool isOut(int elapsedMs) => elapsedMs >= _lightsOutAtMs;

  /// Register a tap at [elapsedMs] within the trial.
  LightsResult registerTap(int elapsedMs) {
    if (_resolved) {
      return const LightsResult(verdict: LightsVerdict.early);
    }
    _resolved = true;

    if (elapsedMs < _lightsOutAtMs) {
      return const LightsResult(verdict: LightsVerdict.early);
    }
    final rt = elapsedMs - _lightsOutAtMs;
    if (rt < 100) {
      return LightsResult(verdict: LightsVerdict.guess, reactionMs: rt);
    }
    return LightsResult(verdict: LightsVerdict.responded, reactionMs: rt);
  }

  /// No tap arrived in time.
  LightsResult timeout() {
    _resolved = true;
    return const LightsResult(verdict: LightsVerdict.missed);
  }

  /// Comparison is to the person's own recent median and nothing else.
  /// Returns null when there is not yet enough of their own history — which is
  /// the correct answer, not a reason to borrow someone else's number.
  static bool? beatOwnMedian(int reactionMs, int? personalMedian) {
    if (personalMedian == null) return null;
    return reactionMs <= personalMedian;
  }
}
