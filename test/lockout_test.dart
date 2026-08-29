import 'package:align/core/clock.dart';
import 'package:align/core/store.dart';
import 'package:align/handoff/intention.dart';
import 'package:align/lockout/lockout_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeClock clock;
  late LockoutService lock;

  setUp(() {
    clock = FakeClock();
    lock = LockoutService(store: MemoryStore(), clock: clock);
  });

  const plan = Intention(goal: 'Finish chapter 4', firstMove: 'Open to p. 82');

  test('a fresh install is not locked', () {
    expect(lock.isLocked, isFalse);
    expect(lock.remaining(), Duration.zero);
    expect(lock.hasClosingQuestion, isFalse);
  });

  test('the block runs its length and then releases', () async {
    await lock.begin(plan, 45);
    expect(lock.isLocked, isTrue);

    clock.advance(const Duration(minutes: 44, seconds: 59));
    expect(lock.isLocked, isTrue);

    clock.advance(const Duration(seconds: 1));
    expect(lock.isLocked, isFalse);
    expect(lock.hasClosingQuestion, isTrue);
  });

  test('INV-5: the exit always works and asks nothing on the way out', () async {
    await lock.begin(plan, 90);
    clock.advance(const Duration(minutes: 3));
    await lock.endEarly();

    expect(lock.isLocked, isFalse);
    expect(
      lock.hasClosingQuestion,
      isFalse,
      reason: 'leaving early is not something to be questioned about',
    );
  });

  test('the plan is held for the return screen, then dropped entirely', () async {
    await lock.begin(plan, 25);
    expect(lock.heldIntention().goal, 'Finish chapter 4');

    clock.advance(const Duration(minutes: 25));
    await lock.finishReturn();

    expect(lock.heldIntention().goal, '');
    expect(
      lock.hasClosingQuestion,
      isFalse,
      reason: 'no history, no chart, no streak — UX rule 3',
    );
  });

  test('a device clock moved backwards fails open, never traps', () async {
    await lock.begin(plan, 45);
    expect(lock.isLocked, isTrue);

    clock.advanceWallOnly(const Duration(hours: -6));
    expect(
      lock.isLocked,
      isFalse,
      reason: 'a timezone change must not hold someone hostage',
    );
  });

  test('a device clock jumped forwards simply ends the block', () async {
    await lock.begin(plan, 45);
    clock.advanceWallOnly(const Duration(hours: 6));
    expect(lock.isLocked, isFalse);
  });

  test('the obstacle is held for the block and dropped after it', () async {
    const withObstacle = Intention(
      goal: 'Finish chapter 4',
      firstMove: 'Open to p. 82',
      obstacle: 'checking my phone',
    );
    await lock.begin(withObstacle, 45);
    // The re-entry reads this back mid-block; it has to still be there.
    expect(lock.heldIntention().obstacle, 'checking my phone');

    clock.advance(const Duration(minutes: 45));
    await lock.finishReturn();
    expect(lock.heldIntention().obstacle, '');
  });

  group('the plan reads as an implementation intention', () {
    test('cue plus concrete action', () {
      expect(plan.sentence, 'When I sit down, I will open to p. 82.');
      expect(plan.thenLine, 'Then: finish chapter 4.');
    });

    test('a missing first move still produces a usable sentence', () {
      const p = Intention(goal: 'Revise stats', firstMove: '');
      expect(p.sentence, 'When I sit down, I will start on Revise stats.');
      expect(p.isUsable, isTrue);
    });

    test('the second if-then binds the obstacle to the way back', () {
      const p = Intention(
        goal: 'Finish chapter 4',
        firstMove: 'Open the book to page 82',
        obstacle: 'I reach for my phone',
      );
      expect(
        p.obstacleSentence,
        'If I reach for my phone, I will come back to open the book to page 82.',
      );
      expect(p.hasObstacle, isTrue);
    });

    test('no obstacle means no second sentence, not an empty one', () {
      const p = Intention(goal: 'Revise stats', firstMove: 'Open the deck');
      expect(p.hasObstacle, isFalse);
      expect(p.obstacleSentence, '');
    });

    test('input is trimmed and capped, never rejected', () {
      final long = Intention.sanitize('  a   very${' long' * 40} goal  ');
      expect(long.length, Intention.maxLength);
      expect(long.contains('  '), isFalse);
    });
  });

  openBlockTests();
}

