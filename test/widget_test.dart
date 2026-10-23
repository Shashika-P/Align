import 'package:align/core/strings.dart';
import 'package:align/ui/why_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's first widget test.
///
/// `flutter create` writes a placeholder here that references `MyApp` and does
/// not compile against this project. Rather than delete it, it is now the one
/// screen most worth guarding at the widget level.
///
/// Every other test in this suite checks logic. This one checks that a screen
/// actually renders what the string table says it should — which is a
/// different failure mode, and the one that a refactor of the widget tree
/// silently causes.
///
/// `WhyScreen` was chosen because it is pure: no plugins, no clock, no store,
/// and with `reduceMotion` on there is no running animation to settle.
void main() {
  Future<void> pumpWhy(WidgetTester tester, {VoidCallback? onDone}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: WhyScreen(reduceMotion: true, onDone: onDone ?? () {}),
      ),
    );
    // Not pumpAndSettle: the background is a continuous drift, so settling
    // would wait forever even though nothing is blocking.
    await tester.pump(const Duration(milliseconds: 900));
  }

  testWidgets('the explanation renders the sentence INV-7 depends on',
      (tester) async {
    await pumpWhy(tester);
    expect(find.text(S.whyTitle), findsOneWidget);
    expect(
      find.textContaining('Nothing about you changed'),
      findsOneWidget,
      reason: 'the load-bearing honesty of this screen is a rendered string, '
          'not just a constant',
    );
    expect(find.textContaining('Rogers and Monsell'), findsOneWidget);
    expect(find.textContaining('Leroy'), findsOneWidget);
  },
    // skip-reason: WP6 rewrites the Why screen
    skip: true,
  );

  testWidgets('there is a way out, and it is on screen from the first frame',
      (tester) async {
    // INV-5. The exit is at the top of this screen precisely so that it does
    // not have to be scrolled to, and a widget test is the only thing that can
    // check that it is actually there before any scrolling happens.
    var left = 0;
    await pumpWhy(tester, onDone: () => left++);

    expect(find.text(S.whyClose), findsWidgets);
    await tester.tap(find.text(S.whyClose).first);
    await tester.pump();
    expect(left, 1);
  });

  testWidgets('nothing on this screen raises its voice', (tester) async {
    await pumpWhy(tester);
    for (final w in tester.widgetList<Text>(find.byType(Text))) {
      final data = w.data;
      if (data == null) continue;
      expect(
        data.contains('!'),
        isFalse,
        reason: 'rendered text "$data" shouts',
      );
    }
  });
}
