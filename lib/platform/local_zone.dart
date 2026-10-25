import 'package:timezone/timezone.dart' as tz;

/// A time zone that behaves like the device's own (FR-CUE-01).
///
/// The earlier build initialised the time-zone database and never set the local
/// location, so `tz.local` was UTC and a cue set for 7:00 pm fired at 7:00 pm
/// UTC, 12:30 am in Asia/Colombo. The device reports only its UTC offset, not
/// an IANA name, so the zone is chosen by behaviour: the first zone in the
/// database whose offset matches the device's at every sample over the coming
/// year. Zones that agree for a year schedule the same cue, so which of them is
/// picked does not matter to the person.
class LocalZone {
  const LocalZone._();

  static const _day = 86400000;

  static tz.Location resolve({
    required int Function(int utcMs) offsetMinutesAt,
    required int nowMs,
  }) {
    final samples = [for (var k = 0; k <= 24; k++) nowMs + k * 15 * _day];
    final wanted = [for (final t in samples) offsetMinutesAt(t)];
    for (final location in tz.timeZoneDatabase.locations.values) {
      var matches = true;
      for (var i = 0; i < samples.length; i++) {
        if (location.timeZone(samples[i]).offset ~/ 60000 != wanted[i]) {
          matches = false;
          break;
        }
      }
      if (matches) return location;
    }
    return tz.UTC;
  }
}
