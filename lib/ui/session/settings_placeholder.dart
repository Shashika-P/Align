import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// Settings, as a placeholder until WP6: one privacy fact (PS-05) and a way
/// back. The legacy settings screen writes v3 keys, so it stays unreachable.
class SettingsPlaceholder extends StatelessWidget {
  const SettingsPlaceholder({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SessionFrame(
      reduceMotion: reduceMotion,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpecControl(
              id: 'settings.back',
              child: TextLink(
                label: Copy.settingsBack.text,
                onTap: () => controller.exit(),
              ),
            ),
            const SizedBox(height: 28),
            Text(Copy.settingsTitle.text, style: t.displaySmall),
            const SizedBox(height: 16),
            Text(Copy.settingsPrivacy.text, style: t.bodyLarge),
          ],
        ),
      ),
    );
  }
}
