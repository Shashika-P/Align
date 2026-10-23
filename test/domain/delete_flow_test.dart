import 'package:align/core/copy.dart';
import 'package:align/core/store.dart';
import 'package:align/data/app_data_eraser.dart';
import 'package:align/data/v4_block_store.dart';
import 'package:align/data/v4_ledger_store.dart';
import 'package:align/data/v4_store.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/block_state.dart';
import 'package:align/domain/ladder.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/domain/session_flow.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/v3_fixtures.dart';

/// WP5: the Ledger screen and the two deletions (DR-04, DR-05, FR-LED-07,
/// FR-SET-01) and the exit from a re-ask (ruling 5).
void main() {
  final neutral = Copy.planNeutralDefault.text;

  LedgerEntry entry(String text, int atMs, {String plan = 'a plan'}) =>
      LedgerEntry.create(createdAtMs: atMs, text: text, planSnapshot: plan);

  SessionController controllerOver(
    MemoryStore store, {
    StepClock? clock,
  }) {
    final v4 = V4Store(store);
    return SessionController(
      plans: V4PlanStore(v4),
      ledger: V4LedgerStore(v4),
      blocks: V4BlockStore(v4),
      eraser: AppDataEraser(store),
      lock: FakeScreenLock(),
      clock: clock ?? StepClock(),
      audio: FakeAudio(),
      haptics: FakeHaptics(),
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
  }

  group('the machine (ARC-07)', () {
    FlowState at(ScreenId id) => FlowState(screen: id, planText: 'p');

    test(
        'Settings opens the Ledger screen and the Ledger screen exits back to '
        'Settings', () {
      final open =
          SessionFlow.transition(at(ScreenId.settings), const OpenLedger());
      expect(open.state.screen, ScreenId.ledger);
      expect(open.effects, isEmpty);

      final back = SessionFlow.transition(at(ScreenId.ledger), const Exit());
      expect(back.state.screen, ScreenId.settings);
      expect(back.effects, isEmpty);
    });

    test('delete all goes from Settings to a fresh Start and erases', () {
      final step =
          SessionFlow.transition(at(ScreenId.settings), const DeleteAll());
      expect(step.state.screen, ScreenId.start);
      expect(step.state.savedText, isNull);
      expect(step.state.planText, isEmpty);
      expect(step.effects.whereType<EraseAll>(), hasLength(1));
    });

    test('delete all and the Ledger link are ignored anywhere else', () {
      for (final id in ScreenId.values.where((i) => i != ScreenId.settings)) {
        final del = SessionFlow.transition(at(id), const DeleteAll());
        expect(del.effects.whereType<EraseAll>(), isEmpty, reason: id.name);
        final open = SessionFlow.transition(at(id), const OpenLedger());
        if (id != ScreenId.ledger) {
          expect(open.state.screen, isNot(ScreenId.ledger), reason: id.name);
        }
      }
    });
  });

  group('leaving a re-ask with the exit control (ruling 5)', () {
    final a = entry('a', 1000);
    final b = entry('b', 2000);
    final c = entry('c', 3000);

    FlowState asking(ScreenId id, {int index = 0}) => FlowState(
          screen: id,
          planText: 'p',
          reAsks: [a, b, c],
          reAskIndex: index,
        );

    test('from the ask, every remaining item is held and nothing is revealed',
        () {
      final step = SessionFlow.transition(asking(ScreenId.reask), const Exit());
      expect(step.state.screen, ScreenId.start);
      expect(step.state.reAsks, isEmpty);
      final outcomes = step.effects.whereType<AskOutcome>().toList();
      expect(outcomes.map((o) => o.entry.id), [a.id, b.id, c.id]);
      expect(
        outcomes.map((o) => o.outcome),
        everyElement(ReAskOutcome.skipped),
      );
    });

    test('from the reveal, the item shown counts as answered, the rest held',
        () {
      final step = SessionFlow.transition(
        asking(ScreenId.reveal, index: 1),
        const Exit(),
      );
      expect(step.state.screen, ScreenId.start);
      final outcomes = step.effects.whereType<AskOutcome>().toList();
      expect(outcomes.map((o) => o.entry.id), [b.id, c.id]);
      expect(outcomes.first.outcome, ReAskOutcome.unmarked);
      expect(outcomes.last.outcome, ReAskOutcome.skipped);
    });

    test(
        'through the controller the rung is unchanged and the next ask is one '
        'current interval away', () async {
      final clock = StepClock(1700000000000);
      final ledger = InMemoryLedgerStore();
      final rung3 = LedgerEntry(
        id: 'r3',
        text: 'rung three',
        createdAtMs: clock.nowMillis() - 60 * Ladder.dayMs,
        planSnapshot: '',
        rung: 3,
        lastAskedMs: clock.nowMillis() - 9 * Ladder.dayMs,
        nextEligibleMs: clock.nowMillis() - Ladder.dayMs,
      );
      final rung1 = entry('rung one', clock.nowMillis() - 30 * Ladder.dayMs);
      ledger.entries.addAll([rung1, rung3]);
      final c = SessionController(
        plans: InMemoryPlanStore(),
        ledger: ledger,
        blocks: InMemoryBlockStore(),
        eraser: InMemoryDataEraser(),
        lock: FakeScreenLock(),
        clock: clock,
        audio: FakeAudio(),
        haptics: FakeHaptics(),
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
      await c.load();
      await c.begin();
      await c.skipPlan();
      await c.finishBlock();
      expect(c.state.screen, ScreenId.reask);

      await c.exit();

      expect(c.state.screen, ScreenId.start);
      final now = clock.nowMillis();
      for (final e in ledger.entries) {
        expect(e.lastAskedMs, now, reason: e.id);
        expect(e.nextEligibleMs, now + Ladder.gapMs(e.rung), reason: e.id);
      }
      expect(ledger.entries.firstWhere((e) => e.id == 'r3').rung, 3);
      expect(ledger.entries.firstWhere((e) => e.id == rung1.id).rung, 1);
    });
  });

  group('delete one sentence (DR-04)', () {
    test('it is gone from storage, text and ladder state with it', () async {
      final store = MemoryStore();
      final v4 = V4Store(store);
      final ledger = V4LedgerStore(v4);
      final keep = entry('keep this one', 1000);
      final drop = entry('drop this one', 2000);
      await ledger.add(keep);
      await ledger.add(drop);

      final c = controllerOver(store);
      await c.load();
      await c.deleteEntry(drop.id);

      expect((await ledger.load()).map((e) => e.id), [keep.id]);
      expect(
        store.getString('align4.ledger')!.contains('drop this one'),
        isFalse,
      );
      expect((await c.ledgerEntries()).map((e) => e.id), [keep.id]);
    });

    test('deleting an unknown id changes nothing', () async {
      final ledger = InMemoryLedgerStore()..entries.add(entry('x', 1));
      final c = SessionController(
        plans: InMemoryPlanStore(),
        ledger: ledger,
        blocks: InMemoryBlockStore(),
        eraser: InMemoryDataEraser(),
        lock: FakeScreenLock(),
        clock: StepClock(),
        audio: FakeAudio(),
        haptics: FakeHaptics(),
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
      await c.load();
      await c.deleteEntry('nope');
      expect(ledger.entries, hasLength(1));
      expect(ledger.writes, 0);
    });

    test('the re-entry card never shows a deleted sentence', () async {
      final store = MemoryStore();
      final v4 = V4Store(store);
      await V4PlanStore(v4).save(const LastPlan('read chapter two', 5));
      final older = entry('older sentence', 1000);
      final newest = entry('newest sentence', 2000);
      await V4LedgerStore(v4).add(older);
      await V4LedgerStore(v4).add(newest);

      final c = controllerOver(store);
      await c.load();
      await c.deleteEntry(newest.id);
      await c.begin();
      await c.confirmPlan('read chapter two');

      expect(c.state.screen, ScreenId.reentry);
      expect(c.state.card!.sentence, 'older sentence');
    });

    test('deleting the only sentence leaves no card', () async {
      final store = MemoryStore();
      final v4 = V4Store(store);
      await V4PlanStore(v4).save(const LastPlan('read chapter two', 5));
      final only = entry('only sentence', 1000);
      await V4LedgerStore(v4).add(only);
      final c = controllerOver(store);
      await c.load();
      await c.deleteEntry(only.id);
      await c.begin();
      await c.confirmPlan('read chapter two');
      expect(c.state.screen, ScreenId.block);
    });
  });

  group('delete all data (DR-05)', () {
    /// A device that has been used: a v3 store plus v4 records of every kind.
    /// A saved block would reopen on the paused screen, so the controller tests
    /// leave it out and the eraser test below covers it.
    Future<MemoryStore> usedDevice({bool withBlock = false}) async {
      final store = realShapedV3();
      final v4 = V4Store(store);
      await V4PlanStore(v4).save(const LastPlan('read chapter two', 5));
      await V4LedgerStore(v4).add(entry('a v4 sentence', 1700550000000));
      await V4SettingsStore(v4).markFirstSessionDone();
      if (withBlock) {
        await V4BlockStore(v4).save(
          const BlockSnapshot(
            state: BlockRunState.paused,
            countedMs: 1000,
            lengthMs: 2700000,
            planSnapshot: 'read chapter two',
          ),
        );
      }
      await v4.write('migration', {'from': 3});
      return store;
    }

    bool owned(String k) =>
        k.startsWith('align4.') || realShapedV3().keys.contains(k);

    test('no key the app owns remains, v4 or v3', () async {
      final store = await usedDevice();
      expect(store.keys.where(owned), isNotEmpty);

      final c = controllerOver(store);
      await c.load();
      await c.openSettings();
      await c.deleteAllData();

      expect(
        store.keys.where(owned),
        isEmpty,
        reason: 'left: ${store.keys.where(owned)}',
      );
      expect(store.keys, isEmpty);
    });

    test('the kept v3 keys and the sentences in v3 form go too', () async {
      final store = realShapedV3(); // never migrated
      final c = controllerOver(store);
      await c.load();
      await c.openSettings();
      await c.deleteAllData();
      for (final k in [
        'ledger_entries',
        'sound_on',
        'haptics_on',
        'reduce_motion',
        'block_minutes',
        'seen_why',
        'review_pace',
        'open_blocks',
        'cue_on',
        'cue_hour',
        'lock_until_ms',
        'lock_goal',
        'ask_did_it_land',
        'session_count',
        'sc_corsi',
      ]) {
        expect(store.keys, isNot(contains(k)), reason: k);
      }
    });

    test('the screen is Start, with nothing carried in memory', () async {
      final store = await usedDevice();
      final c = controllerOver(store);
      await c.load();
      await c.openSettings();
      await c.deleteAllData();
      expect(c.state.screen, ScreenId.start);
      expect(c.state.savedText, isNull);

      // The same controller, straight away: a first session.
      await c.begin();
      expect(c.state.screen, ScreenId.plan);
      expect(c.state.planText, neutral);
      await c.confirmPlan(neutral);
      expect(c.state.screen, ScreenId.block, reason: 'no re-entry card');
    });

    test(
        'the next launch shows Start with no card and no re-asks, as a first '
        'session with default settings', () async {
      final store = await usedDevice();
      final first = controllerOver(store);
      await first.load();
      await first.openSettings();
      await first.deleteAllData();

      final clock = StepClock(1700000000000 + 400 * Ladder.dayMs);
      final next = controllerOver(store, clock: clock);
      await next.load();
      expect(next.state.screen, ScreenId.start);

      await next.begin();
      expect(next.state.planText, neutral);
      await next.confirmPlan(neutral);
      expect(next.state.screen, ScreenId.block, reason: 'no re-entry card');
      await next.finishBlock();
      expect(next.state.screen, ScreenId.closing, reason: 'no re-asks');

      final settings = await V4SettingsStore(V4Store(store)).load();
      expect(settings.firstSessionDone, isFalse);
      expect(await V4BlockStore(V4Store(store)).load(), isNull);
    });

    test('a saved block, the migration marker and settings go too', () async {
      final store = await usedDevice(withBlock: true);
      expect(store.keys, contains('align4.block'));
      await AppDataEraser(store).eraseAll();
      expect(store.keys, isEmpty);
    });

    test('a key that is not the app\'s own is left alone', () async {
      final store = await usedDevice();
      await store.setString('some.other.plugin', 'keep');
      await AppDataEraser(store).eraseAll();
      expect(store.keys, {'some.other.plugin'});
    });
  });
}
