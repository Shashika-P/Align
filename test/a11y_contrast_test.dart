import 'dart:typed_data';

import 'package:align/ui/theme.dart';
import 'package:align/ui/fx/atmosphere.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pixels.dart';
import 'support/screen_tour.dart';

/// NFR-N11, FR-VIS-02, FR-VIS-04: text contrast on every screen, measured
/// against the pixels the background actually renders, over sampled frames of
/// its animation. Not token pairs alone.
///
/// What is measured: the colour a text is drawn in (opacity of its ancestors
/// folded in) against the rendered background pixels under each line of that
/// text, with any fill between them (a field's surface, a button's tint)
/// composited on top. The foreground is the resolved style colour, not
/// anti-aliased glyph pixels. 4.5:1 for normal text, 3:1 for large text
/// (18 pt, or 14 pt bold).
void main() {
  setUpAll(loadRoboto);

  group('tokens', () {
    const p = Palette.neutral;

    test('text and dim text hold 4.5:1 on every surface they sit on', () {
      for (final bg in [p.background, p.backgroundLift, p.surface]) {
        expect(contrast(p.text, bg), greaterThanOrEqualTo(4.5));
        expect(contrast(p.textDim, bg), greaterThanOrEqualTo(4.5));
      }
    });

    test('the accent holds 4.5:1 as text on the background', () {
      // Buttons print their label in the accent over a faint tint of it.
      final tint = over(p.accent.withValues(alpha: 0.14), p.background);
      expect(contrast(p.accent, p.background), greaterThanOrEqualTo(4.5));
      expect(contrast(p.accent, tint), greaterThanOrEqualTo(4.5));
    });
  });

  group('the measure bites', () {
    test('a dim grey on the background is reported', () {
      final bg = Pixels(
        8,
        8,
        ByteData.sublistView(
          Uint8List.fromList(
            List.generate(8 * 8 * 4, (i) => [0x0A, 0x0C, 0x0F, 0xFF][i % 4]),
          ),
        ),
      );
      final sample = TextSample(
        text: 'Exit',
        lines: const [Rect.fromLTWH(0, 0, 8, 8)],
        colour: const Color(0xFF5A6169),
        fontSize: 14.5,
        bold: false,
        fills: const [],
        opacity: 1,
      );
      final found = contrastOf('seeded', [sample], [bg]);
      expect(found.single.fails, isTrue);
      expect(found.single.ratio, closeTo(3.1, 0.2));
    });
  });

  testWidgets('every screen, every sampled frame of the background',
      (tester) async {
    // The background alone, rendered by the real Atmosphere. The screens use
    // two energies (the block is quiet).
    final warm = await Tour.boot(tester);
    expect(warm.controller, isNotNull);
    final frames = <double, List<Pixels>>{
      for (final e in const [0.0, 0.15])
        e: await atmosphereFrames(tester, size: Tour.logicalSize, energy: e),
    };

    final findings = <ContrastFinding>[];
    final worstPerScreen = <String, double>{};
    for (final stop in tourStops) {
      final tour =
          await Tour.boot(tester, agePicker: stop.name == 'Age picker');
      await tour.goTo(stop);
      final energy = tester.widget<Atmosphere>(find.byType(Atmosphere)).energy;
      final background = frames[energy];
      expect(background, isNotNull, reason: '${stop.name}: energy $energy');
      final found = contrastOf(
        stop.name,
        textSamples(tester, Tour.logicalSize),
        background!,
      );
      expect(found, isNotEmpty, reason: '${stop.name}: no text found');
      worstPerScreen[stop.name] =
          found.map((f) => f.ratio).reduce((a, b) => a < b ? a : b);
      findings.addAll(found.where((f) => f.fails));
    }
    // A test report line: this output is the measurement the owner reads (CL-08).
    // ignore: avoid_print
    print('Lowest text contrast per screen (NFR-N11):\n'
        '${worstPerScreen.entries.map((e) => '  ${e.key}: ${e.value.toStringAsFixed(2)}').join('\n')}');
    expect(findings, isEmpty, reason: findings.join('\n'));
  });
}
