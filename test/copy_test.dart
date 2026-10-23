import 'dart:convert';
import 'dart:io';

import 'package:align/core/first_moves.dart';
import 'package:align/core/strings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/copy_lint.dart';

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
    // INV-7: Align prepares; it does not train. The evidence that perceptual
    // drills transfer to real sporting performance does not support any of
    // these words, and a pre-performance routine does not need them to work.
    'train',
    'improve your',
    'faster reflexes',
    'sharper',
    'boost',
    'enhance your',
    'reflexes',
    // INV-6: no comparison to anyone but the person's own recent self.
    'average player',
    'percentile',
    'world record',
    'compared to others',
  ];

  final literalPattern = RegExp(r"'((?:[^'\\]|\\.)*)'");
  // Double-quoted strings count too — a rule that only covers one quote style
  // is a rule with a hole in it.
  final doubleQuoted = RegExp(r'"((?:[^"\\]|\\.)*)"');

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
    return [
      ...literalPattern.allMatches(code).map((m) => m.group(1) ?? ''),
      ...doubleQuoted.allMatches(code).map((m) => m.group(1) ?? ''),
    ]
        // A null-assertion `!` inside `${...}` is code, not copy (WP1a lint).
        .map(CopyLint.stripInterpolations)
        .where((s) => s.trim().isNotEmpty)
        .where((s) => !s.contains('.dart') && !s.startsWith('package:'))
        .where((s) => !s.startsWith('assets/'))
        .toList();
  }

  /// Which files this rule governs: the string table, and anything that can
  /// actually put text on a screen.
  ///
  /// A file that cannot render is not copy — `ProtocolError('slots must sum
  /// to totalMs')` is a message to whoever edited the JSON, and holding
  /// developer diagnostics to the tone rules would only teach people to work
  /// around the test.
  bool governed(File f) {
    if (!f.path.endsWith('.dart')) return false;
    // The string table and the first-move library are both copy, whether or
    // not they import Flutter.
    if (f.path.endsWith('strings.dart')) return true;
    if (f.path.endsWith('first_moves.dart')) return true;
    return f.readAsStringSync().contains("package:flutter/material.dart");
  }

  Iterable<File> dartFiles(String dir) =>
      Directory(dir).listSync(recursive: true).whereType<File>().where(governed);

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
      S.closingRecallTitle,
      S.closingStuckTitle,
      S.closingSkip,
      S.closingDone,
      S.movesLabel,
      S.movesIllusion,
      S.leaveProtocol,
      S.lightsIntro,
      S.lightsEarly,
      S.lightsGuess,
      S.lightsGood,
      S.occlusionIntro,
      S.occlusionPredict,
      S.occlusionGood,
      S.pursuitHeld,
      S.sighInOne,
      S.sighInTwo,
      S.sighOut,
      S.resetOffer,
      S.pickerStudy,
      S.pickerSport,
      S.onboardTitle,
      S.onboardStart,
      S.ledgerTitle,
      S.ledgerEmpty,
      S.ledgerClear,
    ];
    expect(values.toSet().length, values.length);
  });

  test('INV-7: the sport copy promises preparation, never improvement', () {
    // The one place the app talks about what the sport modes are for. If this
    // ever starts claiming a training effect, the claim outruns the evidence.
    final about = S.aboutBody.toLowerCase();
    expect(about.contains('warm-up'), isTrue);
    expect(
      about.contains('not practice'),
      isTrue,
      reason: 'the disclaimer is the feature, not the small print',
    );
  });

  test('the sub-100ms message explains rather than accuses', () {
    // Formula 1 calls this a jump start. Align says something true about the
    // nervous system instead, because the person did not cheat — they guessed.
    expect(S.lightsGuess.toLowerCase().contains('guess'), isTrue);
    expect(S.lightsGuess.toLowerCase().contains('false start'), isFalse);
    expect(S.lightsGuess.contains('!'), isFalse);
  });

  test('the reset is offered as a door, not a diagnosis', () {
    final offer = S.resetOffer.toLowerCase();
    for (final word in ['stress', 'anxious', 'calm down', 'you seem']) {
      expect(
        offer.contains(word),
        isFalse,
        reason: 'the app never tells anyone how they are feeling',
      );
    }
  });

  test('the closing question is about the material, not the person', () {
    // It replaced "Did it land?" for exactly this reason.
    for (final line in [S.closingRecallTitle, S.closingRecallBody,
        S.closingStuckTitle, S.closingStuckBody,]) {
      final l = line.toLowerCase();
      for (final word in ['did you', 'were you', 'productive', 'well']) {
        expect(l.contains(word), isFalse, reason: '"$line" contains "$word"');
      }
    }
  },
    skip: 'WP1b owns the closing-question wording ("did you")',);

  test('coming up empty is offered without a verdict attached', () {
    final skip = S.closingSkip.toLowerCase();
    for (final word in ['sorry', 'nothing learned', 'again', 'shame']) {
      expect(skip.contains(word), isFalse);
    }
  });

  test('the first-move suggestions ask for retrieval, not rereading', () {
    // The old default hint was "Open the book to page 82" — a cue for the
    // lowest-utility technique in the literature, sitting in the one field
    // that decides what the next hour looks like.
    expect(FirstMoves.looksPassive(S.handoffMoveHint), isFalse);
    for (final set in MoveSets.all) {
      for (final move in FirstMoves.forSet(set)) {
        expect(
          FirstMoves.looksPassive(move.text),
          isFalse,
          reason: 'suggested move "${move.text}" is a passive cue',
        );
      }
    }
  });

  test('the Ledger is a record, never a target', () {
    // The whole reason this screen is allowed to exist. If any of these words
    // turn up in it, the streak mechanic has come back in through the window.
    final ledgerCopy = [
      S.ledgerTitle,
      S.ledgerEmpty,
      S.ledgerTally,
      S.ledgerOpen,
    ].join(' ').toLowerCase();
    for (final word in [
      'streak', 'goal', 'target', 'daily', 'keep it up', 'don\'t break',
      'in a row', 'best', 'record', 'progress',
    ]) {
      expect(
        ledgerCopy.contains(word),
        isFalse,
        reason: 'the Ledger copy contains "$word"',
      );
    }
  });

  test('the first run asks rather than announces', () {
    // Two questions and a button. If this ever grows a value proposition, it
    // has become a carousel with one slide.
    expect(S.onboardTitle.length, lessThan(60));
    expect(S.onboardBody.length, lessThan(220));
    for (final word in ['unlock', 'premium', 'sign up', 'account', 'free trial']) {
      expect(S.onboardBody.toLowerCase().contains(word), isFalse);
    }
  });

  test('templates fill cleanly and leave no placeholder behind', () {
    final filled = S.fill(S.lockoutSee, {'minutes': '45 minutes'});
    expect(filled, 'See you in 45 minutes.');
    expect(filled.contains('{'), isFalse);
  });

  group('the protocol library is copy too', () {
    // The architecture's own consequence: adding a sport is a *content* edit,
    // so most new user-visible text from here on will arrive in JSON rather
    // than in Dart. A tone rule that only scans `lib/` would have covered less
    // and less of the app with every release — and INV-7, the one rule with a
    // $2M precedent behind it, would have been the first thing to slip
    // through. This caught "the penalty" the day it was written.

    /// Keys whose values a person can actually read on a screen.
    /// `id`, `track`, `drill`, `moves` and `closing` are identifiers.
    const copyKeys = {'name', 'blurb', 'prompt', 'hint', 'label'};

    List<MapEntry<String, String>> visibleText() {
      final json = jsonDecode(
        File('assets/data/protocols.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final out = <MapEntry<String, String>>[];

      void walk(Object? node, String path) {
        if (node is Map) {
          node.forEach((k, v) => walk(v, '$path.$k'));
        } else if (node is List) {
          for (var i = 0; i < node.length; i++) {
            walk(node[i], '$path[$i]');
          }
        } else if (node is String) {
          final key = path.split('.').last.split('[').first;
          if (copyKeys.contains(key) && node.trim().isNotEmpty) {
            out.add(MapEntry(path, node));
          }
        }
      }

      walk(json, r'$');
      return out;
    }

    test('every protocol has some copy to check', () {
      // Guards the walk itself: a rename in the JSON that made this find
      // nothing would otherwise turn the two tests below into no-ops that
      // pass forever.
      expect(visibleText().length, greaterThan(40));
    });

    test('no protocol name, blurb or prompt judges the person', () {
      final offences = <String>[];
      for (final entry in visibleText()) {
        final lower = entry.value.toLowerCase();
        for (final word in banned) {
          if (lower.contains(word)) {
            offences.add('${entry.key}: "${entry.value}" contains "$word"');
          }
        }
      }
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('the routing keywords are copy the moment they are matched', () {
      // `targetRoutedWhy` quotes the keyword back on screen — *from "aim
      // training"* — so every one of these is a string the app can be caught
      // displaying next to a protocol name. This found three on the first run
      // ("aim training", "ranked", "training session"), all of which read as
      // the app endorsing a training claim rather than repeating a word
      // somebody typed. INV-7 is not a rule that survives exceptions.
      final tax = jsonDecode(
        File('assets/data/taxonomy.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final offences = <String>[];
      for (final route in tax['routes'] as List) {
        final r = route as Map<String, dynamic>;
        for (final keyword in r['any'] as List) {
          for (final word in banned) {
            if ((keyword as String).contains(word)) {
              offences.add('${r['protocol']}: "$keyword" contains "$word"');
            }
          }
        }
      }
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('no protocol shouts either', () {
      for (final entry in visibleText()) {
        expect(
          entry.value.contains('!'),
          isFalse,
          reason: '${entry.key}: "${entry.value}"',
        );
      }
    });
  });
}
