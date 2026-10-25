import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../fx/atmosphere.dart';
import '../fx/effects.dart';

/// The shared frame of a v4 screen: neutral palette, the quiet background,
/// safe area. One palette, no setting (FR-VIS-01).
class SessionFrame extends StatelessWidget {
  const SessionFrame({
    super.key,
    required this.reduceMotion,
    required this.child,
    this.energy = 0.15,
    this.black = false,
  });

  final bool reduceMotion;
  final double energy;

  /// The block screen stays nearly black: a glance at the phone mid-block
  /// should find nothing worth a second look.
  final bool black;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const palette = Palette.neutral;
    return Scaffold(
      backgroundColor: black ? Colors.black : palette.background,
      body: Atmosphere(
        palette: palette,
        energy: energy,
        reduceMotion: reduceMotion,
        child: SafeArea(child: child),
      ),
    );
  }
}

/// A filled-outline primary button. [label] is the registry text.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const palette = Palette.neutral;
    return Press(
      primary: true,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.card),
          color: palette.accent.withValues(alpha: 0.14),
          border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: palette.text),
          ),
        ),
      ),
    );
  }
}

/// A quiet text link, padded to at least 48 dp tall.
class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Palette.neutral.textDim),
          ),
        ),
      );
}

/// The frame around a text field. Its border turns to the neutral accent while
/// the field has focus, so the focus is visible beside the caret (NFR-ACC-02).
class FieldFrame extends StatefulWidget {
  const FieldFrame({super.key, required this.child});

  final Widget child;

  @override
  State<FieldFrame> createState() => _FieldFrameState();
}

class _FieldFrameState extends State<FieldFrame> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    const p = Palette.neutral;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (v) => setState(() => _focused = v),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.card),
          color: p.surface,
          border: Border.all(
            color: _focused ? p.accent : p.stroke,
            width: _focused ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: widget.child,
      ),
    );
  }
}
