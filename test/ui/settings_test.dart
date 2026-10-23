import 'package:align/core/copy.dart';
import 'package:align/core/theme.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/cue_service.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/ui/fx/effects.dart';
import 'package:align/ui/session/session_host.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/deps.dart';
import '../support/fakes.dart';
import '../support/screen_audit.dart';

/// FR-SET-01 (final), FR-CUE-01..03, FR-WHY-02. Settings holds the Ledger link,
/// delete all data, the reminder time, sound, vibration, reduce motion and the
/// link to the About screen, and nothing else.
void main() {
  late TestDeps t;
  late InMemoryPlanStore plans;
  late InMemoryDataEraser eraser;
  late SessionController controller;

  Future<void> boot(
    WidgetTester tester, {
    bool grant = true,
    LastPlan? last = const LastPlan('read chapter two', 1),
  }) async {
    await tester.pumpWidget(const SizedBox());
    plans = InMemoryPlanStore(last);
    t = TestDeps(plans: plans);
    t.notifications.grant = grant;
    eraser = InMemoryDataEraser(plans: plans);
    controller = SessionController(
      plans: plans,
      ledger: InMemoryLedgerStore(),
      blocks: InMemoryBlockStore(),
      eraser: eraser,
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
      neutralDefaultPlan: Copy.planNeutralDefault.text,
      onLeaveApp: () {},
      cue: t.cue,
    );
    await controller.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: SessionHost(
          controller: controller,
          reduceMotion: true,
          deps: t.deps,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }

  Finder control(String id) =>
      find.byWidgetPredicate((w) => w is SpecControl && w.id == id);

  Future<void> tapSpec(WidgetTester tester, String id) async {
    expect(control(id), findsOneWidget, reason: id);
    final press = find.descendant(of: control(id), matching: find.byType(Press));
    await tester.ensureVisible(press);
    await tester.pump();
    await tester.tap(press);
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> toSettings(WidgetTester tester) async {
    await tapSpec(tester, 'start.settings');
    expect(controller.state.screen, ScreenId.settings);
  }

  group('what Settings holds (FR-SET-01)', () {
    testWidgets('exactly the declared controls, each once, 48 x 48 or more',
        (tester) async {
      await boot(tester);
      await toSettings(tester);
      expect(
        auditScreen(
          tester,
          ScreenSpecs.all[ScreenId.settings]!,
          absent: {'settings.deleteConfirm', 'settings.deleteKeep'},
        ),
        isEmpty,
      );
    });

    testWidgets('no block length, review pace, palette, mood or about text',
        (tester) async {
      await boot(tester);
      await toSettings(tester);
      final shown = [
        for (final w in tester.widgetList<Text>(find.byType(Text)))
          if (w.data != null) w.data!.toLowerCase(),
      ].join('\n');
      for (final gone in [
        'block length',
        'until it is done',
        'older sentences',
        'steady',
        'palette',
        'mood',
        'sport',
      ]) {
        expect(shown, isNot(contains(gone)), reason: gone);
      }
      expect(find.text(Copy.settingsPrivacy.text), findsOneWidget);
      expect(find.text(Copy.settingsLedger.text), findsOneWidget);
      expect(find.text(Copy.settingsDeleteAll.text), findsOneWidget);
      expect(find.text(Copy.settingsAbout.text), findsOneWidget);
    });

    testWidgets('the privacy facts do not claim the notification is hidden',
        (tester) async {
      await boot(tester);
      await toSettings(tester);
      final shown = [
        for (final w in tester.widgetList<Text>(find.byType(Text)))
          if (w.data != null) w.data!.toLowerCase(),
      ].join('\n');
      expect(shown, isNot(contains('hidden')));
      expect(shown, isNot(contains('lock screen')));
    });

    testWidgets('the Ledger link and the About link lead on, and back leaves',
        (tester) async {
      await boot(tester);
      await toSettings(tester);
      await tapSpec(tester, 'settings.why');
      expect(controller.state.screen, ScreenId.why);
      await tapSpec(tester, 'why.exit');
      expect(controller.state.screen, ScreenId.settings);
      await tapSpec(tester, 'settings.ledger');
      expect(controller.state.screen, ScreenId.ledger);
    });

    testWidgets('delete all data also cancels the reminder', (tester) async {
      await boot(tester);
      await toSettings(tester);
      await tapSpec(tester, 'settings.cue.1900');
      expect(t.cue.isOn, isTrue);
      final cancels = t.notifications.cancelled;
      await tapSpec(tester, 'settings.deleteAll');
      await tapSpec(tester, 'settings.deleteConfirm');
      expect(eraser.calls, 1);
      expect(t.notifications.cancelled, greaterThan(cancels));
    });
  });

  group('the reminder (FR-CUE-01, FR-CUE-03, EI-01)', () {
    testWidgets('nothing asks for permission just by opening Settings',
        (tester) async {
      await boot(tester);
      await toSettings(tester);
      expect(t.notifications.permissionRequests, 0);
      expect(find.text(Copy.settingsCueOff.text), findsWidgets);
    });

    testWidgets('picking a time is the opt-in: one request, then a schedule '
        'at that time', (tester) async {
      await boot(tester);
      await toSettings(tester);
      await tapSpec(tester, 'settings.cue.1900');
      expect(t.notifications.permissionRequests, 1);
      expect(t.cue.isOn, isTrue);
      expect(t.cue.hour, 19);
      expect(t.cue.minute, 0);
      expect(t.notifications.scheduled.single.payload.body, 'read chapter two');
      expect(
        find.text(Copy.fill(Copy.settingsCueSet.text, {'time': '7:00 pm'})),
        findsOneWidget,
      );
    });

    testWidgets('declining the OS prompt leaves it off and asks no more',
        (tester) async {
      await boot(tester, grant: false);
      await toSettings(tester);
      await tapSpec(tester, 'settings.cue.1900');
      expect(t.cue.isOn, isFalse);
      expect(t.cue.declined, isTrue);
      expect(t.notifications.scheduled, isEmpty);
      // Leave and come back: no prompt, no request.
      await tapSpec(tester, 'settings.back');
      await toSettings(tester);
      expect(t.notifications.permissionRequests, 1);
    });

    testWidgets('off cancels the reminder', (tester) async {
      await boot(tester);
      await toSettings(tester);
      await tapSpec(tester, 'settings.cue.2100');
      expect(t.cue.isOn, isTrue);
      await tapSpec(tester, 'settings.cue.off');
      expect(t.cue.isOn, isFalse);
      expect(t.notifications.cancelled, greaterThan(0));
    });

    testWidgets('a new plan rewrites the reminder with the new text',
        (tester) async {
      await boot(tester);
      await toSettings(tester);
      await tapSpec(tester, 'settings.cue.1900');
      await tapSpec(tester, 'settings.back');
      await tapSpec(tester, 'start.begin');
      await tester.enterText(find.byType(TextField), 'do problem set three');
      await tapSpec(tester, 'plan.confirm');
      expect(
        t.notifications.scheduled.last.payload.body,
        'do problem set three',
      );
    });

    test('the cue texts are the CueTexts the composition root passes', () {
      final texts = CueTexts(
        title: Copy.cueTitle.text,
        channelName: Copy.cueChannelName.text,
        channelDescription: Copy.cueChannelDescription.text,
      );
      expect(texts.title, isNotEmpty);
    });
  });

  group('sound, vibration and reduced motion', () {
    testWidgets('each toggles, persists in the v4 namespace, and leaves v3 '
        'alone', (tester) async {
      await boot(tester);
      await t.prefs.setBool('sound_on', false); // an earlier v3 value
      await toSettings(tester);

      await tapSpec(tester, 'settings.sound');
      expect(t.settings.soundOn, isTrue);
      await tapSpec(tester, 'settings.haptics');
      expect(t.settings.hapticsOn, isFalse);
      await tapSpec(tester, 'settings.reduceMotion');
      expect(t.settings.reduceMotion, isTrue);

      expect(t.prefs.getBool('align4.s.sound_on'), isTrue);
      expect(t.prefs.getBool('align4.s.haptics_on'), isFalse);
      expect(t.prefs.getBool('align4.s.reduce_motion'), isTrue);
      expect(t.prefs.getBool('sound_on'), isFalse, reason: 'v3 is not written');
    });

    testWidgets('an earlier v3 setting is the starting value', (tester) async {
      await tester.pumpWidget(const SizedBox());
      final fresh = TestDeps();
      await fresh.prefs.setBool('sound_on', true);
      await fresh.prefs.setBool('haptics_on', false);
      expect(fresh.settings.soundOn, isTrue);
      expect(fresh.settings.hapticsOn, isFalse);
    });
  });
}
