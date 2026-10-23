import 'dart:convert';
import 'dart:io';

import 'package:align/core/intent_router.dart';
import 'package:align/core/protocol.dart';
import 'package:flutter_test/flutter_test.dart';

/// The offline router, and the two ways it can fail.
///
/// It can fail to route something it should — annoying, recoverable, the list
/// is still there. And it can route something it should not, confidently,
/// which is the one that costs trust. Most of what is below is aimed at the
/// second kind.
void main() {
  late IntentRouter router;
  late ProtocolRepository protocols;

  setUpAll(() {
    router = IntentRouter.parse(
      File('assets/data/taxonomy.json').readAsStringSync(),
    );
    protocols = ProtocolRepository.parse(
      File('assets/data/protocols.json').readAsStringSync(),
    );
  });

  group('the table itself', () {
    test('every route points at a protocol that exists', () {
      // Same contract as protocols.json: a typo here is a build failure, not a
      // text field that silently stops working on somebody's phone.
      router.validateAgainst(protocols.ordered.map((p) => p.id).toSet());
    });

    test('no keyword is claimed by two protocols', () {
      // Enforced in parse(), asserted here so the rule is visible. A keyword
      // owned by two routes is not a decision, it is a coin flip wearing one.
      final owner = <String, String>{};
      for (final r in router.routes) {
        for (final k in r.keywords) {
          expect(
            owner[k],
            anyOf(isNull, equals(r.protocolId)),
            reason: '"$k" is in both ${owner[k]} and ${r.protocolId}',
          );
          owner[k] = r.protocolId;
        }
      }
    });

    test('it is big enough to be worth having', () {
      expect(router.keywordCount, greaterThan(300));
    });

    test('a taxonomy pointing at a protocol that is gone is a hard failure', () {
      final bad = IntentRouter.parse(jsonEncode({
        'routes': [
          {'protocol': 'study_ghost', 'weight': 1, 'any': ['ectoplasm']},
        ],
      }),);
      expect(
        () => bad.validateAgainst({'study_standard'}),
        throwsA(isA<TaxonomyError>()),
      );
    });

    test('a keyword owned twice is refused at load', () {
      expect(
        () => IntentRouter.parse(jsonEncode({
          'routes': [
            {'protocol': 'study_writing', 'any': ['essay']},
            {'protocol': 'endurance', 'any': ['essay']},
          ],
        }),),
        throwsA(isA<TaxonomyError>()),
      );
    });
  });

  group('it routes real work', () {
    void routesTo(String typed, String expected) {
      final match = router.route(typed);
      expect(match, isNotNull, reason: '"$typed" routed nowhere');
      expect(
        match!.protocolId,
        expected,
        reason: '"$typed" went to ${match.protocolId} via "${match.keyword}"',
      );
    }

    test('coursework, in the words people actually use', () {
      routesTo('Calculus', 'study_problem_sets');
      routesTo('calculus past paper for friday', 'study_problem_sets');
      routesTo('Operational Research', 'study_problem_sets');
      routesTo('Excel Solver optimization', 'study_problem_sets');
      routesTo('unified logging for microservices', 'study_deep_reading');
      routesTo('microservices architecture', 'study_deep_reading');
      routesTo('Turnitin viva proposal', 'study_writing');
      routesTo('report authenticity system', 'study_writing');
      routesTo('anki spanish vocab', 'study_memorisation');
      routesTo('exam tomorrow', 'study_exam_morning');
    });

    test('sport, and it does not go anywhere near the study track', () {
      routesTo('indoor cricket', 'cricket_batting');
      routesTo('batting', 'cricket_batting');
      routesTo('MMA solo', 'combat_sports');
      routesTo('f1 race start', 'racing_start');
      routesTo('5k tempo run', 'endurance');
    });

    test('state beats subject, because state is the more urgent fact', () {
      // Somebody who types "overwhelmed" is not asking for the maths protocol,
      // whatever else is in the sentence.
      routesTo('overwhelmed', 'reset');
      routesTo('racing thoughts', 'reset');
    });
  });

  group('it refuses to guess', () {
    for (final nothing in [
      '',
      '   ',
      'asdkjhasd',
      'stuff',
      'the thing i have to do',
      '???',
      '12345',
    ]) {
      test('"$nothing" routes nowhere at all', () {
        // Null means the list is shown. A menu cannot be wrong; a confident
        // mis-route can, and it spends trust at the exact moment the app is
        // being relied on.
        expect(router.route(nothing), isNull);
      });
    }
  });

  group('word boundaries, not substrings', () {
    for (final trap in [
      'start studying', // "start" inside, but "race start" is the keyword
      'the art of war', // "art" is not a keyword; nothing should fire
      'a class about classes',
      'i need to press on', // must not reach "pressure"
      'passport application',
      'my paperwork', // "paper" must not fire inside "paperwork"
      'grandmaster', // "master" / "gran" style traps
    ]) {
      test('"$trap" does not fire a keyword hiding inside a word', () {
        final match = router.route(trap);
        expect(
          match,
          isNull,
          reason: 'matched "${match?.keyword}" -> ${match?.protocolId}',
        );
      });
    }

    test('normalise pads and strips so contains() is a word match', () {
      expect(IntentRouter.normalise('Calculus!'), ' calculus ');
      expect(IntentRouter.normalise('  A—B  '), ' a b ');
      expect(IntentRouter.normalise(''), ' ');
      expect(IntentRouter.normalise('...'), ' ');
    });
  });

  group('specificity wins', () {
    test('a two-word phrase beats a one-word hit inside the same sentence', () {
      // "read the problem set" contains both "reading"-ish material and a
      // problem set. The person said more about the second, so the second is
      // the better evidence.
      expect(router.route('read the problem set')?.protocolId,
          'study_problem_sets',);
      expect(router.route('indoor cricket nets')?.protocolId, 'cricket_batting');
    });

    test('plurals find their singular without the table carrying both', () {
      expect(router.route('reports')?.protocolId, 'study_writing');
      expect(router.route('proposals')?.protocolId, 'study_writing');
    });

    test('the same input always gives the same answer', () {
      // No randomness, no recency, no learning. A router that changes its mind
      // between two identical inputs is one people stop trusting even when it
      // is right.
      for (var i = 0; i < 5; i++) {
        expect(router.route('calculus problem set')?.protocolId,
            'study_problem_sets',);
      }
    });

    test('the matched words are handed back, so the app can show its working', () {
      expect(router.route('indoor cricket')?.keyword, 'indoor cricket');
      expect(router.route('Calculus')?.keyword, 'calculus');
    });
  });
}
