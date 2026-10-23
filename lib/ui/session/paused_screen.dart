import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../domain/session_controller.dart';
import '../../domain/session_flow.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The block, paused (FR-BLK-03), interrupted (FR-BLK-04) or restored after the
/// app was killed: one neutral screen with resume, end and an exit.
///
/// The lock is released here. The screen is an ordinary one: the immersive
/// lock is off (the controller asks the shell), and the back gesture is the
/// usual exit. It shows no time number and no verdict, only that the place is
/// kept.
class PausedScreen extends StatelessWidget {
  const PausedScreen({
    super.key,
    required this.controller,
    required this.reason,
    required this.reduceMotion,
  });

  final SessionController controller;
  final PauseReason reason;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final line = reason == PauseReason.paused
        ? Copy.pausedByPerson.text
        : Copy.pausedInterrupted.text;
    return SessionFrame(
      reduceMotion: reduceMotion,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpecControl(
              id: 'paused.exit',
              child: TextLink(
                label: Copy.pausedExit.text,
                onTap: () => controller.exit(),
              ),
            ),
            const Spacer(),
            Text(line, style: t.titleLarge),
            const Spacer(),
            SpecControl(
              id: 'paused.resume',
              child: PrimaryButton(
                label: Copy.pausedResume.text,
                onTap: () => controller.resumeBlock(),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: SpecControl(
                id: 'paused.end',
                child: TextLink(
                  label: Copy.pausedEnd.text,
                  onTap: () => controller.endBlock(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
