import 'package:align/domain/age_profile.dart';
import 'package:align/domain/cue_ports.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  const neutral = 'Close everything. Write what you already remember.';
  late InMemoryPlanStore plans;
  late InMemoryLedgerStore ledger;
  late FakeAudio audio;
  late FakeHaptics haptics;
  late StepClock clock;
  late int leftApp;

  SessionController make() => SessionController(
        plans: plans,
        ledger: ledger,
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

  setUp(() {
    plans = InMemoryPlanStore();
    ledger = InMemoryLedgerStore();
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
      expect(t.startMs, clock.nowMillis());
      expect(t.endMs, clock.nowMillis() + 45 * 60000);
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
      expect(c.blockTimer!.startMs, clock.nowMillis());
    });

    test('finishing early goes to the closing step', () async {
      final c = await inBlock();
      await c.finishBlock();
      expect(c.state.screen, ScreenId.closing);
      expect(c.blockTimer, isNull);
    });

    test(
        'a killed app loses the block: a new controller opens on Start with '
        'no record', () async {
      await inBlock();
      final fresh = make();
      await fresh.load();
      expect(fresh.state.screen, ScreenId.start);
      expect(fresh.blockTimer, isNull);
      expect(ledger.writes, 0);
    });
  });

  group('SC-01 and SC-06 end to end under a FakeClock', () {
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
      expect(c.blockTimer!.startMs, clock.nowMillis());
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

    test(
        'an interruption in the block is not the opening phase: it changes '
        'nothing here (WP3)', () async {
      final c = make();
      await c.load();
      await c.begin();
      await c.confirmPlan('x');
      await c.interrupt();
      expect(c.state.screen, ScreenId.block);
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

    test('the offer cues each breath phase once: in with a light pulse, out '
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
      expect(audio.played.skip(sounds), [CueSound.breathIn, CueSound.breathOut]);
      expect(haptics.pulsed.skip(pulses), [CueHaptic.light, CueHaptic.medium]);

      clock.advance(const Duration(seconds: 6));
      await c.checkBreath();
      expect(audio.played.last, CueSound.breathIn);
      expect(audio.played, hasLength(sounds + 3));
    });

    test('breath cues only play while the offer is open, and a fresh offer '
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
      expect(audio.played.where((s) => s == CueSound.breathOut), isEmpty,
          reason: 'one jump plays the phase it landed on, once',);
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
