import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/audio.dart';
import 'core/clock.dart';
import 'core/copy.dart';
import 'core/haptics.dart';
import 'core/settings.dart';
import 'core/store.dart';
import 'data/app_data_eraser.dart';
import 'data/migration_v3_to_v4.dart';
import 'data/v3_read_only_store.dart';
import 'data/v4_block_store.dart';
import 'data/v4_ledger_store.dart';
import 'data/v4_store.dart';
import 'domain/age_profile.dart';
import 'domain/session_controller.dart';
import 'platform/audio_adapter.dart';
import 'platform/haptics_adapter.dart';
import 'platform/screen_lock_adapter.dart';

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

  // The first launch of this build moves v3 data to v4 (DR-02). A failure is
  // swallowed on purpose: the app then starts on the intact v3 data and the next
  // launch tries again. Nothing tells the person (a known gap, reported at WP5).
  await MigrationV3ToV4(prefs, clock: SystemClock()).runSafely();

  // v3 is read, never written, until the WP5 migration (ARC-09): the legacy
  // settings class only sees a read-only view. v4 lives under `align4.`.
  final settings = Settings(V3ReadOnlyStore(prefs));
  Haptics.enabled = settings.hapticsOn;

  // Warmed here so the first cue of a session is not the one that stutters.
  final audio = AudioService(settings);
  unawaited(audio.warmUp());

  final controller = SessionController(
    plans: V4PlanStore(V4Store(prefs)),
    ledger: V4LedgerStore(V4Store(prefs)),
    blocks: V4BlockStore(V4Store(prefs)),
    eraser: AppDataEraser(prefs),
    lock: ScreenLockAdapter(),
    clock: SystemClock(),
    audio: AudioAdapter(audio),
    haptics: HapticsAdapter(settings),
    profile: profile,
    neutralDefaultPlan: Copy.planNeutralDefault.text,
    onLeaveApp: SystemNavigator.pop,
  );
  await controller.load();

  runApp(
    AlignApp(controller: controller, reduceMotion: settings.reduceMotion),
  );
}
