import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';

/// First run. One screen, two switches, one button.
///
/// Not a carousel. The protocol is the onboarding — three minutes explains
/// itself faster and more convincingly than four slides describing it, and
/// every slide is a place to drop out before anyone has felt the thing.
///
/// The two switches are here rather than buried in settings for one reason
/// each. **Sound** is off by default and the pack is now most of the app's
/// character, so someone who never finds the toggle never meets the app.
/// **Vibration** is on by default and fires twelve times in the first minute,
/// which in a lecture theatre is a one-star review. Both are worth the four
/// seconds, and both are asked once, ever.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.settings,
    required this.onDone,
  });

  final Settings settings;
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const palette = Palette.buzzing;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        energy: 0.2,
        reduceMotion: reduce,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 24, 32, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(flex: 2),
                Arrive(
                  reduceMotion: reduce,
                  child: Text(S.onboardTitle, style: t.displayLarge),
                ),
                const SizedBox(height: 18),
                Arrive(
                  delay: const Duration(milliseconds: 160),
                  reduceMotion: reduce,
                  child: Text(S.onboardBody, style: t.bodyLarge),
                ),
                const Spacer(flex: 2),
                Arrive(
                  delay: const Duration(milliseconds: 320),
                  reduceMotion: reduce,
                  child: Column(
                    children: [
                      _Choice(
                        label: S.settingsSound,
                        why: S.onboardSoundWhy,
                        value: widget.settings.soundOn,
                        palette: palette,
                        onChanged: (v) async {
                          await widget.settings.setSound(v);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 6),
                      _Choice(
                        label: S.settingsHaptics,
                        why: S.onboardHapticsWhy,
                        value: widget.settings.hapticsOn,
                        palette: palette,
                        onChanged: (v) async {
                          await widget.settings.setHaptics(v);
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 34),
                Arrive(
                  delay: const Duration(milliseconds: 440),
                  reduceMotion: reduce,
                  child: Press(
                    primary: true,
                    onTap: widget.onDone,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Radii.card),
                        color: palette.accent.withValues(alpha: 0.14),
                        border: Border.all(
                          color: palette.accent.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          S.onboardStart,
                          style: t.titleLarge?.copyWith(color: palette.accent),
                        ),
                      ),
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

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.why,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  final String label;
  final String why;
  final bool value;
  final Palette palette;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Press(
      scale: 0.015,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: Motion.control,
        curve: Motion.settle,
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.card),
          color: value
              ? palette.accent.withValues(alpha: 0.07)
              : Colors.transparent,
          border: Border.all(
            color: value
                ? palette.accent.withValues(alpha: 0.34)
                : palette.stroke,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: t.titleLarge),
                  const SizedBox(height: 3),
                  Text(why, style: t.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _Dot(on: value, palette: palette),
          ],
        ),
      ),
    );
  }
}

/// A switch that is a dot moving in a track. Smaller and quieter than the
/// platform control, and it matches everything else on screen.
class _Dot extends StatelessWidget {
  const _Dot({required this.on, required this.palette});
  final bool on;
  final Palette palette;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.control,
    curve: Motion.settle,
    width: 44,
    height: 26,
    padding: const EdgeInsets.all(3),
    alignment: on ? Alignment.centerRight : Alignment.centerLeft,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(13),
      color: on
          ? palette.accent.withValues(alpha: 0.22)
          : palette.grid,
      border: Border.all(
        color: on ? palette.accent.withValues(alpha: 0.5) : palette.stroke,
      ),
    ),
    child: Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? palette.accent : palette.textDim.withValues(alpha: 0.6),
      ),
    ),
  );
}
