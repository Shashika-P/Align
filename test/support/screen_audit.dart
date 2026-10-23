import 'package:align/domain/screen_spec.dart';
import 'package:align/ui/fx/effects.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks the real widget tree against the declared spec (ARC-06): every
/// declared control is present exactly once, nothing interactive is
/// undeclared, and every control is at least 48 x 48.
///
/// [absent] names declared controls that are not on the screen in the state
/// under test (the second step of a two-step delete is only there once the
/// first has been tapped). The ids must be declared, so it cannot hide a typo.
List<String> auditScreen(
  WidgetTester tester,
  ScreenSpec spec, {
  Set<String> absent = const {},
}) {
  final problems = <String>[];

  final found = tester
      .widgetList<SpecControl>(find.byType(SpecControl))
      .map((c) => c.id)
      .toList()
    ..sort();
  final declared = <String>[
    for (final i in spec.inputs)
      if (!absent.contains(i.id)) i.id,
    for (final e in spec.exits)
      if (e.kind == ExitKind.control && !absent.contains(e.id)) e.id,
  ]..sort();
  final every = {
    for (final i in spec.inputs) i.id,
    for (final e in spec.exits) e.id,
  };
  for (final id in absent) {
    if (!every.contains(id)) {
      problems.add('${spec.id.name}: absent "$id" is not declared');
    }
  }
  if (found.join(',') != declared.join(',')) {
    problems.add('${spec.id.name}: controls in the tree $found, declared '
        '$declared');
  }

  for (final (name, finder) in <(String, Finder)>[
    ('TextField', find.byType(TextField)),
    ('Press', find.byType(Press)),
  ]) {
    final all = finder.evaluate().length;
    final wrapped = find
        .descendant(of: find.byType(SpecControl), matching: finder)
        .evaluate()
        .length;
    if (all != wrapped) {
      problems.add('${spec.id.name}: ${all - wrapped} $name outside a '
          'SpecControl');
    }
  }

  for (final press in find.byType(Press).evaluate()) {
    final size = press.size;
    if (size == null || size.height < 48 || size.width < 48) {
      problems.add('${spec.id.name}: a control is smaller than 48 x 48 '
          '($size)');
    }
  }
  return problems;
}
