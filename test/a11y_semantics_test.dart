import 'package:align/core/theme.dart';
import 'package:align/ui/session/session_chrome.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/screen_tour.dart';

/// NFR-ACC-02 (labels, focus order, visible focus) and NFR-ACC-04 (nothing
/// relies on sound or haptics alone), through the real widget tree with
/// semantics on.
///
/// Not covered here, because it needs a device: what TalkBack actually says.
void main() {
  setUpAll(loadRoboto);

  /// One semantics node, in a global frame, in logical pixels.
  ({String label, String hint, bool button, bool field, Rect rect}) describe(
    SemanticsNode node,
    Matrix4 toGlobal,
    double pixelRatio,
  ) {
    final data = node.getSemanticsData();
    final r = MatrixUtils.transformRect(toGlobal, node.rect);
    return (
      label: data.label,
      hint: data.hint,
      button: data.flagsCollection.isButton,
      field: data.flagsCollection.isTextField,
      rect: Rect.fromLTRB(
        r.left / pixelRatio,
        r.top / pixelRatio,
        r.right / pixelRatio,
        r.bottom / pixelRatio,
      ),
    );
  }

  /// All nodes in the order a screen reader walks them.
  List<({String label, String hint, bool button, bool field, Rect rect})> walk(
    WidgetTester tester,
  ) {
    final out =
        <({String label, String hint, bool button, bool field, Rect rect})>[];
    final ratio = tester.view.devicePixelRatio;
    void visit(SemanticsNode node, Matrix4 parent) {
      final toGlobal = node.transform == null
          ? parent
          : (parent.clone()..multiply(node.transform!));
      out.add(describe(node, toGlobal, ratio));
      for (final c in node
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)) {
        visit(c, toGlobal);
      }
    }

    visit(
      tester
          .binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
      Matrix4.identity(),
    );
    return out;
  }

  /// True when [b] does not come before [a] in reading order: lower, or on the
  /// same row and not to the left.
  bool inReadingOrder(Rect a, Rect b) {
    if ((b.center.dy - a.center.dy).abs() <= 16) return b.left >= a.left - 2;
    return b.center.dy > a.center.dy;
  }

  testWidgets('every control has a label a screen reader can speak',
      (tester) async {
    final handle = tester.ensureSemantics();
    final problems = <String>[];
    for (final stop in tourStops) {
      final tour =
          await Tour.boot(tester, agePicker: stop.name == 'Age picker');
      await tour.goTo(stop);
      final nodes = walk(tester);
      for (final e in find.byType(SpecControl).evaluate()) {
        final control = e.widget as SpecControl;
        final box = tester.getRect(find.byWidget(control));
        // Scrolled out of the picture, so out of the semantics tree too.
        if (box.center.dy > Tour.logicalSize.height) continue;
        final inside = nodes
            .where((n) => (n.button || n.field) && n.rect.contains(box.center))
            .toList()
          ..sort(
            (a, b) => (a.rect.width * a.rect.height)
                .compareTo(b.rect.width * b.rect.height),
          );
        if (inside.isEmpty) {
          problems.add('${stop.name}: ${control.id} has no control node');
          continue;
        }
        final n = inside.first;
        if (n.label.trim().isEmpty && n.hint.trim().isEmpty) {
          problems.add('${stop.name}: ${control.id} has no label');
        }
      }
    }
    handle.dispose();
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  testWidgets('the screen reader reads each screen top to bottom',
      (tester) async {
    final handle = tester.ensureSemantics();
    final problems = <String>[];
    for (final stop in tourStops) {
      final tour =
          await Tour.boot(tester, agePicker: stop.name == 'Age picker');
      await tour.goTo(stop);
      final spoken = walk(tester)
          .where((n) => n.label.trim().isNotEmpty && !n.rect.isEmpty)
          .where((n) => n.rect.width < 359) // not the whole-screen container
          .toList();
      for (var i = 1; i < spoken.length; i++) {
        if (!inReadingOrder(spoken[i - 1].rect, spoken[i].rect)) {
          problems.add('${stop.name}: "${spoken[i].label}" is read after '
              '"${spoken[i - 1].label}" but sits above it');
        }
      }
    }
    handle.dispose();
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  testWidgets(
      'Tab reaches every control, in reading order, with a visible ring',
      (tester) async {
    final problems = <String>[];
    for (final stop in tourStops) {
      final tour =
          await Tour.boot(tester, agePicker: stop.name == 'Age picker');
      await tour.goTo(stop);
      final declared = {
        for (final e in find.byType(SpecControl).evaluate())
          (e.widget as SpecControl).id,
      };
      final reached = <String>[];
      Rect? last;
      for (var i = 0; i < declared.length + 1; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 50));
        final focus = FocusManager.instance.primaryFocus;
        if (focus == null || focus.context == null) continue;
        String? id;
        focus.context!.visitAncestorElements((a) {
          if (a.widget is SpecControl) {
            id = (a.widget as SpecControl).id;
            return false;
          }
          return true;
        });
        if (id == null || reached.contains(id)) continue;
        reached.add(id!);
        final rect = (focus.context!.findRenderObject()! as RenderBox)
                .localToGlobal(Offset.zero) &
            (focus.context!.findRenderObject()! as RenderBox).size;
        if (last != null && !inReadingOrder(last, rect)) {
          problems.add('${stop.name}: Tab goes to $id after going down the '
              'screen past it');
        }
        last = rect;
        // A text field shows its caret; the ring is for the controls.
        final isField =
            focus.context!.findAncestorStateOfType<EditableTextState>() != null;
        if (isField) {
          final frame = tester.widget<Container>(
            find
                .descendant(
                  of: find.byType(FieldFrame),
                  matching: find.byType(Container),
                )
                .first,
          );
          final border = (frame.decoration! as BoxDecoration).border!;
          if (border.top.color != Palette.neutral.accent) {
            problems.add('${stop.name}: no focus border on $id');
          }
        }
        if (!isField &&
            find.byKey(const ValueKey('press.focusRing')).evaluate().length !=
                1) {
          problems.add('${stop.name}: no focus ring on $id');
        }
      }
      final missed = declared.difference(reached.toSet());
      if (missed.isNotEmpty) {
        problems.add('${stop.name}: Tab never reaches ${missed.join(', ')}');
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  group('NFR-ACC-04: a sound or a haptic is never the only change', () {
    testWidgets('every cue comes with a new screen', (tester) async {
      final tour = await Tour.boot(tester);
      final c = tour.controller;
      final steps = <String, Future<void> Function()>{
        'begin': () => c.begin(),
        'confirm plan': () => c.confirmPlan(c.state.planText),
        'skip card': () => c.skipReentry(),
        'pause': () => c.pauseBlock(),
        'resume': () => c.resumeBlock(),
        'finish block': () => c.finishBlock(),
        'attempt': () => c.submitAttempt('something about it'),
        'mark remembered': () => c.markRemembered(),
        'next': () => c.nextReAsk(),
        'save sentence': () => c.saveSentence('a sentence'),
      };
      final problems = <String>[];
      for (final step in steps.entries) {
        final before = c.state.screen;
        final cues = tour.audio.played.length + tour.haptics.pulsed.length;
        await step.value();
        await tester.pump(const Duration(milliseconds: 300));
        final after = c.state.screen;
        final now = tour.audio.played.length + tour.haptics.pulsed.length;
        if (now > cues && after == before) {
          problems.add('${step.key}: a cue and no change of screen '
              '($before)');
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });
}
