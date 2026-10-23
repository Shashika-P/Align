import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/session_controller.dart';
import '../fx/effects.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The first-run age picker (FR-AGE-03, FR-AGE-04). It exists only behind a flag
/// that ships off; see `core/flags.dart` and `docs/AGE_PICKER.md`.
///
/// No option is selected and nothing here is required: a band can be chosen or
/// the screen left alone with "Skip". Only the band label is saved, on the
/// device. The band is not read by anything that decides ability, length or
/// access (FR-AGE-06).
class AgePickerScreen extends StatelessWidget {
  const AgePickerScreen({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  static const _bands = [
    (Copy.ageBand1315, '1315'),
    (Copy.ageBand1618, '1618'),
    (Copy.ageBand19Plus, '19plus'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    return SessionFrame(
      reduceMotion: reduceMotion,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 48),
            Text(Copy.ageTitle.text, style: t.displaySmall),
            const SizedBox(height: 16),
            Text(Copy.agePurpose.text, style: t.bodyLarge),
            const SizedBox(height: 28),
            for (final (entry, id) in _bands)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SpecControl(
                  id: 'agePicker.band.$id',
                  child: Press(
                    onTap: () => controller.chooseAgeBand(entry.text),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Radii.card),
                        border: Border.all(color: p.stroke),
                      ),
                      child: Center(
                        child: Text(entry.text, style: t.bodyLarge),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 14),
            SpecControl(
              id: 'agePicker.skip',
              child: TextLink(
                label: Copy.ageSkip.text,
                onTap: () => controller.exit(),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
