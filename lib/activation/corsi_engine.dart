import 'dart:math';

import '../core/session.dart';

/// Outcome of submitting a recall attempt.
enum TrialOutcome {
  /// Correct. The ladder steps up (if allowed).
  cleared,

  /// First miss at this span. The same sequence is shown once more.
  watchAgain,

  /// Second miss at this span. Step down and latch the ceiling here.
  settle,
}

class CorsiTrial {
  const CorsiTrial({
    required this.cells,
    required this.span,
    required this.isReplay,
    required this.isClosing,
  });

  /// Cell indices into a [CorsiEngine.gridSize] × [CorsiEngine.gridSize] grid.
  final List<int> cells;
  final int span;

  /// True when this is the second showing of a sequence just missed.
  final bool isReplay;

  /// True for the deliberately-easy final trial. INV-3, peak–end rule.
  final bool isClosing;
}

/// The Phase 2 span ladder.
///
/// Corsi block-tapping, chosen over N-back on purpose (DESIGN_DOC §3): we want
/// working memory *online*, not spent. The ladder is bounded by demonstrated
/// success and never by pushing the player to failure.
///
/// Invariants, all asserted in `test/corsi_engine_test.dart`:
///   INV-2  span <= 6, span <= ceiling, span <= max(startSpan, peakSpan + 1)
///   INV-3  the final trial is at (peakSpan - 1) and is never the session's
///          hardest trial
class CorsiEngine {
  CorsiEngine({
    required int startSpan,
    required this.mood,
    Random? random,
    int? closingAtMs,
  }) : _random = random ?? Random(),
       _span = startSpan.clamp(minSpan, maxSpan),
       _startSpan = startSpan.clamp(minSpan, maxSpan),
       closingAtMs = closingAtMs ?? ProtocolTiming.closingTrialStartMs;

  /// When, within this slot, the closing trial is due. Protocols declare their
  /// own slot lengths now, so a 50-second span slot must open its closing
  /// window 15 seconds in from its own end — not from the old fixed 90.
  /// Without this, any slot shorter than the original Phase 2 would quietly
  /// stop honouring INV-3.
  final int closingAtMs;

  static const int gridSize = 4;
  static const int cellCount = gridSize * gridSize;

  /// Typical adult Corsi span is around 5. Six is a good day. There is no
  /// reason to go past it and every reason not to.
  static const int maxSpan = 6;
  static const int minSpan = 2;

  final Random _random;
  final Mood mood;
  final int _startSpan;

  int _span;
  int _peakSpan = 0;
  int _ceiling = maxSpan;
  int _missesAtSpan = 0;
  int _trialsAttempted = 0;
  int _trialsCleared = 0;
  int _hardestShown = 0;
  bool _closingIssued = false;

  CorsiTrial? _current;
  final Set<String> _seen = {};

  int get span => _span;
  int get peakSpan => _peakSpan;
  int get startSpan => _startSpan;
  int get ceiling => _ceiling;
  int get trialsAttempted => _trialsAttempted;
  int get trialsCleared => _trialsCleared;
  int get hardestShown => _hardestShown;
  bool get closingIssued => _closingIssued;
  CorsiTrial? get current => _current;

  /// How long a trial at [span] takes to reveal, in ms. The UI uses this to
  /// decide whether another trial fits before the closing window.
  int revealDurationMs(int span) =>
      span * (mood.revealCellMs + mood.revealGapMs) + 400;

  /// A rough allowance for reveal plus recall, used for scheduling.
  int estimatedTrialMs(int span) => revealDurationMs(span) + span * 900 + 700;

  /// True if a normal trial still fits before the closing window opens.
  bool hasRoomForTrial(int phaseElapsedMs) {
    final remaining = closingAtMs - phaseElapsedMs;
    return remaining >= estimatedTrialMs(_span);
  }

