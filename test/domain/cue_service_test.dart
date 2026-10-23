import 'package:align/core/copy.dart';
import 'package:align/core/store.dart';
import 'package:align/data/v4_ledger_store.dart';
import 'package:align/data/v4_store.dart';
import 'package:align/domain/cue_service.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/copy_lint.dart';
import '../support/fakes.dart';

/// FR-CUE-01..03, FR-CUE-02 (OD-14), EI-01, ARC-02. The notification port is
/// faked, so the channel, the visibility request, the body and the moment the
/// permission is asked for are all asserted without a device.
void main() {
  final texts = CueTexts(
    title: Copy.cueTitle.text,
    channelName: Copy.cueChannelName.text,
    channelDescription: Copy.cueChannelDescription.text,
  );

  late MemoryStore prefs;
  late InMemoryPlanStore plans;
  late FakeNotifications notifications;
  late StepClock clock;

  CueService service({PlanStore? planStore, MemoryStore? store}) => CueService(
        store: store ?? prefs,
        notifications: notifications,
        plans: planStore ?? plans,
        clock: clock,
        texts: texts,
      );

  setUp(() {
    prefs = MemoryStore();
    plans = InMemoryPlanStore(const LastPlan('Read the notes on cells', 1));
    notifications = FakeNotifications();
    clock = StepClock();
  });

  group('the payload (FR-CUE-02, OD-14)', () {
    test('the body is the last plan text and nothing else', () async {
      final cue = service();
      await cue.optIn(19, 0);
      final sent = notifications.scheduled.single.payload;
      expect(sent.body, 'Read the notes on cells');
      expect(sent.title, Copy.cueTitle.text);
    });

    test('Ledger sentences never reach the notification', () async {
      // A real Ledger holding a closing sentence, and a real last plan, in the
      // v4 stores. The service has no way to read the Ledger, and the payload
      // carries none of it.
      final store = MemoryStore();
      final v4 = V4Store(store);
      await V4LedgerStore(v4).add(
        LedgerEntry.create(
          createdAtMs: 5,
          text: 'closing sentence about mitochondria',
          planSnapshot: 'plan snapshot text',
        ),
      );
      await V4PlanStore(v4).save(const LastPlan('Read the notes on cells', 1));
      final cue = service(planStore: V4PlanStore(v4), store: store);
      await cue.optIn(19, 0);
      final p = notifications.scheduled.single.payload;
      final everything = [
        p.title,
        p.body,
        p.channelId,
        p.channelName,
        p.channelDescription,
      ].join(' ');
      expect(everything, isNot(contains('mitochondria')));
      expect(everything, isNot(contains('plan snapshot text')));
      expect(p.body, 'Read the notes on cells');
    });

    test('the channel is silent, the lock screen is private, no exact alarm',
        () async {
      await service().optIn(19, 0);
      final p = notifications.scheduled.single.payload;
      expect(p.silent, isTrue);
      expect(p.privateOnLockScreen, isTrue);
      expect(p.exactAlarm, isFalse);
    });

    test('the fixed texts pass the copy-lint and claim nothing is hidden', () {
      final items = [
        LintItem.fromEntry(Copy.cueTitle),
        LintItem.fromEntry(Copy.cueChannelName),
        LintItem.fromEntry(Copy.cueChannelDescription),
      ];
      expect(CopyLint.check(items), isEmpty);
      final all = items.map((i) => i.text).join(' ').toLowerCase();
      for (final claim in ['hidden', 'private', 'secret', 'protected', 'safe']) {
        expect(all, isNot(contains(claim)), reason: claim);
      }
    });

    test('no streak, loss or nudge framing in the texts', () {
      final all = [texts.title, texts.channelName, texts.channelDescription]
          .join(' ')
          .toLowerCase();
      for (final w in ['streak', 'miss', 'lose', 'lost', 'don\'t', 'again']) {
        expect(all, isNot(contains(w)), reason: w);
      }
    });

    test('with no plan only a cancel is sent, never a generic text', () async {
      plans.current = null;
      await service().optIn(19, 0);
      expect(notifications.scheduled, isEmpty);
      expect(notifications.cancelled, greaterThan(0));
    });

    test('a plan that is only spaces sends nothing', () async {
      plans.current = const LastPlan('   ', 1);
      await service().optIn(19, 0);
      expect(notifications.scheduled, isEmpty);
    });
  });

  group('opt-in and decline (FR-CUE-01, FR-CUE-03, EI-01)', () {
    test('nothing asks the OS until the person picks a time', () async {
      final cue = service();
      expect(cue.isOn, isFalse);
      await cue.refresh();
      await cue.cancelAll();
      expect(notifications.permissionRequests, 0);
      expect(notifications.scheduled, isEmpty);
    });

    test('picking a time asks once, then schedules at that time', () async {
      final cue = service();
      final on = await cue.optIn(19, 0);
      expect(on, isTrue);
      expect(notifications.permissionRequests, 1);
      expect(cue.isOn, isTrue);
      expect(cue.hour, 19);
      expect(cue.minute, 0);
      final s = notifications.scheduled.single;
      expect(s.hour, 19);
      expect(s.minute, 0);
      expect(s.firstFireMs, greaterThan(clock.nowMillis()));
    });

    test('declining leaves it off, schedules nothing and records the answer',
        () async {
      notifications.grant = false;
      final cue = service();
      expect(await cue.optIn(19, 0), isFalse);
      expect(cue.isOn, isFalse);
      expect(cue.declined, isTrue);
      expect(notifications.scheduled, isEmpty);
    });

    test('after a decline nothing asks again, across restarts', () async {
      notifications.grant = false;
      await service().optIn(19, 0);
      final requests = notifications.permissionRequests;
      for (var i = 0; i < 3; i++) {
        final restarted = service();
        await restarted.refresh();
        expect(restarted.declined, isTrue);
        expect(restarted.isOn, isFalse);
      }
      expect(notifications.permissionRequests, requests);
    });

    test('the person can still choose a time later, in Settings', () async {
      notifications.grant = false;
      await service().optIn(19, 0);
      notifications.grant = true;
      final later = service();
      expect(await later.optIn(21, 0), isTrue);
      expect(later.isOn, isTrue);
      expect(later.declined, isFalse);
    });

    test('turning it off cancels and keeps no schedule', () async {
      final cue = service();
      await cue.optIn(19, 0);
      final cancels = notifications.cancelled;
      await cue.turnOff();
      expect(cue.isOn, isFalse);
      expect(notifications.cancelled, greaterThan(cancels));
      expect(service().isOn, isFalse);
    });
  });

  group('keeping the cue current', () {
    test('a new plan reschedules with the new text', () async {
      final cue = service();
      await cue.optIn(19, 0);
      plans.current = const LastPlan('Do the second problem set', 2);
      await cue.refresh();
      expect(
        notifications.scheduled.last.payload.body,
        'Do the second problem set',
      );
    });

    test('refresh does nothing when the cue is off', () async {
      final cue = service();
      await cue.refresh();
      expect(notifications.scheduled, isEmpty);
    });

    test('cancelAll (delete all data) cancels the pending notification',
        () async {
      final cue = service();
      await cue.optIn(19, 0);
      final cancels = notifications.cancelled;
      await cue.cancelAll();
      expect(notifications.cancelled, greaterThan(cancels));
    });

    test('a stored reminder is read back as it was chosen', () async {
      final stored = MemoryStore()
        ..setBool('cue_on', true)
        ..setInt('cue_hour', 20)
        ..setInt('cue_minute', 30);
      final cue = service(store: stored);
      expect(cue.isOn, isTrue);
      expect(cue.hour, 20);
      expect(cue.minute, 30);
    });
  });
}
