import 'package:align/core/session_shape.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('a block is divided into proximal goals', () {
    test('every shape accounts for exactly its block length', () {
      for (var m = 5; m <= 180; m += 5) {
        final shape = SessionShape.forMinutes(m);
        expect(
          shape.totalMs,
          m * 60000,
          reason: '$m-minute block does not add up',
        );
        var cursor = 0;
        for (final s in shape.segments) {
          expect(s.startMs, cursor, reason: 'gap or overlap in a $m-minute block');
          expect(s.endMs, greaterThan(s.startMs));
          cursor = s.endMs;
        }
      }
    });

    test('the default block becomes three parts, not one', () {
      // A 45-minute goal is a distal goal. Proximal beat distal 75% to 45% on
      // performance in the experiment this is built on, so the default block
      // stops being one target.
      final shape = SessionShape.forMinutes(45);
      expect(shape.workSegmentCount, 3);
      expect(shape.hasBreaks, isFalse);
    });

    test('nothing is ever chopped into more than four parts', () {
      // Proximal, not fragmented. Sub-goals somebody cannot hold in their head
      // are not sub-goals.
      for (var m = 5; m <= 240; m += 5) {
        expect(
          SessionShape.forMinutes(m).workSegmentCount,
          lessThanOrEqualTo(4),
          reason: '$m minutes',
        );
      }
    });

    test('a short block still gets at least one mark to aim at', () {
      expect(SessionShape.forMinutes(25).workSegmentCount, greaterThan(1));
    });
  });

  group('breaks are earned, not assumed', () {
    test('nothing under fifty minutes gets one', () {
      // The micro-break meta-analysis found vigor and fatigue both moved, but
      // performance on *cognitive* tasks came out at d = -0.09. Interrupting a
      // study block for five minutes is not supported by that.
      for (final m in [15, 25, 30, 45, 49]) {
        expect(
          SessionShape.forMinutes(m).hasBreaks,
          isFalse,
          reason: '$m minutes should be one stretch',
        );
      }
    });

    test('longer blocks get breaks, and they are long enough to be breaks', () {
      // Break length predicted the performance effect (b = .07). A break worth
      // taking is not ninety seconds.
      for (final m in [50, 60, 90, 120]) {
        final shape = SessionShape.forMinutes(m);
        expect(shape.hasBreaks, isTrue, reason: '$m minutes');
        for (final s in shape.segments.where((s) => s.isBreak)) {
          expect(
            s.minutes,
            greaterThanOrEqualTo(6),
            reason: 'a $m-minute block offered a ${s.minutes}-minute break',
          );
        }
      }
    });

    test('a block never opens or closes on a break', () {
      for (var m = 50; m <= 180; m += 10) {
        final segs = SessionShape.forMinutes(m).segments;
        expect(segs.first.isBreak, isFalse, reason: '$m starts on a break');
        expect(segs.last.isBreak, isFalse, reason: '$m ends on a break');
      }
    });
  });

  group('positions and boundaries', () {
    test('the right segment is found at every instant of a block', () {
      final shape = SessionShape.forMinutes(90);
      for (var ms = 0; ms < shape.totalMs; ms += 30000) {
        expect(shape.segmentAt(ms), isNotNull, reason: 'nothing at ${ms}ms');
      }
      expect(shape.segmentAt(shape.totalMs), isNull);
    });

    test('boundaries are ordered, unique, and never the end of the block', () {
      for (final m in [25, 45, 60, 90]) {
        final shape = SessionShape.forMinutes(m);
        final b = shape.boundaries();
        expect(b, orderedEquals(b.toSet().toList()..sort()));
        expect(b.every((x) => x > 0 && x < shape.totalMs), isTrue);
      }
    });

    test('the work index counts work only, so a break never advances it', () {
      final shape = SessionShape.forMinutes(90);
      final work = shape.segments.where((s) => !s.isBreak).toList();
      expect(shape.workIndexOf(work.first), 1);
      expect(shape.workIndexOf(work.last), shape.workSegmentCount);
    });

    test('absurd inputs are clamped rather than crashing', () {
      expect(SessionShape.forMinutes(0).segments, isNotEmpty);
      expect(SessionShape.forMinutes(100000).workSegmentCount,
          lessThanOrEqualTo(4),);
      expect(SessionShape.forMinutes(-5).totalMs, greaterThan(0));
    });
  });
}
