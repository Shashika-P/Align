import 'package:flutter_test/flutter_test.dart';

import 'support/scan.dart';

/// RMV-16, FR-VIS-01: no Mood type and one palette. FR-VIS-03: no grain in the
/// live UI. The vignette is gone too (OD-13).
void main() {
  test('no Mood type or mood-keyed palette is left in lib', () {
    final offences = <String>[];
    for (final f in dartFilesUnder('lib')) {
      final code = stripComments(f.readAsStringSync());
      if (RegExp(r'\bMood\b').hasMatch(code)) offences.add('${f.path}: Mood');
      if (RegExp(r'Palette\.(buzzing|foggy|sport)\b').hasMatch(code)) {
        offences.add('${f.path}: removed palette');
      }
      if (RegExp(r'Palette\.of\(').hasMatch(code)) {
        offences.add('${f.path}: Palette.of');
      }
    }
    expect(offences, isEmpty, reason: offences.join('\n'));
  });

  test('theme.dart declares one palette, the neutral one', () {
    final code = stripComments(
      dartFilesUnder('lib/core')
          .firstWhere((f) => f.path.endsWith('theme.dart'))
          .readAsStringSync(),
    );
    final names = RegExp(r'static const (\w+) = Palette\(')
        .allMatches(code)
        .map((m) => m.group(1))
        .toSet();
    expect(names, {'neutral'});
  });

  test('no grain is painted by the app (FR-VIS-03)', () {
    // `lib/ui/ledger_export.dart` is the film-strip export: nothing imports it
    // (OD-07 is decided in WP8), and its own grain stays out of this scan.
    final offences = <String>[];
    for (final f in [
      ...dartFilesUnder('lib/ui/fx'),
      ...dartFilesUnder('lib/ui/session'),
    ]) {
      final code = stripComments(f.readAsStringSync());
      if (RegExp(r'[Gg]rain|BlendMode\.overlay|ImageShader').hasMatch(code)) {
        offences.add(f.path);
      }
    }
    expect(offences, isEmpty, reason: offences.join(', '));
  });

  test('the detectors bite on seeded text', () {
    expect(RegExp(r'\bMood\b').hasMatch('final Mood m;'), isTrue);
    expect(RegExp(r'\bMood\b').hasMatch('MoodTiming'), isFalse);
  });
}
