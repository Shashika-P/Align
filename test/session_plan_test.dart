import 'package:align/core/first_moves.dart';
import 'package:align/core/session_plan.dart';
import 'package:flutter_test/flutter_test.dart';

/// The method for the hour.
///
/// Built because of one sentence of real use: *"no user guidance, takes way too
/// much time, and I am dumb founded waiting there."* An app that asks somebody
/// to trace a grid for ninety seconds and then wishes them luck has not
/// prepared them for anything.
void main() {
  group('the minutes always add up', () {
    test('every block length splits into exactly three steps', () {
      for (var m = 3; m <= 240; m++) {
        final plan = SessionPlan.forSet(MoveSets.recall, m);
        expect(plan.steps.length, 3, reason: '$m minutes');
        expect(
          plan.steps.fold<int>(0, (sum, s) => sum + s.minutes),
          m,
          reason: '$m minutes does not add up',
        );
        for (final s in plan.steps) {
          expect(s.minutes, greaterThanOrEqualTo(1), reason: '$m minutes');
        }
      }
    });

    test('absurd inputs are clamped rather than crashing', () {
      for (final m in [0, 1, -5, 100000]) {
        final plan = SessionPlan.forSet(MoveSets.recall, m);
        expect(plan.steps.length, 3);
        expect(plan.steps.every((s) => s.minutes >= 1), isTrue);
      }
    });

    test('the body of the work is the longest part', () {
      // If the opening or the close ever outgrows the middle, the method has
      // become a ritual with some studying attached.
      for (final m in [25, 45, 60, 90]) {
        final s = SessionPlan.forSet(MoveSets.problems, m).steps;
        expect(s[1].minutes, greaterThan(s[0].minutes), reason: '$m');
        expect(s[1].minutes, greaterThan(s[2].minutes), reason: '$m');
      }
    });
  });

  group('every subject gets its own method', () {
    test('each move set has three distinct instructions', () {
      for (final set in MoveSets.all) {
        final plan = SessionPlan.forSet(set, 45);
        final texts = plan.steps.map((s) => s.text).toList();
        expect(texts.toSet().length, 3, reason: '$set repeats itself');
        for (final t in texts) {
          expect(t.trim(), isNotEmpty);
          expect(t.length, lessThan(80), reason: 'too long to read mid-session');
        }
      }
    });

    test('an unknown move set falls back rather than failing', () {
      final plan = SessionPlan.forSet('not_a_set', 45);
      expect(plan.steps.length, 3);
      expect(plan.firstMove, SessionPlan.forSet(MoveSets.recall, 45).firstMove);
    });

    test('the methods differ from each other', () {
      // A maths sheet and a vocabulary list do not get the same hour.
      final problems = SessionPlan.forSet(MoveSets.problems, 45).firstMove;
      final language = SessionPlan.forSet(MoveSets.language, 45).firstMove;
      final writing = SessionPlan.forSet(MoveSets.writing, 45).firstMove;
      expect({problems, language, writing}.length, 3);
    });

    test('step one is the first move, and it is retrieval', () {
      // The step people skip, and the one that does the most work. It is also
      // the implementation intention, which is why it has to be concrete.
      final plan = SessionPlan.forSet(MoveSets.recall, 45);
      expect(plan.firstMove, plan.steps.first.text);
      expect(plan.firstMove.toLowerCase(), contains('remember'));
    });
  });

  group('the block knows which step you are on', () {
    final plan = SessionPlan.forSet(MoveSets.problems, 45);

    test('it walks the steps in order and never skips one', () {
      final seen = <String>{};
      for (var minute = 0; minute < 45; minute++) {
        seen.add(plan.stepAt(minute)!.text);
      }
      expect(seen.length, 3, reason: 'a step was never reachable');
    });

    test('it starts on step one and ends on step three', () {
      expect(plan.indexOf(plan.stepAt(0)!), 1);
      expect(plan.indexOf(plan.stepAt(44)!), 3);
    });

    test('a block that overruns stays on the last step', () {
      // Running long is not an error and the method does not expire.
      expect(plan.indexOf(plan.stepAt(500)!), 3);
    });
  });

  group('it stays instruction, never a claim', () {
    test('no step credits the app or promises an outcome', () {
      for (final set in MoveSets.all) {
        for (final step in SessionPlan.forSet(set, 45).steps) {
          final line = '${step.text} ${step.why}'.toLowerCase();
          for (final claim in [
            'align',
            'improve',
            'boost',
            'sharper',
            'guarantee',
            'you will remember',
          ]) {
            expect(line.contains(claim), isFalse, reason: '$set: $claim');
          }
          expect(step.text.contains('!'), isFalse);
        }
      }
    });
  });
}
