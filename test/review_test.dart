import 'dart:io';

import 'package:align/core/ledger.dart';
import 'package:align/core/review.dart';
import 'package:align/core/store.dart';
import 'package:align/core/strings.dart';
import 'package:flutter_test/flutter_test.dart';

const int day = 86400000;

void main() {
  group('the gaps expand, and they stop', () {
    test('every pace starts where it says it starts', () {
      for (final pace in [
        ReviewPace.light,
        ReviewPace.steady,
        ReviewPace.thorough,
      ]) {
        expect(
          ReviewSchedule(pace).gapMsAfter(1),
          (pace.baseDays * day).round(),
          reason: pace.name,
        );
      }
    });

    test('each retrieval buys a longer gap than the last', () {
      for (final pace in [
        ReviewPace.light,
        ReviewPace.steady,
        ReviewPace.thorough,
      ]) {
        final s = ReviewSchedule(pace);
        for (var n = 1; n < 8; n++) {
          expect(
            s.gapMsAfter(n + 1),
            greaterThanOrEqualTo(s.gapMsAfter(n)),
            reason: '${pace.name} went backwards at $n',
          );
        }
      }
    });

    test('nothing ever exceeds its cap', () {
      for (final pace in ReviewPace.values) {
        final s = ReviewSchedule(pace);
        for (var n = 1; n < 40; n++) {
          expect(
            s.gapMsAfter(n),
            lessThanOrEqualTo(pace.capDays * day),
            reason: '${pace.name} at $n',
          );
        }
      }
    });

    test('an item that has been held for months is left alone for good', () {
      // Past the cap, continuing to ask is the app serving itself.
      const s = ReviewSchedule(ReviewPace.steady);
      expect(s.isRetired(1), isFalse);
      expect(s.isRetired(20), isTrue);
    });

    test('off is off, at every level of the arithmetic', () {
      const s = ReviewSchedule(ReviewPace.off);
      expect(s.gapMsAfter(3), 0);
      expect(s.isRetired(1), isTrue);
      expect(ReviewPace.off.maxPerSession, 0);
      expect(ReviewPace.off.isOn, isFalse);
    });

    test('the paces are ordered: thorough asks sooner and more often', () {
      final light = const ReviewSchedule(ReviewPace.light).gapMsAfter(1);
      final steady = const ReviewSchedule(ReviewPace.steady).gapMsAfter(1);
      final thorough = const ReviewSchedule(ReviewPace.thorough).gapMsAfter(1);
      expect(thorough, lessThan(steady));
      expect(steady, lessThan(light));
      expect(ReviewPace.thorough.maxPerSession,
          greaterThan(ReviewPace.light.maxPerSession),);
    });
  });

  group('a miss steps back, it does not punish', () {
    const s = ReviewSchedule(ReviewPace.steady);

    test('one step back, never to zero and never below one', () {
      expect(s.nextSuccesses(successes: 4, remembered: false), 3);
      expect(s.nextSuccesses(successes: 1, remembered: false), 1);
      expect(s.nextSuccesses(successes: 1, remembered: true), 2);
    });

    test('a miss brings it back sooner than a hit would', () {
      const now = 1000000000;
      final missed = s.nextDueMs(nowMs: now, successes: 4, remembered: false);
      final held = s.nextDueMs(nowMs: now, successes: 4, remembered: true);
      expect(missed, lessThan(held));
      expect(missed, greaterThan(now));
    });

    test('successes cannot run away to a gap measured in centuries', () {
      expect(s.nextSuccesses(successes: 12, remembered: true), 12);
    });
  });

  group('the queue never becomes a debt', () {
    late Ledger ledger;
    const now = 30 * day;

    Future<void> seed(int count, {required int agoDays}) async {
      for (var i = 0; i < count; i++) {
        await ledger.record(
          text: 'sentence $i',
          minutes: 45,
          nowMs: now - (agoDays * day) - i,
        );
      }
    }

    setUp(() => ledger = Ledger(MemoryStore()));

    test('however much is owed, only a handful is ever offered', () async {
      // This is the rule the whole file exists to protect. A backlog of four
      // hundred cards is a monument to having stopped, and this is precisely
      // the audience that quits on seeing one.
      await seed(40, agoDays: 20);
      for (final pace in [
        ReviewPace.light,
        ReviewPace.steady,
        ReviewPace.thorough,
      ]) {
        expect(
          ledger.due(now, pace).length,
          pace.maxPerSession,
          reason: pace.name,
        );
      }
    });

    test('nothing is offered at all when the pace is off', () async {
      await seed(10, agoDays: 20);
      expect(ledger.due(now, ReviewPace.off), isEmpty);
    });

    test('a sentence written an hour ago is not asked about today', () async {
      await ledger.record(text: 'fresh', minutes: 45, nowMs: now - 3600000);
      expect(ledger.due(now, ReviewPace.steady), isEmpty);
    });

    test('the oldest thing waiting is the one offered first', () async {
      await ledger.record(text: 'older', minutes: 45, nowMs: now - 20 * day);
      await ledger.record(text: 'newer', minutes: 45, nowMs: now - 10 * day);
      expect(ledger.due(now, ReviewPace.light).first.text, 'older');
    });
  });

  group('grading writes back without losing anything', () {
    late Ledger ledger;
    const now = 30 * day;

    setUp(() async {
      ledger = Ledger(MemoryStore());
      await ledger.record(text: 'Krebs nets 2 ATP', minutes: 45,
          nowMs: now - 10 * day,);
    });

    test('a held item goes out further and stops being due', () async {
      final entry = ledger.due(now, ReviewPace.steady).single;
      await ledger.grade(
        entry: entry,
        remembered: true,
        nowMs: now,
        pace: ReviewPace.steady,
      );
      expect(ledger.due(now, ReviewPace.steady), isEmpty);
      final after = ledger.entries().single;
      expect(after.successes, 2);
      expect(after.dueMs, greaterThan(now));
    });

    test('the sentence and its date survive being graded', () async {
      // It is a schedule, not a report card. The Ledger screen must still show
      // what was written and when it was written.
      final entry = ledger.due(now, ReviewPace.steady).single;
      await ledger.grade(
        entry: entry,
        remembered: false,
        nowMs: now,
        pace: ReviewPace.steady,
      );
      final after = ledger.entries().single;
      expect(after.text, 'Krebs nets 2 ATP');
      expect(after.atMs, now - 10 * day);
      expect(after.minutes, 45);
    });

    test('a miss comes back soon, and is still only one item', () async {
      final entry = ledger.due(now, ReviewPace.thorough).single;
      await ledger.grade(
        entry: entry,
        remembered: false,
        nowMs: now,
        pace: ReviewPace.thorough,
      );
      const later = now + 2 * day;
      expect(ledger.due(later, ReviewPace.thorough).length, 1);
    });

    test('grading with the pace off changes nothing', () async {
      final entry = ledger.entries().single;
      await ledger.grade(
        entry: entry,
        remembered: true,
        nowMs: now,
        pace: ReviewPace.off,
      );
      expect(ledger.entries().single.successes, 1);
      expect(ledger.entries().single.dueMs, 0);
    });
  });

  wiringGuards();
  personalRecordTests();

  group('entries written by older builds still work', () {
    test('a v1 record decodes, keeps its text, and schedules from its date', () {
      // Anybody upgrading has sixty of these on their phone. Losing them, or
      // dumping all sixty on them at once, are both unacceptable.
      final v1 = LedgerEntry.decode('1700000000000|45|The integral was by parts');
      expect(v1, isNotNull);
      expect(v1!.text, 'The integral was by parts');
      expect(v1.minutes, 45);
      expect(v1.successes, 1, reason: 'writing it down was a retrieval');
      expect(v1.dueMs, 0, reason: 'never scheduled');
    });

    test('a v1 sentence containing a pipe is still recovered whole', () {
      final v1 = LedgerEntry.decode('1700000000000|45|a|b|c');
      expect(v1!.text, 'a|b|c');
    });

    test('v2 round-trips, including a sentence that looks like a v1 record', () {
      const nasty = '1700000000000|45|this is not a header';
      const entry = LedgerEntry(
        atMs: 123456789,
        minutes: 25,
        text: nasty,
        successes: 3,
        dueMs: 987654321,
      );
      final back = LedgerEntry.decode(entry.encode())!;
      // The pipes inside the text are sanitised on encode, which is why the
      // version tag has to lead: without it this record would parse as v1.
      expect(back.atMs, 123456789);
      expect(back.minutes, 25);
      expect(back.successes, 3);
      expect(back.dueMs, 987654321);
      expect(back.text.contains('this is not a header'), isTrue);
    });

    test('junk decodes to nothing rather than to a wrong entry', () {
      expect(LedgerEntry.decode(''), isNull);
      expect(LedgerEntry.decode('v2|nope|nope|nope|nope|text'), isNull);
      expect(LedgerEntry.decode('only-one-field'), isNull);
    });
  });
}

