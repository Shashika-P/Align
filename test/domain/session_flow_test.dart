import 'package:align/domain/reentry.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_flow.dart';
import 'package:flutter_test/flutter_test.dart';

/// ARC-07: the session is an explicit state machine in domain. These tests
/// run on the machine alone, with no widgets and no clock.
void main() {
  FlowState at(ScreenId s, [String plan = 'prefill']) =>
      FlowState(screen: s, planText: plan);

  group('Start and Plan', () {
    test('the app opens on Start', () {
      expect(FlowState.initial().screen, ScreenId.start);
    });

    test('Begin moves Start to Plan carrying the pre-fill', () {
      final step = SessionFlow.transition(
        at(ScreenId.start, ''),
        const Begin('Close everything.'),
      );
      expect(step.state.screen, ScreenId.plan);
      expect(step.state.planText, 'Close everything.');
      expect(step.effects, isEmpty);
      expect(step.changed, isTrue);
    });

    test('confirming the plan starts the block and saves the plan', () {
      final step = SessionFlow.transition(
        at(ScreenId.plan),
        const PlanConfirmed('  read\nchapter   two '),
      );
      expect(step.state.screen, ScreenId.block);
      expect(step.state.planText, 'read chapter two');
      expect(
        step.effects.whereType<SaveLastPlan>().single.text,
        'read chapter two',
      );
    });

    test('an empty confirmed plan keeps the pre-fill', () {
      final step = SessionFlow.transition(
        at(ScreenId.plan, 'prefill'),
        const PlanConfirmed('   '),
      );
      expect(step.state.screen, ScreenId.block);
      expect(step.state.planText, 'prefill');
      expect(step.effects.whereType<SaveLastPlan>().single.text, 'prefill');
    });

    test('skipping the plan starts the block and writes nothing (DR-06)', () {
      final step =
          SessionFlow.transition(at(ScreenId.plan), const PlanSkipped());
      expect(step.state.screen, ScreenId.block);
      expect(step.state.planText, 'prefill');
      expect(step.effects, isEmpty);
    });
  });

  group('the re-entry card (FR-OPN-01, FR-OPN-03, FR-OPN-04, RMV-13)', () {
    const card = ReentryCard(sentence: 'the chain rule', writtenAtMs: 1);
    FlowState planWithCard() =>
        const FlowState(screen: ScreenId.plan, planText: 'p', card: card);
    FlowState onCard() =>
        const FlowState(screen: ScreenId.reentry, planText: 'p', card: card);

    test('Begin carries the card into the state', () {
      final step = SessionFlow.transition(
        at(ScreenId.start, ''),
        const Begin('p', card: card),
      );
      expect(step.state.card, same(card));
    });

    test('confirming the plan shows the card when there is one', () {
      final step = SessionFlow.transition(
        planWithCard(),
        const PlanConfirmed('p'),
      );
      expect(step.state.screen, ScreenId.reentry);
      expect(step.effects.whereType<SaveLastPlan>().single.text, 'p');
    });

    test('with no card the plan goes straight to the block (first session)',
        () {
      final step =
          SessionFlow.transition(at(ScreenId.plan), const PlanConfirmed('p'));
      expect(step.state.screen, ScreenId.block);
    });

    test('skipping the plan never shows the card', () {
      final step = SessionFlow.transition(planWithCard(), const PlanSkipped());
      expect(step.state.screen, ScreenId.block);
    });

    test(
        'the card ends into the block by skip or by the timer, writing '
        'nothing', () {
      for (final e in <FlowEvent>[
        const ReentrySkipped(),
        const CardElapsed(),
      ]) {
        final step = SessionFlow.transition(onCard(), e);
        expect(step.state.screen, ScreenId.block, reason: '$e');
        expect(step.effects, isEmpty, reason: '$e');
      }
    });

    test('the breathing offer opens from the card and returns to the block',
        () {
      final open = SessionFlow.transition(onCard(), const OpenBreathing());
      expect(open.state.screen, ScreenId.breathing);
      expect(open.effects, isEmpty);
      final back = SessionFlow.transition(open.state, const Exit());
      expect(back.state.screen, ScreenId.block);
      expect(back.effects, isEmpty);
    });

    test(
        'an interruption on the card or the offer returns to the plan with '
        'no write and no resume', () {
      for (final id in [ScreenId.reentry, ScreenId.breathing]) {
        final step = SessionFlow.transition(
          FlowState(screen: id, planText: 'p', card: card),
          const Interrupted(),
        );
        expect(step.state.screen, ScreenId.plan, reason: id.name);
        expect(step.state.planText, 'p');
        expect(step.effects, isEmpty, reason: id.name);
      }
    });

    test('an interruption elsewhere changes nothing', () {
      for (final id in [
        ScreenId.start,
        ScreenId.plan,
        ScreenId.paused,
        ScreenId.closing,
        ScreenId.settings,
      ]) {
        final step = SessionFlow.transition(at(id), const Interrupted());
        expect(step.changed, isFalse, reason: id.name);
        expect(step.effects, isEmpty);
      }
    });

    test('exit from the card leaves for Start, and the card is dropped', () {
      final step = SessionFlow.transition(onCard(), const Exit());
      expect(step.state.screen, ScreenId.start);
      expect(step.state.card, isNull);
      expect(step.effects, isEmpty);
    });

    test('card events do nothing outside the card', () {
      for (final id in [
        ScreenId.start,
        ScreenId.plan,
        ScreenId.block,
        ScreenId.closing,
      ]) {
        for (final e in <FlowEvent>[
          const ReentrySkipped(),
          const CardElapsed(),
          const OpenBreathing(),
        ]) {
          final step = SessionFlow.transition(at(id), e);
          expect(step.changed, isFalse, reason: '${id.name} $e');
        }
      }
    });
  });

  group('the block can be paused (FR-BLK-03, FR-BLK-04, CON-03)', () {
    FlowState paused(PauseReason r) => FlowState(
          screen: ScreenId.paused,
          planText: 'p',
          pauseReason: r,
        );

    test('pause moves the block to the paused screen and writes nothing', () {
      final s = SessionFlow.transition(at(ScreenId.block), const PauseBlock());
      expect(s.state.screen, ScreenId.paused);
      expect(s.state.pauseReason, PauseReason.paused);
      expect(s.state.planText, 'prefill');
      expect(s.effects, isEmpty);
    });

    test(
        'an interruption in the block lands on the same screen, for a '
        'different reason', () {
      final s = SessionFlow.transition(at(ScreenId.block), const Interrupted());
      expect(s.state.screen, ScreenId.paused);
      expect(s.state.pauseReason, PauseReason.interrupted);
      expect(s.effects, isEmpty);
    });

    test('resume returns to the block; end goes to the closing step', () {
      for (final r in PauseReason.values) {
        final back = SessionFlow.transition(paused(r), const ResumeBlock());
        expect(back.state.screen, ScreenId.block);
        expect(back.state.planText, 'p');
        expect(back.effects, isEmpty);
        final end = SessionFlow.transition(paused(r), const EndBlock());
        expect(end.state.screen, ScreenId.closing);
        expect(end.state.planText, 'p', reason: 'kept for the snapshot');
        expect(end.effects, isEmpty);
      }
    });

    test('a second interruption while paused changes nothing', () {
      final s = SessionFlow.transition(
        paused(PauseReason.paused),
        const Interrupted(),
      );
      expect(s.changed, isFalse);
    });

    test('the closing step after End saves with the plan in force', () {
      final end = SessionFlow.transition(
        paused(PauseReason.interrupted),
        const EndBlock(),
      );
      final save =
          SessionFlow.transition(end.state, const SentenceSaved('limits'));
      expect(save.effects.whereType<SaveEntry>().single.planSnapshot, 'p');
    });

    test('pause events do nothing outside the block and the paused screen', () {
      for (final id in [
        ScreenId.start,
        ScreenId.plan,
        ScreenId.reentry,
        ScreenId.breathing,
        ScreenId.closing,
        ScreenId.settings,
      ]) {
        for (final e in <FlowEvent>[
          const PauseBlock(),
          const ResumeBlock(),
          const EndBlock(),
        ]) {
          expect(
            SessionFlow.transition(at(id), e).changed,
            isFalse,
            reason: '${id.name} $e',
          );
        }
      }
      expect(
        SessionFlow.transition(at(ScreenId.block), const ResumeBlock()).changed,
        isFalse,
      );
    });

    test('the card and the offer have no pause (CON-03)', () {
      for (final id in [ScreenId.reentry, ScreenId.breathing]) {
        expect(
          SessionFlow.transition(at(id), const PauseBlock()).changed,
          isFalse,
        );
      }
    });

    test('leaving to Start drops the reason', () {
      final s =
          SessionFlow.transition(paused(PauseReason.paused), const Exit());
      expect(s.state.screen, ScreenId.start);
      expect(s.state.pauseReason, isNull);
    });
  });

  group('the closing step (FR-CLS-01..04, DR-06)', () {
    FlowState closing([String plan = 'read chapter two']) =>
        at(ScreenId.closing, plan);

    test('the block finishes into the closing step', () {
      final s =
          SessionFlow.transition(at(ScreenId.block), const BlockFinished());
      expect(s.state.screen, ScreenId.closing);
      expect(s.effects, isEmpty);
    });

    test('a sentence is saved with the plan in force, then Start', () {
      final s = SessionFlow.transition(
        closing(),
        const SentenceSaved('  the chain\nrule  '),
      );
      expect(s.state.screen, ScreenId.start);
      final save = s.effects.whereType<SaveEntry>().single;
      expect(save.text, 'the chain rule');
      expect(save.planSnapshot, 'read chapter two');
      expect(s.state.savedText, 'the chain rule');
    });

    test('one word is a valid answer (FR-CLS-04)', () {
      final s =
          SessionFlow.transition(closing(), const SentenceSaved('limits'));
      expect(s.effects.whereType<SaveEntry>().single.text, 'limits');
    });

    test('empty text cannot be saved (FR-CLS-02)', () {
      for (final empty in ['', '   ', '\n\t']) {
        final s = SessionFlow.transition(closing(), SentenceSaved(empty));
        expect(s.state.screen, ScreenId.closing, reason: 'empty: "$empty"');
        expect(s.effects, isEmpty);
      }
    });

    test('nothing comes to mind ends the step and writes nothing (SC-06)', () {
      final s = SessionFlow.transition(closing(), const NothingComesToMind());
      expect(s.state.screen, ScreenId.start);
      expect(s.effects, isEmpty);
      expect(s.state.savedText, isNull);
    });

    test('skip ends the step and writes nothing', () {
      final s = SessionFlow.transition(closing(), const ClosingSkipped());
      expect(s.state.screen, ScreenId.start);
      expect(s.effects, isEmpty);
      expect(s.state.savedText, isNull);
    });

    test('the saved note is shown once: Begin clears it', () {
      final saved = SessionFlow.transition(
        closing(),
        const SentenceSaved('limits'),
      );
      final next = SessionFlow.transition(saved.state, const Begin('x'));
      expect(next.state.savedText, isNull);
    });

    test('the closing events do nothing on other screens', () {
      for (final id in [ScreenId.start, ScreenId.plan, ScreenId.block]) {
        for (final e in <FlowEvent>[
          const SentenceSaved('x'),
          const NothingComesToMind(),
          const ClosingSkipped(),
        ]) {
          final s = SessionFlow.transition(at(id), e);
          expect(s.changed, isFalse, reason: '${id.name} $e');
          expect(s.effects, isEmpty);
        }
      }
    });
  });

  group('exit', () {
    test('leaves every screen except Start for Start, writing nothing', () {
      for (final id in [
        ScreenId.plan,
        ScreenId.reentry,
        ScreenId.block,
        ScreenId.paused,
        ScreenId.closing,
        ScreenId.settings,
      ]) {
        final step = SessionFlow.transition(at(id), const Exit());
        expect(step.state.screen, ScreenId.start, reason: id.name);
        expect(step.effects, isEmpty, reason: id.name);
      }
    });

    test('at Start it leaves the app', () {
      final step = SessionFlow.transition(at(ScreenId.start), const Exit());
      expect(step.state.screen, ScreenId.start);
      expect(step.effects.single, isA<LeaveApp>());
    });
  });

  group('settings', () {
    test('open from Start only, and exit returns to Start', () {
      final open =
          SessionFlow.transition(at(ScreenId.start), const OpenSettings());
      expect(open.state.screen, ScreenId.settings);
      expect(open.effects, isEmpty);
      for (final id in [ScreenId.plan, ScreenId.block, ScreenId.closing]) {
        final ignored = SessionFlow.transition(at(id), const OpenSettings());
        expect(ignored.changed, isFalse, reason: id.name);
      }
    });
  });

  group('events that do not apply', () {
    test('leave the state exactly as it was and do nothing', () {
      final cases = <(ScreenId, FlowEvent)>[
        (ScreenId.start, const PlanConfirmed('x')),
        (ScreenId.start, const BlockFinished()),
        (ScreenId.plan, const BlockFinished()),
        (ScreenId.plan, const Begin('x')),
        (ScreenId.block, const PlanSkipped()),
        (ScreenId.closing, const Begin('x')),
        (ScreenId.settings, const PlanConfirmed('x')),
      ];
      for (final (screen, event) in cases) {
        final before = at(screen);
        final step = SessionFlow.transition(before, event);
        expect(step.changed, isFalse, reason: '$screen $event');
        expect(step.state.screen, screen);
        expect(step.effects, isEmpty);
      }
    });
  });

  group('plan sanitising is in the domain, not the widget', () {
    test('a very long plan is cut to the limit', () {
      final step = SessionFlow.transition(
        at(ScreenId.plan),
        PlanConfirmed('a' * 500),
      );
      expect(step.state.planText.length, lessThanOrEqualTo(160));
    });
  });
}
