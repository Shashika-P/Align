import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/clock.dart';
import 'core/settings.dart';
import 'core/store.dart';
import 'lockout/lockout_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only, and the system bars go away. The screen should have nothing
  // on it but the app — a status bar full of notification icons is the exact
  // thing we are pulling the user out of.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

  final store = await PrefsStore.open();
  final clock = SystemClock();

  runApp(
    AlignApp(
      store: store,
      clock: clock,
      settings: Settings(store),
      lockout: LockoutService(store: store, clock: clock),
    ),
  );
}
