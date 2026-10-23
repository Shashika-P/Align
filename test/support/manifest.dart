/// EI-06: the permission allowlist and the package denylist (CON-01, CON-02).
library;

/// Permissions the app may request. Recorded from the v7 manifest in WP0:
/// notifications only.
const allowedPermissions = <String>{
  'android.permission.POST_NOTIFICATIONS',
};

/// Permissions the merged release manifest carries, measured once in WP1a from
/// the debug build's manifest-merger report (docs/UX_BASELINE.md, addendum).
/// The app asks for the first; the rest are added by plugin dependencies:
/// `VIBRATE` by flutter_local_notifications, and `WAKE_LOCK`,
/// `ACCESS_NETWORK_STATE`, `RECEIVE_BOOT_COMPLETED`, `FOREGROUND_SERVICE` by
/// androidx.work. None of those four is INTERNET, and none lets the app reach a
/// network or touch another app, but each is an addition beyond the v7 source
/// manifest: **owner decision pending** (EI-06 says any addition needs one).
/// The last entry is androidx.core's own-package signature permission.
const mergedManifestPermissions = <String>{
  'android.permission.POST_NOTIFICATIONS',
  'android.permission.VIBRATE',
  'android.permission.WAKE_LOCK',
  'android.permission.ACCESS_NETWORK_STATE',
  'android.permission.RECEIVE_BOOT_COMPLETED',
  'android.permission.FOREGROUND_SERVICE',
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

Set<String> permissionsIn(String manifestXml) => RegExp(
      r'<uses-permission(?:-sdk-23)?\b[^>]*android:name="([^"]+)"',
    ).allMatches(manifestXml).map((m) => m.group(1)!).toSet();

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
/// `http` comes from `audioplayers`, which can play remote URLs. The app plays
/// bundled assets only and holds no INTERNET permission, so nothing can reach
/// the network; but CON-01 reads "no HTTP client in pubspec.lock", so this is
/// an open owner decision (replace the audio package, or waive).
const knownTransitiveExceptions = <String, String>{
  'http': 'audioplayers depends on it; no INTERNET permission; owner decision '
      'pending (CON-01)',
};

bool isDeniedPackage(String name) =>
    _deniedExact.contains(name) || _deniedPrefixes.any(name.startsWith);
