import 'first_moves.dart';
import 'session_shape.dart';

/// A method for the hour, not just a first move.
///
/// ## Why this exists
///
/// Two findings pointed at the same gap from opposite directions.
///
/// **From the evidence** (`docs/EVIDENCE_REVIEW.md`): the largest documented
/// gains in this literature come from changing *what students do during the
/// hour*, not from anything at the doorway. Biwer's Study Smart programme
/// taught students which strategies work and why; they shifted off highlighting
/// and rereading, the belief change held at twelve weeks, and the bottom
/// quartile moved from 60% to 80%. Align influenced the first ten seconds of
/// the hour and then locked itself.
///
/// **From the person using it:** *"no user guidance… I am dumbfounded waiting
/// there."* An app that asks somebody to trace a grid for ninety seconds and
/// then wishes them luck has not prepared them for anything.
///
/// So the plan screen no longer asks for one sentence. It **shows a method** —
/// three steps, with minutes on each, drawn from the six strategies with the
/// best evidence behind them and written as instructions rather than as theory.
///
/// ## The shape
///
/// Every method is the same three beats, because the same three beats are what
/// the strategy literature keeps arriving at:
///
/// 1. **Open cold.** Retrieve before you look at anything. This is the step
///    students skip and the one that does the most work — and it doubles as the
///    implementation intention, because it is specific and it takes ten seconds
///    to begin.
/// 2. **The body of the work**, with one instruction attached that changes
///    *how* rather than *what* — mix the types, say it back, draft without
///    editing.
/// 3. **Close on what came apart**, not on what went well. The last ten minutes
///    spent on the thing you could not do is worth more than the same ten spent
///    reviewing what you already had.
///
/// Nothing here is a claim about Align. Each line is a plain instruction a
/// tutor would give, and every one of them is traceable to a strategy in the
/// review.
class SessionPlan {
  const SessionPlan(this.steps);

  final List<PlanStep> steps;

  /// The sentence that becomes the implementation intention and the line the
  /// block screen opens on. It is step one, because step one is deliberately
  /// the smallest and most concrete thing in the method.
  String get firstMove => steps.isEmpty ? '' : steps.first.text;

  /// Which step the person should be on, [elapsedMinutes] into the block.
  ///
  /// Returns the last step once the block runs past the planned total — a block
  /// that overran is not an error and the method does not expire.
  PlanStep? stepAt(int elapsedMinutes) {
    if (steps.isEmpty) return null;
    var cursor = 0;
    for (final s in steps) {
      cursor += s.minutes;
      if (elapsedMinutes < cursor) return s;
    }
    return steps.last;
  }

  int indexOf(PlanStep step) => steps.indexOf(step) + 1;

  /// Build the method for a block of [blockMinutes] using the protocol's own
  /// move set.
  ///
  /// The minutes are proportional — roughly 12% opening, 66% body, 22% close —
  /// and each step is at least one minute so a short block still reads as three
  /// steps rather than as one step and two rounding errors.
  factory SessionPlan.forSet(String moveSet, int blockMinutes) {
    final total = blockMinutes < 3 ? 3 : blockMinutes;
    final open = (total * 0.12).round().clamp(1, 10);
    final close = (total * 0.22).round().clamp(1, 15);
    final body = (total - open - close).clamp(1, total);

    final lines = _methods[moveSet] ?? _methods[MoveSets.recall]!;
    return SessionPlan([
      PlanStep(minutes: open, text: lines[0], why: _why[0]),
      PlanStep(minutes: body, text: lines[1], why: _why[1]),
      PlanStep(minutes: close, text: lines[2], why: _why[2]),
    ]);
  }

  /// The same method, sized to the first segment of a shaped block. Used when
  /// the block is long enough to have been divided — the person is working to
  /// the segment, so the method should be too.
  factory SessionPlan.forShape(String moveSet, SessionShape shape) =>
      SessionPlan.forSet(moveSet, shape.segments.first.minutes);

  /// One line per step, said once on the plan screen. Not theory — the reason a
  /// tutor would give if you asked why.
  static const _why = [
    'Retrieving before you look is the step people skip.',
    'How you work matters more than how long.',
    'The one you could not do is worth more than the one you could.',
  ];

  /// Written as instructions, in the second person, short enough to read at a
  /// glance mid-session. Each is one of the six strategies in
  /// `docs/EVIDENCE_REVIEW.md`, in the words somebody would actually use.
  static const Map<String, List<String>> _methods = {
    MoveSets.recall: [
      'Close everything. Write what you already remember.',
      'Read a section, look away, say it back before moving on.',
      'Quiz yourself on the whole thing with nothing open.',
    ],
    MoveSets.problems: [
      'Without looking, write the method for the first kind of problem.',
      'Work problems, mixing the types rather than doing all of one.',
      'Redo the one that came apart, from a blank page.',
    ],
    MoveSets.language: [
      'Say yesterday’s words out loud before opening anything.',
      'Cover the translation. Say it, then check.',
      'Use five of today’s words in sentences of your own.',
    ],
    MoveSets.writing: [
      'Write the worst possible first sentence, on purpose.',
      'Draft without editing. Leave gaps rather than stopping.',
      'Read it aloud and change only what you stumbled on.',
    ],
    MoveSets.exam: [
      'Brain dump everything you can remember, with nothing open.',
      'Past paper, timed, no looking things up.',
      'Mark it, and write down only the ones that came apart.',
    ],
    MoveSets.sport: [
      'Name the one thing you are working on today.',
      'Work it slowly and correctly before working it fast.',
      'Finish on a rep that went right.',
    ],
  };
}

class PlanStep {
  const PlanStep({
    required this.minutes,
    required this.text,
    required this.why,
  });

  final int minutes;

  /// The instruction. This is what the person reads mid-session, so it is a
  /// sentence they can act on rather than a label they have to decode.
  final String text;

  /// One line, shown once on the plan screen and never again. Explained waits
  /// feel shorter than unexplained ones, and an explained *instruction* is one
  /// somebody will actually follow.
  final String why;
}
