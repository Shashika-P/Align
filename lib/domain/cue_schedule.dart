/// When the daily cue next fires (FR-CUE-01).
///
/// Pure arithmetic over UTC milliseconds and the zone's offset, so it needs no
/// time-zone database and no `DateTime.now()`: the caller passes the Clock's
/// instant and a function that says what the offset was at any instant.
class CueSchedule {
  const CueSchedule._();

  static const _minute = 60000;
  static const _day = 86400000;

  /// The first instant after [nowMs] at which the local wall clock reads
  /// [hour]:[minute].
  ///
  /// Wall-clock, not "24 hours later": across a spring-forward date the gap
  /// between two 7:00 pm instants is 23 hours, and the cue stays at 7:00 pm.
  /// An instant exactly equal to [nowMs] counts as passed.
  static int nextFireMs({
    required int nowMs,
    required int hour,
    required int minute,
    required int Function(int utcMs) offsetMinutesAt,
  }) {
    final nowLocal = nowMs + offsetMinutesAt(nowMs) * _minute;
    final todayStartLocal = nowLocal - (nowLocal % _day);

    int utcOf(int dayStartLocal) {
      final local = dayStartLocal + (hour * 60 + minute) * _minute;
      // The offset is read at the wall-clock reading taken as if it were UTC,
      // then once more at the instant that gives. Away from a transition the
      // two agree; next to one the second read settles it.
      final first = local - offsetMinutesAt(local) * _minute;
      return local - offsetMinutesAt(first) * _minute;
    }

    final today = utcOf(todayStartLocal);
    return today > nowMs ? today : utcOf(todayStartLocal + _day);
  }
}
