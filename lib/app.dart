import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'domain/session_controller.dart';
import 'ui/session/session_host.dart';
import 'ui/session/settings_deps.dart';

/// The v4 app shell. Everything it needs arrives from `main.dart`, the one
/// composition root (ARC-02): the controller already holds its ports. The v3
/// root is `lib/legacy/app_v3.dart`, compiled but unreachable.
class AlignApp extends StatelessWidget {
  const AlignApp({
    super.key,
    required this.controller,
    required this.reduceMotion,
    required this.deps,
  });

  final SessionController controller;
  final bool reduceMotion;
  final SettingsDeps deps;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Align',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // Text scaling is honoured between 0.85 and 1.3; NFR-ACC revisits the
        // ceiling in WP7.
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: media.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.3,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: SessionHost(
          controller: controller,
          reduceMotion: reduceMotion,
          deps: deps,
        ),
      );
}