  /// Produce the next trial. Pass the elapsed time within Phase 2 so the engine
  /// knows when to hand out the closing trial.
  CorsiTrial nextTrial(int phaseElapsedMs) {
    if (!_closingIssued && phaseElapsedMs >= closingAtMs) {
      return _issueClosingTrial();
    }
    final t = CorsiTrial(
      cells: _generate(_span),
      span: _span,
      isReplay: false,
      isClosing: false,
    );
    _hardestShown = max(_hardestShown, _span);
    _current = t;
    return t;
  }

  /// The last trial of the phase: one below the player's peak, so the warm-up
  /// ends on something they comfortably win. If Phase 2 ends on a miss, the
  /// whole session is remembered as "the thing I'm bad at" — and that is what
  /// gets carried to the desk.
  CorsiTrial _issueClosingTrial() {
    final basis = _peakSpan > 0 ? _peakSpan : _startSpan;
    var closingSpan = (basis - 1).clamp(minSpan, maxSpan);
    // Must never be the hardest thing shown all session.
    if (_hardestShown > 0 && closingSpan >= _hardestShown) {
      closingSpan = (_hardestShown - 1).clamp(minSpan, maxSpan);
    }
    _span = closingSpan;
    _closingIssued = true;
    final t = CorsiTrial(
      cells: _generate(closingSpan),
      span: closingSpan,
      isReplay: false,
      isClosing: true,
    );
    _current = t;
    return t;
  }

  /// Submit a recall attempt for [current].
  TrialOutcome submit(List<int> taps) {
    final trial = _current;
    if (trial == null) return TrialOutcome.watchAgain;
    _trialsAttempted++;

    final correct = _matches(taps, trial.cells);

    if (trial.isClosing) {
      // The closing trial never changes the ladder and never reports a miss
      // in a way the UI can render as failure. It exists to end on capable.
      if (correct) _trialsCleared++;
      return correct ? TrialOutcome.cleared : TrialOutcome.watchAgain;
    }

    if (correct) {
      _trialsCleared++;
      _peakSpan = max(_peakSpan, trial.span);
      _missesAtSpan = 0;
      _span = min(min(_span + 1, _ceiling), maxSpan);
      return TrialOutcome.cleared;
    }

    _missesAtSpan++;
    if (_missesAtSpan == 1) {
      _current = CorsiTrial(
        cells: trial.cells,
        span: trial.span,
        isReplay: true,
        isClosing: false,
      );
      return TrialOutcome.watchAgain;
    }

    // Second miss at this span: latch the ceiling below it and step down.
    // The ladder can never climb past a span that has already been missed
    // twice. Difficulty is bounded by success, never by failure.
    _ceiling = max(minSpan, trial.span - 1);
    _span = max(minSpan, min(_span - 1, _ceiling));
    _missesAtSpan = 0;
    return TrialOutcome.settle;
  }

  /// Re-serve the replay sequence produced by a `watchAgain` outcome.
  CorsiTrial replayTrial() {
    final t = _current!;
    return t;
  }

  bool _matches(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Distinct cells, no repeats within a sequence (standard Corsi), and no
  /// exact sequence repeated inside one session.
  List<int> _generate(int span) {
    for (var attempt = 0; attempt < 40; attempt++) {
      final pool = List<int>.generate(cellCount, (i) => i)..shuffle(_random);
      final seq = pool.take(span).toList();
      if (_tooLinear(seq)) continue;
      final key = seq.join(',');
      if (_seen.contains(key)) continue;
      _seen.add(key);
      return seq;
    }
    final pool = List<int>.generate(cellCount, (i) => i)..shuffle(_random);
    return pool.take(span).toList();
  }

  /// Reject sequences that run straight down a row or column — they are read
  /// as a shape rather than held as a sequence, which skips the working
  /// memory load entirely.
  bool _tooLinear(List<int> seq) {
    if (seq.length < 3) return false;
    final sameRow = seq.every((c) => c ~/ gridSize == seq.first ~/ gridSize);
    final sameCol = seq.every((c) => c % gridSize == seq.first % gridSize);
    return sameRow || sameCol;
  }
}
