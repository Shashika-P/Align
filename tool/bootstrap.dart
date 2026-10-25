// Wires the native Android side into a freshly generated `android/` folder.
//
//     flutter create . --org com.align --project-name align
//     dart run tool/bootstrap.dart
//
// Written in Dart on purpose: anybody who can build this app already has the
// Dart SDK, so there is nothing to install and it behaves identically on
// Windows, macOS and Linux. A shell script would have needed two versions and
// the Windows one is the one that would rot.
//
// Everything it does is described in `platform/README.md`. Doing it by hand is
// a few file operations and XML insertions, which is where a first build
// usually dies — and the failures are quiet ones.
//
// **It is idempotent.** Every insertion checks for itself first, so running it
// again after `flutter clean` or a re-`create` is safe and reports what it
// skipped.
// A command-line tool reports what it did on stdout. `avoid_print` is the
// right rule for the app — a print in a Flutter widget is a leak of developer
// noise into a release build — and the wrong rule for this file, which has no
// other way to speak. Scoped to the one file rather than switched off in
// analysis_options, so the rule keeps covering everything else under tool/.
// ignore_for_file: avoid_print

import 'dart:io';

const _ok = '  ok   ';
const _skip = '  --   ';
const _warn = '  !    ';

int _changed = 0;
int _skipped = 0;

void main(List<String> args) {
  final dry = args.contains('--dry-run');

  _requireRepoRoot();
  final android = Directory('android');
  if (!android.existsSync()) {
    _die(
      'No android/ folder. Run this first:\n'
      '    flutter create . --org com.align --project-name align',
    );
  }

  final manifestFile = File(
    'android/app/src/main/AndroidManifest.xml',
  );
  if (!manifestFile.existsSync()) _die('android/app/src/main/AndroidManifest.xml is missing.');

  // Read the package from the generated Gradle rather than assuming
  // com.align.app, so this still works for anybody who used a different --org.
  final pkg = _detectPackage();
  print('\nPackage: $pkg\n');

  _patchManifest(manifestFile, dry);
  _patchGradle(dry);
  _writeMainActivity(pkg, dry);

  print('');
  print(dry
      ? '$_changed change(s) would be made, $_skipped already in place.'
      : '$_changed change(s) made, $_skipped already in place.',);
  print('');
  print('Next:');
  print('    flutter pub get');
  print('    dart fix --apply          # clears the mechanical lints');
  print('    flutter analyze');
  print('    flutter test');
  print('    flutter run');
}

// ---------------------------------------------------------------------------

void _requireRepoRoot() {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync() ||
      !pubspec.readAsStringSync().contains('name: align')) {
    _die('Run this from the repo root (the folder holding pubspec.yaml).');
  }
}

/// The application id, from `build.gradle` or `build.gradle.kts`.
///
/// Flutter switched the generated Android build files to Kotlin DSL, so both
/// spellings have to be handled — and `namespace` and `applicationId` are
/// written differently in each.
String _detectPackage() {
  for (final path in [
    'android/app/build.gradle.kts',
    'android/app/build.gradle',
  ]) {
    final f = File(path);
    if (!f.existsSync()) continue;
    final src = f.readAsStringSync();
    for (final re in [
      RegExp(r'''namespace\s*=?\s*["']([\w.]+)["']'''),
      RegExp(r'''applicationId\s*=?\s*["']([\w.]+)["']'''),
    ]) {
      final m = re.firstMatch(src);
      if (m != null) return m.group(1)!;
    }
  }
  print('$_warn could not read the package from Gradle; assuming com.align.app');
  return 'com.align.app';
}

