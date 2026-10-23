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
  });

  test('the v3 key list is kept for the migration (WP5)', () {
    expect(File('test/support/v3_keys.dart').existsSync(), isTrue);
  });
}
