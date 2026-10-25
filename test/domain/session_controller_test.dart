import 'dart:io';

import 'package:align/domain/age_profile.dart';
import 'package:align/domain/block_state.dart';
import 'package:align/domain/cue_ports.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/domain/session_flow.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/scan.dart';

void main() {
  const neutral = 'Close everything. Write what you already remember.';
  late InMemoryPlanStore plans;
  late InMemoryLedgerStore ledger;
  late InMemoryBlockStore blocks;
  late FakeScreenLock lock;
  late FakeAudio audio;
  late FakeHaptics haptics;
  late StepClock clock;
  late int leftApp;

  SessionController make() => SessionController(
        plans: plans,
        ledger: ledger,
        blocks: blocks,
        eraser: InMemoryDataEraser(),
        lock: lock,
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
        onLeaveApp: () => leftApp++,
      );

  SessionController make90() => SessionController(
        plans: plans,
        ledger: ledger,
        blocks: blocks,
        eraser: InMemoryDataEraser(),
        lock: lock,
        clock: clock,
        audio: audio,
        haptics: haptics,
        profile: const AgeProfile(
          id: 'long',
          blockMinutes: 90,
          wordingSet: 'default',
          closingFormat: 'one_sentence',
          reAskCap: 2,
        ),
        neutralDefaultPlan: neutral,
        onLeaveApp: () => leftApp++,
      );

  setUp(() {
    plans = InMemoryPlanStore();
    ledger = InMemoryLedgerStore();
    blocks = InMemoryBlockStore();
    lock = FakeScreenLock();
    audio = FakeAudio();
    haptics = FakeHaptics();
    clock = StepClock();
    leftApp = 0;
  });

  group('pre-fill (FR-PLN-02)', () {
    test('first session: the neutral default', () async {
      final c = make();
      await c.load();
      await c.begin();
      expect(c.state.screen, ScreenId.plan);
      expect(c.state.planText, neutral);
    });

    test('later: the last plan, not anything else', () async {
      plans.current = const LastPlan('read chapter two', 5);
      final c = make();
      await c.load();
      await c.begin();
      expect(c.state.planText, 'read chapter two');
    });
  });

  group('writes (DR-06)', () {
    test('confirming saves one record with the time from the clock', () async {
      final c = make();
      await c.load();
      await c.begin();
      await c.confirmPlan('read chapter two');
      expect(plans.writes, 1);
      expect(plans.current!.text, 'read chapter two');
      expect(plans.current!.atMs, clock.nowMillis());
      expect(c.state.screen, ScreenId.block);
    });

    test('skip, exit, settings and the rest of the session write nothing',
        () async {
      final c = make();
      await c.load();
      await c.openSettings();
      await c.exit();
      await c.begin();
      await c.skipPlan();
      await c.finishBlock();
      await c.skipClosing();
      await c.begin();
      await c.exit();
      expect(plans.writes, 0);
      expect(ledger.writes, 0);
    });
  });

  group('cues (CON-17)', () {
    test('a state change plays one sound and one haptic', () async {
      final c = make();
      await c.load();
      await c.begin();
      expect(audio.played, hasLength(1));
      expect(haptics.pulsed, hasLength(1));
      await c.confirmPlan('x');
      expect(audio.played, hasLength(2));
      expect(haptics.pulsed, hasLength(2));
    });

    test('an event that changes nothing plays nothing', () async {
      final c = make();
      await c.load();
      await c.finishBlock();
      await c.skipPlan();
      expect(audio.played, isEmpty);
      expect(haptics.pulsed, isEmpty);
    });
  });

  group('leaving', () {
    test('exit at Start asks the shell to leave the app, once', () async {
      final c = make();
      await c.load();
      await c.exit();
      expect(leftApp, 1);
      expect(c.state.screen, ScreenId.start);
    });

    test('exit elsewhere does not leave the app', () async {
      final c = make();
      await c.load();
      await c.begin();
      await c.exit();
      expect(leftApp, 0);
      expect(c.state.screen, ScreenId.start);
    });
  });

  group('the block runs on clock timestamps (FR-BLK-01, FR-BLK-05)', () {
    Future<SessionController> inBlock() async {
      final c = make();
      await c.load();
      await c.begin();
      await c.confirmPlan('read chapter two');
      return c;
    }

    test('the block starts when the plan is confirmed', () async {
      final c = await inBlock();
      final t = c.blockTimer!;
      expect(t.lengthMs, 45 * 60000);
      expect(t.isRunning, isTrue);
      expect(t.countedAt(clock.nowMillis()), 0);
    });

    test('there is no block timer outside the block', () async {
      final c = make();
      await c.load();
      expect(c.blockTimer, isNull);
      await c.begin();
      expect(c.blockTimer, isNull);
    });

    test('a check before the end changes nothing and plays nothing', () async {
      final c = await inBlock();
      final cues = audio.played.length;
      clock.advance(const Duration(minutes: 44, seconds: 59));
      await c.checkBlock();
      expect(c.state.screen, ScreenId.block);
      expect(audio.played, hasLength(cues));
    });

    test('one jump past the end is enough: no ticks are counted', () async {
      final c = await inBlock();
      clock.advance(const Duration(hours: 3));
      await c.checkBlock();
      expect(c.state.screen, ScreenId.closing);
    });

    test('block end plays one sound and one haptic, once (FR-BLK-05)',
        () async {
      final c = await inBlock();
      final sounds = audio.played.length;
      final pulses = haptics.pulsed.length;
      clock.advance(const Duration(minutes: 45));
      await c.checkBlock();
      await c.checkBlock();
      expect(c.state.screen, ScreenId.closing);
      expect(audio.played, hasLength(sounds + 1));
      expect(haptics.pulsed, hasLength(pulses + 1));
    });

    test('a check outside the block does nothing', () async {
      final c = make();
      await c.load();
      clock.advance(const Duration(hours: 2));
      await c.checkBlock();
      expect(c.state.screen, ScreenId.start);
      expect(audio.played, isEmpty);
    });

    test('exiting drops the block; the next one times from its own start',
        () async {
      final c = await inBlock();
      await c.exit();
      expect(c.blockTimer, isNull);
      clock.advance(const Duration(hours: 1));
      await c.checkBlock();
      expect(c.state.screen, ScreenId.start);
      await c.begin();
      await c.confirmPlan('again');
      expect(c.blockTimer!.countedAt(clock.nowMillis()), 0);
    });

    test('finishing early goes to the closing step', () async {
      final c = await inBlock();
      await c.finishBlock();
      expect(c.state.screen, ScreenId.closing);
      expect(c.blockTimer, isNull);
    });

    test('a killed app keeps no Ledger record and no last-plan change',
        () async {
      await inBlock();
      final planWrites = plans.writes;
      final fresh = make();
      await fresh.load();
      expect(ledger.writes, 0);
      expect(plans.writes, planWrites);
    });
  });

  group('SC-01 and SC-06 end to end under a stepped clock', () {
    Future<SessionController> toClosing() async {
      final c = make();
      await c.load();
      await c.begin();
      await c.confirmPlan('read chapter two');
      clock.advance(const Duration(minutes: 45));
      await c.checkBlock();
      expect(c.state.screen, ScreenId.closing);
      return c;
    }

    test('a typed sentence is saved with the plan snapshot and the clock time',
        () async {
      final c = await toClosing();
      await c.saveSentence('the chain rule');
      expect(c.state.screen, ScreenId.start);
      expect(c.state.savedText, 'the chain rule');
      final e = ledger.entries.single;
      expect(e.text, 'the chain rule');
      expect(e.planSnapshot, 'read chapter two');
      expect(e.createdAtMs, clock.nowMillis());
      expect(e.rung, 1);
    });

    test('nothing comes to mind creates no record and changes no store',
        () async {
      final c = await toClosing();
      final planWrites = plans.writes;
      await c.nothingComesToMind();
      expect(c.state.screen, ScreenId.start);
      expect(ledger.writes, 0);
      expect(plans.writes, planWrites);
      expect(c.state.savedText, isNull);
    });

    test('skip creates no record', () async {
      final c = await toClosing();
      await c.skipClosing();
      expect(c.state.screen, ScreenId.start);
      expect(ledger.writes, 0);
    });

    test('an empty sentence is not saved and the step stays', () async {
      final c = await toClosing();
      await c.saveSentence('   ');
      expect(c.state.screen, ScreenId.closing);
      expect(ledger.writes, 0);
    });

    test('the last plan is untouched by the closing step', () async {
      final c = await toClosing();
      final before = plans.current;
      await c.saveSentence('limits');
      expect(plans.current, same(before));
    });

    test('a skipped plan: the snapshot is the pre-fill in force', () async {
      final c = make();
      await c.load();
      await c.begin();
      await c.skipPlan();
      clock.advance(const Duration(minutes: 45));
      await c.checkBlock();
      await c.saveSentence('limits');
      expect(ledger.entries.single.planSnapshot, neutral);
    });
  });

  group('WP3: pause, interruption and kill-restore (FR-BLK-03..06)', () {
    const minute = 60000;

    Future<SessionController> inBlock({SessionController? c}) async {
      final ctl = c ?? make();
      await ctl.load();
      await ctl.begin();
      await ctl.confirmPlan('read chapter two');
      return ctl;
    }

    /// Time passing with the screen's once-a-second check, as on a device.
    Future<void> run(SessionController c, Duration d) async {
      for (var i = 0; i < d.inSeconds; i++) {
        clock.advance(const Duration(seconds: 1));
        await c.checkBlock();
      }
    }

    int counted(SessionController c) =>
        c.blockTimer!.countedAt(clock.nowMillis());

    test(
        'SC-05: run 10 minutes, pause 30, resume: 10 minutes counted, same '
        'position', () async {
      final c = await inBlock();
      await run(c, const Duration(minutes: 10));
      final before = c.blockTimer!.fraction(clock.nowMillis());
      await c.pauseBlock();
      expect(c.state.screen, ScreenId.paused);
      expect(c.state.pauseReason, PauseReason.paused);
      expect(counted(c), 10 * minute);

      clock.advance(const Duration(minutes: 30));
      await c.checkBlock();
      expect(c.state.screen, ScreenId.paused, reason: 'never ends by itself');
      expect(counted(c), 10 * minute);

      await c.resumeBlock();
      expect(c.state.screen, ScreenId.block);
      expect(counted(c), 10 * minute);
      expect(c.blockTimer!.fraction(clock.nowMillis()), before);
      expect(c.blockTimer!.remainingMs(clock.nowMillis()), 35 * minute);
    });

    test('pausing neither expires nor extends the block', () async {
      final c = await inBlock();
      await run(c, const Duration(minutes: 44));
      await c.pauseBlock();
      clock.advance(const Duration(hours: 5));
      await c.resumeBlock();
      await c.checkBlock();
      expect(c.state.screen, ScreenId.block);
      await run(c, const Duration(seconds: 59));
      expect(c.state.screen, ScreenId.block);
      await run(c, const Duration(seconds: 1));
      expect(c.state.screen, ScreenId.closing, reason: '45 minutes counted');
    });

    test('pause and resume write only the block record', () async {
      final c = await inBlock();
      final planWrites = plans.writes;
      await c.pauseBlock();
      await c.resumeBlock();
      await c.pauseBlock();
      expect(ledger.writes, 0);
      expect(plans.writes, planWrites);
      expect(blocks.current!.state, BlockRunState.paused);
    });

    test('every control-driven change is cued once', () async {
      final c = await inBlock();
      final sounds = audio.played.length;
      await c.pauseBlock();
      await c.resumeBlock();
      await c.pauseBlock();
      await c.endBlock();
      expect(audio.played, hasLength(sounds + 4));
      expect(haptics.pulsed, hasLength(audio.played.length));
      expect(audio.played.last, CueSound.close);
    });

    group('the lock is the immersive screen (FR-BLK-03)', () {
      test(
          'held in the block, released on the paused screen, held again on '
          'resume', () async {
        final c = make();
        await c.load();
        expect(lock.immersive, isTrue);
        await c.begin();
        await c.confirmPlan('x');
        expect(lock.immersive, isTrue);
        await c.pauseBlock();
        expect(lock.immersive, isFalse);
        await c.resumeBlock();
        expect(lock.immersive, isTrue);
        await c.interrupt();
        expect(lock.immersive, isFalse);
        await c.endBlock();
        expect(lock.immersive, isTrue);
      });

      test('a restored block opens with the lock released', () async {
        await run(await inBlock(), const Duration(seconds: 30));
        lock.calls.clear();
        final fresh = make();
        await fresh.load();
        expect(fresh.state.screen, ScreenId.paused);
        expect(lock.immersive, isFalse);
        await fresh.exit();
        expect(lock.immersive, isTrue);
      });
    });

    group('an interruption (FR-BLK-04)', () {
      test('freezes the count, persists at once and is silent while away',
          () async {
        final c = await inBlock();
        await run(c, const Duration(seconds: 7));
        final sounds = audio.played.length;
        final pulses = haptics.pulsed.length;
        await c.interrupt();
        expect(c.state.screen, ScreenId.paused);
        expect(c.state.pauseReason, PauseReason.interrupted);
        expect(counted(c), 7000);
        expect(blocks.current!.state, BlockRunState.interrupted);
        expect(blocks.current!.countedMs, 7000, reason: 'nothing lost');
        expect(audio.played, hasLength(sounds));
        expect(haptics.pulsed, hasLength(pulses));
        clock.advance(const Duration(hours: 2));
        expect(counted(c), 7000);
      });

      test(
          'on return the paused screen is announced once, with a settle '
          'sound and a light pulse', () async {
        final c = await inBlock();
        await c.interrupt();
        final sounds = audio.played.length;
        await c.announceReturn();
        await c.announceReturn();
        expect(audio.played.skip(sounds), [CueSound.settle]);
        expect(haptics.pulsed.last, CueHaptic.light);
        expect(haptics.pulsed, hasLength(audio.played.length));
      });

      test('resuming first means there is nothing left to announce', () async {
        final c = await inBlock();
        await c.interrupt();
        await c.resumeBlock();
        final sounds = audio.played.length;
        await c.announceReturn();
        expect(audio.played, hasLength(sounds));
      });

      test('an interruption outside the block does nothing to the block',
          () async {
        final c = make();
        await c.load();
        await c.interrupt();
        expect(c.state.screen, ScreenId.start);
        expect(blocks.writes, 0);
      });
    });

    group('a killed process (FR-BLK-03, FR-BLK-04, SC-05)', () {
      test(
          'while running: restores paused at the last checkpoint, losing at '
          'most the checkpoint interval and a tick', () async {
        final c = await inBlock();
        await run(c, const Duration(minutes: 10, seconds: 14));
        final reached = counted(c);
        // The process dies here: nothing else is written.
        final fresh = make();
        await fresh.load();
        expect(fresh.state.screen, ScreenId.paused);
        expect(fresh.state.pauseReason, PauseReason.interrupted);
        expect(fresh.state.planText, 'read chapter two');
        final restored = fresh.blockTimer!.countedAt(clock.nowMillis());
        expect(restored, lessThanOrEqualTo(reached));
        expect(
          reached - restored,
          lessThanOrEqualTo(BlockCheckpoint.intervalMs + 1000),
        );
        expect(restored, 10 * minute, reason: 'the 15 s checkpoints');
      });

      test('the dead time is not counted, however long the app stayed dead',
          () async {
        final c = await inBlock();
        await run(c, const Duration(minutes: 3));
        clock.advance(const Duration(days: 2));
        final fresh = make();
        await fresh.load();
        expect(fresh.blockTimer!.countedAt(clock.nowMillis()), 3 * minute);
      });

      test('while paused: restores the exact position', () async {
        final c = await inBlock();
        await run(c, const Duration(minutes: 10, seconds: 3));
        await c.pauseBlock();
        final at = counted(c);
        clock.advance(const Duration(minutes: 30));
        final fresh = make();
        await fresh.load();
        expect(fresh.state.screen, ScreenId.paused);
        expect(fresh.state.pauseReason, PauseReason.paused);
        expect(fresh.blockTimer!.countedAt(clock.nowMillis()), at);
        expect(at, 10 * minute + 3000);
      });

      test(
          'offers resume and end, and writes no record until the closing '
          'step is saved', () async {
        await run(await inBlock(), const Duration(minutes: 10));
        final planWrites = plans.writes;
        final fresh = make();
        await fresh.load();
        expect(ledger.writes, 0);
        expect(plans.writes, planWrites);

        await fresh.resumeBlock();
        expect(fresh.state.screen, ScreenId.block);
        expect(fresh.blockTimer!.countedAt(clock.nowMillis()), 10 * minute);
        clock.advance(const Duration(minutes: 5));
        expect(fresh.blockTimer!.countedAt(clock.nowMillis()), 15 * minute);
        await fresh.checkBlock();
        expect(ledger.writes, 0);
      });

      test(
          'End from the restored screen reaches a closing step that saves '
          'with the plan', () async {
        await run(await inBlock(), const Duration(minutes: 10));
        final fresh = make();
        await fresh.load();
        await fresh.endBlock();
        expect(fresh.state.screen, ScreenId.closing);
        expect(blocks.current, isNull);
        expect(ledger.writes, 0);
        await fresh.saveSentence('limits');
        expect(ledger.entries.single.planSnapshot, 'read chapter two');
        expect(ledger.entries.single.text, 'limits');
      });

      test('exit from the restored screen leaves nothing to restore', () async {
        await run(await inBlock(), const Duration(minutes: 10));
        final fresh = make();
        await fresh.load();
        await fresh.exit();
        expect(fresh.state.screen, ScreenId.start);
        final again = make();
        await again.load();
        expect(again.state.screen, ScreenId.start);
        expect(again.blockTimer, isNull);
      });

      test('the restored screen is announced once', () async {
        await run(await inBlock(), const Duration(seconds: 30));
        final fresh = make();
        await fresh.load();
        final sounds = audio.played.length;
        await fresh.announceReturn();
        await fresh.announceReturn();
        expect(audio.played.skip(sounds), [CueSound.settle]);
      });

      test('an unreadable record opens on Start and is dropped', () async {
        blocks.current = const BlockSnapshot(
          state: BlockRunState.running,
          countedMs: -1,
          lengthMs: 0,
          planSnapshot: '',
        );
        final fresh = make();
        await fresh.load();
        expect(fresh.state.screen, ScreenId.start);
        expect(blocks.current, isNull);
      });
    });

    group('exit in every block state (FR-BLK-02, CON-07)', () {
      test(
          'running, paused and interrupted each leave for Start and clear '
          'the record', () async {
        for (final how in <Future<void> Function(SessionController)>[
          (c) async {},
          (c) => c.pauseBlock(),
          (c) => c.interrupt(),
        ]) {
          final c = await inBlock();
          await how(c);
          await c.exit();
          expect(c.state.screen, ScreenId.start);
          expect(c.blockTimer, isNull);
          expect(blocks.current, isNull);
        }
      });

      test('finishing and the block ending both clear the record', () async {
        final c = await inBlock();
        await c.finishBlock();
        expect(blocks.current, isNull);
        final d = await inBlock();
        clock.advance(const Duration(minutes: 45));
        await d.checkBlock();
        expect(d.state.screen, ScreenId.closing);
        expect(blocks.current, isNull);
      });
    });

    group('persistence interval (not evidence-based)', () {
      test('is 15 s of counted running time', () {
        expect(BlockCheckpoint.intervalMs, 15000);
      });

      test(
          'the block is written at its start, then once per interval, not on '
          'every tick', () async {
        final c = await inBlock();
        expect(blocks.writes, 1);
        await run(c, const Duration(seconds: 14));
        expect(blocks.writes, 1);
        await run(c, const Duration(seconds: 1));
        expect(blocks.writes, 2);
        expect(blocks.current!.countedMs, 15000);
        await run(c, const Duration(seconds: 30));
        expect(blocks.writes, 4);
      });

      test('paused time never triggers a checkpoint', () async {
        final c = await inBlock();
        await c.pauseBlock();
        final writes = blocks.writes;
        clock.advance(const Duration(hours: 1));
        await c.checkBlock();
        expect(blocks.writes, writes);
      });
    });

    group('no break at any length (FR-BLK-06, RMV-15)', () {
      test('a 60-minute run shows no prompt, plays no cue, schedules nothing',
          () async {
        final c = make90();
        await c.load();
        await c.begin();
        await c.confirmPlan('x');
        final seen = <ScreenId>[];
        final sub = c.states.listen((s) => seen.add(s.screen));
        final sounds = audio.played.length;
        final pulses = haptics.pulsed.length;
        await run(c, const Duration(minutes: 60));
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();
        expect(c.state.screen, ScreenId.block);
        expect(seen, isEmpty, reason: 'no screen change, so no break prompt');
        expect(audio.played, hasLength(sounds));
        expect(haptics.pulsed, hasLength(pulses));
        expect(
          blocks.writes,
          lessThanOrEqualTo(60 * 60 ~/ 15 + 2),
          reason: 'checkpoints only',
        );
      });

      test('there is no break screen, event, state, stored field or timer',
          () async {
        final names = <String>[
          ...ScreenId.values.map((e) => e.name),
          ...FlowEventKind.values.map((e) => e.name),
          ...BlockRunState.values.map((e) => e.name),
          ...PauseReason.values.map((e) => e.name),
        ];
        expect(names.where((n) => n.toLowerCase().contains('break')), isEmpty);
        await inBlock();
        final keys = blocks.current!.toJson().keys;
        expect(keys.where((k) => k.toLowerCase().contains('break')), isEmpty);
        for (final f in Directory('lib/domain').listSync().whereType<File>()) {
          final code = stripComments(f.readAsStringSync());
          expect(
            RegExp(r'\bTimer\b|\w*[Bb]reak[A-Z]\w*|breakAt|breakMs')
                .hasMatch(code),
            isFalse,
            reason: '${f.path} schedules or names a break',
          );
        }
      });
    });

    test('the closing step works after a short block (End at 10 of 45)',
        () async {
      final c = await inBlock();
      await run(c, const Duration(minutes: 10));
      await c.pauseBlock();
      await c.endBlock();
      expect(c.state.screen, ScreenId.closing);
      await c.saveSentence('the chain rule');
      expect(ledger.entries.single.text, 'the chain rule');
      expect(ledger.entries.single.planSnapshot, 'read chapter two');
    });
  });

  group('SC-02 and SC-04: the repeat session and the re-entry card', () {
    LedgerEntry written(int at) => LedgerEntry.create(
          createdAtMs: at,
          text: 'the chain rule',
          planSnapshot: 'read chapter two',
        );

    Future<SessionController> repeat() async {
      plans.current = const LastPlan('read chapter two', 5);
      ledger.entries.add(written(clock.nowMillis() - 3 * 86400000));
      final c = make();
      await c.load();
      await c.begin();
      return c;
    }

    test('the card follows the plan when a plan and a sentence both exist',
        () async {
      final c = await repeat();
      expect(c.state.card!.sentence, 'the chain rule');
      await c.confirmPlan('read chapter two');
      expect(c.state.screen, ScreenId.reentry);
      expect(c.blockTimer, isNull);
      expect(c.cardTimer, isNotNull);
    });

    test('no card in a first session', () async {
      final c = make();
      await c.load();
      await c.begin();
      await c.confirmPlan('x');
      expect(c.state.screen, ScreenId.block);
      expect(c.cardTimer, isNull);
    });

    test('no saved last plan means no card, even with a sentence', () async {
      ledger.entries.add(written(1));
      final c = make();
      await c.load();
      await c.begin();
      expect(c.state.card, isNull);
      await c.confirmPlan('x');
      expect(c.state.screen, ScreenId.block);
    });

    test('a saved plan but no sentence means no card', () async {
      plans.current = const LastPlan('read chapter two', 5);
      final c = make();
      await c.load();
      await c.begin();
      await c.confirmPlan('x');
      expect(c.state.screen, ScreenId.block);
    });

    test('a sentence just written shows on the next card', () async {
      plans.current = const LastPlan('read chapter two', 5);
      final c = make();
      await c.load();
      await c.begin();
      await c.skipPlan();
      await c.finishBlock();
      await c.saveSentence('limits');
      await c.begin();
      expect(c.state.card!.sentence, 'limits');
    });

    test('the card advances to the block at ten seconds, with no input',
        () async {
      final c = await repeat();
      await c.confirmPlan('read chapter two');
      clock.advance(const Duration(seconds: 9, milliseconds: 999));
      await c.checkCard();
      expect(c.state.screen, ScreenId.reentry);
      clock.advance(const Duration(milliseconds: 1));
      await c.checkCard();
      expect(c.state.screen, ScreenId.block);
      expect(c.blockTimer!.countedAt(clock.nowMillis()), 0);
      expect(c.cardTimer, isNull);
    });

    test('one jump far past ten seconds is enough, and fires once', () async {
      final c = await repeat();
      await c.confirmPlan('read chapter two');
      clock.advance(const Duration(minutes: 5));
      final cues = audio.played.length;
      await c.checkCard();
      await c.checkCard();
      expect(c.state.screen, ScreenId.block);
      expect(audio.played, hasLength(cues + 1));
    });

    test('a check outside the card does nothing', () async {
      final c = make();
      await c.load();
      clock.advance(const Duration(minutes: 5));
      await c.checkCard();
      expect(c.state.screen, ScreenId.start);
    });

    test('skip goes to the block and writes nothing (FR-OPN-04)', () async {
      final c = await repeat();
      await c.confirmPlan('read chapter two');
      final planWrites = plans.writes;
      final ledgerWrites = ledger.writes;
      await c.skipReentry();
      expect(c.state.screen, ScreenId.block);
      expect(plans.writes, planWrites);
      expect(ledger.writes, ledgerWrites);
    });

    test(
        'an interruption on the card returns to the plan: no write, no '
        'resume, no flag (FR-OPN-03, SC-04)', () async {
      final c = await repeat();
      await c.confirmPlan('read chapter two');
      final planWrites = plans.writes;
      final ledgerWrites = ledger.writes;
      await c.interrupt();
      expect(c.state.screen, ScreenId.plan);
      expect(c.state.planText, 'read chapter two');
      expect(c.cardTimer, isNull);
      expect(plans.writes, planWrites);
      expect(ledger.writes, ledgerWrites);
      // Nothing was remembered about the interruption: a new controller on the
      // same stores starts clean.
      final fresh = make();
      await fresh.load();
      expect(fresh.state.screen, ScreenId.start);
    });

    test('the breathing offer is ignorable and leaves for the block', () async {
      final c = await repeat();
      await c.confirmPlan('read chapter two');
      await c.openBreathing();
      expect(c.state.screen, ScreenId.breathing);
      expect(c.cardTimer, isNull);
      clock.advance(const Duration(minutes: 5));
      await c.checkCard();
      expect(c.state.screen, ScreenId.breathing);
      await c.exit();
      expect(c.state.screen, ScreenId.block);
      expect(plans.writes, 1, reason: 'only the confirmation');
      expect(ledger.writes, 0);
    });

    test(
        'the offer cues each breath phase once: in with a light pulse, out '
        'with a medium one (FR-OPN-05, CON-17)', () async {
      final c = await repeat();
      await c.confirmPlan('read chapter two');
      await c.openBreathing();
      final sounds = audio.played.length;
      final pulses = haptics.pulsed.length;
      await c.checkBreath();
      await c.checkBreath();
      expect(audio.played.skip(sounds), [CueSound.breathIn]);
      expect(haptics.pulsed.skip(pulses), [CueHaptic.light]);

      clock.advance(const Duration(milliseconds: 3999));
      await c.checkBreath();
      expect(audio.played, hasLength(sounds + 1), reason: 'still the same in');

      clock.advance(const Duration(milliseconds: 1));
      await c.checkBreath();
      await c.checkBreath();
      expect(
        audio.played.skip(sounds),
        [CueSound.breathIn, CueSound.breathOut],
      );
      expect(haptics.pulsed.skip(pulses), [CueHaptic.light, CueHaptic.medium]);

      clock.advance(const Duration(seconds: 6));
      await c.checkBreath();
      expect(audio.played.last, CueSound.breathIn);
      expect(audio.played, hasLength(sounds + 3));
    });

    test(
        'breath cues only play while the offer is open, and a fresh offer '
        'starts at the in-breath', () async {
      final c = await repeat();
      await c.checkBreath();
      await c.confirmPlan('read chapter two');
      await c.checkBreath();
      expect(audio.played.where((s) => s == CueSound.breathIn), isEmpty);
      await c.openBreathing();
      clock.advance(const Duration(seconds: 21));
      await c.checkBreath();
      await c.exit();
      await c.checkBreath();
      expect(audio.played.where((s) => s == CueSound.breathIn), hasLength(1));
      expect(
        audio.played.where((s) => s == CueSound.breathOut),
        isEmpty,
        reason: 'one jump plays the phase it landed on, once',
      );
    });

    test('every card state change plays one sound and one haptic (CON-17)',
        () async {
      final c = await repeat();
      await c.confirmPlan('read chapter two');
      final sounds = audio.played.length;
      await c.openBreathing();
      await c.exit();
      await c.finishBlock();
      expect(audio.played, hasLength(sounds + 3));
      expect(haptics.pulsed, hasLength(audio.played.length));
    });
  });

  test('states are published on a stream', () async {
    final c = make();
    await c.load();
    final seen = <ScreenId>[];
    final sub = c.states.listen((s) => seen.add(s.screen));
    await c.begin();
    await c.exit();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(seen, [ScreenId.plan, ScreenId.start]);
  });

  test('the profile is injected, not read from age or band', () {
    expect(make().profile.blockMinutes, 45);
  });
}
