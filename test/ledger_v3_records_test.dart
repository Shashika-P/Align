import 'dart:io';

import 'package:align/data/v3_records.dart';
import 'package:align/core/copy.dart';
import 'package:flutter_test/flutter_test.dart';

/// The v1 to v3 record formats of the legacy Ledger (`lib/data/v3_records.dart`).
/// WP5 migrates from these, so their decoding stays covered. The scheduling
/// and grading tests that used to sit beside them (`review_test.dart`) went
/// with the old review logic in WP4; the ladder is `test/domain/ladder_test.dart`.
void main() {
  const day = 86400000;

  group('entries written by older builds still decode', () {
    test('a v1 record decodes and keeps its text', () {
      final v1 =
          V3LedgerEntry.decode('1700000000000|45|The integral was by parts');
      expect(v1, isNotNull);
      expect(v1!.text, 'The integral was by parts');
      expect(v1.minutes, 45);
      expect(v1.successes, 1);
      expect(v1.dueMs, 0);
    });

    test('a v1 sentence containing a pipe is still recovered whole', () {
      expect(V3LedgerEntry.decode('1700000000000|45|a|b|c')!.text, 'a|b|c');
    });

    test('v2 round-trips, including a sentence that looks like a v1 record',
        () {
      const entry = V3LedgerEntry(
        atMs: 123456789,
        minutes: 25,
        text: '1700000000000|45|this is not a header',
        successes: 3,
        dueMs: 987654321,
      );
      final back = V3LedgerEntry.decode(entry.encode())!;
      expect(back.atMs, 123456789);
      expect(back.minutes, 25);
      expect(back.successes, 3);
      expect(back.dueMs, 987654321);
      expect(back.text.contains('this is not a header'), isTrue);
    });

    test('junk decodes to nothing rather than to a wrong entry', () {
      expect(V3LedgerEntry.decode(''), isNull);
      expect(V3LedgerEntry.decode('v2|nope|nope|nope|nope|text'), isNull);
      expect(V3LedgerEntry.decode('only-one-field'), isNull);
    });

    test('v3 round-trips with the held date intact', () {
      const e = V3LedgerEntry(
        atMs: 123,
        text: 'a|b',
        minutes: 25,
        successes: 3,
        dueMs: 456,
        heldMs: 789,
      );
      final back = V3LedgerEntry.decode(e.encode())!;
      expect(back.atMs, 123);
      expect(back.successes, 3);
      expect(back.dueMs, 456);
      expect(back.heldMs, 789);
    });

    test('a v2 record reads back with no span rather than a wrong one', () {
      final v2 =
          V3LedgerEntry.decode('v2|1000|45|3|2000|The integral was by parts');
      expect(v2, isNotNull);
      expect(v2!.text, 'The integral was by parts');
      expect(v2.successes, 3);
      expect(v2.heldMs, 0);
      expect(v2.heldDays, isNull);
    });
  });

  group('the span is a fact about the person', () {
    test('nothing is claimed until something has actually been held', () {
      const fresh = V3LedgerEntry(atMs: 1000, text: 'x', minutes: 45);
      expect(fresh.heldDays, isNull);
      expect(fresh.copyWith(heldMs: 1000).heldDays, isNull);
    });

    test('the span is written-to-held, not written-to-now', () {
      const e = V3LedgerEntry(
        atMs: 0,
        text: 'Krebs nets 2 ATP',
        minutes: 45,
        heldMs: 19 * day,
      );
      expect(e.heldDays, 19);
    });

    test('the Ledger exposes no aggregate over spans', () {
      final src = File('lib/data/v3_records.dart').readAsStringSync();
      for (final banned in [
        'totalHeld',
        'averageHeld',
        'longestHeld',
        'bestHeld',
        'heldStreak',
      ]) {
        expect(src.contains(banned), isFalse, reason: 'aggregate: $banned');
      }
    });

    test('the copy states a span and credits nothing', () {
      final line = Copy.fill(Copy.reentryWroteDays.text, {'days': '19'});
      expect(line.contains('19'), isTrue);
      for (final claim in ['align', 'better', 'improv', 'stronger']) {
        expect(line.toLowerCase().contains(claim), isFalse, reason: claim);
      }
    });
  });
}
