import 'package:align/domain/cue_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// FR-CUE-01: one cue a day at the time the person chose, in their own local
/// time. The next-fire calculation takes a Clock instant and the zone's offset
/// at any instant, so it is exercised here for the owner's zone
/// (Asia/Colombo, UTC+05:30, no DST) and for a zone that springs forward.
void main() {
  tzdata.initializeTimeZones();

  int Function(int) offsetOf(String zone) {
    final loc = tz.getLocation(zone);
    return (ms) => loc.timeZone(ms).offset ~/ 60000;
  }

  int utc(int y, int mo, int d, int h, [int mi = 0]) =>
      DateTime.utc(y, mo, d, h, mi).millisecondsSinceEpoch;

  group('Asia/Colombo, UTC+05:30', () {
    final colombo = offsetOf('Asia/Colombo');

    test('7:00 pm later today fires at 13:30 UTC', () {
      // 18:30 in Colombo.
      final now = utc(2026, 10, 23, 13, 0);
      expect(
        CueSchedule.nextFireMs(
          nowMs: now,
          hour: 19,
          minute: 0,
          offsetMinutesAt: colombo,
        ),
        utc(2026, 10, 23, 13, 30),
      );
    });

    test('after 7:00 pm the next fire is tomorrow, 24 hours later', () {
      // 19:30 in Colombo.
      final now = utc(2026, 10, 23, 14, 0);
      expect(
        CueSchedule.nextFireMs(
          nowMs: now,
          hour: 19,
          minute: 0,
          offsetMinutesAt: colombo,
        ),
        utc(2026, 10, 24, 13, 30),
      );
    });

    test('exactly at 7:00 pm waits for tomorrow, not now', () {
      final now = utc(2026, 10, 23, 13, 30);
      expect(
        CueSchedule.nextFireMs(
          nowMs: now,
          hour: 19,
          minute: 0,
          offsetMinutesAt: colombo,
        ),
        utc(2026, 10, 24, 13, 30),
      );
    });

    test('a local date that differs from the UTC date is handled', () {
      // 01:00 UTC is 06:30 in Colombo, the same date; 20:00 UTC on the 23rd is
      // 01:30 on the 24th in Colombo, so 7:00 pm is that evening.
      final now = utc(2026, 10, 23, 20, 0);
      expect(
        CueSchedule.nextFireMs(
          nowMs: now,
          hour: 19,
          minute: 0,
          offsetMinutesAt: colombo,
        ),
        utc(2026, 10, 24, 13, 30),
      );
    });
  });

  group('America/New_York across the spring-forward date (2026-03-08)', () {
    final newYork = offsetOf('America/New_York');

    test('the evening before: 7:00 pm EST tonight', () {
      // 2026-03-07 14:00 EST.
      final now = utc(2026, 3, 7, 19, 0);
      expect(
        CueSchedule.nextFireMs(
          nowMs: now,
          hour: 19,
          minute: 0,
          offsetMinutesAt: newYork,
        ),
        utc(2026, 3, 8, 0, 0),
      );
    });

    test('after 7:00 pm EST on the night before, the next fire is 7:00 pm EDT '
        '(23:00 UTC), 23 hours later, not 24', () {
      // 2026-03-07 19:30 EST.
      final now = utc(2026, 3, 8, 0, 30);
      final next = CueSchedule.nextFireMs(
        nowMs: now,
        hour: 19,
        minute: 0,
        offsetMinutesAt: newYork,
      );
      expect(next, utc(2026, 3, 8, 23, 0));
      expect(next - utc(2026, 3, 8, 0, 0), 23 * 3600 * 1000);
    });

    test('on the day itself, before the clocks move', () {
      // 2026-03-08 01:59 EST, a minute before the jump.
      final now = utc(2026, 3, 8, 6, 59);
      expect(
        CueSchedule.nextFireMs(
          nowMs: now,
          hour: 19,
          minute: 0,
          offsetMinutesAt: newYork,
        ),
        utc(2026, 3, 8, 23, 0),
      );
    });

    test('the day after, 7:00 pm EDT stays 23:00 UTC', () {
      final now = utc(2026, 3, 9, 1, 0);
      expect(
        CueSchedule.nextFireMs(
          nowMs: now,
          hour: 19,
          minute: 0,
          offsetMinutesAt: newYork,
        ),
        utc(2026, 3, 9, 23, 0),
      );
    });
  });
}
