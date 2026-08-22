import 'dart:math';

/// A 1-up / 2-down adaptive staircase.
///
/// Two consecutive correct responses make the task harder; a single miss makes
/// it easier. That rule converges on the difficulty where a person is right
/// about **70.7%** of the time — hard enough to require attention, easy enough
/// that most trials succeed. It is how psychophysics has found individual
/// thresholds for sixty years, and it is the honest answer to "everyone has a
/// different processing speed": the app finds out in six to eight trials and
/// never asks.
///
/// Two Align-specific rules are layered on top of the classic procedure:
///
///   INV-2  after two misses at a level, the ceiling latches *below* it. The
///          ladder can never climb back into territory already shown to be too
///          hard. Difficulty is bounded by demonstrated success, never by
///          pushing someone to failure.
///   INV-3  [closingLevel] is one below the peak, so every drill can end on a
///          trial the person comfortably wins. Peak-end.
class Staircase {
  Staircase({
    required this.min,
    required this.max,
    required int start,
    this.stepUp = 1,
    this.stepDown = 1,
  }) : assert(min <= max),
       _level = start.clamp(min, max),
       _startLevel = start.clamp(min, max),
       _ceiling = max;

  /// Easiest and hardest levels this drill will ever serve.
  final int min;
  final int max;
  final int stepUp;
  final int stepDown;

  final int _startLevel;
  int _level;
  int _ceiling;
  int _peak = 0;
  int _consecutiveCorrect = 0;
  int _missesAtLevel = 0;
  int _hardestShown = 0;
  int _trials = 0;
  int _cleared = 0;

  int get level => _level;
  int get startLevel => _startLevel;
  int get peak => _peak;
  int get ceiling => _ceiling;
  int get hardestShown => _hardestShown;
  int get trials => _trials;
  int get cleared => _cleared;

  /// Call when a trial is about to be shown, so the staircase can record what
  /// difficulty the person actually saw.
  int serve() {
    _hardestShown = max2(_hardestShown, _level);
    return _level;
  }

  /// Record the outcome of a served trial.
  void record({required bool correct}) {
    _trials++;
    if (correct) {
      _cleared++;
      _peak = max2(_peak, _level);
      _missesAtLevel = 0;
      _consecutiveCorrect++;
      // 2-down: it takes two in a row to step up.
      if (_consecutiveCorrect >= 2) {
        _consecutiveCorrect = 0;
        _level = min2(min2(_level + stepUp, _ceiling), max);
      }
      return;
    }

    // 1-up: a single miss steps back down.
    _consecutiveCorrect = 0;
    _missesAtLevel++;
    if (_missesAtLevel >= 2) {
      // INV-2: latch the ceiling below a level missed twice.
      _ceiling = max2(min, _level - 1);
      _missesAtLevel = 0;
    }
    _level = max2(min, min2(_level - stepDown, _ceiling));
  }

  /// The deliberately easier final trial. INV-3: never the hardest thing shown.
  int closingLevel() {
    final basis = _peak > 0 ? _peak : _startLevel;
    var closing = (basis - 1).clamp(min, max);
    if (_hardestShown > 0 && closing >= _hardestShown) {
      closing = (_hardestShown - 1).clamp(min, max);
    }
    return closing;
  }

  /// Snapshot for persistence — the app should be calibrated to a person by
  /// their third session and stay that way.
  Map<String, int> toJson() => {
    'level': _level,
    'ceiling': _ceiling,
    'peak': _peak,
  };

  void restore(Map<String, dynamic> json) {
    _level = (json['level'] as int? ?? _startLevel).clamp(min, max);
    _ceiling = (json['ceiling'] as int? ?? max).clamp(min, max);
    _peak = (json['peak'] as int? ?? 0).clamp(0, max);
  }

  static int max2(int a, int b) => a > b ? a : b;
  static int min2(int a, int b) => a < b ? a : b;
}

/// The five named tiers behind the automatic staircase.
///
/// Almost nobody will touch this, and it ships anyway: in the motor-learning
/// experiments behind OPTIMAL theory, **autonomy support** improved learning
/// even when the choice offered was incidental. The choice is an active
/// ingredient, not a settings screen.
enum Tier { gentle, easy, steady, sharp, severe }

extension TierOffset on Tier {
  /// How far this tier shifts the staircase's starting point.
  int get offset => switch (this) {
    Tier.gentle => -2,
    Tier.easy => -1,
    Tier.steady => 0,
    Tier.sharp => 1,
    Tier.severe => 2,
  };

  String get label => switch (this) {
    Tier.gentle => 'Gentle',
    Tier.easy => 'Easy',
    Tier.steady => 'Steady',
    Tier.sharp => 'Sharp',
    Tier.severe => 'Severe',
  };
}

/// Rolling median of a person's own recent results.
///
/// INV-6: the *only* comparison Align ever makes is to the person's own recent
/// self. No leaderboard, no percentile, no published norm shown beside their
/// number. The F1 grid average belongs on an explanation screen, never next to
/// a result.
class PersonalMedian {
  PersonalMedian({this.window = 12});

  final int window;
  final List<int> _values = [];

  void add(int value) {
    _values.add(value);
    if (_values.length > window) _values.removeAt(0);
  }

  bool get hasEnough => _values.length >= 3;
  int get count => _values.length;

  int? get median {
    if (_values.isEmpty) return null;
    final sorted = List<int>.from(_values)..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return ((sorted[mid - 1] + sorted[mid]) / 2).round();
  }

  /// Coefficient of variation — spread relative to the mean.
  ///
  /// Feeds the stress branch. Intra-individual variability rises with arousal
  /// and attention lapses, which makes it a better signal than raw speed. It is
  /// never displayed, and the app never tells anyone they are stressed: it is
  /// a guess, it can be wrong, and a "stress: HIGH" readout is both a health
  /// claim and a way to make someone more stressed.
  double? get coefficientOfVariation {
    if (_values.length < 4) return null;
    final mean = _values.reduce((a, b) => a + b) / _values.length;
    if (mean <= 0) return null;
    final varSum = _values
        .map((v) => (v - mean) * (v - mean))
        .reduce((a, b) => a + b);
    return sqrt(varSum / (_values.length - 1)) / mean;
  }

  List<int> get values => List.unmodifiable(_values);

  String encode() => _values.join(',');

  void restore(String? encoded) {
    _values.clear();
    if (encoded == null || encoded.isEmpty) return;
    for (final part in encoded.split(',')) {
      final v = int.tryParse(part);
      if (v != null) _values.add(v);
    }
    while (_values.length > window) {
      _values.removeAt(0);
    }
  }
}
