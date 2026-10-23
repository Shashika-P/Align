import 'dart:convert';

import 'package:align/core/store.dart';
import 'package:align/data/v4_ledger_store.dart';
import 'package:align/data/v4_store.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/ladder.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

/// SC-03 on the controller and the real machine, under a StepClock:
/// FR-CLS-05, FR-CLS-06, FR-LED-03, FR-LED-05, FR-LED-06, FR-LED-08, OD-15.
void main() {
  const day = Ladder.dayMs;
  const neutral = 'Close everything. Write what you already remember.';
  late InMemoryPlanStore plans;
  late InMemoryLedgerStore ledger;
  late StepClock clock;
  late FakeAudio audio;
  late FakeHaptics haptics;

  SessionController make({int cap = 2}) => SessionController(
        plans: plans,
        ledger: ledger,
        blocks: InMemoryBlockStore(),
        eraser: InMemoryDataEraser(),
        lock: FakeScreenLock(),
        clock: clock,
        audio: audio,
        haptics: haptics,
        profile: AgeProfile(
          id: 'default',
          blockMinutes: 45,
          wordingSet: 'default',
          closingFormat: 'one_sentence',
          reAskCap: cap,
        ),
        neutralDefaultPlan: neutral,
        onLeaveApp: () {},
      );

  LedgerEntry due(String id, {int ageDays = 5, int rung = 1, String? text}) =>
      LedgerEntry(
        id: id,
        text: text ?? 'sentence $id',
        createdAtMs: clock.nowMillis() - ageDays * day,
        planSnapshot: 'read chapter two',
        rung: rung,
        lastAskedMs: null,
        nextEligibleMs: rung == 1 ? null : clock.nowMillis() - day,
      );

  Future<SessionController> toEnd(SessionController c) async {
    await c.load();
    await c.begin();
    await c.skipPlan();
    await c.finishBlock();
    return c;
  }

  setUp(() {
    plans = InMemoryPlanStore();
    ledger = InMemoryLedgerStore();
    clock = StepClock();
    audio = FakeAudio();
    haptics = FakeHaptics();
  });

  group('when the re-asks come', () {
    test('no due entry: the block ends on the new-sentence step', () async {
      ledger.entries.add(due('a', ageDays: 1));
      final c = await toEnd(make());
      expect(c.state.screen, ScreenId.closing);
    });

    test('a due entry: the re-ask comes first, then the new sentence',
        () async {
      ledger.entries.add(due('a'));
      final c = await toEnd(make());
      expect(c.state.screen, ScreenId.reask);
      expect(c.state.currentReAsk!.id, 'a');
      await c.skipReAsk();
      expect(c.state.screen, ScreenId.closing);
    });

    test('ending from the paused screen asks them too', () async {
      ledger.entries.add(due('a'));
      final c = make();
      await c.load();
      await c.begin();
      await c.skipPlan();
      await c.pauseBlock();
      await c.endBlock();
      expect(c.state.screen, ScreenId.reask);
    });

    test('hardest rung first, ending at the new sentence (FR-CLS-06)',
        () async {
      ledger.entries
        ..add(due('easy', ageDays: 9))
        ..add(due('hard', ageDays: 8, rung: 4));
      final c = await toEnd(make());
      final seen = <int>[];
      while (c.state.screen == ScreenId.reask) {
        seen.add(c.state.currentReAsk!.rung);
        await c.skipReAsk();
      }
      expect(seen, [4, 1]);
      expect(c.state.screen, ScreenId.closing);
    });
  });

  group('the cap (FR-LED-05)', () {
    test('50 due: the 2 earliest are asked, nothing else', () async {
      for (var i = 0; i < 50; i++) {
        ledger.entries.add(due('e$i', ageDays: 100 - i));
      }
      final c = await toEnd(make());
      final asked = <String>[];
      while (c.state.screen == ScreenId.reask) {
        asked.add(c.state.currentReAsk!.id);
        await c.skipReAsk();
      }
      expect(asked.toSet(), {'e0', 'e1'});
      expect(c.state.screen, ScreenId.closing);
    });

    test('no counter is stored: the stored JSON holds entries only', () async {
      final base = MemoryStore();
      final real = V4LedgerStore(V4Store(base));
      for (var i = 0; i < 50; i++) {
        await real.add(due('e$i', ageDays: 100 - i));
      }
      final c = SessionController(
        plans: plans,
        ledger: real,
        blocks: InMemoryBlockStore(),
        eraser: InMemoryDataEraser(),
        lock: FakeScreenLock(),
        clock: clock,
        audio: audio,
        haptics: haptics,
        profile: const AgeProfile(
          id: 'default',
          blockMinutes: 45,
          wordingSet: 'default',
          closingFormat: 'one_sentence',
          reAskCap: 2,
        ),
        neutralDefaultPlan: neutral,
        onLeaveApp: () {},
      );
      await toEnd(c);
      await c.skipReAsk();
      await c.skipReAsk();
      final dump = jsonEncode(
        (await real.load()).map((e) => e.toJson()).toList(),
      );
      expect(dump.contains('cap'), isFalse);
      expect(dump.contains('asked"'), isFalse);
      final keys = (await real.load()).expand((e) => e.toJson().keys).toSet();
      expect(keys, {
        'id',
        'text',
        'createdAtMs',
        'planSnapshot',
        'rung',
        'lastAskedMs',
        'nextEligibleMs',
        'easierNext',
      });
    });
  });

  group('outcomes are written (FR-LED-03, CON-04)', () {
    LedgerEntry stored(String id) =>
        ledger.entries.firstWhere((e) => e.id == id);

    test('attempt then "I remembered it": the rung rises', () async {
      ledger.entries.add(due('a', rung: 2));
      final c = await toEnd(make());
      await c.submitAttempt('something');
      expect(c.state.screen, ScreenId.reveal);
      await c.markRemembered();
      expect(stored('a').rung, 3);
      expect(stored('a').lastAskedMs, clock.nowMillis());
      expect(stored('a').nextEligibleMs, clock.nowMillis() + 8 * day);
      expect(c.state.screen, ScreenId.closing);
    });

    test('"I did not remember it": reset to rung 1, easier next time',
        () async {
      ledger.entries.add(due('a', rung: 4));
      final c = await toEnd(make());
      await c.submitAttempt('x');
      await c.markNotRemembered();
      expect(stored('a').rung, 1);
      expect(stored('a').easierNext, isTrue);
    });

    test('an attempt with no mark holds the rung', () async {
      ledger.entries.add(due('a', rung: 3));
      final c = await toEnd(make());
      await c.submitAttempt('x');
      await c.nextReAsk();
      expect(stored('a').rung, 3);
      expect(stored('a').nextEligibleMs, clock.nowMillis() + 8 * day);
      expect(c.state.screen, ScreenId.closing);
    });

    test('a skipped item holds its rung and is not shown (OD-15)', () async {
      ledger.entries.add(due('a', rung: 3));
      final c = await toEnd(make());
      final screens = <ScreenId>[];
      final sub = c.states.listen((s) => screens.add(s.screen));
      await c.skipReAsk();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(screens, [ScreenId.closing]);
      expect(screens.contains(ScreenId.reveal), isFalse);
      expect(stored('a').rung, 3);
      expect(stored('a').lastAskedMs, clock.nowMillis());
      expect(stored('a').nextEligibleMs, clock.nowMillis() + 8 * day);
    });

    test('an empty attempt does not reveal; skip is the way out', () async {
      ledger.entries.add(due('a'));
      final c = await toEnd(make());
      await c.submitAttempt('   ');
      expect(c.state.screen, ScreenId.reask);
      expect(ledger.writes, 0);
    });

    test('the skipped item is not due again before its interval', () async {
      ledger.entries.add(due('a', rung: 2));
      final c = await toEnd(make());
      await c.skipReAsk();
      clock.advance(const Duration(days: 4) - const Duration(seconds: 1));
      final later = await toEnd(make());
      expect(later.state.screen, ScreenId.closing);
      clock.advance(const Duration(seconds: 1));
      final latest = await toEnd(make());
      expect(latest.state.screen, ScreenId.reask);
    });

    test('exit from an ask holds every due item as "skip these" would', () async {
      ledger.entries
        ..add(due('a', ageDays: 9, rung: 3))
        ..add(due('b'));
      final c = await toEnd(make());
      expect(c.state.screen, ScreenId.reask);
      final now = clock.nowMillis();

      await c.exit();

      expect(c.state.screen, ScreenId.start);
      final a = ledger.entries.firstWhere((e) => e.id == 'a');
      final b = ledger.entries.firstWhere((e) => e.id == 'b');
      expect(a.rung, 3);
      expect(b.rung, 1);
      expect(a.lastAskedMs, now);
      expect(b.lastAskedMs, now);
      expect(a.nextEligibleMs, now + Ladder.gapMs(3));
      expect(b.nextEligibleMs, now + Ladder.gapMs(1));
      expect(a.easierNext, isFalse);
      // Nothing was revealed and no new sentence was asked for.
      expect(plans.writes, 0);
    });

    test('exit from the reveal holds the item shown and the rest', () async {
      ledger.entries
        ..add(due('a', ageDays: 9, rung: 3))
        ..add(due('b'));
      final c = await toEnd(make());
      await c.submitAttempt('my attempt');
      expect(c.state.screen, ScreenId.reveal);
      final now = clock.nowMillis();

      await c.exit();

      expect(c.state.screen, ScreenId.start);
      for (final e in ledger.entries) {
        expect(e.lastAskedMs, now, reason: e.id);
        expect(e.nextEligibleMs, now + Ladder.gapMs(e.rung), reason: e.id);
      }
      expect(ledger.entries.firstWhere((e) => e.id == 'a').rung, 3);
    });

    test('a held item does not come back before its current interval',
        () async {
      ledger.entries.add(due('a', ageDays: 20, rung: 2));
      final c = await toEnd(make());
      await c.exit();
      clock.advance(Duration(milliseconds: Ladder.gapMs(2) - 1));
      final early = await toEnd(make());
      expect(early.state.screen, ScreenId.closing);
      clock.advance(const Duration(milliseconds: 1));
      final onTime = await toEnd(make());
      expect(onTime.state.screen, ScreenId.reask);
    });

    test('after the re-asks the new sentence is saved as usual', () async {
      ledger.entries.add(due('a'));
      final c = await toEnd(make());
      await c.skipReAsk();
      await c.saveSentence('limits');
      expect(ledger.entries.map((e) => e.text), contains('limits'));
      expect(ledger.entries.last.planSnapshot, neutral);
    });
  });

  group('skip these (FR-CLS-05)', () {
    test('one call reaches the new sentence with every item held', () async {
      ledger.entries
        ..add(due('a', ageDays: 9, rung: 3))
        ..add(due('b', ageDays: 8, rung: 2));
      final c = await toEnd(make());
      expect(c.state.screen, ScreenId.reask);
      await c.skipTheseReAsks();
      expect(c.state.screen, ScreenId.closing);
      for (final e in ledger.entries) {
        final was = e.id == 'a' ? 3 : 2;
        expect(e.rung, was);
        expect(e.lastAskedMs, clock.nowMillis());
        expect(e.nextEligibleMs, clock.nowMillis() + Ladder.gapMs(was));
      }
    });

    test('from the reveal: the current item is unmarked, the rest held',
        () async {
      ledger.entries
        ..add(due('a', ageDays: 9, rung: 3))
        ..add(due('b', ageDays: 8, rung: 2));
      final c = await toEnd(make());
      await c.submitAttempt('x');
      await c.skipTheseReAsks();
      expect(c.state.screen, ScreenId.closing);
      expect(ledger.entries.map((e) => e.rung), [3, 2]);
      expect(ledger.entries.every((e) => e.lastAskedMs != null), isTrue);
    });
  });

  group('the card sentence (FR-LED-08)', () {
    test('shown on the card: not asked this session, asked in a later one',
        () async {
      plans.current = const LastPlan('read chapter two', 5);
      ledger.entries.add(due('a', ageDays: 3));
      final c = make();
      await c.load();
      await c.begin();
      await c.confirmPlan('read chapter two');
      expect(c.state.screen, ScreenId.reentry);
      await c.skipReentry();
      await c.finishBlock();
      expect(c.state.screen, ScreenId.closing);
      expect(ledger.entries.single.lastAskedMs, isNull);

      // A later session with no card: the same sentence is eligible.
      plans.current = null;
      final later = make();
      await later.load();
      await later.begin();
      await later.skipPlan();
      await later.finishBlock();
      expect(later.state.screen, ScreenId.reask);
      expect(later.state.currentReAsk!.id, 'a');
    });

    test('a card that was never shown excludes nothing', () async {
      plans.current = const LastPlan('read chapter two', 5);
      ledger.entries.add(due('a', ageDays: 3));
      final c = make();
      await c.load();
      await c.begin();
      await c.skipPlan();
      await c.finishBlock();
      expect(c.state.screen, ScreenId.reask);
    });
  });

  group('cues (CON-17)', () {
    test('moving to the next item is cued once', () async {
      ledger.entries
        ..add(due('a', ageDays: 9))
        ..add(due('b', ageDays: 8));
      final c = await toEnd(make());
      final sounds = audio.played.length;
      await c.skipReAsk();
      expect(c.state.screen, ScreenId.reask);
      expect(audio.played, hasLength(sounds + 1));
      expect(haptics.pulsed, hasLength(audio.played.length));
    });

    test('an empty attempt changes nothing and plays nothing', () async {
      ledger.entries.add(due('a'));
      final c = await toEnd(make());
      final sounds = audio.played.length;
      await c.submitAttempt('');
      expect(audio.played, hasLength(sounds));
    });
  });
}
