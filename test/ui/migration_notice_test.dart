import 'package:align/core/copy.dart';
import 'package:align/core/theme.dart';
import 'package:align/data/migration_v3_to_v4.dart';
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
import '../support/screen_audit.dart';
import '../support/v3_fixtures.dart';

/// The v3 to v4 migration is silent when it fails (WP5). From WP6 a neutral line
/// on Settings and on the Ledger screen says the earlier sentences are still on
/// the device and the next launch will try again. It adds no control and no
/// required interaction, and it disappears once the migration has completed.
void main() {
  Future<MigrationResult> run({required bool fail}) async {
    final store = ObservedStore(realShapedV3());
    if (fail) store.failOnWrite = 1;
    return MigrationV3ToV4(store, clock: StepClock(migrationMs)).runSafely();
  }

  Future<SessionController> boot(
    WidgetTester tester,
    MigrationResult result,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final controller = SessionController(
      plans: InMemoryPlanStore(),
      ledger: InMemoryLedgerStore(),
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
      neutralDefaultPlan: Copy.planNeutralDefault.text,
      onLeaveApp: () {},
    );
    await controller.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: SessionHost(
          controller: controller,
          reduceMotion: true,
          deps: testDeps(migrationPending: result.sentencesNotMoved),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    return controller;
  }

  Future<void> tapSpec(WidgetTester tester, String id) async {
    final target = find.byWidgetPredicate((w) => w is SpecControl && w.id == id);
    expect(target, findsOneWidget, reason: id);
    final press = find.descendant(of: target, matching: find.byType(Press));
    await tester.ensureVisible(press);
    await tester.pump();
    await tester.tap(press);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  test('the line is neutral, tagged and passes the lint', () {
    expect(
      Copy.settingsMigration.text,
      'Your earlier sentences are still on this device. '
      'Opening the app again will retry moving them.',
    );
    expect(Copy.settingsMigration.tag, PsTag.ps05);
    expect(
      CopyLint.check([LintItem.fromEntry(Copy.settingsMigration)]),
      isEmpty,
    );
  });

  test('only a failed or unverified run leaves sentences unmoved', () async {
    expect(MigrationResult.failed.sentencesNotMoved, isTrue);
    expect(MigrationResult.verificationFailed.sentencesNotMoved, isTrue);
    for (final ok in [
      MigrationResult.nothingToDo,
      MigrationResult.migrated,
      MigrationResult.finishedCleanup,
    ]) {
      expect(ok.sentencesNotMoved, isFalse, reason: '$ok');
    }
  });

  testWidgets('a failing migration shows the line on Settings and the Ledger '
      'screen, with no new control', (tester) async {
    final result = await run(fail: true);
    expect(result, MigrationResult.failed, reason: 'the WP5 fixture fails');
    final controller = await boot(tester, result);

    await tapSpec(tester, 'start.settings');
    expect(find.text(Copy.settingsMigration.text), findsOneWidget);
    expect(
      auditScreen(
        tester,
        ScreenSpecs.all[ScreenId.settings]!,
        absent: {'settings.deleteConfirm', 'settings.deleteKeep'},
      ),
      isEmpty,
    );

    await tapSpec(tester, 'settings.ledger');
    expect(controller.state.screen, ScreenId.ledger);
    expect(find.text(Copy.settingsMigration.text), findsOneWidget);
    expect(
      auditScreen(
        tester,
        ScreenSpecs.all[ScreenId.ledger]!,
        // No sentences here, so no row controls.
        absent: {'ledger.delete', 'ledger.deleteConfirm', 'ledger.deleteKeep'},
      ),
      isEmpty,
    );
  });

  testWidgets('it is not shown after a completed migration', (tester) async {
    final result = await run(fail: false);
    expect(result, MigrationResult.migrated);
    await boot(tester, result);
    await tapSpec(tester, 'start.settings');
    expect(find.text(Copy.settingsMigration.text), findsNothing);
    await tapSpec(tester, 'settings.ledger');
    expect(find.text(Copy.settingsMigration.text), findsNothing);
  });

  testWidgets('and not on a fresh install either', (tester) async {
    final result =
        await MigrationV3ToV4(ObservedStore(), clock: StepClock(migrationMs))
            .runSafely();
    expect(result, MigrationResult.nothingToDo);
    await boot(tester, result);
    await tapSpec(tester, 'start.settings');
    expect(find.text(Copy.settingsMigration.text), findsNothing);
  });
}
