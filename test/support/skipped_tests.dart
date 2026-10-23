import 'dart:io';

import 'scan.dart';

/// Tests that belong to a later work package. Each is skipped with a reason
/// that names the package. The list cannot grow (see skipped_tests_test.dart);
/// nothing is deleted. Key: `file::test name`.
const allowedSkips = <String, String>{
  'test/copy_test.dart::the closing question is about the material, not the person':
      'WP1b owns the closing-question wording ("did you")',
  'test/protocol_test.dart::every engine in the library is used by something':
      'WP2 removes the unused span_path engine',
  'test/staircase_test.dart::settles near a level where most trials succeed':
      'WP2 removes the staircase',
  'test/widget_test.dart::the explanation renders the sentence INV-7 depends on':
      'WP6 rewrites the Why screen',
};

/// Ceiling for [allowedSkips]. Lowering it is progress; raising it is not
/// allowed.
const skippedCeiling = 4;

/// Skipped tests found in [src]: `file::test name` to reason.
Map<String, String> skippedTestsInSource(String src, String file) {
  final found = <String, String>{};
  final skip = RegExp(r'''skip:\s*(['"])((?:(?!\1)[^\\]|\\.)*)\1''');
  final call =
      RegExp(r'''\b(?:test|testWidgets)\(\s*(['"])((?:(?!\1)[^\\]|\\.)*)\1''');
  // `testWidgets` takes a bool, so it carries its reason in a comment:
  // `// skip-reason: WP6 ...` directly above `skip: true`.
  final bare = RegExp(r'skip:\s*true');
  final reason = RegExp(r'//\s*skip-reason:\s*(.*)');
  final matches = <(int, String)>[
    for (final m in skip.allMatches(src)) (m.start, m.group(2)!),
    for (final m in bare.allMatches(src))
      (
        m.start,
        reason.allMatches(src.substring(0, m.start)).lastOrNull?.group(1) ??
            'no reason',
      ),
  ];
  for (final (start, why) in matches) {
    String? name;
    for (final c in call.allMatches(src.substring(0, start))) {
      name = c.group(2);
    }
    found['$file::${name ?? '<unknown>'}'] = why;
  }
  return found;
}

Map<String, String> skippedTestsIn(Directory dir) {
  final found = <String, String>{};
  for (final f in dartFilesUnder(dir.path)) {
    final rel = relativePath(f);
    if (rel.startsWith('test/support/')) continue;
    if (rel.endsWith('skipped_tests_test.dart')) continue;
    found.addAll(skippedTestsInSource(f.readAsStringSync(), rel));
  }
  return found;
}
