import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/scan.dart';

/// WP2 (RMV-03, RMV-04, RMV-08, RMV-13, RMV-18, CL-02, CL-03, CL-07): what was
/// removed stays removed. A file that comes back, or a reference to one, fails
/// the build. Nothing here reads app state; it reads the tree.
void main() {
  const removedPaths = [
    // The Corsi task and its view (RMV-04).
    'lib/activation',
    'lib/ui/activation_view.dart',
    'lib/ui/grid_painter.dart',
    // The drills, their views and the tap scorer (RMV-04, RMV-03).
    'lib/drills',
    'lib/ui/drills',
    'lib/grounding',
    'lib/ui/grounding_view.dart',
    // Learned difficulty (RMV-08).
    'lib/core/staircase.dart',
    // The router, taxonomy, first moves and recents (RMV-18, OD-16).
    'lib/core/intent_router.dart',
    'lib/core/first_moves.dart',
    'lib/core/recents.dart',
    'assets/data/taxonomy.json',
    // The protocol library: the study path is the state machine (CL-02).
    'lib/core/protocol.dart',
    'lib/core/phase_guide.dart',
    'lib/core/session_plan.dart',
    'assets/data/protocols.json',
    // The v3 screens and root that only served the above (CL-02).
    'lib/legacy',
    'lib/ui/protocol_runner.dart',
    'lib/ui/start_screen.dart',
    'lib/ui/plan_screen.dart',
    'lib/ui/library_screen.dart',
    'lib/ui/lockout_screen.dart',
    'lib/core/session.dart',
    // The v3 return screen (needed LockoutService); WP3's paused screen
    // replaces it.
    'lib/ui/return_view.dart',
    // The v3 Ledger screen and the Ledger class that kept the block and minute
    // totals (CON-13, FR-LED-09); WP5's Ledger screen replaces them.
    'lib/ui/ledger_screen.dart',
    'lib/core/ledger.dart',
    // WP6: the untagged string table, the review pace, and the legacy
    // settings, Why and reminder-ask screens (RMV-01..14, ARC-04).
    'lib/core/strings.dart',
    'lib/core/review.dart',
    'lib/ui/settings_screen.dart',
    'lib/ui/why_screen.dart',
    'lib/ui/cue_ask.dart',
    'lib/ui/session/settings_placeholder.dart',
    // WP9 (CL-07): dead code, and the home shortcut and widget (Q2, WP8
    // skipped for v1). `sport-track-v7` and `srs-wp7` keep it recoverable.
    'lib/lockout',
    'test/lockout_test.dart',
    'lib/handoff',
    'lib/ui/ledger_export.dart',
    'lib/core/home_shortcut.dart',
    'android/app/src/main/kotlin/com/align/align/AlignWidgetProvider.kt',
    'android/app/src/main/res/layout/align_widget.xml',
    'android/app/src/main/res/xml/align_widget_info.xml',
    'android/app/src/main/res/drawable/widget_background.xml',
    'platform/android',
    // WP9b: the Android project exists, so the bootstrap and its guide are obsolete.
    'platform/README.md',
    'tool/bootstrap.dart',
    'test/support/fake_clock.dart',
  ];

  /// Words that only the removed code used. A comment may still mention the
  /// history; code and data may not.
  final removedNames = <RegExp>[
    RegExp(r'\bCorsi\w*'),
    RegExp(r'\bStaircase\b'),
    RegExp(r'\bIntentRouter\b'),
    RegExp(r'\bFirstMoves\b'),
    RegExp(r'\bMoveSets\b'),
    RegExp(r'\bRecents\b'),
    RegExp(r'\bTapScorer\b'),
    RegExp(r'\bResetSignal\b'),
    RegExp(r'\bCyclicSigh\w*'),
    RegExp(r'\bProtocolRepository\b'),
    RegExp(r'\bSessionPlan\b'),
    RegExp(r'\bProtocolRunner\b'),
    RegExp(r'\bLockoutScreen\b'),
    RegExp(r'ledgerTally'),
    // WP6: review pace, the reminder-ask screen and the v3 preference helpers.
    RegExp(r'\bReviewPace\b'),
    RegExp(r'\bCueAsk\b'),
    RegExp(r'\bDailyCue\b'),
    RegExp(r'\bSettingsPlaceholder\b'),
    RegExp(
      r'\b(reviewPace|setReviewPace|seenWhy|markWhySeen|openBlocks|'
      r'setOpenBlocks|setBlockMinutes|blockOptions)\b',
    ),
    RegExp(r'(LockoutService|HomeShortcut|LedgerExport|LedgerCard)'),
    // Packages dropped in WP9; also matches `package:` imports.
    RegExp(r'(home_widget|sensors_plus|share_plus|path_provider)'),
    RegExp(r'taxonomy\.json'),
    RegExp(r'protocols\.json'),
    RegExp(r'lib/(activation|drills|grounding|legacy)/'),
  ];

  test('every removed file, folder and asset is gone', () {
    final back = [
      for (final p in removedPaths)
        if (File(p).existsSync() || Directory(p).existsSync()) p,
    ];
    expect(back, isEmpty, reason: 'came back: $back');
  });

  test('no code, data or tool refers to a removed name', () {
    final offences = <String>[];
    const self = 'test/removed_files_test.dart';
    for (final dir in ['lib', 'test']) {
      for (final f in dartFilesUnder(dir)) {
        final path = relativePath(f);
        if (path == self) continue;
        final code = stripComments(f.readAsStringSync());
        for (final re in removedNames) {
          final m = re.firstMatch(code);
          if (m != null) offences.add('$path: ${m.group(0)}');
        }
      }
    }
    for (final path in ['pubspec.yaml', 'tool/make_audio.py']) {
      final text = File(path).readAsStringSync().split('\n').where(
            (l) => !l.trimLeft().startsWith('#'),
          );
      for (final line in text) {
        for (final re in removedNames) {
          if (re.hasMatch(line)) offences.add('$path: ${line.trim()}');
        }
      }
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('the detector bites on seeded text', () {
    expect(
      removedNames.any((r) => r.hasMatch('final c = CorsiEngine();')),
      isTrue,
    );
    expect(
      removedNames.any((r) => r.hasMatch('assets/data/protocols.json')),
      isTrue,
    );
    expect(removedNames.any((r) => r.hasMatch('final c = Clock();')), isFalse);
    expect(
      removedNames.any((r) => r.hasMatch('final p = ReviewPace.steady;')),
      isTrue,
    );
  });

  test('the drill-era instance haptics are gone (WP6)', () {
    // tick, settle, enter, latch, close and commit had no caller outside
    // haptics.dart itself once the drills went.
    final code = stripComments(File('lib/platform/haptics.dart').readAsStringSync());
    for (final name in [
      'tick',
      'settle',
      'enter',
      'latch',
      'close',
      'commit',
      'breathTrough',
      'breathPeak',
    ]) {
      expect(
        RegExp('void $name\\(').hasMatch(code),
        isFalse,
        reason: 'Haptics.$name came back',
      );
    }
    final callers = <String>[];
    for (final f in dartFilesUnder('lib')) {
      if (relativePath(f) == 'lib/platform/haptics.dart') continue;
      final c = stripComments(f.readAsStringSync());
      if (RegExp(r'\b[hH]aptics\.(tick|settle|enter|latch|close|commit)\(')
          .hasMatch(c)) {
        callers.add(relativePath(f));
      }
    }
    expect(callers, isEmpty);
  });

  test('the v3 key list is kept for the migration (WP5)', () {
    expect(File('test/support/v3_keys.dart').existsSync(), isTrue);
  });

  test('only the v3 key list names an aggregate or removed key (DR-08)', () {
    // The migration and "delete all data" read the list in lib/data/v3_keys.
    // Nothing else may read or write these keys, so none can come back.
    const names = [
      'session_count',
      'protocol_use_count',
      'protocol_used_at',
      'last_protocol_id',
      'ledger_blocks',
      'ledger_minutes',
      'rt_history',
      'seen_first_run',
      'last_target',
      'last_recall',
    ];
    final offences = <String>[];
    for (final f in dartFilesUnder('lib')) {
      final path = relativePath(f);
      if (path == 'lib/data/v3_keys.dart') continue;
      final code = stripComments(f.readAsStringSync());
      for (final n in names) {
        if (code.contains("'$n'") || code.contains('"$n"')) {
          offences.add('$path: $n');
        }
      }
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });
}
