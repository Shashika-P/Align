import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// Start (FR-ENT-01, FR-ENT-03): one primary control, one way to Settings, and
/// the OS back gesture as the exit. No subject field, no library, no picker.
class StartScreen extends StatelessWidget {
  const StartScreen({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return SessionFrame(
      reduceMotion: reduceMotion,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 64),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SpecControl(
                  id: 'start.begin',
                  child: PrimaryButton(
                    label: Copy.startBegin.text,
                    onTap: () => controller.begin(),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: SpecControl(
              id: 'start.settings',
              child: TextLink(
                label: Copy.startSettings.text,
                onTap: () => controller.openSettings(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
