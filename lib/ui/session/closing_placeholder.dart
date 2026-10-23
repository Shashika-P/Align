import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The closing step, as a placeholder until WP1b. It stands in for the single
/// required interaction after the work (R2) with one control, and has an exit.
class ClosingPlaceholder extends StatelessWidget {
  const ClosingPlaceholder({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => SessionFrame(
        reduceMotion: reduceMotion,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(),
              SpecControl(
                id: 'closing.done',
                child: PrimaryButton(
                  label: Copy.closingDone.text,
                  onTap: () => controller.closingDone(),
                ),
              ),
              const SizedBox(height: 10),
              SpecControl(
                id: 'closing.exit',
                child: TextLink(
                  label: Copy.closingExit.text,
                  onTap: () => controller.exit(),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      );
}
