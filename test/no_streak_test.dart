
import 'package:flutter_test/flutter_test.dart';

import 'support/scan.dart';

/// NFR-TST-10 / CON-10: no streak, XP, coin, league, badge or leaderboard
/// construct in `lib/`, as an identifier. Comments that refuse them are fine.
void main() {
  test('no denylisted identifier in lib/', () {
    final offences = <String>[];
    for (final f in dartFilesUnder('lib')) {
      offences.addAll(
        denylistedIdentifiers(f.readAsStringSync())
            .map((id) => '${relativePath(f)}: $id'),
      );
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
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
