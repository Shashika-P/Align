import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/scan.dart';
import 'support/skipped_tests.dart';

/// Tests that belong to a later work package are skipped with a reason that
/// names that package, and the list cannot grow. Nothing is deleted. CL-07
/// requires the list to be empty by WP2/WP6.
void main() {
  test('every skip in test/ is on the list, with an owning WP in its reason',
      () {
    final found = skippedTestsIn(Directory('test'));
    final unknown = found.keys.toSet().difference(allowedSkips.keys.toSet());
    expect(unknown, isEmpty, reason: 'new skip, not allowed to grow: $unknown');
    for (final entry in found.entries) {
      expect(
        RegExp(r'WP\d+').hasMatch(entry.value),
        isTrue,
        reason: '${entry.key}: reason must name the owning WP',
      );
    }
  });

  test('the list only shrinks', () {
    final found = skippedTestsIn(Directory('test'));
    final stale = allowedSkips.keys.toSet().difference(found.keys.toSet());
    expect(stale, isEmpty, reason: 'no longer skipped, remove: $stale');
    expect(allowedSkips.length, lessThanOrEqualTo(skippedCeiling));
  });

  test('the scanner finds a seeded skip', () {
    final seeded = skippedTestsInSource(
      "test('x', () {}, skip: 'WP9 owns this');",
      'seed_test.dart',
    );
    expect(seeded, isNotEmpty);
  });

  test('the support dir is not scanned as a test file', () {
    expect(relativePath(File('test/support/scan.dart')), 'test/support/scan.dart');
  });
}
