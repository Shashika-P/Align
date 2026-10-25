import 'package:align/platform/local_zone.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// The cue is scheduled in a time zone chosen to behave like the device's own.
/// The earlier build called `initializeTimeZones()` and never set the local
/// location, so `tz.local` was UTC and a 7:00 pm cue fired at 7:00 pm UTC. This
/// resolver picks a zone from the device's offsets over a year.
void main() {
  setUpAll(tzdata.initializeTimeZones);

  int Function(int) offsetOf(String zone) {
    final loc = tz.getLocation(zone);
    return (ms) => loc.timeZone(ms).offset ~/ 60000;
  }

  final now = DateTime.utc(2026, 10, 23, 12).millisecondsSinceEpoch;

  test('a zone with no DST resolves to a zone with the same fixed offset', () {
    final colombo = offsetOf('Asia/Colombo');
    final loc = LocalZone.resolve(offsetMinutesAt: colombo, nowMs: now);
    for (var k = 0; k < 24; k++) {
      final at = now + k * 15 * 86400000;
      expect(loc.timeZone(at).offset ~/ 60000, 330, reason: 'day ${k * 15}');
    }
  });

  test('a DST zone resolves to a zone that follows the same changes', () {
    final newYork = offsetOf('America/New_York');
    final loc = LocalZone.resolve(offsetMinutesAt: newYork, nowMs: now);
    final winter = DateTime.utc(2027, 1, 15).millisecondsSinceEpoch;
    final summer = DateTime.utc(2027, 7, 15).millisecondsSinceEpoch;
    expect(loc.timeZone(winter).offset ~/ 60000, -300);
    expect(loc.timeZone(summer).offset ~/ 60000, -240);
  });

  test('an offset no zone has falls back to UTC rather than failing', () {
    final loc = LocalZone.resolve(offsetMinutesAt: (_) => 7, nowMs: now);
    expect(loc.name, 'UTC');
  });
}
