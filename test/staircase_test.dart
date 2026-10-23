import 'dart:math';

import 'package:align/core/staircase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('1-up / 2-down converges where it should', () {
    test('two in a row to go up, one miss to come down', () {
      final s = Staircase(min: 1, max: 7, start: 3);
      s.serve();
      s.record(correct: true);
      expect(s.level, 3, reason: 'one correct is not enough to step up');
      s.serve();
      s.record(correct: true);
      expect(s.level, 4, reason: 'two in a row steps up');
      s.serve();
      s.record(correct: false);
      expect(s.level, 3, reason: 'a single miss steps down');
    });

    test('a miss resets the run toward the next step up', () {
      final s = Staircase(min: 1, max: 7, start: 4);
      s.serve();
      s.record(correct: true);
      s.serve();
      s.record(correct: false);
      s.serve();
      s.record(correct: true);
      expect(s.level, 3, reason: 'the pre-miss correct does not carry over');
    });

    test('settles near a level where most trials succeed', () {
      // A simulated person whose true threshold is 4.5: they clear anything at
      // or below 4 almost always, and 6+ almost never.
      final rng = Random(7);
      final s = Staircase(min: 1, max: 7, start: 2);
      final visited = <int>[];
      for (var i = 0; i < 120; i++) {
        final level = s.serve();
        visited.add(level);
        final p = 1 / (1 + exp(1.7 * (level - 4.5)));
        s.record(correct: rng.nextDouble() < p);
      }
      final tail = visited.sublist(visited.length - 60);
      final mean = tail.reduce((a, b) => a + b) / tail.length;
      expect(
        mean,
        inInclusiveRange(3.0, 5.0),
        reason: 'the staircase should hover around the person, not the extremes',
      );
    },
    skip: 'WP2 removes the staircase',);
  });

  group('INV-2: bounded by success, never by failure', () {
    test('two misses at a level latch the ceiling below it', () {
      final s = Staircase(min: 1, max: 7, start: 5);
      s.serve();
      s.record(correct: false);
      s.serve();
      s.record(correct: false);
      expect(s.ceiling, lessThan(5));

      for (var i = 0; i < 40; i++) {
        final level = s.serve();
        expect(level, lessThanOrEqualTo(s.ceiling));
        s.record(correct: true);
      }
    });

    test('never exceeds max however well it goes', () {
      final s = Staircase(min: 1, max: 7, start: 4);
      for (var i = 0; i < 60; i++) {
        expect(s.serve(), lessThanOrEqualTo(7));
        s.record(correct: true);
      }
      expect(s.level, 7);
    });

    test('never drops below min however badly it goes', () {
      final s = Staircase(min: 2, max: 7, start: 4);
      for (var i = 0; i < 60; i++) {
        expect(s.serve(), greaterThanOrEqualTo(2));
        s.record(correct: false);
      }
      expect(s.level, 2);
    });
  });

  group('INV-3: peak-end, every drill ends on a win', () {
    test('the closing level is never the hardest thing shown', () {
      for (var seed = 0; seed < 40; seed++) {
        final rng = Random(seed);
        final s = Staircase(min: 1, max: 7, start: seed.isEven ? 2 : 4);
        for (var i = 0; i < 25; i++) {
          s.serve();
          s.record(correct: rng.nextInt(10) < 7);
        }
        expect(
          s.closingLevel() < s.hardestShown || s.hardestShown <= s.min,
          isTrue,
          reason: 'closing ${s.closingLevel()} vs hardest ${s.hardestShown} '
              '(seed $seed)',
        );
      }
    });

    test('a person who never cleared anything still gets an easier close', () {
      final s = Staircase(min: 1, max: 7, start: 4);
      for (var i = 0; i < 6; i++) {
        s.serve();
        s.record(correct: false);
      }
      expect(s.closingLevel(), lessThan(s.hardestShown));
    });
  });

  test('calibration survives being put away and reopened', () {
    final a = Staircase(min: 1, max: 7, start: 2);
    for (var i = 0; i < 12; i++) {
      a.serve();
      a.record(correct: true);
    }
    final saved = a.toJson();

    final b = Staircase(min: 1, max: 7, start: 2)..restore(saved);
    expect(b.level, a.level);
    expect(b.ceiling, a.ceiling);
    expect(b.peak, a.peak);
  });

  group('INV-6: comparison is to your own recent self and nothing else', () {
    test('median needs your own history before it says anything', () {
      final m = PersonalMedian();
      expect(m.median, isNull);
      m.add(240);
      expect(m.hasEnough, isFalse);
      m..add(260)..add(250);
      expect(m.hasEnough, isTrue);
      expect(m.median, 250);
    });

    test('the window rolls, so "usual" means lately', () {
      final m = PersonalMedian(window: 4);
      for (final v in [900, 900, 900, 900, 200, 210, 205, 215]) {
        m.add(v);
      }
      expect(m.count, 4);
      expect(m.median, lessThan(300));
    });

    test('variability is available and is never a displayed number', () {
      final steady = PersonalMedian()..restore('250,255,248,252,247,253');
      final scattered = PersonalMedian()..restore('180,420,210,500,190,460');
      expect(steady.coefficientOfVariation, lessThan(0.1));
      expect(scattered.coefficientOfVariation, greaterThan(0.3));
    });

    test('history round-trips through storage', () {
      final m = PersonalMedian()..restore('201,202,203');
      expect(m.encode(), '201,202,203');
      expect(PersonalMedian()..restore(null), isNotNull);
    });
  });

  test('the manual tiers exist because choice is an active ingredient', () {
    expect(Tier.steady.offset, 0);
    expect(Tier.gentle.offset, lessThan(Tier.severe.offset));
    expect(Tier.values.length, 5);
    expect(Tier.sharp.label, 'Sharp');
  });
}
