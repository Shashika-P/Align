import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/manifest.dart';
import 'support/scan.dart';

/// NFR-TST-09 / EI-06 / CON-01 / CON-02: the app asks for nothing that lets it
/// reach a network or touch another app, and no package that does.
void main() {
  group('permission allowlist', () {
    test('the source manifest requests only allowed permissions', () {
      final xml =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final extra = permissionsIn(xml).difference(allowedPermissions);
      expect(extra, isEmpty, reason: 'not on the EI-06 allowlist: $extra');
    });

    test('the source manifest declares RECEIVE_BOOT_COMPLETED explicitly', () {
      final xml =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(
        permissionsIn(xml),
        contains('android.permission.RECEIVE_BOOT_COMPLETED'),
      );
    });

    test('the source manifest declares both reminder receivers, not exported '
        '(boot ruling, option A)', () {
      final xml =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(reminderReceiverProblems(receiversIn(xml)), isEmpty);
    });

    test('the source manifest turns backup off (OD-08, NFR-PRV-03)', () {
      final xml =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(allowBackupIn(xml), 'false');
    });

    test('the receiver check fails on seeded manifests', () {
      const exported = '''
<application>
  <receiver android:exported="true" android:name="$reminderReceiver" />
  <receiver android:exported="false" android:name="$bootReceiver">
    <intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/></intent-filter>
  </receiver>
</application>''';
      final problems = reminderReceiverProblems(receiversIn(exported));
      expect(problems.any((p) => p.contains('exported')), isTrue);
      expect(problems.any((p) => p.contains('lacks')), isTrue);
      expect(
        reminderReceiverProblems(receiversIn('<application/>')),
        hasLength(2),
      );
      expect(allowBackupIn('<application android:label="a">'), isNull);
    });

    test('no exact-alarm permission is requested (FR-CUE-01, EI-01)', () {
      final xml =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final asked = permissionsIn(xml);
      expect(asked, isNot(contains('android.permission.SCHEDULE_EXACT_ALARM')));
      expect(asked, isNot(contains('android.permission.USE_EXACT_ALARM')));
      // The adapter schedules inexactly; nothing in lib asks for exact mode.
      for (final f in dartFilesUnder('lib')) {
        final code = stripComments(f.readAsStringSync());
        expect(
          RegExp(r'(?<!in)exactAllowWhileIdle|AndroidScheduleMode\.exact\b')
              .hasMatch(code),
          isFalse,
          reason: f.path,
        );
      }
    });

    test('every allowed permission has a reason', () {
      allowedPermissionReasons.forEach((p, why) {
        expect(why.trim(), isNotEmpty, reason: p);
      });
    });

    test('the source manifest strips nothing: no tools:node removals', () {
      final xml =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(removalsIn(xml), isEmpty);
    });

    test('a removal entry is not a request, and a plain entry is', () {
      const xml = '''
<manifest>
  <uses-permission android:name="android.permission.WAKE_LOCK" tools:node="remove" />
  <uses-permission android:name="android.permission.VIBRATE" />
</manifest>''';
      expect(permissionsIn(xml), {'android.permission.VIBRATE'});
      expect(removalsIn(xml), {'android.permission.WAKE_LOCK'});
    });

    test('the recorded merged release set holds nothing from the never-list '
        'and none of the removed permissions', () {
      expect(mergedManifestPermissions.intersection(neverPermissions), isEmpty);
      expect(
        mergedManifestPermissions.intersection(const {
          'android.permission.WAKE_LOCK',
          'android.permission.ACCESS_NETWORK_STATE',
          'android.permission.FOREGROUND_SERVICE',
        }),
        isEmpty,
      );
      expect(
        mergedManifestPermissions,
        containsAll(allowedPermissions),
      );
    });

    test('the source manifest has no INTERNET (always checked)', () {
      final xml =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(
        permissionsIn(xml),
        isNot(contains('android.permission.INTERNET')),
      );
    });

    test('the release merged manifest has no INTERNET and nothing unrecorded '
        '(NFR-REL-01)', () {
      final f = File(releaseMergedManifest);
      if (!f.existsSync()) {
        // A test report line: this output is the measurement the owner reads (CL-08).
        // ignore: avoid_print
        print('release manifest not checked: build it with '
            '`flutter build apk --release`, then re-run this test '
            '(WP10 gate, NFR-REL-01)');
        return;
      }
      final live = permissionsIn(f.readAsStringSync());
      expect(live, isNot(contains('android.permission.INTERNET')));
      expect(
        live.difference(mergedManifestPermissions),
        isEmpty,
        reason: 'a new permission arrived with a dependency: ask the owner',
      );
      // The strict form (a missing file fails, the receivers and the backup
      // setting are read from the merge) is `test_release/release_gate_test.dart`.
    });

    test('http is a named waiver, with its reason', () {
      expect(knownTransitiveExceptions['http'], contains('WAIVED'));
      expect(knownTransitiveExceptions['http'], contains('INTERNET'));
    });

    test('the debug and profile manifests add only the hot-reload INTERNET',
        () {
      for (final flavour in ['debug', 'profile']) {
        final xml = File('android/app/src/$flavour/AndroidManifest.xml')
            .readAsStringSync();
        expect(
          permissionsIn(xml).difference(debugOnlyPermissions),
          isEmpty,
          reason: flavour,
        );
      }
    });

    test('a merged manifest from a local debug build matches the record', () {
      final f = File(
        'build/app/intermediates/merged_manifests/debug/processDebugManifest/'
        'AndroidManifest.xml',
      );
      // Only present after a local build; CI-less by design (no network in the
      // gate). When present it must match what was recorded.
      if (!f.existsSync()) return;
      final live = permissionsIn(f.readAsStringSync());
      expect(
        live.difference(
            {...mergedManifestPermissions, ...debugOnlyPermissions},),
        isEmpty,
        reason: 'a new permission arrived with a dependency: ask the owner',
      );
    });

    test('the never-list is not on the allowlist', () {
      expect(allowedPermissions.intersection(neverPermissions), isEmpty);
    });

    test('a seeded INTERNET permission fails', () {
      const xml = '''
<manifest>
  <uses-permission android:name="android.permission.INTERNET" />
</manifest>''';
      final extra = permissionsIn(xml).difference(allowedPermissions);
      expect(extra, contains('android.permission.INTERNET'));
    });

    test('seeded permissions that block other apps fail', () {
      for (final p in [
        'android.permission.BIND_ACCESSIBILITY_SERVICE',
        'android.permission.PACKAGE_USAGE_STATS',
        'android.permission.SYSTEM_ALERT_WINDOW',
        'android.permission.SCHEDULE_EXACT_ALARM',
        'android.permission.USE_EXACT_ALARM',
      ]) {
        final xml = '<manifest><uses-permission android:name="$p"/></manifest>';
        expect(
          permissionsIn(xml).difference(allowedPermissions),
          contains(p),
          reason: p,
        );
        expect(neverPermissions, contains(p));
      }
    });
  });

  group('no network package (CON-01)', () {
    test('pubspec.yaml and pubspec.lock list no denylisted package', () {
      final names = <String>{
        ...packageNamesInPubspec(File('pubspec.yaml').readAsStringSync()),
        if (File('pubspec.lock').existsSync())
          ...packageNamesInLock(File('pubspec.lock').readAsStringSync()),
      };
      final bad = names
          .where(isDeniedPackage)
          .where((n) => !knownTransitiveExceptions.containsKey(n))
          .toList()
        ..sort();
      expect(bad, isEmpty, reason: 'network, analytics or ad packages: $bad');
    });

    test('a direct dependency is never an exception', () {
      final direct =
          packageNamesInPubspec(File('pubspec.yaml').readAsStringSync());
      expect(direct.where(knownTransitiveExceptions.containsKey), isEmpty);
    });

    test('every exception is still in the lock (a stale one is removed)', () {
      final lock = packageNamesInLock(File('pubspec.lock').readAsStringSync());
      expect(
        knownTransitiveExceptions.keys.where((k) => !lock.contains(k)),
        isEmpty,
      );
      expect(knownTransitiveExceptions.length, lessThanOrEqualTo(1));
    });

    test('the denylist catches seeded packages', () {
      for (final p in [
        'http',
        'dio',
        'firebase_core',
        'firebase_analytics',
        'sentry_flutter',
        'google_mobile_ads',
        'amplitude_flutter',
        'web_socket_channel',
      ]) {
        expect(isDeniedPackage(p), isTrue, reason: p);
      }
      expect(isDeniedPackage('shared_preferences'), isFalse);
    });
  });
}
