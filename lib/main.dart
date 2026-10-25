import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'platform/audio_service.dart';
import 'platform/system_clock.dart';
import 'ui/copy.dart';
import 'platform/cue.dart';
import 'domain/flags.dart';
import 'platform/haptics.dart';
import 'ui/settings.dart';
import 'platform/prefs_store.dart';
import 'data/app_data_eraser.dart';
import 'data/layered_settings_store.dart';
import 'data/migration_v3_to_v4.dart';
import 'data/v4_block_store.dart';
import 'data/v4_ledger_store.dart';
import 'data/v4_store.dart';
import 'domain/age_profile.dart';
import 'domain/cue_service.dart';
import 'domain/session_controller.dart';
import 'platform/audio_adapter.dart';
import 'platform/haptics_adapter.dart';
import 'platform/screen_lock_adapter.dart';
import 'ui/session/settings_deps.dart';

/// The one composition root (ARC-02): the real adapters are built here and
/// injected; nothing below this file constructs a store, a clock or a plugin.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only, and the system bars go away. A status bar full of
  // notification icons is the exact thing the person is stepping out of.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

  // Deliberately unguarded: a malformed data file is a build error, not a
  // runtime degradation (ARC-03).
  final profile = AgeProfile.parse(
    await rootBundle.loadString('assets/data/age_profile.json'),
  );

  final prefs = await PrefsStore.open();
  final clock = SystemClock();

  // The first launch of this build moves v3 data to v4 (DR-02). A failure is
  // swallowed on purpose: the app then starts on the intact v3 data and the next
  // launch tries again. Settings and the Ledger screen say so while it has not
  // completed.
  final migration = await MigrationV3ToV4(prefs, clock: clock).runSafely();

  // Settings write to the v4 namespace only; a v3 value is the starting value
  // until the person changes it, and v3 keys are never written.
  final settingsStore = LayeredSettingsStore(prefs);
  final settings = Settings(settingsStore);
  Haptics.enabled = settings.hapticsOn;
  settings.addListener(() => Haptics.enabled = settings.hapticsOn);

  // Warmed here so the first cue of a session is not the one that stutters.
  final audio = AudioService(settings);
  unawaited(audio.warmUp());

  final plans = V4PlanStore(V4Store(prefs));
  final cue = CueService(
    store: settingsStore,
    notifications: AndroidNotifications(clock),
    plans: plans,
    clock: clock,
    texts: CueTexts(
      title: Copy.cueTitle.text,
      channelName: Copy.cueChannelName.text,
      channelDescription: Copy.cueChannelDescription.text,
    ),
  );

  final controller = SessionController(
    plans: plans,
    ledger: V4LedgerStore(V4Store(prefs)),
    blocks: V4BlockStore(V4Store(prefs)),
    eraser: AppDataEraser(prefs),
    lock: ScreenLockAdapter(),
    clock: clock,
    audio: AudioAdapter(audio),
    haptics: HapticsAdapter(settings),
    profile: profile,
    neutralDefaultPlan: Copy.planNeutralDefault.text,
    onLeaveApp: SystemNavigator.pop,
    cue: cue,
    ageBands: settings,
    startOnAgePicker: Flags.shipped.showsPickerAtLaunch(
      band: settings.ageBand,
      seen: settings.agePickerSeen,
    ),
  );
  await controller.load();

  // Re-arm the reminder with the newest plan, in case the platform dropped it.
  unawaited(cue.refresh());

  runApp(
    AlignApp(
      controller: controller,
      reduceMotion: settings.reduceMotion,
      deps: SettingsDeps(
        settings: settings,
        cue: cue,
        migrationPending: migration.sentencesNotMoved,
      ),
    ),
  );
}
