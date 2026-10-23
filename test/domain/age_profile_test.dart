import 'dart:io';

import 'package:align/domain/age_profile.dart';
import 'package:flutter_test/flutter_test.dart';

/// FR-AGE-01, FR-AGE-02, ARC-03: one data-driven profile, validated at load,
/// with an error that names the file and the field.
void main() {
  String doc(String profiles) => '{"version":1,"profiles":[$profiles]}';
  const good = '''
{"id":"default","blockMinutes":45,"wordingSet":"default",
 "closingFormat":"one_sentence","reAskCap":2}''';

  test('the shipped file parses to exactly one profile', () {
    final p = AgeProfile.parse(
      File('assets/data/age_profile.json').readAsStringSync(),
    );
    expect(p.id, 'default');
    expect(p.blockMinutes, 45);
    expect(p.reAskCap, 2);
  });

  test('a valid profile parses', () {
    final p = AgeProfile.parse(doc(good));
    expect(p.wordingSet, 'default');
    expect(p.closingFormat, 'one_sentence');
  });

  test('zero or two profiles are refused (FR-AGE-02)', () {
    expect(() => AgeProfile.parse(doc('')), throwsA(isA<AgeProfileError>()));
    expect(
      () => AgeProfile.parse(doc('$good,$good')),
      throwsA(isA<AgeProfileError>()),
    );
  });

  test('errors name the file and the field', () {
    for (final (bad, field) in [
      (
        '{"id":"d","blockMinutes":0,"wordingSet":"w","closingFormat":"c",'
            '"reAskCap":2}',
        'blockMinutes'
      ),
      (
        '{"id":"d","blockMinutes":45,"wordingSet":"w","closingFormat":"c",'
            '"reAskCap":-1}',
        'reAskCap'
      ),
      (
        '{"id":"d","blockMinutes":"45","wordingSet":"w","closingFormat":"c",'
            '"reAskCap":2}',
        'blockMinutes'
      ),
      (
        '{"id":"d","blockMinutes":45,"closingFormat":"c","reAskCap":2}',
        'wordingSet'
      ),
    ]) {
      try {
        AgeProfile.parse(doc(bad));
        fail('expected an error for $field');
      } on AgeProfileError catch (e) {
        expect(e.message, contains('age_profile.json'));
        expect(e.message, contains(field));
      }
    }
  });

  test('malformed JSON is an AgeProfileError, not a crash', () {
    expect(() => AgeProfile.parse('{'), throwsA(isA<AgeProfileError>()));
    expect(() => AgeProfile.parse('[]'), throwsA(isA<AgeProfileError>()));
  });

  test('no engine reads age or band: the profile has no such field', () {
    final src = File('lib/domain/age_profile.dart').readAsStringSync();
    expect(src.contains('birth'), isFalse);
    expect(
      RegExp(r'\bage\b', caseSensitive: false).hasMatch(
        src
            .split('\n')
            .where((l) => !l.trimLeft().startsWith('///'))
            .join('\n'),
      ),
      isFalse,
    );
  });
}
