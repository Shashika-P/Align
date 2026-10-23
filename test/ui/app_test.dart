import 'package:align/app.dart';
import 'package:align/core/copy.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/deps.dart';
import '../support/fakes.dart';

/// The composition root opens on Start and walks SC-01 end to end through the
/// real widget tree, with fakes for every port.
void main() {
  testWidgets('the app opens on Start and completes the placeholder session',
      (tester) async {
    final plans = InMemoryPlanStore();
    final controller = SessionController(
      plans: plans,
      ledger: InMemoryLedgerStore(),
      blocks: InMemoryBlockStore(),
      eraser: InMemoryDataEraser(),
      lock: FakeScreenLock(),
      clock: StepClock(),
      audio: FakeAudio(),
      haptics: FakeHaptics(),
      profile: const AgeProfile(
        id: 'default',
        blockMinutes: 45,
        wordingSet: 'default',
        closingFormat: 'one_sentence',
        reAskCap: 2,
      ),
      neutralDefaultPlan: Copy.planNeutralDefault.text,
      onLeaveApp: () {},
    );
    await controller.load();

    await tester.pumpWidget(
      AlignApp(
        controller: controller,
        reduceMotion: true,
        deps: testDeps(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(Copy.startBegin.text), findsOneWidget);

    await tester.tap(find.text(Copy.startBegin.text));
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.state.screen, ScreenId.plan);
    expect(find.text(Copy.planNeutralDefault.text), findsOneWidget);

    await tester.tap(find.text(Copy.planConfirm.text));
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.state.screen, ScreenId.block);
    expect(plans.current!.text, Copy.planNeutralDefault.text);
  });
}
