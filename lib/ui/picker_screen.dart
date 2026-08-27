import 'package:flutter/material.dart';

import '../core/cue.dart';
import '../core/ledger.dart';
import '../core/motion.dart';
import '../core/protocol.dart';
import '../core/recents.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import 'ledger_screen.dart';
import 'settings_screen.dart';

/// The picker, without becoming a menu.
///
/// UX rule 1 still stands: a menu is a decision, and decisions are the thing
/// being removed. So the default path has none — a cold open goes straight into
/// the protocol you used last, behind a card you can tap once to change. Do the
/// same thing every day and you never see this screen.
///
/// When you do see it, it is **two levels deep at most**. The first level is
/// three things: what you were doing, quick ready, and the two tracks. A single
/// scroll of twenty-two rows was the exact menu this rule exists to prevent —
/// it shipped in v2 and it was wrong.
class PickerScreen extends StatefulWidget {
  const PickerScreen({
    super.key,
    required this.repository,
    required this.recents,
    required this.settings,
    required this.ledger,
    this.cue,
    required this.nowMs,
    required this.onChosen,
  });

  final ProtocolRepository repository;
  final Recents recents;
  final Settings settings;
  final Ledger ledger;
  final DailyCue? cue;
  final int nowMs;
  final void Function(Protocol) onChosen;

  @override
  State<PickerScreen> createState() => _PickerScreenState();
}

class _PickerScreenState extends State<PickerScreen> {
  Track? _open;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.neutral;
    final reduce = widget.settings.reduceMotion ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        reduceMotion: reduce,
        child: SafeArea(
        child: Stack(
          children: [
            AnimatedSwitcher(
              duration: Motion.screen,
              switchInCurve: Motion.settle,
              switchOutCurve: Motion.exit,
              child: _open == null
                  ? _topLevel(context, palette)
                  : _trackLevel(context, palette, _open!),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: Icon(
                  Icons.circle_outlined,
                  size: 15,
                  color: palette.stroke,
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsScreen(settings: widget.settings),
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }

  Widget _topLevel(BuildContext context, Palette palette) {
    final t = Theme.of(context).textTheme;
    final quick = widget.repository.byId('quick_ready');
    final used = widget.recents
        .mostUsed(limit: 2)
        .map(widget.repository.byId)
        .whereType<Protocol>()
        .toList();

    // Two possible continuity lines, and the retrieval one wins when it
    // exists: what a person produced last time is worth more to them than what
    // they intended to do.
    final recall = widget.recents.lastRecallIfFresh(widget.nowMs);
    final plan = widget.recents.lastPlanIfFresh(widget.nowMs);

    return ListView(
      key: const ValueKey('top'),
      padding: const EdgeInsets.fromLTRB(28, 34, 28, 40),
      children: [
        if (recall != null)
          _Continuity(S.fill(S.continuityRecall, {'recall': '“$recall”'}), palette)
        else if (plan != null)
          _Continuity(S.fill(S.continuityLast, {'plan': plan}), palette),
        Text(S.pickerFirstRun, style: t.displaySmall),
        const SizedBox(height: 26),

        if (quick != null)
          _Row(
            palette: palette,
            title: quick.name,
            blurb: quick.blurb,
            trailing: _duration(quick.totalMs),
            emphasised: true,
            onTap: () => widget.onChosen(quick),
          ),

        if (used.isNotEmpty) ...[
          const SizedBox(height: 22),
          _Header(S.pickerRecent, palette),
          for (final p in used)
            _Row(
              palette: palette,
              title: p.name,
              blurb: p.blurb,
              trailing: _duration(p.totalMs),
              onTap: () => widget.onChosen(p),
            ),
        ],

        const SizedBox(height: 22),
        _Row(
          palette: palette,
          title: S.pickerStudy,
          blurb: S.pickerStudyBlurb,
          trailing: '${widget.repository.forTrack(Track.study).length}',
          onTap: () => setState(() => _open = Track.study),
        ),
        _Row(
          palette: palette,
          title: S.pickerSport,
          blurb: S.pickerSportBlurb,
          trailing: '${widget.repository.forTrack(Track.sport).length}',
          onTap: () => setState(() => _open = Track.sport),
        ),

        if (!widget.ledger.isEmpty) ...[
          const SizedBox(height: 30),
          Hairline(palette: palette),
          const SizedBox(height: 18),
          Press(
            scale: 0.012,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LedgerScreen(
                  ledger: widget.ledger,
                  nowMs: widget.nowMs,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.ledgerOpen, style: t.bodyMedium),
                  Text('${widget.ledger.blocks}', style: t.labelSmall),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _trackLevel(BuildContext context, Palette palette, Track track) {
    final t = Theme.of(context).textTheme;
    final items = [
      ...widget.repository.forTrack(track),
      // The two quiet ones live at the bottom of the study list, where someone
      // who needs them will find them without having to be told they might.
      if (track == Track.study)
        ...widget.repository
            .forTrack(Track.quick)
            .where((p) => p.id != 'quick_ready'),
    ];

    return ListView(
      key: ValueKey('track_${track.name}'),
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 40),
      children: [
        TextButton(
          onPressed: () => setState(() => _open = null),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
            foregroundColor: palette.textDim,
          ),
          child: Text(S.pickerBack, style: t.bodyMedium),
        ),
        const SizedBox(height: 12),
        Text(
          track == Track.study ? S.pickerStudy : S.pickerSport,
          style: t.displaySmall,
        ),
        const SizedBox(height: 22),
        for (final p in items)
          _Row(
            palette: palette,
            title: p.name,
            blurb: p.blurb,
            trailing: _duration(p.totalMs),
            onTap: () => widget.onChosen(p),
          ),
      ],
    );
  }

  static String _duration(int totalMs) {
    final seconds = (totalMs / 1000).round();
    if (seconds < 60) return '${seconds}s';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return s == 0 ? '${m}m' : '${m}m ${s}s';
  }
}

class _Continuity extends StatelessWidget {
  const _Continuity(this.text, this.palette);
  final String text;
  final Palette palette;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: palette.textDim.withValues(alpha: 0.7),
      ),
    ),
  );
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
    required this.title,
    required this.blurb,
    required this.trailing,
    required this.onTap,
    this.emphasised = false,
  });

  final Palette palette;
  final String title;
  final String blurb;
  final String trailing;
  final VoidCallback onTap;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Press(
        scale: 0.02,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.card),
            color: emphasised
                ? palette.accent.withValues(alpha: 0.06)
                : palette.surface.withValues(alpha: 0.45),
            border: Border.all(
              color: emphasised
                  ? palette.accent.withValues(alpha: 0.42)
                  : palette.stroke,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(title, style: t.titleLarge)),
                  Text(
                    trailing,
                    style: t.bodyMedium?.copyWith(
                      color: palette.textDim.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
              if (blurb.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(blurb, style: t.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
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
      body: Atmosphere(
        palette: Palette.neutral,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Arrive(
                  child: Text(
                    S.fill(S.resumeStarting, {'name': protocol.name}),
                    style: t.displaySmall,
                  ),
                ),
                const SizedBox(height: 20),
                Arrive(
                  delay: const Duration(milliseconds: 220),
                  child: Press(
                    onTap: onChange,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(S.pickerChange, style: t.bodyMedium),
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
