import 'package:align/core/copy.dart';
import 'package:align/core/theme.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/ui/session/why_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/screen_audit.dart';

/// The About screen, rendered. Every other test in this suite checks logic;
/// this one checks that the screen draws exactly the sentences the audit table
/// lists (FR-WHY-01) and that its way out is on screen from the first frame
/// (INV-5).
///
/// `WhyScreen` is pure: no plugins, no clock, no store, and with `reduceMotion`
/// on there is no running animation to settle.
void main() {
  Future<void> pumpWhy(WidgetTester tester, {VoidCallback? onExit}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: WhyScreen(reduceMotion: true, onExit: onExit ?? () {}),
      ),
    );
    // Not pumpAndSettle: the background is a continuous drift, so settling
    // would wait forever even though nothing is blocking.
    await tester.pump(const Duration(milliseconds: 900));
  }

  final sentences = [
    for (final e in Copy.all)
      if (e.key.startsWith('why.') && e.tag != PsTag.label) e,
  ];

  testWidgets('every audited sentence is rendered, once, and nothing else',
      (tester) async {
    await pumpWhy(tester);
    expect(sentences, isNotEmpty);
    for (final s in sentences) {
      expect(find.text(s.text), findsOneWidget, reason: s.key);
    }
    expect(find.text(Copy.whyTitle.text), findsOneWidget);

    // Every piece of text on the screen is a registry entry: no literal, no
    // sentence that the audit table does not know.
    final registry = {for (final e in Copy.all) e.text};
    for (final w in tester.widgetList<Text>(find.byType(Text))) {
      final data = w.data;
      if (data == null) continue;
      expect(registry, contains(data), reason: '"$data" is not in the registry');
    }
  });

  testWidgets('it matches its declared spec: one exit, nothing to fill in',
      (tester) async {
    await pumpWhy(tester);
    expect(auditScreen(tester, ScreenSpecs.all[ScreenId.why]!), isEmpty);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('there is a way out, and it is on screen from the first frame',
      (tester) async {
    // INV-5. The exit is at the top of this screen precisely so that it does
    // not have to be scrolled to.
    var left = 0;
    await pumpWhy(tester, onExit: () => left++);

    expect(find.text(Copy.whyClose.text), findsOneWidget);
    await tester.tap(find.text(Copy.whyClose.text));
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
