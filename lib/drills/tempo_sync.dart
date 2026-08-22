import 'dart:math';

/// Cadence entrainment.
///
/// A pulse at a fixed tempo; tap with it. Nothing is scored and nothing gets
/// harder — the target is the cadence of the thing you are about to do, so the
/// parameter is the sport, not the level.
///
/// It is here because a run-up, a stroke rate and a rhythm section are all the
/// same problem: getting a body onto an external beat before the beat matters.
class TempoSync {
  TempoSync({required this.bpm});

  /// Beats per minute. A cricket run-up sits near 150; rowing near 24 strokes
  /// a minute doubled to 48 so the pulse is not glacial; a 5k cadence near 170.
  final int bpm;

  int get periodMs => (60000 / bpm).round();

  int beatIndexAt(int elapsedMs) => elapsedMs ~/ periodMs;

  /// 0.0 at the beat, rising to 1.0 just before the next.
  double phaseAt(int elapsedMs) => (elapsedMs % periodMs) / periodMs;

  /// Signed distance to the nearest beat. Negative means early.
  int errorFromNearestBeat(int tapMs) {
    final before = (tapMs ~/ periodMs) * periodMs;
    final after = before + periodMs;
    final dBefore = tapMs - before;
    final dAfter = tapMs - after;
    return dBefore.abs() <= dAfter.abs() ? dBefore : dAfter;
  }

  final List<int> _errors = [];

  int get taps => _errors.length;

  void registerTap(int elapsedMs) => _errors.add(errorFromNearestBeat(elapsedMs));

  double get meanAbsError {
    if (_errors.isEmpty) return 0;
    return _errors.map((e) => e.abs()).reduce((a, b) => a + b) / _errors.length;
  }

  /// Spread matters more than offset. Drummers sit consistently behind the
  /// beat on purpose; that is not a problem, and neither is this.
  double get jitter {
    if (_errors.length < 2) return 0;
    final mean = _errors.reduce((a, b) => a + b) / _errors.length;
    final varSum =
        _errors.map((e) => (e - mean) * (e - mean)).reduce((a, b) => a + b);
    return sqrt(varSum / (_errors.length - 1));
  }

  /// Which of three warm sentences closes the drill. There is no fourth,
  /// unkind one.
  int closingBand() {
    if (_errors.length < 4) return 0;
    if (jitter <= 60) return 2;
    if (jitter <= 130) return 1;
    return 0;
  }

  void reset() => _errors.clear();
}
