import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/copy_lint.dart';

/// WP10 (50-test-plan parts C to F): the printable facilitator pack for round
/// R3 is complete, makes no claim for the app, and passes the same lint as
/// the app's copy. Reads files only.
void main() {
  const packPath = 'docs/research/R3_facilitator_pack.md';
  final pack = File(packPath).readAsStringSync();

  /// One lint item per non-empty line, markdown marks removed.
  List<LintItem> proseLines(String text) {
    final items = <LintItem>[];
    var n = 0;
    for (final raw in text.split('\n')) {
      n++;
      final line = raw
          .replaceAll(RegExp(r'^[\s>#*\-|]+'), '')
          .replaceAll(RegExp(r'[|*`]+'), ' ')
          .trim();
      if (line.isEmpty || RegExp(r'^[-: ]+$').hasMatch(line)) continue;
      items.add(LintItem(key: 'line $n', text: line, tag: 'ps03'));
    }
    return items;
  }

  /// The requirement IDs in the "would change our mind" table (part F).
  Set<String> partFIds() {
    final plan = File('docs/srs/50-test-plan.md').readAsStringSync();
    final start = plan.indexOf('## F.');
    final end = plan.indexOf('## G.');
    return {
      for (final m in RegExp(
        r'^\|\s*((?:N?FR|NFR)-[A-Z0-9-]+)\s*\|',
        multiLine: true,
      ).allMatches(plan.substring(start, end)))
        m.group(1)!,
    };
  }

  test('the pack passes the app copy-lint, line by line', () {
    final problems = CopyLint.check(proseLines(pack));
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('the lint catches a seeded claim in the pack', () {
    for (final bad in [
      'The app will improve your recall.',
      'Record the score for each tester.',
      'Testers who fail the task are noted.',
      'Done!',
    ]) {
      expect(CopyLint.check(proseLines(bad)), isNotEmpty, reason: bad);
    }
  });

  test('the script has all nine steps of part C', () {
    for (final step in [
      'Welcome',
      'Task 1',
      'Task 2',
      'Task 3',
      'Task 4',
      'Paraphrase probes',
      'SUS',
      'Interview',
      'Close',
    ]) {
      expect(pack, contains(step), reason: step);
    }
  });

  test('the recording sheet has every N-series field of part D', () {
    for (final f in [
      'N01', 'N02', 'N03', 'N04', 'N05', 'N06', 'N07', 'N08', 'N09', //
      'N10', 'N13', 'Questions asked', 'Observer notes',
    ]) {
      expect(pack, contains(f), reason: f);
    }
  });

  test('the SUS sheet has the ten items and the scoring rule', () {
    for (var i = 1; i <= 10; i++) {
      expect(pack, contains('SUS-$i '), reason: 'SUS-$i');
    }
    expect(pack, contains('x 2.5'));
  });

  test('consent, assent and guardian consent texts are present', () {
    expect(pack, contains('Consent'));
    expect(pack, contains('Assent'));
    expect(pack, contains('Guardian consent'));
    expect(pack, contains('collects nothing'));
  });

  test('every part F row is in the pack with a tick column', () {
    final ids = partFIds();
    expect(ids, isNotEmpty);
    expect(pack, contains('Observable this round'));
    for (final id in ids) {
      final row = RegExp('^\\|\\s*$id\\s*\\|.*\\|\\s*\\[ \\]\\s*\\|', multiLine: true);
      expect(row.hasMatch(pack), isTrue, reason: '$id has no row with a tick box');
    }
  });
}