/// Blocks that end when the work does.
///
/// The top request from the neurodivergent-user research, and the one mode
/// where the existing invariants needed checking rather than assuming: an
/// unbounded lock is a trap, and "done" and "abandoned" are different events
/// that must not collapse into one.
void openBlockTests() {
  group('a block with no declared end', () {
    late FakeClock clock;
    late LockoutService lock;
    const intention = Intention(
      goal: 'The three integrals are worked',
      firstMove: 'Set up the first one',
    );

    setUp(() {
      clock = FakeClock();
      lock = LockoutService(store: MemoryStore(), clock: clock);
    });

    test('it knows it is open, and a timed block does not', () async {
      await lock.begin(intention, 45, open: true);
      expect(lock.isOpen, isTrue);
      await lock.finishReturn();
      await lock.begin(intention, 45);
      expect(lock.isOpen, isFalse);
    });

    test('it is still bounded, because an unbounded lock is a trap', () async {
      // Somebody falls asleep. The block has to end on its own eventually or
      // the app has trapped them, which INV-5 forbids and a battery forbids
      // harder.
      await lock.begin(intention, 45, open: true);
      clock.advance(const Duration(hours: 3));
      expect(lock.isLocked, isTrue, reason: 'three hours is a long sitting');
      clock.advance(const Duration(hours: 2));
      expect(lock.isLocked, isFalse, reason: 'past the ceiling it lets go');
    });

    test('the declared length is ignored entirely', () async {
      await lock.begin(intention, 25, open: true);
      clock.advance(const Duration(minutes: 40));
      expect(
        lock.isLocked,
        isTrue,
        reason: 'a 25 in settings must not end an open block at 25',
      );
    });

    test('finishing is not the same event as abandoning', () async {
      // "It is done" earns the closing question. "Something came up" does not,
      // and never has — there is no sentence worth asking for at the end of an
      // hour that did not happen.
      await lock.begin(intention, 45, open: true);
      clock.advance(const Duration(minutes: 37));
      await lock.finishNow();
      expect(lock.isLocked, isFalse);
      expect(lock.hasClosingQuestion, isTrue);
    });

    test('abandoning an open block still asks nothing', () async {
      await lock.begin(intention, 45, open: true);
      clock.advance(const Duration(minutes: 5));
      await lock.endEarly();
      expect(lock.isLocked, isFalse);
      expect(lock.hasClosingQuestion, isFalse);
    });

    test('a finished open block reports what it actually took', () async {
      // The Ledger records minutes against the entry, so this number has to be
      // the real one rather than the ceiling.
      await lock.begin(intention, 45, open: true);
      clock.advance(const Duration(minutes: 37));
      await lock.finishNow();
      expect(lock.blockMinutes, 37);
    });

    test('elapsed counts up and the plan survives the whole block', () async {
      await lock.begin(intention, 45, open: true);
      expect(lock.elapsedMinutes, 0);
      clock.advance(const Duration(minutes: 20));
      expect(lock.elapsedMinutes, 20);
      expect(lock.heldIntention().goal, 'The three integrals are worked');
    });

    test('openness does not leak into the next block', () async {
      await lock.begin(intention, 45, open: true);
      await lock.finishNow();
      await lock.finishReturn();
      expect(lock.isOpen, isFalse);
      await lock.begin(intention, 45, open: true);
      await lock.endEarly();
      expect(lock.isOpen, isFalse);
    });
  });
}
