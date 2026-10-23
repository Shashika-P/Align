import 'dart:io';

import 'package:align/core/copy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/copy_lint.dart';
import 'support/legacy_lists.dart';
import 'support/scan.dart';

/// NFR-CPY-01 / ARC-04 infrastructure: every string is an entry with a tag,
/// and the lint is a function with seeded failures, so it cannot quietly stop
/// checking.
void main() {
  LintItem item(String text, {String? tag = 'ps03', String key = 'seed'}) =>
      LintItem(key: key, text: text, tag: tag);

  group('the registry passes its own lint', () {
    test('every entry is tagged, allowed and clean', () {
      final problems = CopyLint.check(Copy.all.map(LintItem.fromEntry));
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('keys are unique', () {
      final keys = Copy.all.map((e) => e.key).toList();
      expect(keys.toSet().length, keys.length);
    });

    test('the neutral default plan is PS-03 and says what the ruling said', () {
      expect(Copy.planNeutralDefault.tag, PsTag.ps03);
      expect(
        Copy.planNeutralDefault.text,
        'Close everything. Write what you already remember.',
      );
    });

    test('the lock statement is PS-04 and verbatim', () {
      expect(Copy.blockStatement.tag, PsTag.ps04);
      expect(
        Copy.blockStatement.text,
        'This app locks only itself. It does not block other apps.',
      );
    });
  });

  group('the lint fails on seeded problems', () {
    test('an untagged string', () {
      expect(CopyLint.check([item('Hello', tag: null)]), isNotEmpty);
    });

    test('an unknown tag and the prohibited PS-10', () {
      expect(CopyLint.check([item('Hello', tag: 'ps99')]), isNotEmpty);
      expect(CopyLint.check([item('Hello', tag: 'ps10')]), isNotEmpty);
    });

    test('an exclamation mark', () {
      expect(CopyLint.check([item('Well done!')]), isNotEmpty);
    });

    test('banned words, each in its own string', () {
      const banned = [
        'You will fail',
        'That is wrong',
        'You missed one',
        'Nothing is lost',
        'Your score',
        'A streak of days',
        'Earn points',
        'Your rank',
        'You must start',
        'Do not be lazy',
        'Stop procrastinating',
        'Train your memory',
        'Improve your recall',
        'Sharper focus',
        'Boost your day',
        'Faster reflexes',
        'Enhance your study',
      ];
      for (final text in banned) {
        expect(CopyLint.check([item(text)]), isNotEmpty, reason: text);
      }
    });

    test('effect sizes and citations', () {
      const research = [
        'Recall improved d = 0.5',
        'Gain of g=0.4',
        'Smith et al. found it',
        'Studies show it',
        'Research says so',
        'The evidence is strong',
        'p < 0.05',
      ];
      for (final text in research) {
        expect(CopyLint.check([item(text)]), isNotEmpty, reason: text);
      }
    });

    test('each prohibited topic, one seeded phrase per rule (NFR-CPY-02)', () {
      const seeds = {
        'physiology': [
          'Your HRV rises',
          'This calms the vagal system',
          'It settles the nervous system',
          'Six breaths per minute is optimal',
        ],
        'chemistry': [
          'Releases dopamine',
          'Raises BDNF',
          'Lowers cortisol',
          'Boosts acetylcholine',
        ],
        'phone presence': [
          'A phone nearby drains you',
          'Brain drain from your phone',
        ],
        'caffeine, sleep or exercise prescription': [
          'Stop caffeine after noon',
          'Get sleep before the exam',
          'Exercise before you study',
          'Set a cut-off hour for coffee',
        ],
        'attention span': [
          'Your attention span is your age in minutes',
          'Attention spans are short',
        ],
        'proof or consolidation': [
          'Scientifically proven',
          'It helps memory consolidation',
        ],
        'focus or calm for exams': [
          'Stay calm for exams',
          'Focus for your exam',
        ],
        'comparison with others': [
          'Better than other students',
          'Compared to your classmates',
        ],
        'worry or anxiety': [
          'Write down your worries',
          'For exam anxiety',
        ],
        'task-switching research': [
          'Rogers and Monsell timed it',
          'Leroy named attention residue',
          'The task switch cost is paid early',
        ],
      };
      for (final entry in seeds.entries) {
        for (final text in entry.value) {
          final problems = CopyLint.check([item(text)]);
          expect(
            problems.any((p) => p.contains('prohibited topic')),
            isTrue,
            reason: '${entry.key}: "$text" was not caught',
          );
        }
      }
      expect(seeds.keys.toSet(), CopyLint.prohibitedTopics.keys.toSet());
    });

    test('a label that is a sentence or longer than three words', () {
      expect(
        CopyLint.check([item('One two three four', tag: 'label')]),
        isNotEmpty,
      );
      expect(CopyLint.check([item('Begin.', tag: 'label')]), isNotEmpty);
      expect(CopyLint.check([item('Begin', tag: 'label')]), isEmpty);
      expect(CopyLint.check([item('Your first move', tag: 'label')]), isEmpty);
    });

    test('a banned word inside a label is still caught', () {
      expect(CopyLint.check([item('Score', tag: 'label')]), isNotEmpty);
    });
  });

  group('what the lint must not flag', () {
    test('a null assertion inside an interpolation is code, not copy', () {
      const literal = r"'Step ${_plan.indexOf(_step!)} of ${total}'";
      expect(CopyLint.stripInterpolations(literal).contains('!'), isFalse);
      expect(CopyLint.hasExclamation(literal), isFalse);
      expect(CopyLint.hasExclamation("'Well done!'"), isTrue);
    });

    test('ordinary words that contain a banned stem', () {
      expect(CopyLint.check([item('Close everything.')]), isEmpty);
      expect(CopyLint.check([item('Write what you remember.')]), isEmpty);
    });

    test('ordinary sentences are not caught by the prohibited-topic rules', () {
      const harmless = [
        'Pay attention to the first line.',
        'Read one exercise from the book.',
        'Do the exercises at the end of the chapter.',
        'Asleep or awake, begin.',
        'Sleepy readers can take a pause.',
        'The leader of the group read first.',
        'Focus on the first page.',
        'Write what you remember about the exam board.',
        'Calm words are fine on their own.',
        'A phone call can wait.',
        'Other apps are not blocked.',
        'Your first move',
        'Close everything. Write what you already remember.',
        'On 3 Oct you planned: read chapter two',
      ];
      for (final text in harmless) {
        expect(CopyLint.check([item(text)]), isEmpty, reason: text);
      }
    });
  });

  group('the transitional legacy list is empty (NFR-CPY-01, ARC-04)', () {
    test('the untagged table and its list are both gone', () {
      expect(legacyStringKeys, isEmpty);
      expect(legacyStringCeiling, 0);
      expect(File('lib/core/strings.dart').existsSync(), isFalse);
    });

    test('nothing imports the removed table', () {
      final offences = [
        for (final f in dartFilesUnder('lib'))
          if (RegExp(r'strings\.dart|\bS\.[a-z]\w*')
              .hasMatch(stripComments(f.readAsStringSync())))
            relativePath(f),
      ];
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('a seeded untagged string still fails the lint', () {
      expect(CopyLint.check([item('Hello', tag: null)]), isNotEmpty);
    });
  });

  group('FR-CPY-02: no literal is rendered outside the registry', () {
    test('lib/ui/session has no text literal in a widget', () {
      final offences = scanRenderedLiterals('lib/ui/session');
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('the scanner itself finds a seeded literal', () {
      expect(
        scanRenderedLiteralsIn("Text('Hello')\nconst x = 1;"),
        isNotEmpty,
      );
      expect(scanRenderedLiteralsIn('Text(Copy.startBegin.text)'), isEmpty);
    });
  });
}
