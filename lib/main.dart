import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/audio.dart';
import 'core/clock.dart';
import 'core/cue.dart';
import 'core/home_shortcut.dart';
import 'core/intent_router.dart';
import 'core/ledger.dart';
import 'core/protocol.dart';
import 'core/recents.dart';
import 'core/settings.dart';
import 'core/store.dart';
import 'lockout/lockout_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only, and the system bars go away. A status bar full of
  // notification icons is the exact thing we are pulling the person out of.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

  final source = await rootBundle.loadString('assets/data/protocols.json');
  // Deliberately unguarded: a protocol file that fails validation is a build
  // error, not a runtime degradation. The invariants that used to live in Dart
  // constants now live in that JSON, and a silent fallback would let a content
  // edit quietly break them.
  final repository = ProtocolRepository.parse(source);

  // Same contract as the protocol file: a taxonomy that points at a protocol
  // which does not exist is a build error, caught here, rather than a text
  // field that silently stops routing on somebody's phone.
  final router = IntentRouter.parse(
    await rootBundle.loadString('assets/data/taxonomy.json'),
  );
  router.validateAgainst(repository.ordered.map((p) => p.id).toSet());

  final store = await PrefsStore.open();
  final clock = SystemClock();
  final settings = Settings(store);

  // Warmed here rather than on first play, so the opening tone of a session is
  // never the one that stutters. Failures are swallowed inside the service —
  // the app is complete in silence.
  final audio = AudioService(settings);
  unawaited(audio.warmUp());
  unawaited(HomeShortcut.init());

  runApp(
    AlignApp(
      clock: clock,
      settings: settings,
      recents: Recents(store),
      ledger: Ledger(store),
      lockout: LockoutService(store: store, clock: clock),
      repository: repository,
      router: router,
      audio: audio,
      cue: DailyCue(store),
    ),
  );
}
