import 'package:align/core/copy.dart';
import 'package:align/core/theme.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/ui/fx/effects.dart';
import 'package:align/ui/session/session_host.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/aggregate_denylist.dart';
import '../support/deps.dart';
import '../support/fakes.dart';
import '../support/screen_audit.dart';

/// WP5: the Ledger screen (FR-LED-07), Settings' link to it and data deletion
/// (FR-SET-01, DR-04, DR-05), through the real widgets. CON-13: per-entry facts
/// only.
void main() {
  late InMemoryPlanStore plans;
  late InMemoryLedgerStore ledger;
  late InMemoryBlockStore blocks;
  late InMemoryDataEraser eraser;
  late FakeAudio audio;
  late SessionController controller;

  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  String dateOf(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  final oldest = DateTime(2023, 10, 3, 12).millisecondsSinceEpoch;
  final middle = DateTime(2023, 11, 9, 12).millisecondsSinceEpoch;
  final newest = DateTime(2023, 11, 14, 12).millisecondsSinceEpoch;

  LedgerEntry entry(
    String text,
    int atMs, {
    String plan = 'read chapter two',
  }) =>
      LedgerEntry.create(createdAtMs: atMs, text: text, planSnapshot: plan);

  Future<void> boot(WidgetTester tester, List<LedgerEntry> entries) async {
    await tester.pumpWidget(const SizedBox());
    plans = InMemoryPlanStore();
    ledger = InMemoryLedgerStore()..entries.addAll(entries);
    blocks = InMemoryBlockStore();
    eraser = InMemoryDataEraser(plans: plans, ledger: ledger, blocks: blocks);
    audio = FakeAudio();
    controller = SessionController(
      plans: plans,
      ledger: ledger,
      blocks: blocks,
      eraser: eraser,
      lock: FakeScreenLock(),
      clock: StepClock(newest),
      audio: audio,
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
          deps: testDeps(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }

  Finder control(String id) =>
      find.byWidgetPredicate((w) => w is SpecControl && w.id == id);

  Future<void> tapSpec(WidgetTester tester, String id, {int at = 0}) async {
    final target = control(id);
    expect(target, findsWidgets, reason: id);
    final press =
        find.descendant(of: target.at(at), matching: find.byType(Press));
    await tester.ensureVisible(press);
    await tester.pump();
    await tester.tap(press);
    await tester.pump(const Duration(milliseconds: 200));
    // The Ledger screen loads its sentences asynchronously: one more frame.
    await tester.pump();
  }

  Future<void> toLedger(WidgetTester tester) async {
    await tapSpec(tester, 'start.settings');
    await tapSpec(tester, 'settings.ledger');
    expect(controller.state.screen, ScreenId.ledger);
  }

  List<String> allText(WidgetTester tester) => [
        for (final t in tester.widgetList<Text>(find.byType(Text)))
          if (t.data != null) t.data!,
      ];

  group('Settings (FR-SET-01)', () {
    testWidgets('offers the Ledger link, delete all data and a way back',
        (tester) async {
      await boot(tester, []);
      await tapSpec(tester, 'start.settings');
      expect(controller.state.screen, ScreenId.settings);
      expect(find.text(Copy.settingsLedger.text), findsOneWidget);
      expect(find.text(Copy.settingsDeleteAll.text), findsOneWidget);
      expect(find.text(Copy.settingsPrivacy.text), findsOneWidget);
      expect(
        auditScreen(
          tester,
          ScreenSpecs.all[ScreenId.settings]!,
          absent: {'settings.deleteConfirm', 'settings.deleteKeep'},
        ),
        isEmpty,
      );
    });

    testWidgets('delete all data asks first, and keep leaves everything',
        (tester) async {
      await boot(tester, [entry('a sentence', newest)]);
      await tapSpec(tester, 'start.settings');
      await tapSpec(tester, 'settings.deleteAll');
      expect(find.text(Copy.settingsDeleteAsk.text), findsOneWidget);
      expect(
        auditScreen(
          tester,
          ScreenSpecs.all[ScreenId.settings]!,
          absent: {'settings.deleteAll'},
        ),
        isEmpty,
      );
      expect(eraser.calls, 0);
      expect(find.byType(Dialog), findsNothing);

      await tapSpec(tester, 'settings.deleteKeep');
      expect(find.text(Copy.settingsDeleteAsk.text), findsNothing);
      expect(find.text(Copy.settingsDeleteAll.text), findsOneWidget);
      expect(eraser.calls, 0);
      expect(ledger.entries, hasLength(1));
    });

    testWidgets('confirming erases everything and lands on Start',
        (tester) async {
      await boot(tester, [entry('a sentence', newest)]);
      await tapSpec(tester, 'start.settings');
      await tapSpec(tester, 'settings.deleteAll');
      await tapSpec(tester, 'settings.deleteConfirm');
      expect(eraser.calls, 1);
      expect(controller.state.screen, ScreenId.start);
      expect(ledger.entries, isEmpty);
      expect(find.text(Copy.startBegin.text), findsOneWidget);
    });

    testWidgets('the ask is gone when Settings is opened again',
        (tester) async {
      await boot(tester, []);
      await tapSpec(tester, 'start.settings');
      await tapSpec(tester, 'settings.deleteAll');
      await tapSpec(tester, 'settings.back');
      await tapSpec(tester, 'start.settings');
      expect(find.text(Copy.settingsDeleteAsk.text), findsNothing);
    });
  });

  group('the Ledger screen (FR-LED-07)', () {
    testWidgets('is reached from Settings and matches its spec',
        (tester) async {
      await boot(tester, [entry('the chain rule', newest)]);
      await toLedger(tester);
      expect(find.text(Copy.ledgerTitle.text), findsOneWidget);
      expect(
        auditScreen(
          tester,
          ScreenSpecs.all[ScreenId.ledger]!,
          absent: {'ledger.deleteConfirm', 'ledger.deleteKeep'},
        ),
        isEmpty,
      );
    });

    testWidgets('lists sentences newest first, each with its date and plan',
        (tester) async {
      await boot(tester, [
        entry('oldest sentence', oldest, plan: 'plan one'),
        entry('newest sentence', newest, plan: 'plan three'),
        entry('middle sentence', middle, plan: 'plan two'),
      ]);
      await toLedger(tester);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('newest sentence'), lessThan(top('middle sentence')));
      expect(top('middle sentence'), lessThan(top('oldest sentence')));

      for (final at in [oldest, middle, newest]) {
        expect(find.text(dateOf(at)), findsOneWidget, reason: dateOf(at));
      }
      expect(find.text('You planned: plan one'), findsOneWidget);
      expect(find.text('You planned: plan three'), findsOneWidget);
    });

    testWidgets('a migrated sentence with no plan shows its date only',
        (tester) async {
      await boot(tester, [entry('from the old version', oldest, plan: '')]);
      await toLedger(tester);
      expect(find.text('from the old version'), findsOneWidget);
      expect(find.text(dateOf(oldest)), findsOneWidget);
      expect(find.textContaining('You planned'), findsNothing);
    });

    testWidgets('shows no total, average, longest or count (CON-13)',
        (tester) async {
      await boot(tester, [
        entry('first sentence', oldest),
        entry('second sentence', middle),
        entry('third sentence', newest),
      ]);
      await toLedger(tester);

      final texts = allText(tester);
      expect(texts, isNotEmpty);
      final words = texts
          .expand((t) => t.toLowerCase().split(RegExp(r'[^a-z]+')))
          .toList();
      expect(aggregateKeys(words), isEmpty);
      for (final banned in ['sessions', 'minutes', 'hours', 'average', 'of']) {
        expect(words, isNot(contains(banned)), reason: banned);
      }
      // Every number on the screen belongs to one entry's own date.
      final dates = {
        for (final at in [oldest, middle, newest]) dateOf(at),
      };
      for (final t in texts.where((t) => RegExp(r'\d').hasMatch(t))) {
        expect(dates, contains(t), reason: 'a number outside an entry: "$t"');
      }
    });

    testWidgets(
        'an empty Ledger says so, has no delete control and has an exit',
        (tester) async {
      await boot(tester, []);
      await toLedger(tester);
      expect(find.text(Copy.ledgerEmpty.text), findsOneWidget);
      expect(control('ledger.delete'), findsNothing);
      await tapSpec(tester, 'ledger.back');
      expect(controller.state.screen, ScreenId.settings);
    });

    testWidgets('exit and the OS back gesture both return to Settings',
        (tester) async {
      await boot(tester, [entry('x', newest)]);
      await toLedger(tester);
      await tapSpec(tester, 'ledger.back');
      expect(controller.state.screen, ScreenId.settings);

      await tapSpec(tester, 'settings.ledger');
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.state.screen, ScreenId.settings);
    });
  });

  group('delete one sentence (DR-04)', () {
    testWidgets('asks first; keep leaves the sentence', (tester) async {
      await boot(tester, [entry('keep me', newest)]);
      await toLedger(tester);
      await tapSpec(tester, 'ledger.delete');
      expect(find.text(Copy.ledgerDeleteAsk.text), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(ledger.entries, hasLength(1));
      expect(
        auditScreen(
          tester,
          ScreenSpecs.all[ScreenId.ledger]!,
          absent: {'ledger.delete'},
        ),
        isEmpty,
      );

      await tapSpec(tester, 'ledger.deleteKeep');
      expect(find.text(Copy.ledgerDeleteAsk.text), findsNothing);
      expect(find.text('keep me'), findsOneWidget);
      expect(ledger.entries, hasLength(1));
    });

    testWidgets('confirming removes that sentence from storage and the screen',
        (tester) async {
      await boot(tester, [
        entry('stay one', oldest),
        entry('go away', middle),
        entry('stay two', newest),
      ]);
      await toLedger(tester);
      final cues = audio.played.length;

      // Rows are newest first: stay two, go away, stay one.
      await tapSpec(tester, 'ledger.delete', at: 1);
      await tapSpec(tester, 'ledger.deleteConfirm');

      expect(controller.state.screen, ScreenId.ledger);
      expect(ledger.entries.map((e) => e.text), ['stay one', 'stay two']);
      expect(find.text('go away'), findsNothing);
      expect(find.text('stay one'), findsOneWidget);
      expect(find.text('stay two'), findsOneWidget);
      expect(audio.played.length, greaterThan(cues), reason: 'a cue (CON-17)');
    });

    testWidgets('deleting the last sentence shows the empty state',
        (tester) async {
      await boot(tester, [entry('only one', newest)]);
      await toLedger(tester);
      await tapSpec(tester, 'ledger.delete');
      await tapSpec(tester, 'ledger.deleteConfirm');
      expect(ledger.entries, isEmpty);
      expect(find.text(Copy.ledgerEmpty.text), findsOneWidget);
    });
  });
}
