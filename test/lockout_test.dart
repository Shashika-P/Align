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
    expect(lock.shouldAskDidItLand, isFalse);
  });

  test('the block runs its length and then releases', () async {
    await lock.begin(plan, 45);
    expect(lock.isLocked, isTrue);

    clock.advance(const Duration(minutes: 44, seconds: 59));
    expect(lock.isLocked, isTrue);

    clock.advance(const Duration(seconds: 1));
    expect(lock.isLocked, isFalse);
    expect(lock.shouldAskDidItLand, isTrue);
  });

  test('INV-5: the exit always works and asks nothing on the way out', () async {
    await lock.begin(plan, 90);
    clock.advance(const Duration(minutes: 3));
    await lock.endEarly();

    expect(lock.isLocked, isFalse);
    expect(
      lock.shouldAskDidItLand,
      isFalse,
      reason: 'leaving early is not something to be questioned about',
    );
  });

  test('the plan is held for the return screen, then dropped entirely', () async {
    await lock.begin(plan, 25);
    expect(lock.heldIntention().goal, 'Finish chapter 4');

    clock.advance(const Duration(minutes: 25));
    await lock.answerDidItLand(true);

    expect(lock.heldIntention().goal, '');
    expect(
      lock.shouldAskDidItLand,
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
    await lock.answerDidItLand(null);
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
}
