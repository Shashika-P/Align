import 'package:align/domain/age_profile.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  const neutral = 'Close everything. Write what you already remember.';
  late InMemoryPlanStore plans;
  late FakeAudio audio;
  late FakeHaptics haptics;
  late StepClock clock;
  late int leftApp;

  SessionController make() => SessionController(
        plans: plans,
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
      await c.closingDone();
      await c.begin();
      await c.exit();
      expect(plans.writes, 0);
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
