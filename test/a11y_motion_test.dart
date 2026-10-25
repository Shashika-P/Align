import 'package:flutter/rendering.dart';
import 'package:align/core/theme.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/ui/fx/atmosphere.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pixels.dart';
import 'support/screen_tour.dart';

/// NFR-ACC-03, FR-VIS-02: with reduced motion the background holds still and no
/// animation runs outside the listed exceptions. Reduced motion comes from
/// either the app's own setting or the OS flag.
void main() {
  setUpAll(loadRoboto);

  /// Screens that keep a ticker running under reduced motion, and why. A ticker
  /// is not motion: these redraw a line or a word on a clock, and the circle on
  /// the breathing screen stays still.
  const tickerScreens = {
    ScreenId.reentry: 'a once-a-second tick for the card timer and its line',
    ScreenId.breathing: 'the in/out word follows the pace; the circle is still',
    ScreenId.block: 'a once-a-second tick for the block timer and its line',
  };

  Future<void> pumpAtmosphere(
    WidgetTester tester, {
    required bool reduceMotion,
    required GlobalKey key,
  }) =>
      tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 360,
            height: 640,
            child: RepaintBoundary(
              key: key,
              child: Atmosphere(
                palette: Palette.neutral,
                reduceMotion: reduceMotion,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

  Future<Pixels> shot(WidgetTester tester, GlobalKey key) async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = (await tester.runAsync(() => boundary.toImage()))!;
    return (await tester.runAsync(() => Pixels.of(image)))!;
  }

  testWidgets(
      'the background drifts when motion is allowed (the check can see)',
      (tester) async {
    final key = GlobalKey();
    await pumpAtmosphere(tester, reduceMotion: false, key: key);
    final a = await shot(tester, key);
    await tester.pump(const Duration(seconds: 6));
    final b = await shot(tester, key);
    expect(a.sameAs(b), isFalse);
  });

  testWidgets('with reduced motion the background is one static frame',
      (tester) async {
    final key = GlobalKey();
    await pumpAtmosphere(tester, reduceMotion: true, key: key);
    final a = await shot(tester, key);
    await tester.pump(const Duration(seconds: 30));
    final b = await shot(tester, key);
    expect(a.sameAs(b), isTrue);
    expect(tester.binding.transientCallbackCount, 0);
  });

  for (final source in ['the in-app setting', 'the OS flag']) {
    testWidgets('$source: no screen animates beyond the listed tickers',
        (tester) async {
      final problems = <String>[];
      for (final stop in tourStops) {
        final tour = await Tour.boot(
          tester,
          agePicker: stop.name == 'Age picker',
          settingsReduceMotion: source == 'the in-app setting',
          osReduceMotion: source == 'the OS flag',
        );
        await tour.goTo(stop);
        await tester.pump(const Duration(seconds: 2));
        final running = tester.binding.transientCallbackCount;
        final allowed = tickerScreens.containsKey(stop.screen) ? 1 : 0;
        if (running > allowed) {
          problems.add('${stop.name}: $running animation callbacks, '
              '$allowed allowed');
        }
        // Whole-screen stillness: two frames, thirty seconds apart, differ only
        // where a listed ticker draws.
        if (!tickerScreens.containsKey(stop.screen)) {
          final a = await tour.pixels();
          await tester.pump(const Duration(seconds: 30));
          final b = await tour.pixels();
          if (!a.sameAs(b)) problems.add('${stop.name}: the picture moved');
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
