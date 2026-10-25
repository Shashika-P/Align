import 'package:align/ui/copy.dart';
import 'package:align/ui/theme.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/ladder.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/ui/fx/effects.dart';
import 'package:align/ui/session/reask_prompt.dart';
import 'package:align/ui/session/session_host.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/copy_lint.dart';
import '../support/deps.dart';
import '../support/fakes.dart';
import '../support/screen_audit.dart';

/// SC-03 through the real widgets: FR-CLS-05, FR-CLS-06, FR-LED-04, FR-LED-06,
/// OD-15, NFR-N13.
void main() {
  const day = Ladder.dayMs;
  final noon = DateTime.utc(2023, 11, 14, 12).millisecondsSinceEpoch;
  late InMemoryLedgerStore ledger;
  late StepClock clock;
  late SessionController controller;
  var taps = 0;

  LedgerEntry item(
    String id, {
    String text = 'the product rule',
    String plan = 'read chapter two',
    int ageDays = 5,
    int rung = 1,
    bool easier = false,
  }) =>
      LedgerEntry(
        id: id,
        text: text,
        createdAtMs: noon - ageDays * day,
        planSnapshot: plan,
        rung: rung,
        lastAskedMs: null,
        nextEligibleMs: rung == 1 ? null : noon - day,
        easierNext: easier,
      );

  Future<void> boot(WidgetTester tester, List<LedgerEntry> entries) async {
    // A second boot in one test must not reuse the first tree's state.
    await tester.pumpWidget(const SizedBox());
    clock = StepClock(noon);
    ledger = InMemoryLedgerStore();
    ledger.entries.addAll(entries);
    controller = SessionController(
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

  Future<void> tapSpec(WidgetTester tester, String id) async {
    final target = find.byWidgetPredicate(
      (w) => w is SpecControl && w.id == id,
    );
    expect(target, findsOneWidget, reason: id);
    taps++;
    await tester.tap(find.descendant(of: target, matching: find.byType(Press)));
    await tester.pump(const Duration(milliseconds: 200));
  }

  /// Start to the first re-ask prompt; taps are counted from the next one.
  Future<void> toFirstAsk(WidgetTester tester) async {
    await tapSpec(tester, 'start.begin');
    await tapSpec(tester, 'plan.skip');
    await tapSpec(tester, 'block.finish');
    expect(controller.state.screen, ScreenId.reask);
    taps = 0;
  }

  List<String> allText(WidgetTester tester) => [
        for (final t in tester.widgetList<Text>(find.byType(Text)))
          if (t.data != null) t.data!,
      ];

  group('the ask (FR-CLS-05)', () {
    testWidgets('matches its spec and the original is not on it',
        (tester) async {
      await boot(tester, [item('a', text: 'the product rule')]);
      await toFirstAsk(tester);
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.reask]!), isEmpty);
      expect(find.text('the product rule'), findsNothing);
      expect(find.textContaining('product rule'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('the original appears only after an attempt', (tester) async {
      await boot(tester, [item('a')]);
      await toFirstAsk(tester);
      await tapSpec(tester, 'reask.attempt');
      expect(controller.state.screen, ScreenId.reask, reason: 'empty attempt');
      expect(find.text('the product rule'), findsNothing);
      await tester.enterText(find.byType(TextField), 'product something');
      await tapSpec(tester, 'reask.attempt');
      expect(controller.state.screen, ScreenId.reveal);
      expect(auditScreen(tester, ScreenSpecs.all[ScreenId.reveal]!), isEmpty);
      expect(find.text('the product rule'), findsOneWidget);
    });

    testWidgets('a few words are an attempt; the app compares nothing',
        (tester) async {
      await boot(tester, [item('a')]);
      await toFirstAsk(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tapSpec(tester, 'reask.attempt');
      expect(find.text('the product rule'), findsOneWidget);
      // Nothing is marked or moved by the attempt alone.
      expect(ledger.entries.single.lastAskedMs, isNull);
    });

    testWidgets('skip reveals nothing and goes on', (tester) async {
      await boot(tester, [item('a'), item('b', text: 'second one')]);
      await toFirstAsk(tester);
      await tapSpec(tester, 'reask.skip');
      expect(controller.state.screen, ScreenId.reask);
      expect(find.text('the product rule'), findsNothing);
      expect(find.text('second one'), findsNothing);
      await tapSpec(tester, 'reask.skip');
      expect(controller.state.screen, ScreenId.closing);
      expect(find.text('the product rule'), findsNothing);
      expect(find.text('second one'), findsNothing);
      expect(ledger.entries.map((e) => e.rung), [1, 1]);
    });

    testWidgets('marking is optional: Next moves on, a mark moves the rung',
        (tester) async {
      await boot(tester, [item('a', ageDays: 9), item('b', ageDays: 8)]);
      await toFirstAsk(tester);
      await tester.enterText(find.byType(TextField), 'x');
      await tapSpec(tester, 'reask.attempt');
      await tapSpec(tester, 'reveal.next');
      expect(ledger.entries.firstWhere((e) => e.id == 'a').rung, 1);
      await tester.enterText(find.byType(TextField), 'y');
      await tapSpec(tester, 'reask.attempt');
      await tapSpec(tester, 'reveal.remembered');
      expect(ledger.entries.firstWhere((e) => e.id == 'b').rung, 2);
      expect(controller.state.screen, ScreenId.closing);
    });

    testWidgets('every control on both screens is skippable or optional',
        (tester) async {
      for (final id in [ScreenId.reask, ScreenId.reveal]) {
        expect(ScreenSpecs.all[id]!.inputs.where((i) => i.required), isEmpty);
      }
    });

    testWidgets('exit works on both screens (INV-5)', (tester) async {
      await boot(tester, [item('a')]);
      await toFirstAsk(tester);
      await tapSpec(tester, 'reask.exit');
      expect(controller.state.screen, ScreenId.start);
      // Leaving holds the item as "skip these" would, and reveals nothing.
      expect(ledger.entries.single.lastAskedMs, noon);
      expect(ledger.entries.single.rung, 1);
      expect(
        ledger.entries.single.nextEligibleMs,
        noon + Ladder.gapMs(1),
      );
      expect(find.text('the product rule'), findsNothing);
      clock.advance(Duration(milliseconds: Ladder.gapMs(1)));
      await tapSpec(tester, 'start.begin');
      await tapSpec(tester, 'plan.skip');
      await tapSpec(tester, 'block.finish');
      await tester.enterText(find.byType(TextField), 'x');
      await tapSpec(tester, 'reask.attempt');
      await tapSpec(tester, 'reveal.exit');
      expect(controller.state.screen, ScreenId.start);
    });
  });

  group('skip these (FR-CLS-05, SC-03)', () {
    testWidgets('one tap reaches the new-sentence step; every item is held',
        (tester) async {
      await boot(tester, [
        item('a', ageDays: 9, rung: 3),
        item('b', ageDays: 8),
      ]);
      await toFirstAsk(tester);
      await tapSpec(tester, 'reask.skipThese');
      expect(taps, 1);
      expect(controller.state.screen, ScreenId.closing);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(Copy.closingPrompt.text), findsOneWidget);
      expect(find.text('the product rule'), findsNothing);
      expect(ledger.entries.map((e) => e.rung), [3, 1]);
      expect(
        ledger.entries.every((e) => e.lastAskedMs == clock.nowMillis()),
        isTrue,
      );
    });

    testWidgets('it is also on the reveal and still reaches closing',
        (tester) async {
      await boot(tester, [item('a', ageDays: 9), item('b', ageDays: 8)]);
      await toFirstAsk(tester);
      await tester.enterText(find.byType(TextField), 'x');
      await tapSpec(tester, 'reask.attempt');
      await tapSpec(tester, 'reveal.skipThese');
      expect(controller.state.screen, ScreenId.closing);
    });
  });

  group('N13: taps from the first re-ask prompt to the new-sentence step', () {
    testWidgets('with and without "skip these"', (tester) async {
      final results = <String, int>{};

      // Skip these: one tap.
      await boot(tester, [item('a', ageDays: 9), item('b', ageDays: 8)]);
      await toFirstAsk(tester);
      await tapSpec(tester, 'reask.skipThese');
      results['skip these'] = taps;

      // Skipping each item: one tap per item.
      await boot(tester, [item('a', ageDays: 9), item('b', ageDays: 8)]);
      await toFirstAsk(tester);
      await tapSpec(tester, 'reask.skip');
      await tapSpec(tester, 'reask.skip');
      results['skip each item'] = taps;

      // Answering each item: attempt, then mark or Next (typing is not a tap).
      await boot(tester, [item('a', ageDays: 9), item('b', ageDays: 8)]);
      await toFirstAsk(tester);
      for (var i = 0; i < 2; i++) {
        await tester.enterText(find.byType(TextField), 'x');
        await tapSpec(tester, 'reask.attempt');
        await tapSpec(tester, 'reveal.next');
      }
      results['answer each item'] = taps;

      // A test report line: this output is the measurement the owner reads (CL-08).

      // ignore: avoid_print
      print('N13 taps (2 items due, cap 2): $results');
      expect(results, {
        'skip these': 1,
        'skip each item': 2,
        'answer each item': 4,
      });
      expect(controller.state.screen, ScreenId.closing);
    });
  });

  group('no count or list of what is due (FR-LED-06)', () {
    testWidgets('with 50 due, no screen shows a number from the due set',
        (tester) async {
      await boot(tester, [
        for (var i = 0; i < 50; i++) item('e$i', ageDays: 100 - i),
      ]);
      final seen = <String>[];
      await tapSpec(tester, 'start.begin');
      seen.addAll(allText(tester));
      await tapSpec(tester, 'plan.skip');
      seen.addAll(allText(tester));
      await tapSpec(tester, 'block.finish');
      expect(controller.state.screen, ScreenId.reask);
      for (var i = 0; i < 2; i++) {
        final prompt = ReAskPrompt.prompt(controller.state.currentReAsk!);
        seen.addAll(allText(tester).where((t) => t != prompt));
        expect(allText(tester), contains(prompt));
        await tester.enterText(find.byType(TextField), 'x');
        await tapSpec(tester, 'reask.attempt');
        seen.addAll(
          allText(tester).where((t) => t != prompt && t != 'the product rule'),
        );
        await tapSpec(tester, 'reveal.next');
      }
      seen.addAll(allText(tester));
      expect(controller.state.screen, ScreenId.closing);
      final digits = seen.where((t) => RegExp(r'\d').hasMatch(t));
      expect(digits, isEmpty, reason: 'numbers on screen: $digits');
      final countWords = RegExp(
        r'\b(due|left|remaining|more|waiting|overdue|of \d)\b',
        caseSensitive: false,
      );
      expect(seen.where(countWords.hasMatch), isEmpty);
    });
  });

  group('the prompt text (FR-CLS-05, OD-16)', () {
    final entry = LedgerEntry(
      id: 'p',
      text: 'x',
      createdAtMs: noon,
      planSnapshot: 'read chapter two',
      rung: 1,
      lastAskedMs: null,
      nextEligibleMs: null,
    );

    test('a saved plan of the person\'s own: date and plan', () {
      expect(
        ReAskPrompt.prompt(entry),
        'On 14 Nov you planned: read chapter two',
      );
    });

    test('the neutral default names the date only', () {
      final e = LedgerEntry(
        id: 'p',
        text: 'x',
        createdAtMs: noon,
        planSnapshot: Copy.planNeutralDefault.text,
        rung: 1,
        lastAskedMs: null,
        nextEligibleMs: null,
      );
      expect(ReAskPrompt.prompt(e), 'On 14 Nov you wrote a sentence.');
      expect(ReAskPrompt.prompt(e), isNot(contains('planned')));
    });

    test('no saved plan (migrated from v3) names the date only', () {
      for (final plan in ['', '   ']) {
        final e = LedgerEntry(
          id: 'p',
          text: 'x',
          createdAtMs: noon,
          planSnapshot: plan,
          rung: 1,
          lastAskedMs: null,
          nextEligibleMs: null,
        );
        expect(ReAskPrompt.prompt(e), 'On 14 Nov you wrote a sentence.');
      }
    });

    test('the assembled prompts pass the copy-lint rules', () {
      final items = [
        for (final text in [
          ReAskPrompt.prompt(entry),
          ReAskPrompt.ask(entry),
          ReAskPrompt.ask(entry.copyWith(easierNext: true)),
          ReAskPrompt.cue(
            LedgerEntry(
              id: 'c',
              text: 'the chain rule',
              createdAtMs: noon,
              planSnapshot: '',
              rung: 1,
              lastAskedMs: null,
              nextEligibleMs: null,
              easierNext: true,
            ),
          )!,
        ])
          LintItem(key: 'assembled', text: text, tag: 'ps01'),
      ];
      expect(CopyLint.check(items), isEmpty);
    });

    test('every new registry string passes the copy-lint', () {
      final mine = Copy.all.where(
        (e) => e.key.startsWith('reask.') || e.key.startsWith('reveal.'),
      );
      expect(mine, hasLength(13));
      expect(CopyLint.check(mine.map(LintItem.fromEntry)), isEmpty);
    });

    test('the lint bites on a judging mark label (seeded)', () {
      expect(
        CopyLint.check(const [
          LintItem(key: 'seed', text: 'I failed to remember it', tag: 'ps08'),
        ]),
        isNotEmpty,
      );
    });
  });

  group('the cue after a reset (FR-LED-04)', () {
    LedgerEntry sentence(String text, {bool easier = true}) => LedgerEntry(
          id: 'c',
          text: text,
          createdAtMs: noon,
          planSnapshot: 'p',
          rung: 1,
          lastAskedMs: null,
          nextEligibleMs: null,
          easierNext: easier,
        );

    test('1, 2, 3 and 7 words: the cue is shorter than the sentence', () {
      for (final s in [
        'limits',
        'the chain',
        'the chain rule',
        'a b c d e f g',
      ]) {
        final cue = ReAskPrompt.cue(sentence(s));
        final shown = cue?.replaceFirst('It began: ', '');
        if (s == 'limits') {
          expect(cue, isNull, reason: 'one word has no word cue');
        } else {
          expect(shown!.split(' ').length, lessThan(s.split(' ').length));
        }
      }
    });

    test('a one-word sentence gets the shorter question, no hint', () {
      final e = sentence('limits');
      expect(ReAskPrompt.ask(e), Copy.reaskAskShort.text);
      expect(ReAskPrompt.cue(e), isNull);
      expect(ReAskPrompt.ask(e).contains('limits'), isFalse);
    });

    test('without the flag there is no cue and the usual question', () {
      final e = sentence('the chain rule', easier: false);
      expect(ReAskPrompt.cue(e), isNull);
      expect(ReAskPrompt.ask(e), Copy.reaskAsk.text);
    });

    testWidgets('shown with the prompt, before the attempt, only if reset',
        (tester) async {
      await boot(tester, [
        item('a', text: 'the chain rule', ageDays: 9, easier: true),
        item('b', text: 'the chain rule too', ageDays: 8),
      ]);
      await toFirstAsk(tester);
      expect(find.text('It began: the'), findsOneWidget);
      expect(find.text(Copy.reaskAskShort.text), findsOneWidget);
      expect(find.text('the chain rule'), findsNothing);
      await tapSpec(tester, 'reask.skip');
      expect(find.textContaining('It began'), findsNothing);
      expect(find.text(Copy.reaskAsk.text), findsOneWidget);
    });

    testWidgets(
        'gone after remembered, unmarked and skipped, back after a reset',
        (tester) async {
      final reset = item('a', text: 'the chain rule', easier: true);
      for (final o in [
        ReAskOutcome.remembered,
        ReAskOutcome.unmarked,
        ReAskOutcome.skipped,
      ]) {
        expect(ReAskPrompt.cue(Ladder.apply(reset, o, noon)), isNull);
      }
      expect(
        ReAskPrompt.cue(Ladder.apply(reset, ReAskOutcome.notRemembered, noon)),
        isNotNull,
      );
    });
  });
}
