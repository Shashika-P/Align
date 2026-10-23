import 'package:align/core/copy.dart';
import 'package:align/core/theme.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/cue_ports.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/ui/fx/effects.dart';
import 'package:align/ui/session/session_chrome.dart';
import 'package:align/ui/session/session_host.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/deps.dart';
import '../support/fakes.dart';
import '../support/scan.dart';
import '../support/screen_audit.dart';

/// Every screen is checked against its declared spec (ARC-06), and the
/// requirements that are visible in the widget tree (FR-ENT-01, FR-PLN-01,
/// FR-PLN-03, FR-BLK-02, INV-5).
void main() {
  late InMemoryPlanStore plans;
  late InMemoryLedgerStore ledger;
  late InMemoryBlockStore blocks;
  late FakeScreenLock lock;
  late StepClock clock;
  late FakeAudio audio;
  late FakeHaptics haptics;
  late SessionController controller;
  late int leftApp;

  SessionController newController() => SessionController(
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
        neutralDefaultPlan: Copy.planNeutralDefault.text,
        onLeaveApp: () => leftApp++,
      );

  /// The process was killed: a new controller over the same stores.
  Future<SessionController> restart(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    controller = newController();
    await controller.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: SessionHost(
          controller: controller,
          reduceMotion: true,
          deps: testDeps(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    return controller;
  }

  Future<void> boot(
    WidgetTester tester, {
    LastPlan? last,
    List<LedgerEntry> entries = const [],
  }) async {
    plans = InMemoryPlanStore(last);
    ledger = InMemoryLedgerStore()..entries.addAll(entries);
    blocks = InMemoryBlockStore();
    lock = FakeScreenLock();
    clock = StepClock();
    audio = FakeAudio();
    haptics = FakeHaptics();
    leftApp = 0;
    controller = newController();
    await controller.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: SessionHost(
          controller: controller,
          reduceMotion: true,
          deps: testDeps(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> tapSpec(WidgetTester tester, String id) async {
    final target = find.byWidgetPredicate(
      (w) => w is SpecControl && w.id == id,
    );
    expect(target, findsOneWidget, reason: id);
    await tester.tap(find.descendant(of: target, matching: find.byType(Press)));
    await tester.pump(const Duration(milliseconds: 200));
  }

  group('each screen matches its spec', () {
    testWidgets('Start', (tester) async {
      await boot(tester);
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.start]!), isEmpty);
    });

    testWidgets('Plan', (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      expect(controller.state.screen, ScreenId.plan);
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.plan]!), isEmpty);
    });

    testWidgets('Block, Closing and Settings', (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.block]!), isEmpty);
      await tapSpec(tester, 'block.finish');
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.closing]!), isEmpty);
      await tapSpec(tester, 'closing.skip');
      await tapSpec(tester, 'start.settings');
      expect(
        auditScreen(
          tester,
          ScreenSpecs.all[ScreenId.settings]!,
          absent: {'settings.deleteConfirm', 'settings.deleteKeep'},
        ),
        isEmpty,
      );
    });
  });

  group('the audit bites', () {
    testWidgets('an undeclared control is reported', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              SpecControl(
                id: 'start.begin',
                child: Press(
                  onTap: () {},
                  child: const SizedBox(width: 80, height: 80),
                ),
              ),
              Press(onTap: () {}, child: const SizedBox(width: 80, height: 80)),
            ],
          ),
        ),
      );
      final problems = auditScreen(tester, ScreenSpecs.all[ScreenId.start]!);
      expect(problems.any((p) => p.contains('outside a SpecControl')), isTrue);
    });

    testWidgets('a declared control that is missing is reported',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.plan]!), isNotEmpty);
    });

    testWidgets('a control below 48 x 48 is reported', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: Press(
              onTap: () {},
              child: const SizedBox(width: 20, height: 20),
            ),
          ),
        ),
      );
      final problems = auditScreen(
        tester,
        const ScreenSpec(
          id: ScreenId.settings,
          widget: 'X',
          inputs: [],
          exits: [ExitSpec('x', ExitKind.control)],
        ),
      );
      expect(problems.any((p) => p.contains('smaller than 48')), isTrue);
    });

    test('a screen class that is not in the specs is found by the scan', () {
      final declared = ScreenSpecs.all.values.map((s) => s.widget).toSet();
      final found = <String>{};
      for (final f in dartFilesUnder('lib/ui/session')) {
        found.addAll(
          RegExp(r'^class (\w+(?:Screen|Placeholder))\b', multiLine: true)
              .allMatches(f.readAsStringSync())
              .map((m) => m.group(1)!),
        );
      }
      expect(found, declared, reason: 'every screen class is declared');
      final seeded = {...found, 'SneakyScreen'};
      expect(seeded.difference(declared), {'SneakyScreen'});
    });
  });

  group('Start (FR-ENT-01, FR-ENT-03)', () {
    testWidgets('one primary control, one way to Settings, no field',
        (tester) async {
      await boot(tester);
      expect(find.byType(PrimaryButton), findsOneWidget);
      expect(find.text(Copy.startBegin.text), findsOneWidget);
      expect(find.text(Copy.startSettings.text), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('the OS back gesture leaves the app from Start',
        (tester) async {
      await boot(tester);
      final pop = tester.widget<PopScope>(
        find
            .descendant(
              of: find.byType(SessionHost),
              matching: find.byWidgetPredicate((w) => w is PopScope),
            )
            .first,
      );
      expect(pop.canPop, isTrue);
    });
  });

  group('Plan (FR-PLN-01, FR-PLN-02, FR-PLN-03)', () {
    testWidgets('first session: the field holds the neutral default',
        (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, Copy.planNeutralDefault.text);
    });

    testWidgets('later: the field holds the last plan', (tester) async {
      await boot(tester, last: const LastPlan('read chapter two', 1));
      await tapSpec(tester, 'start.begin');
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'read chapter two',
      );
    });

    testWidgets('with a pre-fill, one tap reaches the block', (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      expect(controller.state.screen, ScreenId.block);
      expect(plans.current!.text, Copy.planNeutralDefault.text);
    });

    testWidgets('an edit then confirm saves the edit', (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tester.enterText(find.byType(TextField), 'my own first move');
      await tapSpec(tester, 'plan.confirm');
      expect(plans.current!.text, 'my own first move');
    });

    testWidgets('skip starts the block and writes nothing', (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.skip');
      expect(controller.state.screen, ScreenId.block);
      expect(plans.writes, 0);
    });

    testWidgets('the OS back gesture is the exit event, not a pop',
        (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.start);
      expect(leftApp, 0);
    });
  });

  group('Block (FR-BLK-02)', () {
    testWidgets('states the lock\'s limits verbatim and has an exit',
        (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      expect(
        find.text('This app locks only itself. It does not block other apps.'),
        findsOneWidget,
      );
      await tapSpec(tester, 'block.exit');
      expect(controller.state.screen, ScreenId.start);
    });
  });

  group('Block (FR-BLK-01, FR-BLK-05, FR-BLK-06)', () {
    Future<void> toBlock(WidgetTester tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
    }

    testWidgets('offers Finish and Exit and nothing else to press',
        (tester) async {
      await toBlock(tester);
      expect(find.text(Copy.blockFinish.text), findsOneWidget);
      expect(find.text(Copy.blockExit.text), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('finish goes to the closing step', (tester) async {
      await toBlock(tester);
      await tapSpec(tester, 'block.finish');
      expect(controller.state.screen, ScreenId.closing);
    });

    testWidgets('when the clock reaches the end the closing step appears',
        (tester) async {
      await toBlock(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(controller.state.screen, ScreenId.block);
      clock.advance(const Duration(minutes: 45));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.closing);
      expect(find.text(Copy.closingPrompt.text), findsOneWidget);
      expect(audio.played, hasLength(3));
      expect(haptics.pulsed, hasLength(3));
    });
  });

  group('Closing (FR-CLS-01..04)', () {
    Future<void> toClosing(WidgetTester tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      await tapSpec(tester, 'block.finish');
    }

    testWidgets('one field, save, nothing comes to mind, skip and an exit',
        (tester) async {
      await toClosing(tester);
      expect(find.text(Copy.closingPrompt.text), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(Copy.closingSave.text), findsOneWidget);
      expect(find.text(Copy.closingNothing.text), findsOneWidget);
      expect(find.text(Copy.closingSkip.text), findsOneWidget);
      expect(find.text(Copy.closingExit.text), findsOneWidget);
    });

    testWidgets('no character counter and no minimum is shown', (tester) async {
      await toClosing(tester);
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump();
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && RegExp(r'\d+\s*/\s*\d+').hasMatch(w.data ?? ''),
        ),
        findsNothing,
      );
      expect(
        tester
            .widget<TextField>(find.byType(TextField))
            .decoration!
            .counterText,
        '',
      );
    });

    testWidgets('save with no text records nothing and stays', (tester) async {
      await toClosing(tester);
      await tapSpec(tester, 'closing.save');
      expect(controller.state.screen, ScreenId.closing);
      expect(ledger.writes, 0);
    });

    testWidgets('one word is saved, then Start shows it was saved',
        (tester) async {
      await toClosing(tester);
      await tester.enterText(find.byType(TextField), 'limits');
      await tapSpec(tester, 'closing.save');
      expect(controller.state.screen, ScreenId.start);
      expect(ledger.entries.single.text, 'limits');
      expect(find.text(Copy.startSaved.text), findsOneWidget);
      expect(find.textContaining('limits'), findsOneWidget);
    });

    testWidgets('nothing comes to mind writes nothing and shows no note',
        (tester) async {
      await toClosing(tester);
      await tapSpec(tester, 'closing.nothing');
      expect(controller.state.screen, ScreenId.start);
      expect(ledger.writes, 0);
      expect(find.text(Copy.startSaved.text), findsNothing);
    });

    testWidgets('skip writes nothing and shows no note', (tester) async {
      await toClosing(tester);
      await tester.enterText(find.byType(TextField), 'typed but skipped');
      await tapSpec(tester, 'closing.skip');
      expect(controller.state.screen, ScreenId.start);
      expect(ledger.writes, 0);
      expect(find.text(Copy.startSaved.text), findsNothing);
    });
  });

  group('every screen offers an exit that works (INV-5)', () {
    testWidgets('Plan, Block, Closing and Settings leave for Start',
        (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.back');
      expect(controller.state.screen, ScreenId.start);

      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      await tapSpec(tester, 'block.exit');
      expect(controller.state.screen, ScreenId.start);

      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      await tapSpec(tester, 'block.finish');
      await tapSpec(tester, 'closing.exit');
      expect(controller.state.screen, ScreenId.start);

      await tapSpec(tester, 'start.settings');
      await tapSpec(tester, 'settings.back');
      expect(controller.state.screen, ScreenId.start);
    });
  });

  group('the block can be paused (WP3: FR-BLK-02..04, CON-03, CON-07)', () {
    Future<void> toBlock(WidgetTester tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
    }

    double? bar(WidgetTester tester) => tester
        .widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        )
        .value;

    final timeText = RegExp(r'\d+\s*:\s*\d\d|\b\d+\s*(s|sec|min|minutes?)\b');
    Finder anyTimeNumber() => find.byWidgetPredicate(
          (w) => w is Text && timeText.hasMatch(w.data ?? ''),
        );

    testWidgets(
        'the block has pause, finish and exit and shows no time '
        'number', (tester) async {
      await toBlock(tester);
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.block]!), isEmpty);
      expect(find.text(Copy.blockPause.text), findsOneWidget);
      expect(find.text(Copy.blockStatement.text), findsOneWidget);
      expect(anyTimeNumber(), findsNothing);
    });

    testWidgets(
        'pause shows the paused screen: resume, end and exit, the '
        'lock released', (tester) async {
      await toBlock(tester);
      expect(lock.immersive, isTrue);
      await tapSpec(tester, 'block.pause');
      expect(controller.state.screen, ScreenId.paused);
      expect(
        auditScreen(tester, ScreenSpecs.all[ScreenId.paused]!),
        isEmpty,
      );
      expect(find.text(Copy.pausedByPerson.text), findsOneWidget);
      expect(find.text(Copy.pausedResume.text), findsOneWidget);
      expect(find.text(Copy.pausedEnd.text), findsOneWidget);
      expect(find.text(Copy.pausedExit.text), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(anyTimeNumber(), findsNothing);
      expect(lock.immersive, isFalse, reason: 'immersive lock released');
    });

    testWidgets('paused: normal back is the exit, leaving for Start',
        (tester) async {
      await toBlock(tester);
      await tapSpec(tester, 'block.pause');
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.start);
      expect(leftApp, 0);
      expect(lock.immersive, isTrue);
    });

    testWidgets('resume restores the same position and the lock',
        (tester) async {
      await toBlock(tester);
      clock.advance(const Duration(minutes: 10));
      await tester.pump(const Duration(seconds: 2));
      final before = bar(tester)!;
      expect(before, closeTo(10 / 45, 0.01));

      await tapSpec(tester, 'block.pause');
      clock.advance(const Duration(minutes: 30));
      await tester.pump(const Duration(seconds: 2));
      await tapSpec(tester, 'paused.resume');
      expect(controller.state.screen, ScreenId.block);
      expect(lock.immersive, isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(bar(tester)!, closeTo(before, 0.01));
    });

    testWidgets('end from the paused screen goes to the closing step',
        (tester) async {
      await toBlock(tester);
      await tapSpec(tester, 'block.pause');
      await tapSpec(tester, 'paused.end');
      expect(controller.state.screen, ScreenId.closing);
      expect(ledger.writes, 0);
    });

    testWidgets('exit works in every block state', (tester) async {
      await toBlock(tester);
      await tapSpec(tester, 'block.exit');
      expect(controller.state.screen, ScreenId.start);

      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      await tapSpec(tester, 'block.pause');
      await tapSpec(tester, 'paused.exit');
      expect(controller.state.screen, ScreenId.start);
      expect(blocks.current, isNull);
    });

    testWidgets(
        'backgrounding shows the neutral return screen, announced '
        'when the person is back', (tester) async {
      await toBlock(tester);
      final sounds = audio.played.length;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.paused);
      expect(find.text(Copy.pausedInterrupted.text), findsOneWidget);
      expect(find.text(Copy.pausedResume.text), findsOneWidget);
      expect(find.text(Copy.pausedEnd.text), findsOneWidget);
      expect(audio.played, hasLength(sounds), reason: 'silent while away');

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 200));
      expect(audio.played.skip(sounds), [CueSound.settle]);
      expect(haptics.pulsed.last, CueHaptic.light);
    });

    testWidgets(
        'a killed app comes back on the return screen with resume '
        'and end, announced once', (tester) async {
      await toBlock(tester);
      clock.advance(const Duration(minutes: 10));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 15));
      final sounds = audio.played.length;
      final fresh = await restart(tester);
      expect(fresh.state.screen, ScreenId.paused);
      expect(find.text(Copy.pausedInterrupted.text), findsOneWidget);
      expect(find.text(Copy.pausedResume.text), findsOneWidget);
      expect(find.text(Copy.pausedEnd.text), findsOneWidget);
      expect(lock.immersive, isFalse);
      expect(audio.played.skip(sounds), [CueSound.settle]);
      expect(ledger.writes, 0);

      await tapSpec(tester, 'paused.resume');
      expect(fresh.state.screen, ScreenId.block);
    });

    testWidgets(
        'no break is offered during a long block (the 60-minute run is in '
        'the controller test)', (tester) async {
      await toBlock(tester);
      for (var i = 0; i < 4; i++) {
        clock.advance(const Duration(minutes: 10));
        await tester.pump(const Duration(seconds: 2));
      }
      expect(controller.state.screen, ScreenId.block);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.textContaining('break', findRichText: true), findsNothing);
    });
  });

  group('the re-entry card (SC-02, SC-04, FR-OPN-01..06)', () {
    Future<void> toCard(WidgetTester tester) async {
      await boot(
        tester,
        last: const LastPlan('read chapter two', 5),
        entries: [
          LedgerEntry.create(
            createdAtMs: 1700000000000 - 3 * 86400000,
            text: 'the chain rule',
            planSnapshot: 'read chapter two',
          ),
        ],
      );
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
    }

    testWidgets('matches its spec: skip, the breathing link and an exit',
        (tester) async {
      await toCard(tester);
      expect(controller.state.screen, ScreenId.reentry);
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.reentry]!), isEmpty);
    });

    testWidgets(
        'shows the sentence, its age, the plan, progress and the '
        'timing line; asks for nothing', (tester) async {
      await toCard(tester);
      expect(find.text('the chain rule'), findsOneWidget);
      expect(find.text('You wrote this 3 days ago.'), findsOneWidget);
      expect(find.text('read chapter two'), findsOneWidget);
      expect(find.text(Copy.reentryTiming.text), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('advances to the block at ten seconds with no input',
        (tester) async {
      await toCard(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(controller.state.screen, ScreenId.reentry);
      clock.advance(const Duration(seconds: 10));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.block);
    });

    testWidgets('skip goes to the block and writes nothing', (tester) async {
      await toCard(tester);
      final planWrites = plans.writes;
      await tapSpec(tester, 'reentry.skip');
      expect(controller.state.screen, ScreenId.block);
      expect(plans.writes, planWrites);
      expect(ledger.writes, 0);
    });

    testWidgets(
        'backgrounding ends the card and returns to the plan step '
        'with no write', (tester) async {
      await toCard(tester);
      final planWrites = plans.writes;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.plan);
      expect(plans.writes, planWrites);
      expect(ledger.writes, 0);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'read chapter two',
      );
    });

    testWidgets('the breathing offer has an exit and returns to the block',
        (tester) async {
      await toCard(tester);
      await tapSpec(tester, 'reentry.breathe');
      expect(controller.state.screen, ScreenId.breathing);
      expect(
        auditScreen(tester, ScreenSpecs.all[ScreenId.breathing]!),
        isEmpty,
      );
      expect(find.text(Copy.breathingInstruction.text), findsOneWidget);
      await tapSpec(tester, 'breathing.exit');
      expect(controller.state.screen, ScreenId.block);
    });

    testWidgets('the card exit leaves for Start', (tester) async {
      await toCard(tester);
      await tapSpec(tester, 'reentry.exit');
      expect(controller.state.screen, ScreenId.start);
    });

    testWidgets(
        'no card in a first session: Begin reaches the block in one '
        'more tap', (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      expect(controller.state.screen, ScreenId.block);
    });

    testWidgets('the full repeat session, SC-02, with a cue per change',
        (tester) async {
      await toCard(tester);
      await tapSpec(tester, 'reentry.skip');
      await tapSpec(tester, 'block.finish');
      await tester.enterText(find.byType(TextField), 'limits');
      await tapSpec(tester, 'closing.save');
      expect(controller.state.screen, ScreenId.start);
      expect(audio.played, hasLength(5));
      expect(haptics.pulsed, hasLength(5));
    });

    test('card and breathing copy claim nothing (FR-OPN-05, INV-7)', () {
      final claims = RegExp(
        r'calm|relax|focus|nervous system|HRV|benefit',
        caseSensitive: false,
      );
      for (final e in Copy.all) {
        if (e.key.startsWith('reentry.') || e.key.startsWith('breathing.')) {
          expect(claims.hasMatch(e.text), isFalse, reason: e.key);
        }
      }
      expect(
        Copy.all.where((e) => e.key.startsWith('breathing.')),
        isNotEmpty,
      );
    });
  });

  group('the full session, SC-01', () {
    testWidgets('Start, Plan, block, closing, Start, with a cue per change',
        (tester) async {
      await boot(tester);
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.confirm');
      await tapSpec(tester, 'block.finish');
      await tester.enterText(find.byType(TextField), 'the chain rule');
      await tapSpec(tester, 'closing.save');
      expect(controller.state.screen, ScreenId.start);
      expect(audio.played, hasLength(4));
      expect(haptics.pulsed, hasLength(4));
    });
  });
}
