import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'settings_screen.dart';

/// The only choice in the entire app. Two taps, about three seconds.
///
/// It exists because "I can't start" arrives in two opposite states: wired off
/// a feed, or flat and foggy. Yerkes–Dodson says both ends fail, and a warm-up
/// that only calms will put a foggy student to sleep.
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
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.moodQuestion,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 48),
              _MoodButton(
                label: S.moodBuzzing,
                hint: S.moodBuzzingHint,
                color: Palette.buzzing.accent,
                onTap: () => onChosen(Mood.buzzing),
              ),
              const SizedBox(height: 20),
              _MoodButton(
                label: S.moodFoggy,
                hint: S.moodFoggyHint,
                color: Palette.foggy.accent,
                onTap: () => onChosen(Mood.foggy),
              ),
              if (onWoundUp != null) ...[
                const SizedBox(height: 20),
                _MoodButton(
                  label: S.moodWound,
                  hint: S.moodWoundHint,
                  color: palette.textDim,
                  onTap: onWoundUp!,
                ),
              ],
            ],
          ),
        ),
        // Settings live behind a small dot, not a menu. It should be possible
        // to use this app for months without ever finding it.
        Positioned(
          top: 8,
          right: 8,
          child: IconButton(
            icon: Icon(Icons.circle_outlined, size: 16, color: palette.grid),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(settings: settings),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({
    required this.label,
    required this.hint,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String hint;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, $hint',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 16),
              Text(label, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hint,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
