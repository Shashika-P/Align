import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// Settings, as a placeholder until WP6: one privacy fact (PS-05), the link to
/// the Ledger screen, data deletion and a way back. The legacy settings screen
/// writes v3 keys, so it stays unreachable.
///
/// Deleting is two steps on this screen, no dialog: the first control asks, the
/// second deletes, and "Keep it" is the quiet way out. Nothing is required.
class SettingsPlaceholder extends StatefulWidget {
  const SettingsPlaceholder({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  State<SettingsPlaceholder> createState() => _SettingsPlaceholderState();
}

class _SettingsPlaceholderState extends State<SettingsPlaceholder> {
  bool _asking = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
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
            const SizedBox(height: 28),
            SpecControl(
              id: 'settings.ledger',
              child: TextLink(
                label: Copy.settingsLedger.text,
                onTap: () => widget.controller.openLedger(),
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