void _patchManifest(File f, bool dry) {
  var src = f.readAsStringSync();
  final before = src;

  // 1. POST_NOTIFICATIONS. Deliberately NOT SCHEDULE_EXACT_ALARM — the cue is
  //    inexact on purpose and that permission triggers a Play declaration
  //    Align has no business making.
  if (!src.contains('android.permission.POST_NOTIFICATIONS')) {
    src = src.replaceFirst(
      '<application',
      '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />\n\n    <application',
    );
  }

  // 2. Portrait from the very first frame. Dart sets it too, but the first
  //    frame lands before Dart runs.
  if (!src.contains('android:screenOrientation')) {
    src = src.replaceFirst(
      'android:name=".MainActivity"',
      'android:name=".MainActivity"\n            android:screenOrientation="portrait"',
    );
  }

  if (src == before) {
    _report(_skip, 'AndroidManifest.xml (already wired)');
    return;
  }
  _write(f.path, src, dry, label: 'AndroidManifest.xml');

  if (src.contains('android.permission.INTERNET')) {
    print('$_warn the manifest declares INTERNET. Align makes no network '
        'calls, and its absence is what lets the Play Data safety form answer '
        '"none" to everything. Remove it before shipping.');
  }
}

/// Core-library desugaring, which `flutter_local_notifications` requires.
///
/// Handles both the Groovy and Kotlin DSL spellings, because Flutter now
/// generates `.kts` and the syntax differs in both blocks.
void _patchGradle(bool dry) {
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  final f = kts.existsSync() ? kts : groovy;
  if (!f.existsSync()) {
    print('$_warn no android/app/build.gradle[.kts] — skipping desugaring.');
    return;
  }

  var src = f.readAsStringSync();
  if (src.contains('coreLibraryDesugaring')) {
    _report(_skip, '${f.path} (desugaring already on)');
    return;
  }
  final isKts = f.path.endsWith('.kts');

  final compileOptions = isKts
      ? '''
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
'''
      : '''
    compileOptions {
        coreLibraryDesugaringEnabled true
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
''';

  // Replace an existing compileOptions block if flutter create wrote one,
  // otherwise open one right after `android {`.
  final existing = RegExp(r'\n\s*compileOptions\s*\{[\s\S]*?\n\s*\}\n');
  if (existing.hasMatch(src)) {
    src = src.replaceFirst(existing, '\n$compileOptions');
  } else {
    src = src.replaceFirst(RegExp(r'android\s*\{'), 'android {\n$compileOptions');
  }

  final dep = isKts
      ? '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
      : '\ndependencies {\n    coreLibraryDesugaring \'com.android.tools:desugar_jdk_libs:2.1.4\'\n}\n';
  src = '$src\n$dep';

  _write(f.path, src, dry, label: '${f.path} (desugaring)');
}

/// The Do Not Disturb channel. Align asks for no permissions of its own — the
/// OS does the silencing, with the person's consent, where it belongs.
void _writeMainActivity(String pkg, bool dry) {
  final path =
      'android/app/src/main/kotlin/${pkg.replaceAll('.', '/')}/MainActivity.kt';
  final existing = File(path);
  if (existing.existsSync() &&
      existing.readAsStringSync().contains('align/focus')) {
    _report(_skip, '$path (channel already there)');
    return;
  }
  _write(path, '''
package $pkg

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * One channel, one method: open the system's own Do Not Disturb settings.
 *
 * Align holds no notification-policy permission and never silences anything
 * itself. It opens the place where the person can, which is the only version
 * of this feature that does not need a permission the app has no business
 * holding.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "align/focus")
            .setMethodCallHandler { call, result ->
                if (call.method == "openDoNotDisturb") {
                    startActivity(Intent(Settings.ACTION_ZEN_MODE_PRIORITY_SETTINGS))
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
''', dry, label: path,);
}

// ---------------------------------------------------------------------------

void _write(String path, String contents, bool dry, {String? label}) {
  final f = File(path);
  if (f.existsSync() && f.readAsStringSync() == contents) {
    _report(_skip, label ?? path);
    return;
  }
  if (!dry) {
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(contents);
  }
  _report(_ok, label ?? path);
}

void _report(String tag, String what) {
  print('$tag $what');
  if (tag == _ok) {
    _changed++;
  } else if (tag == _skip) {
    _skipped++;
  }
}

Never _die(String message) {
  stderr.writeln('\n$message\n');
  exit(1);
}
