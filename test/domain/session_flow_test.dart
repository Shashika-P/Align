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

  group('the rest of the session (placeholders until WP1b)', () {
    test('block finishes into the closing step, which returns to Start', () {
      var s = SessionFlow.transition(at(ScreenId.block), const BlockFinished());
      expect(s.state.screen, ScreenId.closing);
      s = SessionFlow.transition(s.state, const ClosingDone());
      expect(s.state.screen, ScreenId.start);
      expect(s.effects, isEmpty);
    });
  });

  group('exit', () {
    test('leaves every screen except Start for Start, writing nothing', () {
      for (final id in [
        ScreenId.plan,
        ScreenId.block,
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
