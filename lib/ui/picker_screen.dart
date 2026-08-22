import 'package:flutter/material.dart';

import '../core/protocol.dart';
import '../core/recents.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'settings_screen.dart';

/// The picker, without becoming a menu.
///
/// UX rule 1 still stands: a menu is a decision, and decisions are the thing
/// being removed. So the default path has none — a cold open goes straight
/// into the protocol you used last, behind a card you can tap once to change.
/// Do the same thing every day and you never see this screen.
///
/// When you do see it: Quick ready first, then what you actually use, then the
/// two tracks. Never an alphabetical list of twenty things.
class PickerScreen extends StatelessWidget {
  const PickerScreen({
    super.key,
    required this.repository,
    required this.recents,
    required this.settings,
    required this.nowMs,
    required this.onChosen,
  });

  final ProtocolRepository repository;
  final Recents recents;
  final Settings settings;
  final int nowMs;
  final void Function(Protocol) onChosen;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final palette = Palette.neutral;
    final quick = repository.forTrack(Track.quick);
    final used = recents
        .mostUsed()
        .map(repository.byId)
        .whereType<Protocol>()
        .where((p) => p.track != Track.quick)
        .toList();
    final lastPlan = recents.lastPlanIfFresh(nowMs);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 40),
              children: [
                if (lastPlan != null) ...[
                  Text(
                    S.fill(S.continuityLast, {'plan': lastPlan}),
                    style: t.bodyMedium?.copyWith(
                      color: palette.textDim.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                Text(S.pickerFirstRun, style: t.displaySmall),
                const SizedBox(height: 28),

                _Header(S.pickerQuick, palette),
                for (final p in quick)
                  _Row(palette: palette, protocol: p, onTap: onChosen,
                      emphasised: p.id == 'quick_ready'),

                if (used.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  _Header(S.pickerRecent, palette),
                  for (final p in used)
                    _Row(palette: palette, protocol: p, onTap: onChosen),
                ],

                const SizedBox(height: 26),
                _Header(S.pickerStudy, palette),
                for (final p in repository.forTrack(Track.study))
                  _Row(palette: palette, protocol: p, onTap: onChosen),

                const SizedBox(height: 26),
                _Header(S.pickerSport, palette),
                for (final p in repository.forTrack(Track.sport))
                  _Row(palette: palette, protocol: p, onTap: onChosen),
              ],
            ),
            Positioned(
              top: 4,
              right: 4,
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
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label, this.palette);
  final String label;
  final Palette palette;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      label,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: palette.textDim.withValues(alpha: 0.6),
        letterSpacing: 1.4,
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.palette,
    required this.protocol,
    required this.onTap,
    this.emphasised = false,
  });

  final Palette palette;
  final Protocol protocol;
  final void Function(Protocol) onTap;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final seconds = (protocol.totalMs / 1000).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => onTap(protocol),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: emphasised
                  ? palette.accent.withValues(alpha: 0.45)
                  : palette.grid,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(protocol.name, style: t.titleLarge)),
                  Text(
                    _duration(seconds),
                    style: t.bodyMedium?.copyWith(
                      color: palette.textDim.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
              if (protocol.blurb.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(protocol.blurb, style: t.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _duration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return s == 0 ? '${m}m' : '${m}m ${s}s';
  }
}

/// The 1.5-second card that stands between a cold open and the protocol you
/// used last. One tap changes it; doing nothing starts it.
class ResumeCard extends StatelessWidget {
  const ResumeCard({
    super.key,
    required this.protocol,
    required this.onChange,
  });

  final Protocol protocol;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Palette.neutral.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.fill(S.resumeStarting, {'name': protocol.name}),
                style: t.displaySmall,
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: onChange,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: Palette.neutral.textDim,
                ),
                child: Text(S.pickerChange, style: t.bodyMedium),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
