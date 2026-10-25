import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/session_controller.dart';
import '../fx/effects.dart';
import 'session_chrome.dart';
import 'settings_deps.dart';
import 'spec_control.dart';

/// Settings (FR-SET-01): the privacy fact, the Ledger link, the reminder time,
/// sound, vibration, reduce motion, the About link and data deletion. Nothing
/// else; there is no block length, no pace and no palette.
///
/// Choosing a reminder time is the opt-in (FR-CUE-01): the OS is asked for the
/// notification permission only then. Deleting is two steps on this screen, no
/// dialog: the first control asks, the second deletes, and "Keep it" is the
/// quiet way out. Nothing is required.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.deps,
    required this.reduceMotion,
  });

  final SessionController controller;
  final SettingsDeps deps;
  final bool reduceMotion;

  /// The reminder times offered, as (hour, minute, spec id suffix).
  static const times = [
    (8, 0, '0800'),
    (12, 0, '1200'),
    (16, 0, '1600'),
    (19, 0, '1900'),
    (21, 0, '2100'),
  ];

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _asking = false;

  Future<void> _pick(int hour, int minute) async {
    await widget.deps.cue.optIn(hour, minute);
    if (mounted) setState(() {});
  }

  Future<void> _off() async {
    await widget.deps.cue.turnOff();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    final settings = widget.deps.settings;
    final cue = widget.deps.cue;
    return SessionFrame(
      reduceMotion: widget.reduceMotion,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpecControl(
              id: 'settings.back',
              child: TextLink(
                label: Copy.settingsBack.text,
                onTap: () => widget.controller.exit(),
              ),
            ),
            const SizedBox(height: 28),
            Text(Copy.settingsTitle.text, style: t.displaySmall),
            const SizedBox(height: 16),
            Text(Copy.settingsPrivacy.text, style: t.bodyLarge),
            if (widget.deps.migrationPending) ...[
              const SizedBox(height: 12),
              Text(
                Copy.settingsMigration.text,
                style: t.bodyMedium?.copyWith(color: p.textDim),
              ),
            ],
            const SizedBox(height: 28),
            SpecControl(
              id: 'settings.ledger',
              child: TextLink(
                label: Copy.settingsLedger.text,
                onTap: () => widget.controller.openLedger(),
              ),
            ),
            const SizedBox(height: 20),
            Text(Copy.settingsCue.text, style: t.labelSmall),
            const SizedBox(height: 6),
            Text(
              Copy.settingsCueExplain.text,
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (h, m, id) in SettingsScreen.times)
                  SpecControl(
                    id: 'settings.cue.$id',
                    child: _Pill(
                      label: Copy.timeOfDay(h, m),
                      selected: cue.isOn && cue.hour == h && cue.minute == m,
                      onTap: () => _pick(h, m),
                    ),
                  ),
                SpecControl(
                  id: 'settings.cue.off',
                  child: _Pill(
                    label: Copy.settingsCueOff.text,
                    selected: !cue.isOn,
                    onTap: _off,
                  ),
                ),
              ],
            ),
            if (cue.isOn) ...[
              const SizedBox(height: 10),
              Text(
                Copy.fill(Copy.settingsCueSet.text, {
                  'time': Copy.timeOfDay(cue.hour ?? 19, cue.minute ?? 0),
                }),
                style: t.bodyMedium,
              ),
            ],
            const SizedBox(height: 20),
            SpecControl(
              id: 'settings.sound',
              child: _Toggle(
                label: Copy.settingsSound.text,
                value: settings.soundOn,
                onChanged: (v) async {
                  await settings.setSound(v);
                  if (mounted) setState(() {});
                },
              ),
            ),
            SpecControl(
              id: 'settings.haptics',
              child: _Toggle(
                label: Copy.settingsHaptics.text,
                value: settings.hapticsOn,
                onChanged: (v) async {
                  await settings.setHaptics(v);
                  if (mounted) setState(() {});
                },
              ),
            ),
            SpecControl(
              id: 'settings.reduceMotion',
              child: _Toggle(
                label: Copy.settingsReduceMotion.text,
                value: settings.reduceMotion,
                onChanged: (v) async {
                  await settings.setReduceMotion(v);
                  if (mounted) setState(() {});
                },
              ),
            ),
            const SizedBox(height: 12),
            SpecControl(
              id: 'settings.why',
              child: TextLink(
                label: Copy.settingsAbout.text,
                onTap: () => widget.controller.openWhy(),
              ),
            ),
            const SizedBox(height: 12),
            if (!_asking)
              SpecControl(
                id: 'settings.deleteAll',
                child: TextLink(
                  label: Copy.settingsDeleteAll.text,
                  onTap: () => setState(() => _asking = true),
                ),
              )
            else ...[
              Text(
                Copy.settingsDeleteAsk.text,
                style: t.bodyMedium?.copyWith(color: p.textDim),
              ),
              const SizedBox(height: 12),
              SpecControl(
                id: 'settings.deleteKeep',
                child: PrimaryButton(
                  label: Copy.settingsDeleteKeep.text,
                  onTap: () => setState(() => _asking = false),
                ),
              ),
              const SizedBox(height: 4),
              SpecControl(
                id: 'settings.deleteConfirm',
                child: TextLink(
                  label: Copy.settingsDeleteConfirm.text,
                  onTap: () => widget.controller.deleteAllData(),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// A choice in a row of choices. The chosen one is marked by its border, not by
/// a word.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const p = Palette.neutral;
    return Semantics(
      selected: selected,
      child: Press(
        scale: 0.04,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.chip),
            color: selected
                ? p.accent.withValues(alpha: 0.14)
                : Colors.transparent,
            border: Border.all(
              color: selected ? p.accent.withValues(alpha: 0.45) : p.stroke,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: selected ? p.text : p.textDim,
                ),
          ),
        ),
      ),
    );
  }
}

/// A label and a switch drawn by hand. The state is read out to assistive
/// technology; the person sees it as the knob's side and fill.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const p = Palette.neutral;
    return Semantics(
      toggled: value,
      label: label,
      excludeSemantics: true,
      child: Press(
        scale: 0.01,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child:
                    Text(label, style: Theme.of(context).textTheme.bodyLarge),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 26,
                padding: const EdgeInsets.all(3),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: value ? p.accent.withValues(alpha: 0.22) : p.grid,
                  border: Border.all(
                    color: value ? p.accent.withValues(alpha: 0.5) : p.stroke,
                  ),
                ),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? p.accent : p.textDim.withValues(alpha: 0.6),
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
