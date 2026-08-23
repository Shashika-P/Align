/// What the first move should be, and why the app suggests it rather than
/// waiting to be told.
///
/// The finding this whole file exists to act on: **telling students what works
/// does not change what they do.** Carpenter's review of five kinds of
/// intervention found that informing students about retrieval practice — and
/// even letting them directly experience it — was not sufficient to get them
/// to choose it. Only two things moved behaviour: **reducing the effort of
/// doing it**, and **personalised feedback showing it worked**.
///
/// So Align does not lecture. It puts the good move one tap away, already
/// written, and later shows the person what that move produced.
///
/// The second finding, from Bjork's work on the illusions of learning: 76% of
/// students reread, and 72% of people who *demonstrably* learned better from
/// spacing still believed massing had worked better. Ease of processing is
/// mistaken for learning. That is why the old placeholder in this app —
/// "Open the book to page 82" — was quietly the worst possible suggestion: it
/// is a cue for rereading, the lowest-utility technique in the literature.
library;

enum MoveKind {
  /// Getting it out of your head rather than back into it. The highest-utility
  /// technique there is, and the one people avoid because it feels harder.
  retrieval,

  /// Coming back to old material rather than starting new.
  spacing,

  /// Producing the answer before checking it.
  generation,

  /// Working out why, not just what.
  elaboration,

  /// Setting the first physical action, for tasks where recall is not the
  /// bottleneck.
  action,
}

class FirstMove {
  const FirstMove(this.text, this.kind);
  final String text;
  final MoveKind kind;
}

/// Which set of suggestions a protocol wants. Declared per protocol in JSON,
/// because the right first move for a maths sheet is not the right first move
/// for a vocabulary list.
class MoveSets {
  static const recall = 'recall';
  static const problems = 'problems';
  static const language = 'language';
  static const writing = 'writing';
  static const exam = 'exam';
  static const sport = 'sport';

  static const all = {recall, problems, language, writing, exam, sport};
}

class FirstMoves {
  /// Suggestions for [setId]. When [spacedGap] is true — the person last used
  /// this protocol two or more days ago — a spacing move is promoted to the
  /// front, because distributed practice is one of only two techniques rated
  /// high utility and the gap is exactly when it applies.
  static List<FirstMove> forSet(String setId, {bool spacedGap = false}) {
    final base = switch (setId) {
      MoveSets.problems => _problems,
      MoveSets.language => _language,
      MoveSets.writing => _writing,
      MoveSets.exam => _exam,
      MoveSets.sport => _sport,
      _ => _recall,
    };
    if (!spacedGap) return base;
    final spacer = _spacingFor(setId);
    return [spacer, ...base.where((m) => m.kind != MoveKind.spacing)].take(4).toList();
  }

  /// Retrieval first, because it is the move people skip.
  static const _recall = [
    FirstMove('Close the book and write what I remember', MoveKind.retrieval),
    FirstMove('Say the last section out loud without looking', MoveKind.retrieval),
    FirstMove('Cover the answers and work down the page', MoveKind.generation),
    FirstMove('Start with last time, not today', MoveKind.spacing),
  ];

  /// Maths gets a different set on purpose. See the doc: the retrieval-practice
  /// effect for mathematics came out at g = 0.18 with a confidence interval
  /// crossing zero, so pushing recall at someone doing a problem sheet would be
  /// borrowing an effect from a domain where it was not measured.
  static const _problems = [
    FirstMove('Do question one without looking at the worked example', MoveKind.generation),
    FirstMove('Write the method down before touching the numbers', MoveKind.elaboration),
    FirstMove('Redo the one I got stuck on last time', MoveKind.spacing),
    FirstMove('Mix in two from an older topic', MoveKind.spacing),
  ];

  static const _language = [
    FirstMove('Cover the translations and go down the list', MoveKind.retrieval),
    FirstMove('Say ten out loud before opening anything', MoveKind.retrieval),
    FirstMove('Use five of them in sentences of my own', MoveKind.generation),
    FirstMove('Go back over last week first', MoveKind.spacing),
  ];

