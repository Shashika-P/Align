import 'package:flutter/material.dart';

import '../core/cue.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';

/// Asked once, after the first finished block, and never again.
///
/// The order matters more than the wording: the question arrives *after* the
/// app has been useful, not before. An app that asks for notification
/// permission on the first launch is asking a stranger for their phone number.
class CueAsk extends StatelessWidget {
  const CueAsk({
    super.key,
    required this.cue,
    required this.lastPlan,
    required this.onDone,
  });

  final DailyCue cue;
  final String? lastPlan;
  final VoidCallback onDone;

  /// Four times that cover most study habits, so most people never open a
  /// picker. The fifth option opens one.
  static const _presets = [(9, 0), (14, 0), (19, 0), (21, 0)];

  static String label(int h, int m) {
    final suffix = h < 12 ? 'am' : 'pm';
    final hour = h % 12 == 0 ? 12 : h % 12;
    return m == 0 ? '$hour$suffix' : '$hour:${m.toString().padLeft(2, '0')}$suffix';
  }

  Future<void> _choose(BuildContext context, int h, int m) async {
    final granted = await cue.requestPermission();
    if (granted) {
      await cue.enable(h, m, plan: lastPlan);
    } else {
      // Declining the OS prompt is a normal answer. It is recorded as asked so
      // nobody is ever asked twice.
      await cue.markAsked();
    }
    onDone();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const palette = Palette.neutral;

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        energy: 0.15,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Arrive(child: Text(S.cueTitle, style: t.displaySmall)),
                const SizedBox(height: 14),
                Arrive(
                  delay: const Duration(milliseconds: 160),
                  child: Text(S.cueBody, style: t.bodyLarge),
                ),
                const SizedBox(height: 34),
                Arrive(
                  delay: const Duration(milliseconds: 300),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final (h, m) in _presets)
                        _Time(
                          label: label(h, m),
                          palette: palette,
                          onTap: () => _choose(context, h, m),
                        ),
                      _Time(
                        label: S.cueAnother,
                        palette: palette,
                        dim: true,
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: const TimeOfDay(hour: 19, minute: 0),
                          );
                          if (picked == null) return;
                          if (!context.mounted) return;
                          await _choose(context, picked.hour, picked.minute);
                        },
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Arrive(
                  delay: const Duration(milliseconds: 420),
                  child: Press(
                    onTap: () async {
                      await cue.markAsked();
                      onDone();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(S.cueNotNow, style: t.bodyMedium),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Time extends StatelessWidget {
  const _Time({
    required this.label,
    required this.palette,
    required this.onTap,
    this.dim = false,
  });

  final String label;
  final Palette palette;
  final VoidCallback onTap;
  final bool dim;

  @override
  Widget build(BuildContext context) => Press(
    scale: 0.035,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.chip),
        color: dim ? Colors.transparent : palette.surface.withValues(alpha: 0.5),
        border: Border.all(
          color: dim ? palette.stroke : palette.accent.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: dim ? palette.textDim : palette.text,
        ),
      ),
    ),
  );
}
