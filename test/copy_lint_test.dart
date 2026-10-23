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
  });

  group('legacy strings are frozen', () {
    test('S has no key the legacy list does not know (a new string must be '
        'in the tagged registry instead)', () {
      final current = scanLegacyStringKeys(File('lib/core/strings.dart'));
      final unknown = current.difference(legacyStringKeys);
      expect(
        unknown,
        isEmpty,
        reason: 'new strings go in lib/core/copy.dart with a tag: $unknown',
      );
    });

    test('the list only shrinks: no stale key and never above the ceiling', () {
      final current = scanLegacyStringKeys(File('lib/core/strings.dart'));
      expect(
        legacyStringKeys.difference(current),
        isEmpty,
        reason: 'remove keys from legacy_lists.dart when they are deleted',
      );
      expect(legacyStringKeys.length, lessThanOrEqualTo(legacyStringCeiling));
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
