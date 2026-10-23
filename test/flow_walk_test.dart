import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_flow.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/flow_walk.dart';

/// NFR-TST-08, NFR-TST-05, ARC-06. The ceiling is two required inputs on any
/// path. The walk follows the real state machine through the declared screen
/// specs, so the design is what is tested; `test/ui/session_screens_test.dart`
/// then checks the real widgets against the same specs.
void main() {
  const specs = ScreenSpecs.all;

  group('the ceiling (CON-11)', () {
    test('no path needs more than two required inputs', () {
      final r = walk(specs);
      expect(r.problems, isEmpty, reason: r.problems.join('\n'));
      expect(r.paths, isNotEmpty);
      assertCeiling(r, specs);
    });

    test('SC-01 and SC-02 need exactly two: the plan and the closing', () {
      final r = walk(specs);
      final session = r.paths.firstWhere(
        (p) => p.contains(ScreenId.block) && p.contains(ScreenId.closing),
      );
      expect(r.requiredOn(session, specs), 2);
    });

    test('SC-02 goes through the card and still needs exactly two', () {
      final r = walk(specs);
      final repeat = r.paths.where(
        (p) =>
            p.contains(ScreenId.reentry) &&
            p.contains(ScreenId.block) &&
            p.contains(ScreenId.closing),
      );
      expect(repeat, isNotEmpty);
      for (final p in repeat) {
        expect(r.requiredOn(p, specs), 2);
      }
    });

    test('the card and the breathing offer ask for nothing (FR-OPN-01)', () {
      for (final id in [ScreenId.reentry, ScreenId.breathing]) {
        expect(
          specs[id]!
              .inputs
              .where((i) => i.required || i.kind == InputKind.text),
          isEmpty,
          reason: id.name,
        );
        expect(specs[id]!.exits, isNotEmpty, reason: id.name);
      }
      expect(
        specs[ScreenId.reentry]!.inputs.map((i) => i.id).toSet(),
        {'reentry.skip', 'reentry.breathe'},
      );
      expect(
        specs[ScreenId.reentry]!
            .inputs
            .firstWhere((i) => i.id == 'reentry.skip')
            .skippable,
        isTrue,
      );
    });

    test('re-asks add no required input and the ceiling stays two (SC-03)', () {
      final r = walk(specs);
      final withAsks = r.paths.where(
        (p) =>
            p.contains(ScreenId.block) &&
            p.contains(ScreenId.reask) &&
            p.contains(ScreenId.closing),
      );
      expect(withAsks, isNotEmpty);
      for (final p in withAsks) {
        expect(r.requiredOn(p, specs), 2, reason: p.join('>'));
      }
      final viaReveal = r.paths.where((p) => p.contains(ScreenId.reveal));
      expect(viaReveal, isNotEmpty);
      for (final id in [ScreenId.reask, ScreenId.reveal]) {
        expect(specs[id]!.inputs.where((i) => i.required), isEmpty);
        expect(specs[id]!.exits, isNotEmpty);
      }
      assertCeiling(r, specs);
    });

    test('"skip these" is one control on the ask and reaches the new sentence',
        () {
      final ask = specs[ScreenId.reask]!;
      final skipAll = ask.inputs.firstWhere((i) => i.id == 'reask.skipThese');
      expect(skipAll.fires, FlowEventKind.skipThese);
      expect(skipAll.skippable, isTrue);
      final r = walk(specs);
      expect(r.problems, isEmpty);
      final step = SessionFlow.transition(
        FlowState(
          screen: ScreenId.reask,
          reAsks: [
            LedgerEntry.create(createdAtMs: 0, text: 'a', planSnapshot: ''),
            LedgerEntry.create(createdAtMs: 1, text: 'b', planSnapshot: ''),
          ],
        ),
        const SkipThese(),
      );
      expect(step.state.screen, ScreenId.closing);
      expect(step.effects.whereType<AskOutcome>(), hasLength(2));
    });

    test('pausing the block adds no required input (SC-05)', () {
      final r = walk(specs);
      final paused = r.paths.where(
        (p) => p.contains(ScreenId.block) && p.contains(ScreenId.paused),
      );
      expect(paused, isNotEmpty);
      for (final p in paused) {
        expect(r.requiredOn(p, specs), lessThanOrEqualTo(2));
      }
      expect(specs[ScreenId.paused]!.inputs.where((i) => i.required), isEmpty);
    });

    test('the block can be paused and its screen has an exit in every state',
        () {
      expect(
        specs[ScreenId.block]!.inputs.map((i) => i.id),
        containsAll(['block.pause', 'block.finish']),
      );
      expect(specs[ScreenId.block]!.exits.map((e) => e.id), ['block.exit']);
      expect(
        specs[ScreenId.paused]!.inputs.map((i) => i.id).toSet(),
        {'paused.resume', 'paused.end'},
      );
      expect(specs[ScreenId.paused]!.exits.map((e) => e.id), ['paused.exit']);
    });

    test('the card and the offer have no pause control (CON-03)', () {
      for (final id in [ScreenId.reentry, ScreenId.breathing]) {
        final fires = specs[id]!.inputs.map((i) => i.fires);
        expect(
          fires,
          isNot(contains(FlowEventKind.pauseBlock)),
          reason: id.name,
        );
      }
    });

    test('a seeded third required input fails the build', () {
      final seeded = {
        ...specs,
        ScreenId.start: ScreenSpec(
          id: ScreenId.start,
          widget: 'StartScreen',
          inputs: [
            ...specs[ScreenId.start]!.inputs,
            const InputSpec(
              'seed.third',
              InputKind.text,
              required: true,
            ),
          ],
          exits: specs[ScreenId.start]!.exits,
          root: true,
        ),
      };
      final r = walk(seeded);
      expect(() => assertCeiling(r, seeded), throwsStateError);
    });

    test('a required input cannot be declared pre-filled or skippable', () {
      const bad = ScreenSpec(
        id: ScreenId.plan,
        widget: 'PlanScreen',
        inputs: [
          InputSpec('a', InputKind.text, required: true, prefilled: true),
          InputSpec('b', InputKind.button, required: true, skippable: true),
        ],
        exits: [ExitSpec('x', ExitKind.control)],
      );
      expect(bad.problems(), hasLength(2));
    });
  });

  group('the closing step (FR-CLS-01, FR-CLS-03, FR-CLS-04)', () {
    final closing = specs[ScreenId.closing]!;
    InputSpec input(String id) => closing.inputs.firstWhere(
          (i) => i.id == id,
          orElse: () => throw StateError('closing declares no $id'),
        );

    test('declares one field, save, nothing comes to mind, skip and one exit',
        () {
      expect(
        closing.inputs.map((i) => i.id).toSet(),
        {'closing.field', 'closing.save', 'closing.nothing', 'closing.skip'},
      );
      expect(closing.exits.map((e) => e.id), ['closing.exit']);
    });

    test('the save control is the one required input of the step', () {
      expect(input('closing.save').required, isTrue);
      expect(input('closing.save').fires, FlowEventKind.sentenceSaved);
      expect(closing.inputs.where((i) => i.required), hasLength(1));
      expect(input('closing.skip').skippable, isTrue);
    });

    test('each control fires the event the machine expects', () {
      expect(input('closing.nothing').fires, FlowEventKind.nothingComesToMind);
      expect(input('closing.skip').fires, FlowEventKind.closingSkipped);
    });

    test('the block offers finish and an exit (INV-5)', () {
      final block = specs[ScreenId.block]!;
      expect(block.inputs.map((i) => i.id), contains('block.finish'));
      expect(block.exits, isNotEmpty);
    });
  });

  group('baseline (FR-ENT-01)', () {
    // docs/UX_BASELINE.md section 4: 5 scripted taps and 3 required taps from
    // launch to the locked block in v7 (onboarding included).
    test('launch to the block is no worse than v7', () {
      final r = walk(specs);
      expect(r.tapsToBlock, lessThanOrEqualTo(5));
      expect(r.tapsToBlock, 2, reason: 'Begin, then confirm the plan');
    });
  });

  group('exit on every route (INV-5, NFR-TST-05)', () {
    test('every screen declares an exit and the machine honours it', () {
      for (final spec in specs.values) {
        expect(spec.exits, isNotEmpty, reason: spec.id.name);
      }
      final r = walk(specs);
      expect(r.problems, isEmpty);
    });

    test('a seeded screen with no exit is reported', () {
      final seeded = {
        ...specs,
        ScreenId.closing: const ScreenSpec(
          id: ScreenId.closing,
          widget: 'ClosingPlaceholder',
          inputs: [InputSpec('closing.save', InputKind.button)],
          exits: [],
        ),
      };
      expect(walk(seeded).problems, isNotEmpty);
    });

    test('a control that fires an event the machine ignores is reported', () {
      final seeded = {
        ...specs,
        ScreenId.block: const ScreenSpec(
          id: ScreenId.block,
          widget: 'BlockPlaceholder',
          inputs: [
            InputSpec(
              'block.bogus',
              InputKind.button,
              fires: FlowEventKind.planConfirmed,
            ),
          ],
          exits: [ExitSpec('block.exit', ExitKind.control)],
        ),
      };
      expect(walk(seeded).problems, isNotEmpty);
    });

    test('the system back exit is only allowed on the root', () {
      const bad = ScreenSpec(
        id: ScreenId.plan,
        widget: 'PlanScreen',
        inputs: [],
        exits: [ExitSpec('x', ExitKind.systemBack)],
      );
      expect(bad.problems(), isNotEmpty);
    });
  });

  group('reachability', () {
    test('with the age picker off, every other screen is reachable from Start',
        () {
      final r = walk(specs);
      expect(r.problems, isEmpty, reason: r.problems.join('\n'));
      expect(
        r.reached,
        ScreenId.values.where((id) => id != ScreenId.agePicker).toSet(),
      );
    });

    test('with the age picker on, it is where the app opens and Start follows',
        () {
      final r = walk(specs, agePicker: true);
      expect(r.problems, isEmpty, reason: r.problems.join('\n'));
      expect(r.reached, ScreenId.values.toSet());
      assertCeiling(r, specs);
      // Nothing is required on the picker, so the ceiling stays two and the
      // launch-to-block count does not grow (FR-AGE-04).
      expect(
        specs[ScreenId.agePicker]!.inputs.where((i) => i.required),
        isEmpty,
      );
      expect(r.tapsToBlock, 2);
      expect(
        r.paths.where((p) => p.first == ScreenId.agePicker),
        isNotEmpty,
      );
    });

    test('the ceiling holds in both flag states', () {
      for (final on in [false, true]) {
        final r = walk(specs, agePicker: on);
        assertCeiling(r, specs);
        for (final p in r.paths) {
          expect(r.requiredOn(p, specs), lessThanOrEqualTo(2), reason: '$on');
        }
      }
    });
  });

  group('Settings and the Why screen (FR-SET-01, FR-WHY-02)', () {
    test('Settings declares exactly the final controls and nothing else', () {
      expect(
        specs[ScreenId.settings]!.inputs.map((i) => i.id).toSet(),
        {
          'settings.ledger',
          'settings.why',
          'settings.cue.0800',
          'settings.cue.1200',
          'settings.cue.1600',
          'settings.cue.1900',
          'settings.cue.2100',
          'settings.cue.off',
          'settings.sound',
          'settings.haptics',
          'settings.reduceMotion',
          'settings.deleteAll',
          'settings.deleteConfirm',
          'settings.deleteKeep',
        },
      );
      expect(
        specs[ScreenId.settings]!.inputs.where((i) => i.required),
        isEmpty,
      );
    });

    test('the Why screen is two taps from Start and is never on a required '
        'path', () {
      final r = walk(specs);
      expect(r.taps[ScreenId.why], 2);
      expect(r.tapsToPress('settings.cue.1900', specs), 2);
      expect(r.tapsToPress('settings.ledger', specs), 2);
      expect(r.tapsToPress('settings.deleteAll', specs), 2);
      // No path to the block, the closing step or a re-ask passes through it.
      for (final p in r.paths) {
        if (p.contains(ScreenId.why)) {
          expect(p.contains(ScreenId.block), isFalse, reason: p.join('>'));
          expect(p.contains(ScreenId.closing), isFalse, reason: p.join('>'));
        }
      }
      expect(specs[ScreenId.why]!.inputs.where((i) => i.required), isEmpty);
      expect(specs[ScreenId.why]!.exits, isNotEmpty);
    });
  });

  group('the Ledger and deletion are reachable (NFR-TST-11, FR-LED-07, '
      'FR-SET-01)', () {
    test('the Ledger screen is two taps from Start', () {
      final r = walk(specs);
      expect(r.problems, isEmpty, reason: r.problems.join('\n'));
      expect(r.taps[ScreenId.settings], 1);
      expect(r.taps[ScreenId.ledger], 2);
    });

    test('delete all data can be pressed within two taps of Start', () {
      final r = walk(specs);
      expect(r.tapsToPress('settings.deleteAll', specs), 2);
      // Confirming it lands on Start with the erase effect.
      final step = SessionFlow.transition(
        const FlowState(screen: ScreenId.settings),
        sampleEvent(FlowEventKind.deleteAll),
      );
      expect(step.state.screen, ScreenId.start);
      expect(step.effects.whereType<EraseAll>(), hasLength(1));
      expect(
        specs[ScreenId.settings]!
            .inputs
            .firstWhere((i) => i.id == 'settings.deleteConfirm')
            .fires,
        FlowEventKind.deleteAll,
      );
    });

    test('a per-entry delete control is within three taps', () {
      final r = walk(specs);
      expect(r.tapsToPress('ledger.delete', specs), 3);
    });

    test('Settings and the Ledger screen require nothing and have exits', () {
      for (final id in [ScreenId.settings, ScreenId.ledger]) {
        expect(specs[id]!.inputs.where((i) => i.required), isEmpty);
        expect(specs[id]!.exits, isNotEmpty);
        expect(specs[id]!.inputs.where((i) => i.kind == InputKind.text), isEmpty);
      }
      assertCeiling(walk(specs), specs);
    });

    test('removing the Ledger link from Settings fails the walk', () {
      final settings = specs[ScreenId.settings]!;
      final seeded = {
        ...specs,
        ScreenId.settings: ScreenSpec(
          id: ScreenId.settings,
          widget: settings.widget,
          inputs: [
            for (final i in settings.inputs)
              if (i.id != 'settings.ledger') i,
          ],
          exits: settings.exits,
        ),
      };
      final r = walk(seeded);
      expect(r.problems, contains('ledger: not reachable'));
      expect(r.tapsToPress('ledger.delete', seeded), isNull);
    });

    test('removing the delete-all confirmation is noticed', () {
      final settings = specs[ScreenId.settings]!;
      final seeded = {
        ...specs,
        ScreenId.settings: ScreenSpec(
          id: ScreenId.settings,
          widget: settings.widget,
          inputs: [
            for (final i in settings.inputs)
              if (i.fires != FlowEventKind.deleteAll) i,
          ],
          exits: settings.exits,
        ),
      };
      final reachesStart = edgesOf(seeded, <String>[]).any(
        (e) => e.from == ScreenId.settings && e.to == ScreenId.start &&
            e.control != 'settings.back',
      );
      expect(reachesStart, isFalse);
    });
  });

  group('how an undeclared screen is caught', () {
    test('1. every ScreenId has a spec', () {
      for (final id in ScreenId.values) {
        expect(specs[id], isNotNull, reason: id.name);
        expect(specs[id]!.id, id);
      }
    });

    // Every screen class in lib/ui/session must be declared; that scan runs in
    // test/ui/session_screens_test.dart, where the folder exists.
    test('2. an undeclared screen class is not in the specs', () {
      final seeded = RegExp(
        r'^class (\w+(?:Screen|Placeholder))\b',
        multiLine: true,
      ).allMatches('class SneakyScreen extends StatelessWidget {}').map(
            (m) => m.group(1)!,
          );
      expect(seeded, contains('SneakyScreen'));
      expect(
        specs.values.map((s) => s.widget),
        isNot(contains('SneakyScreen')),
      );
    });
  });
}
