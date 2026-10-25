import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../test/support/copy_lint.dart';
import '../test/support/manifest.dart';
import '../test/support/release_checklist.dart';

/// NFR-REL-01 / RC-07: the release gate run. Run it after a fresh
/// `flutter build apk --release`:
///
///     flutter test test_release
///
/// Unlike `manifest_test.dart`, a missing release manifest FAILS here instead
/// of printing a note, and an open mandatory checklist item blocks the release.
///
/// This folder is outside `test/` on purpose: a plain `flutter test` (the
/// everyday gate) must not need a release build, and Dart's tag selectors
/// cannot leave a tag out of one run and put it back in another.
void main() {
  /// Everything wrong with a release merged manifest; null means no file.
  List<String> manifestProblems(String? xml) {
    if (xml == null) {
      return [
        'release manifest not checked: build it with '
            '`flutter build apk --release`',
      ];
    }
    final live = permissionsIn(xml);
    return [
      if (live.contains('android.permission.INTERNET')) 'INTERNET is requested',
      for (final p in live.difference(mergedManifestPermissions))
        'unrecorded permission $p',
      for (final p in mergedManifestPermissions.difference(live))
        'recorded permission $p is gone (update the record and the checklist)',
      ...reminderReceiverProblems(receiversIn(xml)),
      if (allowBackupIn(xml) != 'false') 'allowBackup is not "false" (OD-08)',
    ];
  }

  test('the gate fails when there is no release manifest (seeded)', () {
    expect(manifestProblems(null), isNotEmpty);
  });

  test('the gate fails on seeded INTERNET, an extra permission, a missing '
      'receiver and backup left on', () {
    final problems = manifestProblems('''
<manifest>
  <uses-permission android:name="android.permission.INTERNET"/>
  <uses-permission android:name="android.permission.CAMERA"/>
<application></application></manifest>''').join('\n');
    expect(problems, contains('INTERNET'));
    expect(problems, contains('CAMERA'));
    expect(problems, contains('not declared'));
    expect(problems, contains('allowBackup'));
  });

  test('the release merged manifest: allowlisted permissions only, no '
      'INTERNET, both reminder receivers non-exported, backup off', () {
    final f = File(releaseMergedManifest);
    final problems =
        manifestProblems(f.existsSync() ? f.readAsStringSync() : null);
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('the store listing lines pass the copy-lint (RC-01)', () {
    final text = File('STORE_LISTING.md').readAsStringSync();
    final lines = RegExp(r'^\[(L\d+) (ps\d\d|label)\] (.+)$', multiLine: true)
        .allMatches(text)
        .map(
          (m) => LintItem(key: m.group(1)!, tag: m.group(2), text: m.group(3)!),
        )
        .toList();
    expect(lines, isNotEmpty);
    expect(CopyLint.check(lines), isEmpty);
  });

  test('no mandatory checklist item is open (RC-07)', () {
    final open = openMandatoryItems(
      File('docs/RELEASE_CHECKLIST.md').readAsStringSync(),
    );
    expect(
      open,
      isEmpty,
      reason: 'open mandatory items block the release: $open',
    );
  });
}
