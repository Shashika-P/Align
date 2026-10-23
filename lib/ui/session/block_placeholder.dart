import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The locked block, as a placeholder until WP1b: the plain statement of the
/// lock's limits (PS-04), a way to finish and a way out. WP1b replaces this
/// with the real block; the statement and the exit stay (FR-BLK-02).
class BlockPlaceholder extends StatelessWidget {
  const BlockPlaceholder({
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
      black: true,
      energy: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              Copy.blockStatement.text,
              style: t.bodyLarge?.copyWith(color: Palette.neutral.textDim),
            ),
            const Spacer(),
            SpecControl(
              id: 'block.finish',
              child: PrimaryButton(
                label: Copy.blockFinish.text,
                onTap: () => controller.finishBlock(),
              ),
            ),
            const SizedBox(height: 10),
            SpecControl(
              id: 'block.exit',
              child: TextLink(
                label: Copy.blockExit.text,
                onTap: () => controller.exit(),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
