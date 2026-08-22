import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/clock.dart';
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

  final store = await PrefsStore.open();
  final clock = SystemClock();

  runApp(
    AlignApp(
      clock: clock,
      settings: Settings(store),
      recents: Recents(store),
      lockout: LockoutService(store: store, clock: clock),
      repository: repository,
    ),
  );
}
