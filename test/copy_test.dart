import 'dart:io';

import 'package:align/core/strings.dart';
import 'package:flutter_test/flutter_test.dart';

/// INV-4, enforced rather than remembered.
///
/// The person opens this app on the days when they are already telling
/// themselves they are behind. The app must not join in. That is a rule about
/// *every* string, and rules about every string do not survive six months of
/// edits unless a test holds them.
void main() {
  /// Words that either judge the user or turn the warm-up into a game.
  const banned = <String>[
    'fail',
    'failed',
    'failure',
    'wrong',
    'incorrect',
    'mistake',
    'error',
    'missed',
    'lost',
    'score',
    'streak',
    'points',
    'combo',
    'rank',
    'leaderboard',
    'level up',
    'penalty',
    'you should',
    'try harder',
    'must',
    'lazy',
    'procrastinat',
    // health claims we will not make, in the app or the store listing
    'dopamine',
    'detox',
    'cure',
    'treat',
    'anxiety',
    'adhd',
  ];

  final literalPattern = RegExp(r"'((?:[^'\\]|\\.)*)'");

  bool isCode(String line) {
    final t = line.trimLeft();
    // Comments describe the rules; only what the person can read counts.
    // Import paths and channel names are not copy either.
    return !t.startsWith('//') &&
        !t.startsWith('import ') &&
        !t.startsWith('export ') &&
        !t.startsWith('part ');
  }

  List<String> literalsIn(File f) {
    final code = f.readAsLinesSync().where(isCode).join('\n');
    return literalPattern
        .allMatches(code)
        .map((m) => m.group(1) ?? '')
        .where((s) => s.trim().isNotEmpty)
        .where((s) => !s.contains('.dart') && !s.startsWith('package:'))
        .toList();
  }

  Iterable<File> dartFiles(String dir) => Directory(
    dir,
  ).listSync(recursive: true).whereType<File>().where(
    (f) => f.path.endsWith('.dart'),
  );

  test('no user-visible string judges the person', () {
    final offences = <String>[];
    for (final f in dartFiles('lib')) {
      for (final lit in literalsIn(f)) {
        final lower = lit.toLowerCase();
        for (final word in banned) {
          if (lower.contains(word)) {
            offences.add('${f.path}: "$lit" contains "$word"');
          }
        }
      }
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('nothing in the app shouts', () {
    for (final f in dartFiles('lib')) {
      for (final lit in literalsIn(f)) {
        expect(
          lit.contains('!'),
          isFalse,
          reason: '${f.path}: "$lit" — this app never raises its voice',
        );
      }
    }
  });

  test('the string table has no duplicates hiding a copy-paste', () {
    final values = <String>[
      S.moodQuestion,
      S.moodBuzzing,
      S.moodFoggy,
      S.groundingHint,
      S.activationIntro,
      S.activationRecall,
      S.activationReplay,
      S.activationEase,
      S.activationClosing,
      S.handoffTitle,
      S.handoffMoveTitle,
      S.lockoutHeadline,
      S.lockoutExit,
      S.returnQuestion,
      S.returnYes,
      S.returnNo,
      S.returnAfterYes,
      S.returnAfterNo,
    ];
    expect(values.toSet().length, values.length);
  });

  test('the two return answers are worded as equals', () {
    // One of them is not the good one. If the copy ever starts congratulating
    // "Yes" and consoling "Not really", the question becomes a test.
    expect(S.returnAfterYes.length, lessThan(60));
    expect(S.returnAfterNo.length, lessThan(60));
    expect(S.returnAfterNo.toLowerCase().contains('sorry'), isFalse);
    expect(S.returnAfterYes.toLowerCase().contains('well done'), isFalse);
  });

  test('templates fill cleanly and leave no placeholder behind', () {
    final filled = S.fill(S.lockoutSee, {'minutes': '45 minutes'});
    expect(filled, 'See you in 45 minutes.');
    expect(filled.contains('{'), isFalse);
  });
}
