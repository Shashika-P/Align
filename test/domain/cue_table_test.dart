import 'package:align/domain/cue_table.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/flow_walk.dart';

/// CON-17: every state change is announced by a sound, a haptic and a visual
/// change. The visual one is the screen itself changing; this is the table of
/// the other two.
void main() {
  test('every transition a person can take has exactly one sound and haptic',
      () {
    final problems = <String>[];
    final edges = edgesOf(ScreenSpecs.all, problems);
    expect(problems, isEmpty);
    expect(edges, isNotEmpty);
    for (final e in edges.where((e) => !e.leavesApp)) {
      final cue = CueTable.forTransition(e.from, e.to);
      expect(cue, isNotNull, reason: '${e.from.name} > ${e.to.name}');
      expect(e.from == e.to, isFalse);
    }
  });

  test('no cue when nothing changed', () {
    expect(CueTable.forTransition(ScreenId.plan, ScreenId.plan), isNull);
  });

  test('ending from the paused screen is cued like finishing the block', () {
    final end = CueTable.forTransition(ScreenId.paused, ScreenId.closing)!;
    final finish = CueTable.forTransition(ScreenId.block, ScreenId.closing)!;
    expect(end.sound, finish.sound);
    expect(end.haptic, finish.haptic);
    expect(CueTable.returned.sound.name, 'settle');
    expect(CueTable.returned.haptic.name, 'light');
  });

  test('the commit gets the heaviest cue', () {
    final cue = CueTable.forTransition(ScreenId.plan, ScreenId.block)!;
    expect(cue.haptic.name, 'heavy');
    expect(cue.sound.name, 'commit');
  });
}
