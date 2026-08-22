/// The if–then plan formed in Phase 3.
///
/// Gollwitzer's implementation intentions are specifically cue→action
/// structures. "I'll study hard tonight" is a goal intention and does almost
/// nothing; "when I sit down, I will open the book to page 82" is an
/// implementation intention and carries a large effect on goal attainment.
///
/// The failure point is never chapter 4. It is the thirty seconds before
/// page 82. Hence two fields, and the first move is the one that matters.
class Intention {
  const Intention({
    required this.goal,
    required this.firstMove,
    this.obstacle = '',
  });

  /// "Finish chapter 4"
  final String goal;

  /// "Open the book to page 82"
  final String firstMove;

  /// "Checking my phone"
  ///
  /// The third field, and the one with the most evidence behind it. Gollwitzer's
  /// if–then is strongest when the *if* is the obstacle rather than the
  /// armchair, and mental contrasting — naming the wish *and* what stands in
  /// its way — outperforms an implementation intention on its own, including
  /// in trials aimed squarely at academic procrastination.
  ///
  /// The first sentence starts the session. This one saves it.
  ///
  /// It appears only from the fourth session onward. For the first three the
  /// ritual is still forming and a third field would be one demand too many.
  final String obstacle;

  static const int maxLength = 80;

  bool get hasGoal => goal.trim().isNotEmpty;
  bool get hasFirstMove => firstMove.trim().isNotEmpty;

  /// The plan is usable with just a first move. We never block the hand-off:
  /// stalling someone at the door is the opposite of the app's job.
  bool get isUsable => hasGoal || hasFirstMove;

  /// The sentence held on screen for four seconds before the black.
  String get sentence {
    final move = firstMove.trim();
    if (move.isEmpty) return 'When I sit down, I will start on ${goal.trim()}.';
    return 'When I sit down, I will ${_lowerFirst(move)}.';
  }

  String get thenLine {
    final g = goal.trim();
    if (g.isEmpty) return '';
    return 'Then: ${_lowerFirst(g)}.';
  }

  bool get hasObstacle => obstacle.trim().isNotEmpty;

  /// The second if–then. Cue is the obstacle; action is the way back.
  String get obstacleSentence {
    if (!hasObstacle) return '';
    final back = firstMove.trim().isNotEmpty
        ? _lowerFirst(firstMove.trim())
        : (goal.trim().isNotEmpty ? _lowerFirst(goal.trim()) : 'come back to it');
    return 'If ${_lowerFirst(obstacle.trim())}, I will come back to $back.';
  }

  static String _lowerFirst(String s) {
    if (s.isEmpty) return s;
    // Leave acronyms and proper-looking nouns alone.
    if (s.length > 1 && s[0] == s[0].toUpperCase() && s[1] == s[1].toUpperCase()) {
      return s;
    }
    return s[0].toLowerCase() + s.substring(1);
  }

  static String sanitize(String raw) {
    final trimmed = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    return trimmed.length <= maxLength
        ? trimmed
        : trimmed.substring(0, maxLength);
  }

  Intention copyWith({String? goal, String? firstMove, String? obstacle}) =>
      Intention(
        goal: goal ?? this.goal,
        firstMove: firstMove ?? this.firstMove,
        obstacle: obstacle ?? this.obstacle,
      );

  static const empty = Intention(goal: '', firstMove: '', obstacle: '');
}