  static const _writing = [
    FirstMove('Write the first sentence badly', MoveKind.action),
    FirstMove('Say the argument out loud in one sentence', MoveKind.elaboration),
    FirstMove('List what I already know before opening a source', MoveKind.retrieval),
    FirstMove('Open the file and set a heading', MoveKind.action),
  ];

  static const _exam = [
    FirstMove('Write down everything I remember about topic one', MoveKind.retrieval),
    FirstMove('Do one past question with the book shut', MoveKind.generation),
    FirstMove('Say why the method works, not just the steps', MoveKind.elaboration),
    FirstMove('Read the whole paper before writing anything', MoveKind.action),
  ];

  static const _sport = [
    FirstMove('Watch the ball out of the hand', MoveKind.action),
    FirstMove('Take the first one easy, on purpose', MoveKind.action),
    FirstMove('Pick one thing to look at and stay on it', MoveKind.action),
    FirstMove('Say the plan out loud before I start', MoveKind.elaboration),
  ];

  static FirstMove _spacingFor(String setId) => switch (setId) {
    MoveSets.problems =>
      const FirstMove('Redo two from last time before anything new', MoveKind.spacing),
    MoveSets.language =>
      const FirstMove('Go back over last week first', MoveKind.spacing),
    MoveSets.sport =>
      const FirstMove('Start where it came apart last time', MoveKind.spacing),
    _ => const FirstMove('Start with last time, not today', MoveKind.spacing),
  };

  /// Cues that describe putting information back in rather than getting it out.
  ///
  /// The list is deliberately specific. An earlier draft matched the bare word
  /// "read", which is wrong twice over: a *first* reading is how the material
  /// gets in, and it would have fired on "read the whole paper before writing
  /// anything" — good exam advice. It is **rereading** that the evidence rates
  /// low utility, not reading. A guard that cannot tell those apart is worse
  /// than no guard, because it teaches people to ignore it.
  static const _passive = [
    'reread', 're-read', 'read it again', 'read again', 'read over',
    'read through', 'read my notes', 'read the notes', 'read over my notes',
    'go over', 'go through', 'look over', 'look through',
    'review my notes', 'revise my notes', 'rewrite my notes', 'copy out',
    'highlight', 'underline', 'skim', 'watch the video',
    'listen to the lecture', 'watch the lecture again',
  ];

  /// Cues that mean the person is already retrieving, so the note would be
  /// wrong and patronising.
  static const _active = [
    'without looking', 'from memory', 'close the book', 'book shut', 'cover',
    'test', 'quiz', 'recall', 'remember', 'say', 'out loud', 'write out',
    'shut', 'blank page', 'no notes', 'try to',
  ];

  /// One dim line, shown under the field at the moment the choice is being
  /// made, or null.
  ///
  /// This is the only place in the app that states a fact about learning, and
  /// it is placed here rather than in an onboarding screen because information
  /// on its own does not change behaviour. It works — if it works — only
  /// because the one-tap alternative is sitting directly above it.
  ///
  /// It never blocks, never turns red, and never appears twice.
  static bool looksPassive(String typed) {
    final t = typed.toLowerCase();
    if (t.trim().isEmpty) return false;
    if (_active.any(t.contains)) return false;
    return _passive.any(t.contains);
  }

  /// Whether a gap counts as spaced. Two days is the point where "start with
  /// last time" stops being fussy and starts being the highest-value thing
  /// the person could do.
  static const int spacedGapMs = 2 * 24 * 60 * 60 * 1000;

  static bool isSpacedGap(int? lastUsedMs, int nowMs) {
    if (lastUsedMs == null) return false;
    final gap = nowMs - lastUsedMs;
    return gap >= spacedGapMs && gap <= 45 * 24 * 60 * 60 * 1000;
  }
}
