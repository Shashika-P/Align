import 'package:flutter/material.dart';

import '../../core/copy.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// About this app (FR-WHY-01, FR-WHY-02). A few plain sentences: what the steps
/// are, what the app does not do, where the data lives. Every sentence is a
/// permitted kind (PS-01..PS-09) and is listed against its kind in
/// `docs/WHY_AUDIT.md`; a sentence with no permitted kind is deleted, not
/// reworded. There is no research, no study, no number and no claim about the
/// person (CON-14, INV-7).
///
/// Reached from Settings only and never a required step. The exit is the first
/// control on the screen, so it needs no scrolling to find.
class WhyScreen extends StatelessWidget {
  const WhyScreen({super.key, required this.reduceMotion, required this.onExit});

  final bool reduceMotion;
  final VoidCallback onExit;

  /// The sentences, in reading order.
  static const sentences = [
    Copy.whyPlan,
    Copy.whyAsks,
    Copy.whySkip,
    Copy.whyLimits,
    Copy.whyPrivacy,
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SessionFrame(
      reduceMotion: reduceMotion,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpecControl(
              id: 'why.exit',
              child: TextLink(label: Copy.whyClose.text, onTap: onExit),
            ),
            const SizedBox(height: 28),
            Text(Copy.whyTitle.text, style: t.displaySmall),
            const SizedBox(height: 24),
            for (final s in sentences) ...[
              Text(s.text, style: t.bodyLarge),
              const SizedBox(height: 18),
            ],
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}
