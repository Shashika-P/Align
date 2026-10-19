import 'package:flutter/material.dart';

import '../core/protocol.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';

/// Every warm-up, in one flat list, one tap deep — and off the main path.
///
/// The old picker put this in front of everybody: six rows leading to two lists
/// of eleven, before anyone had done anything. It was the largest single source
/// of the thirty-four decisions v6 removed.
///
/// It is not deleted, because somebody who wants the cricket batting protocol
/// and does not know to type "batting" needs a way to find it. It is *moved*:
/// one line under the Begin button, reached deliberately rather than passed
/// through by default.
///
/// **Flat, not two levels.** The old version nested by track to avoid "a single
/// scroll of twenty-two rows". That reasoning was right for a screen everybody
/// saw and wrong for one only reached on purpose: somebody who came here came
/// to browse, and hiding half the library behind another tap serves nobody.
/// Headers separate the tracks; nothing hides.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({
    super.key,
    required this.repository,
    required this.settings,
    required this.onChosen,
  });

  final ProtocolRepository repository;
  final Settings settings;
  final void Function(Protocol) onChosen;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const palette = Palette.neutral;
    final reduce = settings.reduceMotion ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    final quick = repository.forTrack(Track.quick);
    final study = repository.forTrack(Track.study);
    final sport = repository.forTrack(Track.sport);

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
              Text(S.libraryTitle, style: t.displaySmall),
              const SizedBox(height: 26),

              for (final group in [
                (label: null, items: quick),
                (label: S.pickerStudy, items: study),
                (label: S.pickerSport, items: sport),
              ]) ...[
                if (group.label != null && group.items.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(group.label!, style: t.labelSmall),
                  const SizedBox(height: 8),
                ],
                for (final p in group.items)
                  _Row(
                    palette: palette,
                    protocol: p,
                    onTap: () => onChosen(p),
                  ),
              ],
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.palette,
    required this.protocol,
    required this.onTap,
  });

  final Palette palette;
  final Protocol protocol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final seconds = (protocol.totalMs / 1000).round();
    return Press(
      scale: 0.012,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(protocol.name, style: t.titleLarge),
                  const SizedBox(height: 2),
                  Text(protocol.blurb, style: t.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Text(
              seconds < 60 ? '${seconds}s' : '${(seconds / 60).round()} min',
              style: t.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
