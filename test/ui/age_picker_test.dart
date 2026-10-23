import 'package:align/core/copy.dart';
import 'package:align/core/flags.dart';
import 'package:align/core/theme.dart';
import 'package:align/domain/age_band.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/ui/fx/effects.dart';
import 'package:align/ui/session/session_host.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/copy_lint.dart';
import '../support/deps.dart';
import '../support/fakes.dart';
import '../support/scan.dart';
import '../support/screen_audit.dart';

/// FR-AGE-03..06, RMV-11: the age picker is behind a flag, off, and tested in
/// both states. When on it has no preselected option, can be ignored, stores a
/// band label only and says why it asks. Nothing branches on a band.
void main() {
  const profile = AgeProfile(
    id: 'default',
    blockMinutes: 45,
    wordingSet: 'default',
    closingFormat: 'one_sentence',
    reAskCap: 2,
  );

  late TestDeps t;
  late SessionController controller;

  Future<void> boot(WidgetTester tester, {required bool flagOn}) async {
    await tester.pumpWidget(const SizedBox());
    t = TestDeps();
    final flags = Flags(agePicker: flagOn);
    controller = SessionController(
      plans: InMemoryPlanStore(),
      ledger: InMemoryLedgerStore(),
      blocks: InMemoryBlockStore(),
      eraser: InMemoryDataEraser(),
      lock: FakeScreenLock(),
      clock: StepClock(),
      audio: FakeAudio(),
      haptics: FakeHaptics(),
      profile: profile,
      neutralDefaultPlan: Copy.planNeutralDefault.text,
      onLeaveApp: () {},
      ageBands: t.settings,
      startOnAgePicker: flags.showsPickerAtLaunch(
        band: t.settings.ageBand,
        seen: t.settings.agePickerSeen,
      ),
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

  Future<void> tapSpec(WidgetTester tester, String id) async {
    final target = find.byWidgetPredicate((w) => w is SpecControl && w.id == id);
    expect(target, findsOneWidget, reason: id);
    await tester.tap(find.descendant(of: target, matching: find.byType(Press)));
    await tester.pump(const Duration(milliseconds: 200));
  }

  group('the flag (FR-AGE-03, RMV-11)', () {
    test('ships off', () {
      expect(Flags.shipped.agePicker, isFalse);
      expect(const Flags().agePicker, isFalse);
    });

    test('off: the picker is never due, whatever the stored state', () {
      const off = Flags(agePicker: false);
      expect(off.showsPickerAtLaunch(band: null, seen: false), isFalse);
      expect(off.showsPickerAtLaunch(band: '16-18', seen: false), isFalse);
    });

    test('on: due once, until a band is chosen or it is left alone', () {
      const on = Flags(agePicker: true);
      expect(on.showsPickerAtLaunch(band: null, seen: false), isTrue);
      expect(on.showsPickerAtLaunch(band: null, seen: true), isFalse);
      expect(on.showsPickerAtLaunch(band: '13-15', seen: false), isFalse);
    });

    test('every flag is listed in one place, with a removal criterion', () {
      expect(Flags.all.keys, contains('agePicker'));
      expect(Flags.removalCriterion['agePicker'], isNotEmpty);
    });
  });

  group('flag OFF', () {
    testWidgets('the app opens on Start and no picker is reachable',
        (tester) async {
      await boot(tester, flagOn: false);
      expect(controller.state.screen, ScreenId.start);
      expect(find.text(Copy.ageTitle.text), findsNothing);
      for (final band in AgeBand.values) {
        expect(find.text(band.label), findsNothing);
      }
      // Walk the whole of Start, Settings and back: nothing leads to it.
      await tapSpec(tester, 'start.settings');
      expect(find.text(Copy.ageTitle.text), findsNothing);
      await tapSpec(tester, 'settings.back');
      expect(controller.state.screen, ScreenId.start);
    });
  });

  group('flag ON', () {
    testWidgets('opens on the picker; it matches its spec', (tester) async {
      await boot(tester, flagOn: true);
      expect(controller.state.screen, ScreenId.agePicker);
      expect(
        auditScreen(tester, ScreenSpecs.all[ScreenId.agePicker]!),
        isEmpty,
      );
    });

    testWidgets('shows the three bands, none selected, with the reason it asks',
        (tester) async {
      await boot(tester, flagOn: true);
      expect(find.text(Copy.agePurpose.text), findsOneWidget);
      expect(
        Copy.agePurpose.text,
        'This sets wording and length. It is saved only on this device.',
      );
      expect(find.text('13-15'), findsOneWidget);
      expect(find.text('16-18'), findsOneWidget);
      expect(find.text('19 and over'), findsOneWidget);
      expect(
        [for (final b in AgeBand.values) b.label],
        ['13-15', '16-18', '19 and over'],
      );
      // No option is selected: nothing is stored, and there is no radio,
      // checkbox or switch on the screen.
      expect(t.settings.ageBand, isNull);
      expect(find.byType(Radio<String>), findsNothing);
      expect(find.byType(Checkbox), findsNothing);
      expect(find.byType(Switch), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('it can be ignored: skip goes to Start, stores no band, and '
        'is not shown again', (tester) async {
      await boot(tester, flagOn: true);
      await tapSpec(tester, 'agePicker.skip');
      expect(controller.state.screen, ScreenId.start);
      expect(t.settings.ageBand, isNull);
      expect(t.settings.agePickerSeen, isTrue);
      expect(
        const Flags(agePicker: true).showsPickerAtLaunch(
          band: t.settings.ageBand,
          seen: t.settings.agePickerSeen,
        ),
        isFalse,
      );
    });

    testWidgets('leaving by the system back also proceeds, with nothing stored',
        (tester) async {
      await boot(tester, flagOn: true);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.start);
      expect(t.settings.ageBand, isNull);
    });

    testWidgets('choosing a band stores the label only, on the device only',
        (tester) async {
      await boot(tester, flagOn: true);
      await tapSpec(tester, 'agePicker.band.1618');
      expect(controller.state.screen, ScreenId.start);
      expect(t.settings.ageBand, '16-18');
      final keys = t.prefs.keys.where((k) => k.contains('age')).toList();
      expect(keys.toSet(), {
        'align4.s.age_band',
        'align4.s.age_picker_seen',
      });
      expect(t.prefs.getString('align4.s.age_band'), '16-18');
      for (final k in t.prefs.keys) {
        expect(k.toLowerCase().contains('birth'), isFalse, reason: k);
      }
    });

    testWidgets('a band changes nothing the app does (FR-AGE-06)',
        (tester) async {
      await boot(tester, flagOn: true);
      final before = (
        controller.profile.blockMinutes,
        controller.profile.reAskCap,
        controller.profile.wordingSet,
      );
      await tapSpec(tester, 'agePicker.band.1315');
      expect(controller.profile.blockMinutes, before.$1);
      expect(controller.profile.reAskCap, before.$2);
      expect(controller.profile.wordingSet, before.$3);
      // Start, Plan and the block are the same screens in the same order.
      await tapSpec(tester, 'start.begin');
      expect(controller.state.screen, ScreenId.plan);
      await tapSpec(tester, 'plan.confirm');
      expect(controller.state.screen, ScreenId.block);
    });

    test('the picker copy passes the lint and states no outcome', () {
      final items = [
        for (final e in Copy.all)
          if (e.key.startsWith('age.')) LintItem.fromEntry(e),
      ];
      expect(items, isNotEmpty);
      expect(CopyLint.check(items), isEmpty);
    });
  });

  test('nothing branches on a band in lib (FR-AGE-06)', () {
    // The band is a label that is stored and, in the future, read by the
    // profile loader. No file but the picker, the settings store and the
    // band type itself may even name it.
    const allowed = {
      'lib/domain/age_band.dart',
      'lib/core/settings.dart',
      'lib/core/flags.dart',
      'lib/domain/session_controller.dart',
      'lib/domain/session_flow.dart',
      'lib/domain/screen_spec.dart',
      'lib/ui/session/age_picker_screen.dart',
      'lib/ui/session/session_host.dart',
      'lib/main.dart',
    };
    final offenders = <String>[];
    for (final f in dartFilesUnder('lib')) {
      final rel = f.path.replaceAll(r'\', '/');
      if (allowed.contains(rel)) continue;
      if (RegExp(r'\bAgeBand\b|\bageBand\b').hasMatch(f.readAsStringSync())) {
        offenders.add(rel);
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
