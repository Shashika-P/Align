/// EI-06: the permission allowlist and the package denylist (CON-01, CON-02).
library;

/// Permissions the app may request in its own source manifest, each with the
/// reason it is there (EI-06: any addition needs an owner decision).
const allowedPermissionReasons = <String, String>{
  'android.permission.POST_NOTIFICATIONS': 'the daily cue (FR-CUE-*)',
  // Owner ruling after WP1a: the WP6 reminder must survive a reboot.
  'android.permission.RECEIVE_BOOT_COMPLETED':
      'the WP6 reminder must survive a reboot',
};

/// Where Gradle leaves the merged release manifest after a release build.
const releaseMergedManifest = 'build/app/intermediates/merged_manifests/'
    'release/processReleaseManifest/AndroidManifest.xml';

Set<String> get allowedPermissions => allowedPermissionReasons.keys.toSet();

/// Permissions a plugin dependency adds that the source manifest removes with
/// `tools:node="remove"` (owner ruling after WP1a). The app uses none of them.
const removedPermissions = <String>{
  'android.permission.WAKE_LOCK',
  'android.permission.ACCESS_NETWORK_STATE',
  'android.permission.FOREGROUND_SERVICE',
};

/// Permissions the merged release manifest carries, measured from the release
/// build's merged manifest in WP1b (`flutter build apk --release`). The app asks
/// for POST_NOTIFICATIONS and RECEIVE_BOOT_COMPLETED itself; `VIBRATE` comes
/// from flutter_local_notifications. The last entry is androidx.core's
/// own-package signature permission.
///
/// `androidx.work` arrives through `home_widget` -> `androidx.glance:glance-
/// appwidget:1.0.0` -> `androidx.glance:glance` -> `work-runtime-ktx:2.7.1`
/// (Gradle dependencyInsight, WP1b). It would add WAKE_LOCK,
/// ACCESS_NETWORK_STATE and FOREGROUND_SERVICE; the source manifest removes
/// those three with `tools:node="remove"`, and the merger report lists them as
/// REJECTED. None is INTERNET.
const mergedManifestPermissions = <String>{
  'android.permission.POST_NOTIFICATIONS',
  'android.permission.VIBRATE',
  'android.permission.RECEIVE_BOOT_COMPLETED',
  'com.align.align.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',
};

/// Added by `android/app/src/debug` and `profile` (Flutter's template, for hot
/// reload). Not in a release build.
const debugOnlyPermissions = <String>{'android.permission.INTERNET'};

/// Never on the list, whatever an owner decision says about the rest
/// (EI-06): network, exact alarms, accessibility, usage stats, overlays.
const neverPermissions = <String>{
  'android.permission.INTERNET',
  'android.permission.SCHEDULE_EXACT_ALARM',
  'android.permission.USE_EXACT_ALARM',
  'android.permission.BIND_ACCESSIBILITY_SERVICE',
  'android.permission.PACKAGE_USAGE_STATS',
  'android.permission.SYSTEM_ALERT_WINDOW',
};

final _permissionTag = RegExp(r'<uses-permission(?:-sdk-23)?\b[^>]*>');
final _permissionName = RegExp(r'android:name="([^"]+)"');
final _isRemoval = RegExp(r'tools:node\s*=\s*"remove"');

/// The permissions a manifest asks for. A `tools:node="remove"` entry asks for
/// nothing, so it is not counted.
Set<String> permissionsIn(String manifestXml) => {
      for (final m in _permissionTag.allMatches(manifestXml))
        if (!_isRemoval.hasMatch(m.group(0)!))
          _permissionName.firstMatch(m.group(0)!)!.group(1)!,
    };

/// The permissions a manifest removes from the merge.
Set<String> removalsIn(String manifestXml) => {
      for (final m in _permissionTag.allMatches(manifestXml))
        if (_isRemoval.hasMatch(m.group(0)!))
          _permissionName.firstMatch(m.group(0)!)!.group(1)!,
    };

/// Package names declared in `pubspec.yaml` (dependencies and dev).
Set<String> packageNamesInPubspec(String yaml) {
  final names = <String>{};
  var inDeps = false;
  for (final line in yaml.split('\n')) {
    if (RegExp(r'^(dependencies|dev_dependencies):').hasMatch(line)) {
      inDeps = true;
      continue;
    }
    if (RegExp(r'^\S').hasMatch(line)) inDeps = false;
    final m = RegExp(r'^  ([a-z0-9_]+):').firstMatch(line);
    if (inDeps && m != null) names.add(m.group(1)!);
  }
  return names;
}

/// Package names resolved in `pubspec.lock`.
Set<String> packageNamesInLock(String lock) => RegExp(
      r'^  ([a-z0-9_]+):\s*$',
      multiLine: true,
    ).allMatches(lock).map((m) => m.group(1)!).toSet();

const _deniedExact = {
  'http', 'dio', 'retrofit', 'chopper', 'web_socket_channel', //
  'socket_io_client', 'cloud_firestore', 'google_mobile_ads',
  'in_app_purchase', 'purchases_flutter',
};

const _deniedPrefixes = [
  'firebase_', 'sentry', 'amplitude', 'mixpanel', 'appsflyer', 'adjust_', //
  'facebook_', 'admob', 'posthog', 'segment_',
];

/// Denylisted packages that arrive only as someone else's dependency, with the
/// reason. Frozen: nothing is added here, and a stale entry fails the test.
///
/// `http` comes from `audioplayers`, which can play remote URLs. WAIVER for v1
/// (owner ruling after WP1a): the guarantee is that the release manifest holds
/// no INTERNET permission, which `manifest_test.dart` checks. Revisit only if
/// Play review or trust demands it.
const knownTransitiveExceptions = <String, String>{
  'http': 'WAIVED for v1: audioplayers depends on it; the guarantee is no '
      'INTERNET in the release manifest (NFR-REL-01)',
};

bool isDeniedPackage(String name) =>
    _deniedExact.contains(name) || _deniedPrefixes.any(name.startsWith);
