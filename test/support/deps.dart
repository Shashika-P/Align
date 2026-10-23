import 'package:align/core/copy.dart';
import 'package:align/core/settings.dart';
import 'package:align/core/store.dart';
import 'package:align/data/layered_settings_store.dart';
import 'package:align/domain/cue_service.dart';
import 'package:align/domain/plan.dart';
import 'package:align/ui/session/settings_deps.dart';

import 'fakes.dart';

/// Everything the Settings screen needs, over in-memory fakes: the layered
/// settings store on a [MemoryStore], the cue service on a
/// [FakeNotifications], and the migration status.
class TestDeps {
  TestDeps({
    MemoryStore? prefs,
    FakeNotifications? notifications,
    PlanStore? plans,
    bool migrationPending = false,
  })  : prefs = prefs ?? MemoryStore(),
        notifications = notifications ?? FakeNotifications() {
    store = LayeredSettingsStore(this.prefs);
    settings = Settings(store);
    cue = CueService(
      store: store,
      notifications: this.notifications,
      plans: plans ?? InMemoryPlanStore(const LastPlan('read chapter two', 1)),
      clock: StepClock(),
      texts: CueTexts(
        title: Copy.cueTitle.text,
        channelName: Copy.cueChannelName.text,
        channelDescription: Copy.cueChannelDescription.text,
      ),
    );
    deps = SettingsDeps(
      settings: settings,
      cue: cue,
      migrationPending: migrationPending,
    );
  }

  final MemoryStore prefs;
  final FakeNotifications notifications;
  late final LayeredSettingsStore store;
  late final Settings settings;
  late final CueService cue;
  late final SettingsDeps deps;
}

SettingsDeps testDeps({bool migrationPending = false}) =>
    TestDeps(migrationPending: migrationPending).deps;