/// A source-level guard for wiring that has no other way of failing loudly.
///
/// `SettingsScreen` takes `ledger` and `cue` as optional parameters and
/// documents them as "present when settings was opened from the picker" — and
/// then the picker did not pass them, for three releases. Nothing broke, no
/// test went red, and clearing the Ledger and switching off the daily cue were
/// simply unreachable from anywhere in the app.
///
/// An optional parameter that exactly one call site is supposed to supply is a
/// parameter that will one day not be supplied. This is the cheapest thing
/// that would have caught it without a widget test.
void wiringGuards() {
  test('the picker hands settings everything settings can show', () {
    final source = File('lib/ui/start_screen.dart').readAsStringSync();
    final call = source.substring(source.indexOf('SettingsScreen('));
    final args = call.substring(0, call.indexOf('),'));
    // `cue:` left the list in v6: the start screen has no cue to hand over,
    // and settings reads the pace from Settings rather than the DailyCue.
    for (final param in ['settings:', 'ledger:']) {
      expect(
        args.contains(param),
        isTrue,
        reason: 'start_screen.dart builds SettingsScreen without $param',
      );
    }
  });
}

/// The personal record: the one thing the evidence says converts knowing into
/// doing, and the one thing this app had banned itself from doing.
///
/// Carpenter (2023) reviewed five ways to get students to actually *use*
/// retrieval practice. Telling them it works is not enough. Letting them
/// experience it working is not enough either. **Individualised feedback
/// showing concrete learning benefit** is one of the three things that is —
/// and Theobald's meta-analysis of 49 SRL studies found feedback was the
/// moderator predicting larger effects.
///
/// It coexists with INV-7 on one distinction: a claim about the app is a claim;
/// a record of what the person did is not.
void personalRecordTests() {
  const day = 86400000;

  group('the span is a fact about the person', () {
    test('nothing is claimed until something has actually been held', () {
      const fresh = LedgerEntry(atMs: 1000, text: 'x', minutes: 45);
      expect(fresh.heldDays, isNull);
      expect(
        fresh.copyWith(heldMs: 1000).heldDays,
        isNull,
        reason: 'held on the same instant it was written is not a span',
      );
    });

    test('the span is written-to-held, not written-to-now', () {
      // It has to be the retrieval date. Counting to today would let the number
      // grow while somebody does nothing, which is attendance wearing the
      // costume of learning.
      const e = LedgerEntry(
        atMs: 0,
        text: 'Krebs nets 2 ATP',
        minutes: 45,
        heldMs: 19 * day,
      );
      expect(e.heldDays, 19);
    });

    test('grading records the date on a hold and leaves it on a miss', () async {
      final ledger = Ledger(MemoryStore());
      const now = 30 * day;
      await ledger.record(text: 'held', minutes: 45, nowMs: now - 10 * day);

      final entry = ledger.due(now, ReviewPace.steady).single;
      await ledger.grade(
        entry: entry,
        remembered: false,
        nowMs: now,
        pace: ReviewPace.steady,
      );
      expect(
        ledger.entries().single.heldDays,
        isNull,
        reason: 'a miss is not a hold, and must not manufacture a span',
      );

      await ledger.grade(
        entry: ledger.entries().single,
        remembered: true,
        nowMs: now,
        pace: ReviewPace.steady,
      );
      expect(ledger.entries().single.heldDays, 10);
    });
  });

  group('it stays a record and never becomes a score', () {
    test('the Ledger exposes no aggregate over spans', () {
      // The rule that keeps this side of the line. A total, an average or a
      // longest would be a number to optimise, and the Ledger's founding
      // reasoning is that a number to optimise is a number to fall behind on.
      final src = File('lib/core/ledger.dart').readAsStringSync();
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
      // INV-7 is unchanged. The line names the person and the days; it does not
      // name Align, and it does not say anything got better.
      final line = S.fill(S.reviewSpan, {'days': '19'});
      expect(line.contains('19'), isTrue);
      for (final claim in [
        'align',
        'better',
        'improv',
        'stronger',
        'thanks to',
        'because you used',
      ]) {
        expect(line.toLowerCase().contains(claim), isFalse, reason: claim);
      }
    });
  });

  group('v3 records, and every older one, still work', () {
    test('v3 round-trips with the held date intact', () {
      const e = LedgerEntry(
        atMs: 123,
        text: 'a|b',
        minutes: 25,
        successes: 3,
        dueMs: 456,
        heldMs: 789,
      );
      final back = LedgerEntry.decode(e.encode())!;
      expect(back.atMs, 123);
      expect(back.successes, 3);
      expect(back.dueMs, 456);
      expect(back.heldMs, 789);
    });

    test('a v2 record reads back with no span rather than a wrong one', () {
      // Anybody on 5.3 through 6.0 has these. The app does not know when they
      // were last held, and inventing a date would be inventing the evidence.
      final v2 = LedgerEntry.decode('v2|1000|45|3|2000|The integral was by parts');
      expect(v2, isNotNull);
      expect(v2!.text, 'The integral was by parts');
      expect(v2.successes, 3);
      expect(v2.heldMs, 0);
      expect(v2.heldDays, isNull);
    });

    test('a v1 record still survives two format changes', () {
      final v1 = LedgerEntry.decode('1700000000000|45|a|b|c');
      expect(v1!.text, 'a|b|c');
      expect(v1.successes, 1);
      expect(v1.heldDays, isNull);
    });
  });
}
