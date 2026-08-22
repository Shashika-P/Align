import 'package:flutter/material.dart';

import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';

/// Four switches and a paragraph. Anything more would be a menu.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.settings});

  final Settings settings;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Palette.neutral.background,
      appBar: AppBar(
        backgroundColor: Palette.neutral.background,
        elevation: 0,
        title: Text(S.settingsTitle, style: t.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          Text(S.settingsBlock, style: t.bodyLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: Settings.blockOptions.map((m) {
              final selected = s.blockMinutes == m;
              return ChoiceChip(
                label: Text('$m'),
                selected: selected,
                onSelected: (_) async {
                  await s.setBlockMinutes(m);
                  setState(() {});
                },
                showCheckmark: false,
                backgroundColor: Palette.neutral.grid,
                selectedColor: Palette.neutral.accentDim,
                labelStyle: t.bodyLarge,
                side: BorderSide(color: Palette.neutral.grid),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(S.settingsHaptics, style: t.bodyLarge),
            value: s.hapticsOn,
            onChanged: (v) async {
              await s.setHaptics(v);
              setState(() {});
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(S.settingsSound, style: t.bodyLarge),
            value: s.soundOn,
            onChanged: (v) async {
              await s.setSound(v);
              setState(() {});
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(S.settingsReduceMotion, style: t.bodyLarge),
            value: s.reduceMotion,
            onChanged: (v) async {
              await s.setReduceMotion(v);
              setState(() {});
            },
          ),
          const SizedBox(height: 28),
          Text(S.settingsAbout, style: t.bodyLarge),
          const SizedBox(height: 10),
          Text(S.aboutBody, style: t.bodyMedium),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
