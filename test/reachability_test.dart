import 'package:flutter_test/flutter_test.dart';

import 'support/legacy_lists.dart';
import 'support/scan.dart';

/// WP1a: legacy code stays compiled but unreachable. Starting from
/// `lib/main.dart` and following imports, the only legacy files the app can
/// reach are the few the new code reuses, and that list may only shrink.
void main() {
  const newFiles = {
    'lib/main.dart',
    'lib/app.dart',
    'lib/core/copy.dart',
    'lib/core/clock.dart',
    'lib/core/store.dart',
  };
  const newDirs = [
    'lib/domain/',
    'lib/data/',
    'lib/platform/',
    'lib/ui/session/',
  ];
  bool isNew(String path) =>
      newFiles.contains(path) || newDirs.any(path.startsWith);

  final reached = reachableFrom('lib/main.dart');
  final reachedLegacy = reached.where((p) => !isNew(p)).toSet();

  test('main.dart reaches no legacy screen or engine', () {
    final unexpected = reachedLegacy.difference(legacyReachableAllowed);
    expect(
      unexpected,
      isEmpty,
      reason: 'legacy files reachable from main.dart: $unexpected',
    );
  });

  test('every allowed legacy file is still reached, so the list shrinks', () {
    final stale = legacyReachableAllowed.difference(reachedLegacy);
    expect(stale, isEmpty, reason: 'remove from legacy_lists.dart: $stale');
    expect(
      legacyReachableAllowed.length,
      lessThanOrEqualTo(legacyReachableCeiling),
    );
  });

  test('the legacy root and every old screen exist but are not reached', () {
    for (final legacy in [
      'lib/legacy/app_v3.dart',
      'lib/ui/start_screen.dart',
      'lib/ui/plan_screen.dart',
      'lib/ui/protocol_runner.dart',
      'lib/ui/lockout_screen.dart',
      'lib/ui/library_screen.dart',
      'lib/ui/settings_screen.dart',
      'lib/ui/ledger_screen.dart',
      'lib/core/intent_router.dart',
      'lib/core/recents.dart',
    ]) {
      expect(reached, isNot(contains(legacy)), reason: legacy);
    }
  });

  test('onboarding is gone (RMV-17)', () {
    final onboarding = reached.where((p) => p.contains('onboarding'));
    expect(onboarding, isEmpty);
    expect(
      dartFilesUnder('lib').where((f) => f.path.contains('onboarding')),
      isEmpty,
    );
  });

  test('the reachability scan follows imports (seeded)', () {
    expect(reached, contains('lib/domain/session_flow.dart'));
    expect(reached, contains('lib/core/theme.dart'));
    expect(resolveImport('lib/ui/session/a.dart', '../../core/x.dart'),
        'lib/core/x.dart',);
    expect(resolveImport('lib/a.dart', 'package:align/core/x.dart'),
        'lib/core/x.dart',);
    expect(
        resolveImport('lib/a.dart', 'package:flutter/material.dart'), isNull,);
  });
}
