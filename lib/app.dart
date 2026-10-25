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
        // The OS text scale is honoured up to 2.0, Android's largest (NFR-N12);
        // below 0.85 the layouts have no reason to shrink.
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: media.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 2.0,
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
