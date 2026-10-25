import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/screen_tour.dart';

/// NFR-ACC-01 (24 logical px, the Must floor) and NFR-ACC-05 (48 dp, a Should).
///
/// Every tappable thing on every screen is measured by the box that answers a
/// tap: each `GestureDetector` with a tap handler (which is what `Press` is)
/// and each `TextField`. The 24 px floor fails the build. Anything under 48 dp
/// is only reported, labelled as a platform convention and not evidence.
void main() {
  setUpAll(loadRoboto);

  testWidgets('every tappable is at least 24 px; those under 48 dp are listed',
      (tester) async {
    final belowFloor = <String>[];
    final belowConvention = <String>[];
    var measured = 0;
    for (final stop in tourStops) {
      final tour =
          await Tour.boot(tester, agePicker: stop.name == 'Age picker');
      await tour.goTo(stop);

      for (final e in find.byType(SpecControl).evaluate()) {
        final control = e.widget as SpecControl;
        // The box that answers the tap sits inside the control.
        final hit = find.descendant(
          of: find.byWidget(control),
          matching: control.button
              ? find.byType(GestureDetector)
              : find.byType(TextField),
        );
        expect(hit, findsWidgets, reason: '${stop.name}: ${control.id}');
        final size = tester.getSize(hit.first);
        measured++;
        final label = '${stop.name}: ${control.id} '
            '${size.width.toStringAsFixed(0)} x ${size.height.toStringAsFixed(0)}';
        if (size.width < 24 || size.height < 24) belowFloor.add(label);
        if (size.width < 48 || size.height < 48) belowConvention.add(label);
      }
    }
    expect(measured, greaterThan(40));
    // A test report line: this output is the measurement the owner reads (CL-08).
    // ignore: avoid_print
    print('Under 48 dp (NFR-ACC-05, platform convention, not evidence): '
        '${belowConvention.isEmpty ? 'none' : '\n  ${belowConvention.join('\n  ')}'}');
    expect(belowFloor, isEmpty, reason: belowFloor.join('\n'));
  });

  testWidgets('nothing answers a tap outside a declared control',
      (tester) async {
    final strays = <String>[];
    for (final stop in tourStops) {
      final tour =
          await Tour.boot(tester, agePicker: stop.name == 'Age picker');
      await tour.goTo(stop);
      final all = find.byWidgetPredicate(
        (w) => w is GestureDetector && (w.onTap != null || w.onTapUp != null),
      );
      final wrapped = find.descendant(
        of: find.byType(SpecControl),
        matching: all,
      );
      final extra = all.evaluate().length - wrapped.evaluate().length;
      if (extra != 0) strays.add('${stop.name}: $extra');
    }
    expect(strays, isEmpty, reason: strays.join('\n'));
  });
}
