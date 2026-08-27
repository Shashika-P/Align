import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import 'settings_screen.dart';

/// The only choice in the study track. Two taps, about three seconds.
///
/// It exists because "I can't start" arrives in two opposite states: wired off
/// a feed, or flat and foggy. Yerkes–Dodson says both ends fail, and a warm-up
/// that only calms will put a foggy student to sleep.
///
/// The two options carry the colour they will turn the app, so the choice is
/// legible before it is made rather than explained after.
class MoodView extends StatelessWidget {
  const MoodView({
    super.key,
    required this.palette,
    required this.settings,
    required this.onChosen,
    this.onWoundUp,
  });

  final Palette palette;
  final Settings settings;
  final void Function(Mood) onChosen;

  /// The third answer does not pick a tempo — it opens the Reset. Offering it
  /// by hand matters because the person who most needs it is the one any
  /// inference is most likely to misread.
  final VoidCallback? onWoundUp;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final reduce = settings.reduceMotion ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        energy: 0.1,
        reduceMotion: reduce,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Arrive(
                      reduceMotion: reduce,
                      child: Text(S.moodQuestion, style: t.displaySmall),
                    ),
                    const SizedBox(height: 40),
                    Arrive(
                      delay: const Duration(milliseconds: 120),
                      reduceMotion: reduce,
                      child: _MoodButton(
                        label: S.moodBuzzing,
                        hint: S.moodBuzzingHint,
                        colour: Palette.buzzing.accent,
                        onTap: () => onChosen(Mood.buzzing),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Arrive(
                      delay: const Duration(milliseconds: 200),
                      reduceMotion: reduce,
                      child: _MoodButton(
                        label: S.moodFoggy,
                        hint: S.moodFoggyHint,
                        colour: Palette.foggy.accent,
                        onTap: () => onChosen(Mood.foggy),
                      ),
                    ),
                    if (onWoundUp != null) ...[
                      const SizedBox(height: 12),
                      Arrive(
                        delay: const Duration(milliseconds: 280),
                        reduceMotion: reduce,
                        child: _MoodButton(
                          label: S.moodWound,
                          hint: S.moodWoundHint,
                          colour: palette.textDim,
                          onTap: onWoundUp!,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Settings live behind a small dot, not a menu. It should be
              // possible to use this app for months without finding it.
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  icon: Icon(
                    Icons.circle_outlined,
                    size: 15,
                    color: palette.stroke,
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(settings: settings),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({
    required this.label,
    required this.hint,
    required this.colour,
    required this.onTap,
  });

  final String label;
  final String hint;
  final Color colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label, $hint',
      child: Press(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.card),
            color: colour.withValues(alpha: 0.05),
            border: Border.all(color: colour.withValues(alpha: 0.32)),
          ),
          child: Row(
            children: [
              Halo(
                colour: colour,
                intensity: 0.35,
                blur: 14,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: colour,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(label, style: t.titleLarge),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hint,
                  textAlign: TextAlign.right,
                  style: t.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
