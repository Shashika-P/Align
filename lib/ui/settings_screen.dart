import 'package:flutter/material.dart';

import '../core/cue.dart';
import '../core/ledger.dart';
import '../core/motion.dart';
import '../core/review.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import 'why_screen.dart';

/// Four choices and a paragraph. Anything more would be a menu.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    this.ledger,
    this.cue,
  });

  final Settings settings;

  /// Present when settings was opened from the picker.
  final DailyCue? cue;

  /// Present when settings was opened from the picker, which is the only place
  /// that has anything to clear.
  final Ledger? ledger;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _confirmingClear = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final t = Theme.of(context).textTheme;
    const palette = Palette.neutral;
    final reduce = s.reduceMotion ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        reduceMotion: reduce,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(28, 10, 28, 40),
            children: [
              Press(
                onTap: () => Navigator.of(context).pop(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(S.pickerBack, style: t.bodyMedium),
                ),
              ),
              const SizedBox(height: 14),
              Text(S.settingsTitle, style: t.displaySmall),
              const SizedBox(height: 30),

              Text(S.settingsBlock, style: t.labelSmall),
              const SizedBox(height: 4),
              Text(S.settingsBlockWhy, style: t.bodyMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in Settings.blockOptions)
                    _Pill(
                      label: '$m',
                      selected: !s.openBlocks && s.blockMinutes == m,
                      palette: palette,
                      onTap: () async {
                        await s.setBlockMinutes(m);
                        setState(() {});
                      },
                    ),
                  // The fifth choice on the same row, because it is a kind of
                  // block and not a mode hidden behind a switch. A Wrap rather
                  // than a Row: this one is words, and at 1.3x text scale a
                  // fixed row of five would overflow.
                  _Pill(
                    label: S.settingsUntilDone,
                    selected: s.openBlocks,
                    palette: palette,
                    onTap: () async {
                      await s.setOpenBlocks(true);
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 30),

              _Toggle(
                label: S.settingsHaptics,
                palette: palette,
                value: s.hapticsOn,
                onChanged: (v) async {
                  await s.setHaptics(v);
                  setState(() {});
                },
              ),
              _Toggle(
                label: S.settingsSound,
                palette: palette,
                value: s.soundOn,
                onChanged: (v) async {
                  await s.setSound(v);
                  setState(() {});
                },
              ),
              _Toggle(
                label: S.settingsReduceMotion,
                palette: palette,
                value: s.reduceMotion,
                onChanged: (v) async {
                  await s.setReduceMotion(v);
                  setState(() {});
                },
              ),

              if (widget.cue != null && widget.cue!.isOn) ...[
                const SizedBox(height: 8),
                _Toggle(
                  label: S.settingsCue,
                  palette: palette,
                  value: true,
                  onChanged: (_) async {
                    await widget.cue!.disable();
                    setState(() {});
                  },
                ),
                Text(
                  S.fill(S.cueSet, {
                    'time': _cueTime(widget.cue!),
                  }),
                  style: t.bodyMedium,
                ),
              ] else if (widget.cue != null && widget.cue!.hasBeenAsked) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(S.settingsCue, style: t.bodyLarge),
                    Text(S.settingsCueOff, style: t.bodyMedium),
                  ],
                ),
              ],

              const SizedBox(height: 24),
              const Hairline(palette: palette),
              const SizedBox(height: 20),
              Text(S.settingsReview, style: t.labelSmall),
              const SizedBox(height: 4),
              Text(S.reviewSettingWhy, style: t.bodyMedium),
              const SizedBox(height: 14),
              // Four choices, laid out as full-width rows rather than pills,
              // because each one needs a line explaining what it will actually
              // do to somebody's week.
              for (final p in ReviewPace.values)
                _PaceRow(
                  pace: p,
                  palette: palette,
                  selected: s.reviewPace == p,
                  onTap: () async {
                    await s.setReviewPace(p);
                    setState(() {});
                  },
                ),

              if (widget.ledger != null && !widget.ledger!.isEmpty) ...[
                const SizedBox(height: 22),
                const Hairline(palette: palette),
                const SizedBox(height: 18),
                // A private record nobody can delete is not private.
                Press(
                  onTap: () async {
                    if (!_confirmingClear) {
                      setState(() => _confirmingClear = true);
                      return;
                    }
                    await widget.ledger!.clear();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      _confirmingClear ? S.settingsClearSure : S.ledgerClear,
                      style: t.bodyMedium?.copyWith(
                        color: _confirmingClear
                            ? palette.text
                            : palette.textDim,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 30),
              const Hairline(palette: palette),
              const SizedBox(height: 20),
              // Offered once after the first block, and it lives here
              // afterwards. Something the app said once and can never be asked
              // to say again is a thing people ask about in reviews.
              Press(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => WhyScreen(
                      reduceMotion: s.reduceMotion,
                      onDone: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(S.settingsWhy, style: t.bodyLarge),
                ),
              ),
              const SizedBox(height: 22),
              const Hairline(palette: palette),
              const SizedBox(height: 20),
              Text(S.settingsAbout, style: t.labelSmall),
              const SizedBox(height: 12),
              Text(S.aboutBody, style: t.bodyMedium),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

String _cueTime(DailyCue cue) {
  final h = cue.hour ?? 19;
  final m = cue.minute ?? 0;
  final suffix = h < 12 ? 'am' : 'pm';
  final hour = h % 12 == 0 ? 12 : h % 12;
  return m == 0
      ? '$hour$suffix'
      : '$hour:${m.toString().padLeft(2, '0')}$suffix';
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Palette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
    scale: 0.04,
    onTap: onTap,
    child: AnimatedContainer(
      duration: Motion.control,
      curve: Motion.settle,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.chip),
        color: selected
            ? palette.accent.withValues(alpha: 0.14)
            : Colors.transparent,
        border: Border.all(
          color: selected
              ? palette.accent.withValues(alpha: 0.45)
              : palette.stroke,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: selected ? palette.text : palette.textDim,
        ),
      ),
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final Palette palette;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Press(
    scale: 0.01,
    onTap: () => onChanged(!value),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          AnimatedContainer(
            duration: Motion.control,
            curve: Motion.settle,
            width: 44,
            height: 26,
            padding: const EdgeInsets.all(3),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: value
                  ? palette.accent.withValues(alpha: 0.22)
                  : palette.grid,
              border: Border.all(
                color: value
                    ? palette.accent.withValues(alpha: 0.5)
                    : palette.stroke,
              ),
            ),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value
                    ? palette.accent
                    : palette.textDim.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One pace, its consequence in a sentence, and a mark when it is the chosen
/// one. No radio buttons: the whole row is the target.
class _PaceRow extends StatelessWidget {
  const _PaceRow({
    required this.pace,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final ReviewPace pace;
  final Palette palette;
  final bool selected;
  final VoidCallback onTap;

  String get _label => switch (pace) {
        ReviewPace.off => S.paceOff,
        ReviewPace.light => S.paceLight,
        ReviewPace.steady => S.paceSteady,
        ReviewPace.thorough => S.paceThorough,
      };

  String get _why => switch (pace) {
        ReviewPace.off => S.paceOffWhy,
        ReviewPace.light => S.paceLightWhy,
        ReviewPace.steady => S.paceSteadyWhy,
        ReviewPace.thorough => S.paceThoroughWhy,
      };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Press(
      scale: 0.015,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AnimatedContainer(
          duration: Motion.control,
          curve: Motion.settle,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.card),
            color: selected
                ? palette.accent.withValues(alpha: 0.08)
                : Colors.transparent,
            border: Border.all(
              color: selected
                  ? palette.accent.withValues(alpha: 0.4)
                  : palette.stroke,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _label,
                style: t.bodyLarge?.copyWith(
                  color: selected ? palette.text : palette.textDim,
                ),
              ),
              const SizedBox(height: 2),
              Text(_why, style: t.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
