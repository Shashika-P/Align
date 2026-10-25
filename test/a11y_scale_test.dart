import 'package:align/ui/copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/screen_tour.dart';

/// NFR-N12 (largest font scale) and NFR-I18N-02 (longer strings) on the core
/// flow: Start, Plan, re-entry card, block, paused, closing, re-ask, Ledger,
/// Settings, About, on a 360 x 640 phone.
///
/// The app honours the OS text scale up to 2.0 (Android's largest). Four cases:
///  - scale 2.0, English strings: no overflow (fails the build);
///  - scale 1.0, strings twice as long (NFR-I18N-02): no overflow (fails);
///  - scale 2.0, strings 1.4 times as long: no overflow (fails);
///  - scale 2.0, strings twice as long: reported, never failed.
void main() {
  setUpAll(loadRoboto);

  /// Screens that cannot pass a case and why. Empty unless a fix was not small
  /// enough for WP7; every entry is also in the WP7 report.
  const exceptions = <String, String>{};

  Future<Map<String, List<String>>> run(
    WidgetTester tester, {
    required double scale,
    required double strings,
  }) async {
    Copy.debugTransform = pseudoLong(strings);
    addTearDown(() => Copy.debugTransform = null);
    final problems = <String, List<String>>{};
    for (final stop in tourStops.where((s) => s.core)) {
      final seen = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (d) => seen.add(d.exceptionAsString());
      try {
        final tour = await Tour.boot(tester, textScale: scale);
        await tour.goTo(stop, beforeArrival: seen.clear);
        await tester.pump(const Duration(milliseconds: 500));
      } finally {
        FlutterError.onError = previous;
      }
      if (seen.isNotEmpty) {
        problems[stop.name] = [for (final s in seen) s.split('\n').first];
      }
    }
    return problems;
  }

  String describe(Map<String, List<String>> problems) => problems.entries
      .map((e) => '${e.key}: ${e.value.toSet().join(' | ')}')
      .join('\n');

  Map<String, List<String>> unexcused(Map<String, List<String>> p) => {
        for (final e in p.entries)
          if (!exceptions.containsKey(e.key)) e.key: e.value,
      };

  testWidgets('the app hands the OS text scale to its screens up to 2.0',
      (tester) async {
    for (final scale in [1.0, 1.3, 2.0]) {
      final tour = await Tour.boot(tester, textScale: scale);
      final seen = tester
          .element(find.byType(Scaffold))
          .findAncestorWidgetOfExactType<MediaQuery>()!
          .data
          .textScaler
          .scale(10);
      expect(seen, closeTo(10 * scale, 0.01), reason: 'OS scale $scale');
      expect(tour.controller, isNotNull);
    }
  });

  testWidgets('largest text scale (2.0), English strings', (tester) async {
    final p = await run(tester, scale: 2.0, strings: 1.0);
    expect(unexcused(p), isEmpty, reason: describe(p));
  });

  testWidgets('strings twice as long at text scale 1.0 (NFR-I18N-02)',
      (tester) async {
    final p = await run(tester, scale: 1.0, strings: 2.0);
    expect(unexcused(p), isEmpty, reason: describe(p));
  });

  testWidgets('strings 1.4 times as long at the largest text scale',
      (tester) async {
    final p = await run(tester, scale: 2.0, strings: 1.4);
    expect(unexcused(p), isEmpty, reason: describe(p));
  });

  testWidgets('strings twice as long at the largest text scale (report only)',
      (tester) async {
    final p = await run(tester, scale: 2.0, strings: 2.0);
    // A test report line: this output is the measurement the owner reads (CL-08).
    // ignore: avoid_print
    print('2x strings at scale 2.0 (report only): '
        '${p.isEmpty ? 'no overflow' : '\n${describe(p)}'}');
  });

  test('the lengthening keeps placeholders and reaches the factor', () {
    final long = pseudoLong(2.0);
    expect(long('Begin').length, greaterThanOrEqualTo(10));
    expect(long('On {date} you planned: {plan}'), contains('{date}'));
    expect(long('x'), long('x'));
  });
}
