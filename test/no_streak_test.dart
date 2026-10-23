import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/legacy_lists.dart';
import 'support/scan.dart';

/// NFR-TST-10 / CON-10: no streak, XP, coin, league, badge or leaderboard
/// construct in `lib/`, as an identifier. Comments that refuse them are fine.
void main() {
  test('no denylisted identifier in lib/', () {
    final offences = <String>[];
    for (final f in dartFilesUnder('lib')) {
      if (legacyIdentifierViolators.contains(relativePath(f))) continue;
      offences.addAll(
        denylistedIdentifiers(f.readAsStringSync())
            .map((id) => '${relativePath(f)}: $id'),
      );
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('every excluded file still violates, so the list shrinks', () {
    final stale = [
      for (final rel in legacyIdentifierViolators)
        if (!File(rel).existsSync() ||
            denylistedIdentifiers(File(rel).readAsStringSync()).isEmpty)
          rel,
    ];
    expect(stale, isEmpty, reason: 'remove from legacy_lists.dart: $stale');
    expect(
      legacyIdentifierViolators.length,
      lessThanOrEqualTo(legacyIdentifierCeiling),
    );
  });

  test('the scanner finds seeded identifiers', () {
    for (final seed in [
      'int streakCount = 0;',
      'var xp = 1;',
      'class CoinPurse {}',
      'void awardBadge() {}',
      'final leagueTable = [];',
      'leaderboard.add(1);',
    ]) {
      expect(denylistedIdentifiers(seed), isNotEmpty, reason: seed);
    }
  });

  test('the scanner ignores comments and string text', () {
    expect(denylistedIdentifiers('// no streak here'), isEmpty);
    expect(denylistedIdentifiers("const s = 'xp';"), isEmpty);
    expect(denylistedIdentifiers('final taxpayer = 1;'), isEmpty);
  });
}
