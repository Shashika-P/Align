import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/release_checklist.dart';

/// WP10 (RC-07, NFR-REL-01): the release checklist is complete in form. Whether
/// the owner has done each item is the checklist's own content, read by the
/// release run (`test_release/release_gate_test.dart`), not by this test.
void main() {
  final text = File('docs/RELEASE_CHECKLIST.md').readAsStringSync();
  final rows = {for (final r in checklistRows(text)) r.id: r};

  test('every required item has exactly one row and a valid status', () {
    expect(checklistProblems(text), isEmpty);
  });

  test('a seeded row without a status, or with a bad one, fails', () {
    const header = '| ID | Item | Status |\n|---|---|---|\n';
    final all = [
      for (final id in requiredChecklistIds) '| $id | x | open |',
    ];
    final good = '$header${all.join('\n')}';
    expect(checklistProblems(good), isEmpty);
    expect(
      checklistProblems(
        good.replaceFirst('| RC-03 | x | open |', '| RC-03 | x |  |'),
      ),
      isNotEmpty,
    );
    expect(
      checklistProblems(
        good.replaceFirst('| RC-03 | x | open |', '| RC-03 | x | maybe |'),
      ),
      isNotEmpty,
    );
    expect(
      checklistProblems(good.replaceFirst('| RC-03 | x | open |', '')),
      contains('RC-03: no row'),
    );
  });

  test('a done row names its evidence', () {
    for (final r in rows.values.where((r) => r.status == 'done')) {
      expect(r.cells['Evidence required'], isNotEmpty, reason: r.id);
    }
  });

  test('the legal questions are open and say so, with counsel', () {
    for (var i = 4; i <= 9; i++) {
      final id = 'OQ-00$i';
      final r = rows[id]!;
      expect(r.status, 'open', reason: id);
      expect(r.cells['Notes'], contains('open, counsel'), reason: id);
    }
    // The SRS says only that they are settled "before release" (50-test-plan
    // part H). The checklist must not add a claim about which builds they block.
    final lower = text.toLowerCase();
    expect(lower.contains('block an internal'), isFalse);
    expect(lower.contains('block a public'), isFalse);
  });

  test('the two device checks are owner actions and not verified yet', () {
    for (final id in ['DEV-01', 'DEV-02']) {
      expect(
        rows[id]!.cells['Verified'],
        startsWith('not verified'),
        reason: id,
      );
    }
  });

  test('the open-mandatory finder sees an open mandatory item', () {
    const head = '| ID | Status |\n|---|---|\n';
    expect(openMandatoryItems('$head| RC-02 | open |'), ['RC-02']);
    expect(openMandatoryItems('$head| RC-02 | waived |'), isEmpty);
    expect(openMandatoryItems('$head| RC-08 | open |'), isEmpty);
  });
}
