import 'dart:math';

import 'package:align/domain/ladder.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:flutter_test/flutter_test.dart';

/// FR-LED-03, FR-LED-04, FR-LED-05, FR-LED-08, CON-04, CON-05, NFR-TST-02/03.
/// The intervals (2 d doubling, 60 d cap) and the cap of 2 are the v7 build's
/// declared "steady" values from docs/UX_BASELINE.md section 8; they are not
/// evidence-based.
void main() {
  const day = Ladder.dayMs;
  const t0 = 1700000000000;

  LedgerEntry entry({
    String id = 'e1',
    int created = t0,
    int rung = 1,
    int? lastAsked,
    int? next,
    bool easier = false,
    String text = 'the chain rule',
  }) =>
      LedgerEntry(
        id: id,
        text: text,
        createdAtMs: created,
        planSnapshot: 'read chapter two',
        rung: rung,
        lastAskedMs: lastAsked,
        nextEligibleMs: next,
        easierNext: easier,
      );

  group('the intervals (FR-LED-03)', () {
    test('2 days doubling per rung, held at 60 days from rung 6', () {
      expect(
        [for (var r = 1; r <= 7; r++) Ladder.gapMs(r) ~/ day],
        [2, 4, 8, 16, 32, 60, 60],
      );
    });

    test('a rung outside 1..6 is read as the nearest', () {
      expect(Ladder.gapMs(0), Ladder.gapMs(1));
      expect(Ladder.gapMs(99), 60 * day);
    });

    test('an entry never asked is due two days after it was written', () {
      final e = entry();
      expect(Ladder.dueMs(e), t0 + 2 * day);
    });

    test('an asked entry is due at its next-eligible date', () {
      expect(
        Ladder.dueMs(entry(rung: 3, lastAsked: t0, next: t0 + 9 * day)),
        t0 + 9 * day,
      );
    });
  });

  group('outcomes move the rung (CON-04, FR-LED-03)', () {
    const now = t0 + 3 * day;

    test('remembered: rung rises, asked now, next after the new rung', () {
      final e = Ladder.apply(entry(), ReAskOutcome.remembered, now);
      expect(e.rung, 2);
      expect(e.lastAskedMs, now);
      expect(e.nextEligibleMs, now + 4 * day);
      expect(e.easierNext, isFalse);
    });

    test('remembered at the top rung stays on it', () {
      final e = Ladder.apply(entry(rung: 6), ReAskOutcome.remembered, now);
      expect(e.rung, 6);
      expect(e.nextEligibleMs, now + 60 * day);
    });

    test('not remembered: reset to rung 1, easierNext set', () {
      final e = Ladder.apply(entry(rung: 4), ReAskOutcome.notRemembered, now);
      expect(e.rung, 1);
      expect(e.lastAskedMs, now);
      expect(e.nextEligibleMs, now + 2 * day);
      expect(e.easierNext, isTrue);
    });

    for (final o in [ReAskOutcome.unmarked, ReAskOutcome.skipped]) {
      test('${o.name}: the rung is held; next is last-asked plus its interval',
          () {
        for (var r = 1; r <= 6; r++) {
          final e = Ladder.apply(entry(rung: r), o, now);
          expect(e.rung, r);
          expect(e.lastAskedMs, now);
          expect(e.nextEligibleMs, now + Ladder.gapMs(r));
          expect(
            e.nextEligibleMs! - e.lastAskedMs!,
            greaterThanOrEqualTo(Ladder.gapMs(r)),
          );
        }
      });
    }

    test('the rung rises only after remembered, for every sequence', () {
      final rng = Random(4);
      for (var run = 0; run < 200; run++) {
        var e = entry();
        var clock = t0;
        for (var i = 0; i < 12; i++) {
          final o = ReAskOutcome.values[rng.nextInt(4)];
          final before = e.rung;
          clock += 70 * day;
          e = Ladder.apply(e, o, clock);
          if (o == ReAskOutcome.remembered) {
            expect(e.rung, min(before + 1, Ladder.maxRung));
          } else if (o == ReAskOutcome.notRemembered) {
            expect(e.rung, 1);
          } else {
            expect(e.rung, before, reason: o.name);
          }
        }
      }
    });

    test('a held item is not due before its current interval has passed', () {
      final held = Ladder.apply(entry(rung: 3), ReAskOutcome.skipped, now);
      expect(Ladder.dueMs(held) >= now + 8 * day, isTrue);
      expect(
        Ladder.select([held], nowMs: now + 8 * day - 1, cap: 2),
        isEmpty,
      );
      expect(Ladder.select([held], nowMs: now + 8 * day, cap: 2), hasLength(1));
    });

    test('easierNext is cleared by any later ask (FR-LED-04)', () {
      final reset =
          Ladder.apply(entry(rung: 3), ReAskOutcome.notRemembered, now);
      expect(reset.easierNext, isTrue);
      for (final o in [
        ReAskOutcome.remembered,
        ReAskOutcome.unmarked,
        ReAskOutcome.skipped,
      ]) {
        expect(
          Ladder.apply(reset, o, now + 3 * day).easierNext,
          isFalse,
          reason: o.name,
        );
      }
      expect(
        Ladder.apply(reset, ReAskOutcome.notRemembered, now + 3 * day)
            .easierNext,
        isTrue,
      );
    });
  });

  group('the word cue (FR-LED-04)', () {
    int words(String s) => s.trim().split(RegExp(r'\s+')).length;

    test('half the words rounded down, at least one, never all', () {
      expect(Ladder.wordCue('limits'), isNull, reason: '1 word');
      expect(Ladder.wordCue('the chain'), 'the');
      expect(Ladder.wordCue('the chain rule'), 'the');
      expect(Ladder.wordCue('a b c d e f g'), 'a b c');
    });

    test('shorter than the sentence for 1, 2, 3 and 7 words', () {
      for (final s in [
        'limits',
        'the chain',
        'the chain rule',
        'a b c d e f g',
      ]) {
        final cue = Ladder.wordCue(s);
        if (cue != null) expect(words(cue), lessThan(words(s)), reason: s);
      }
    });

    test('extra spaces do not count as words', () {
      expect(Ladder.wordCue('  the   chain  rule '), 'the');
      expect(Ladder.wordCue('   '), isNull);
    });
  });

  group('selection (FR-LED-05, FR-LED-08, FR-CLS-06)', () {
    const now = t0 + 100 * day;

    test('only due entries, earliest-due first, up to the cap', () {
      final list = [
        entry(id: 'late', created: t0 + 50 * day),
        entry(id: 'early', created: t0),
        entry(id: 'mid', created: t0 + 10 * day),
        entry(id: 'future', created: t0 + 99 * day),
      ];
      final picked = Ladder.select(list, nowMs: now, cap: 2);
      expect(picked.map((e) => e.id).toSet(), {'early', 'mid'});
    });

    test('with 50 due, only the cap is asked: the 2 earliest', () {
      final list = [
        for (var i = 0; i < 50; i++) entry(id: 'e$i', created: t0 + i * 60000),
      ];
      final picked = Ladder.select(list.reversed, nowMs: now, cap: 2);
      expect(picked.map((e) => e.id).toSet(), {'e0', 'e1'});
    });

    test('a cap of zero asks nothing', () {
      expect(Ladder.select([entry()], nowMs: now, cap: 0), isEmpty);
    });

    test('the card sentence is excluded, and eligible again without it', () {
      final list = [entry(id: 'card'), entry(id: 'other', created: t0 + day)];
      expect(
        Ladder.select(list, nowMs: now, cap: 2, excludeId: 'card')
            .map((e) => e.id),
        ['other'],
      );
      expect(Ladder.select(list, nowMs: now, cap: 2), hasLength(2));
    });

    test('the cap is filled by the next-earliest when one is excluded', () {
      final list = [
        entry(id: 'a', created: t0),
        entry(id: 'b', created: t0 + day),
        entry(id: 'c', created: t0 + 2 * day),
      ];
      expect(
        Ladder.select(list, nowMs: now, cap: 2, excludeId: 'a')
            .map((e) => e.id)
            .toSet(),
        {'b', 'c'},
      );
    });

    test('shown hardest rung first (property)', () {
      final rng = Random(11);
      for (var run = 0; run < 300; run++) {
        final n = rng.nextInt(30);
        final list = [
          for (var i = 0; i < n; i++)
            entry(
              id: 'e$i',
              created: t0 + rng.nextInt(60) * day,
              rung: 1 + rng.nextInt(6),
              lastAsked: t0,
              next: t0 + rng.nextInt(90) * day,
            ),
        ];
        final cap = rng.nextInt(5);
        final shown = Ladder.select(list, nowMs: now, cap: cap);
        expect(shown.length, lessThanOrEqualTo(cap));
        final rungs = [...shown.map((e) => e.rung), 0];
        for (var i = 1; i < rungs.length; i++) {
          expect(rungs[i], lessThanOrEqualTo(rungs[i - 1]), reason: '$rungs');
        }
        expect(rungs.last, 0, reason: 'ends at the new-sentence step');
      }
    });

    test('the cap counter is not stored: entries carry no such field', () {
      final picked = Ladder.select([entry()], nowMs: now, cap: 2);
      final keys = picked.single.toJson().keys;
      expect(keys.any((k) => k.contains('cap')), isFalse);
    });
  });
}
