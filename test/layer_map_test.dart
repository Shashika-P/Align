import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/scan.dart';

/// WP9 (CL-09, CL-10, ARC-01, ARC-10, NFR-MNT-02): the layer map is the whole
/// of `lib/`. The legacy folders and the legacy exclusion lists are gone, and
/// the top CHANGELOG entry says what was removed.
void main() {
  const layers = ['domain', 'data', 'platform', 'ui'];
  const rootFiles = {'lib/main.dart', 'lib/app.dart'};

  test('lib holds only the four layers and the composition root', () {
    final offences = <String>[];
    for (final f in dartFilesUnder('lib')) {
      final rel = relativePath(f);
      final inLayer = layers.any((l) => rel.startsWith('lib/$l/'));
      if (!inLayer && !rootFiles.contains(rel)) offences.add(rel);
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('the legacy folders no longer exist', () {
    for (final dir in ['lib/core', 'lib/lockout', 'lib/handoff']) {
      expect(Directory(dir).existsSync(), isFalse, reason: dir);
    }
  });

  test('the legacy exclusion lists are gone', () {
    expect(File('test/support/legacy_lists.dart').existsSync(), isFalse);
    expect(File('test/reachability_test.dart').existsSync(), isFalse);
  });

  test('domain imports no other layer', () {
    final offences = <String>[];
    for (final f in dartFilesUnder('lib/domain')) {
      for (final i in importsOf(f)) {
        final target = resolveImport(relativePath(f), i);
        if (target != null && !target.startsWith('lib/domain/')) {
          offences.add('${f.path}: $i');
        }
      }
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('onboarding and the old settings, Why and reminder screens are gone '
      '(RMV-17)', () {
    expect(
      dartFilesUnder('lib').where((f) => f.path.contains('onboarding')),
      isEmpty,
    );
  });

  test('lib never imports test code, so fakes stay out of the app', () {
    final offences = <String>[];
    for (final f in dartFilesUnder('lib')) {
      for (final i in importsOf(f)) {
        if (i.contains('/test/') || i.startsWith('package:flutter_test')) {
          offences.add('${f.path}: $i');
        }
      }
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('MemoryStore lives in test support only, and FakeClock is gone', () {
    final offences = <String>[];
    for (final f in dartFilesUnder('lib')) {
      final code = stripComments(f.readAsStringSync());
      if (RegExp(r'\b(FakeClock|MemoryStore)\b').hasMatch(code)) {
        offences.add(relativePath(f));
      }
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('the top CHANGELOG entry has a Removed line (ARC-05)', () {
    final lines = File('CHANGELOG.md').readAsLinesSync();
    final first = lines.indexWhere((l) => l.startsWith('## '));
    expect(first, isNonNegative);
    var next = lines.indexWhere((l) => l.startsWith('## '), first + 1);
    if (next < 0) next = lines.length;
    final entry = lines.sublist(first, next);
    expect(
      entry.any((l) => RegExp(r'^\*\*Removed\b').hasMatch(l)),
      isTrue,
      reason: 'top entry "${lines[first]}" has no **Removed line',
    );
  });
}
