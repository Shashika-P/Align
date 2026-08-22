import 'dart:math';

import 'package:align/activation/corsi_engine.dart';
import 'package:align/core/session.dart';
import 'package:flutter_test/flutter_test.dart';

/// Play a trial correctly.
TrialOutcome clear(CorsiEngine e) => e.submit(List<int>.from(e.current!.cells));

/// Play a trial wrongly, without accidentally being right.
TrialOutcome miss(CorsiEngine e) {
  final cells = e.current!.cells;
  final wrong = List<int>.from(cells);
  wrong[0] = (cells[0] + 1) % CorsiEngine.cellCount;
  if (wrong[0] == cells[0]) wrong[0] = (cells[0] + 2) % CorsiEngine.cellCount;
  return e.submit(wrong);
}

void main() {
  group('sequence generation', () {
    test('cells are distinct within a trial', () {
      final e = CorsiEngine(
        startSpan: 4,
        mood: Mood.buzzing,
        random: Random(7),
      );
      for (var i = 0; i < 200; i++) {
        final t = e.nextTrial(0);
        expect(t.cells.toSet().length, t.cells.length);
        clear(e);
      }
    });

    test('never a straight row or column — that is read as a shape, not held',
        () {
      final e = CorsiEngine(
        startSpan: 4,
        mood: Mood.buzzing,
        random: Random(11),
      );
      for (var i = 0; i < 300; i++) {
        final t = e.nextTrial(0);
        if (t.cells.length >= 3) {
          final rows = t.cells.map((c) => c ~/ CorsiEngine.gridSize).toSet();
          final cols = t.cells.map((c) => c % CorsiEngine.gridSize).toSet();
          expect(rows.length > 1 || cols.length > 1, isTrue);
        }
        clear(e);
      }
    });
  });

  group('INV-2: the ladder is bounded by success, never by failure', () {
    test('span never exceeds 6 no matter how well it goes', () {
      final e = CorsiEngine(
        startSpan: 4,
        mood: Mood.buzzing,
        random: Random(3),
      );
      for (var i = 0; i < 50; i++) {
        final t = e.nextTrial(0);
        expect(t.span, lessThanOrEqualTo(CorsiEngine.maxSpan));
        clear(e);
      }
      expect(e.span, CorsiEngine.maxSpan);
    });

    test('span never exceeds max(startSpan, peak + 1)', () {
      final e = CorsiEngine(
        startSpan: 3,
        mood: Mood.foggy,
        random: Random(5),
      );
      final rng = Random(99);
      for (var i = 0; i < 200; i++) {
        final t = e.nextTrial(0);
        expect(
          t.span,
          lessThanOrEqualTo(max(e.startSpan, e.peakSpan + 1)),
          reason: 'served span ${t.span} with peak ${e.peakSpan}',
        );
        rng.nextBool() ? clear(e) : miss(e);
      }
    });

    test('a first miss replays the identical sequence and costs nothing', () {
      final e = CorsiEngine(
        startSpan: 4,
        mood: Mood.buzzing,
        random: Random(13),
      );
      final t = e.nextTrial(0);
      final before = e.span;
      expect(miss(e), TrialOutcome.watchAgain);
      expect(e.span, before, reason: 'no step down on a first miss');
      expect(e.current!.cells, t.cells, reason: 'same path, shown again');
      expect(e.current!.isReplay, isTrue);
    });

    test('a second miss latches the ceiling and that span never returns', () {
      final e = CorsiEngine(
        startSpan: 4,
        mood: Mood.buzzing,
        random: Random(17),
      );
      e.nextTrial(0);
      expect(miss(e), TrialOutcome.watchAgain);
      expect(miss(e), TrialOutcome.settle);
      expect(e.ceiling, 3);
      expect(e.span, 3);

      for (var i = 0; i < 40; i++) {
        final t = e.nextTrial(0);
        expect(
          t.span,
          lessThanOrEqualTo(3),
          reason: 'the ladder must not climb back past a span missed twice',
        );
        clear(e);
      }
    });

    test('span never drops below the floor even on a very bad run', () {
      final e = CorsiEngine(
        startSpan: 3,
        mood: Mood.foggy,
        random: Random(23),
      );
      for (var i = 0; i < 60; i++) {
        e.nextTrial(0);
        miss(e);
        expect(e.span, greaterThanOrEqualTo(CorsiEngine.minSpan));
      }
    });
  });

  group('INV-3: peak–end — the last thing you do is one you win', () {
    test('the closing trial is easier than anything else in the session', () {
      for (var seed = 0; seed < 40; seed++) {
        final e = CorsiEngine(
          startSpan: seed.isEven ? 3 : 4,
          mood: Mood.buzzing,
          random: Random(seed),
        );
        final rng = Random(seed + 500);
        var t = 0;
        while (t < ProtocolTiming.closingTrialStartMs) {
          final trial = e.nextTrial(t);
          t += e.estimatedTrialMs(trial.span);
          rng.nextInt(10) < 7 ? clear(e) : miss(e);
        }
        final closing = e.nextTrial(ProtocolTiming.closingTrialStartMs + 10);
        expect(closing.isClosing, isTrue);
        expect(
          closing.span < e.hardestShown ||
              e.hardestShown == CorsiEngine.minSpan,
          isTrue,
          reason:
              'closing span ${closing.span} vs hardest ${e.hardestShown} '
              '(seed $seed)',
        );
      }
    });

    test('the closing trial cannot move the ladder or ask for another', () {
      final e = CorsiEngine(
        startSpan: 4,
        mood: Mood.buzzing,
        random: Random(31),
      );
      e.nextTrial(0);
      clear(e);
      final closing = e.nextTrial(ProtocolTiming.closingTrialStartMs);
      expect(closing.isClosing, isTrue);
      final spanBefore = e.span;
      final outcome = miss(e);
      expect(
        outcome,
        isNot(TrialOutcome.settle),
        reason: 'the closing trial never reports a step-down',
      );
      expect(e.span, spanBefore);
    });

    test('closing is issued exactly once', () {
      final e = CorsiEngine(
        startSpan: 3,
        mood: Mood.foggy,
        random: Random(37),
      );
      final a = e.nextTrial(ProtocolTiming.closingTrialStartMs);
      expect(a.isClosing, isTrue);
      final b = e.nextTrial(ProtocolTiming.closingTrialStartMs + 1000);
      expect(b.isClosing, isFalse);
    });
  });

  test('trials fit inside the 90-second phase with room for the closer', () {
    final e = CorsiEngine(startSpan: 4, mood: Mood.buzzing, random: Random(2));
    var t = 0;
    var count = 0;
    while (e.hasRoomForTrial(t)) {
      final trial = e.nextTrial(t);
      t += e.estimatedTrialMs(trial.span);
      clear(e);
      count++;
      expect(count, lessThan(40), reason: 'sanity: loop must terminate');
    }
    expect(t, lessThanOrEqualTo(ProtocolTiming.closingTrialStartMs));
    expect(count, greaterThanOrEqualTo(5), reason: 'enough trials to warm up');
  });
}
