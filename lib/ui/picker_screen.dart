import 'package:flutter/material.dart';

import '../core/cue.dart';
import '../core/intent_router.dart';
import '../core/ledger.dart';
import '../core/motion.dart';
import '../core/protocol.dart';
import '../core/recents.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../handoff/intention.dart';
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
    required this.router,
    required this.onChosen,
  });

  final ProtocolRepository repository;
  final Recents recents;
  final Settings settings;
  final Ledger ledger;
  final DailyCue? cue;
  final int nowMs;
  final IntentRouter router;

  /// The protocol, and whatever the person typed on the way to choosing it.
  /// The text is carried whether or not it did the choosing.
  final void Function(Protocol, String target) onChosen;

  @override
  State<PickerScreen> createState() => _PickerScreenState();
}

class _PickerScreenState extends State<PickerScreen> {
  Track? _open;
  final _target = TextEditingController();
  RouteMatch? _match;

  String get _typed => _target.text.trim();

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  /// Re-routed on every keystroke, because a few hundred string comparisons
  /// against a bundled table is not work. The result appearing *while* they
  /// type is most of why this reads as intelligent rather than as a search box.
  ///
  /// Unconditionally `setState`, deliberately. An earlier version only rebuilt
  /// when the matched protocol changed, which is wrong twice: the first
  /// character typed leaves the match null and would never have shown the
  /// no-match line, and refining "cricket" to "indoor cricket" keeps the same
  /// protocol while changing the words quoted underneath it.
  void _reroute(String text) => setState(() => _match = widget.router.route(text));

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
                    builder: (_) => SettingsScreen(
                      settings: widget.settings,
                      // Both of these are optional on the constructor and were
                      // documented as "present when opened from the picker" —
                      // and then were not passed, which made clearing the
                      // Ledger and switching off the daily cue unreachable
                      // from anywhere in the app. An optional parameter that
                      // exactly one call site is supposed to supply is a
                      // parameter that will one day not be supplied.
                      ledger: widget.ledger,
                      cue: widget.cue,
                    ),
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
        _TargetField(
          controller: _target,
          palette: palette,
          match: _match,
          matchedProtocol:
              _match == null ? null : widget.repository.byId(_match!.protocolId),
          onChanged: _reroute,
          onStart: (p) => widget.onChosen(p, _typed),
        ),
        const SizedBox(height: 26),
        const Hairline(palette: palette),
        const SizedBox(height: 22),

        if (quick != null)
          _Row(
            palette: palette,
            title: quick.name,
            blurb: quick.blurb,
            trailing: _duration(quick.totalMs),
            emphasised: true,
            onTap: () => widget.onChosen(quick, _typed),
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
              onTap: () => widget.onChosen(p, _typed),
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
            onTap: () => widget.onChosen(p, _typed),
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

/// One field, and whatever it resolved to.
///
/// The design rule this obeys is that **the route is always visible and always
/// one tap from being overruled**. A router the person cannot see is a router
/// they cannot trust, and the first time it guesses wrong silently is the last
/// time they type into it. So the match is stated in plain words, the words
/// that caused it are quoted underneath, and the whole list is still sitting
/// below this field — untyped, this screen is exactly what it was before.
class _TargetField extends StatelessWidget {
  const _TargetField({
    required this.controller,
    required this.palette,
    required this.match,
    required this.matchedProtocol,
    required this.onChanged,
    required this.onStart,
  });

  final TextEditingController controller;
  final Palette palette;
  final RouteMatch? match;
  final Protocol? matchedProtocol;
  final ValueChanged<String> onChanged;
  final void Function(Protocol) onStart;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final typed = controller.text.trim();
    final found = matchedProtocol;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // This is the screen's headline now, not a field label. The picker
        // used to open with "What are you getting ready for?" and then ask
        // essentially the same question again twelve pixels lower; one of them
        // had to go, and the one attached to an input is the useful one.
        Text(S.targetLabel, style: t.displaySmall),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.card),
            color: palette.surface,
            border: Border.all(
              color: found != null
                  ? palette.accent.withValues(alpha: 0.4)
                  : palette.stroke,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            maxLength: Intention.maxLength,
            style: t.bodyLarge,
            cursorColor: palette.accent,
            decoration: InputDecoration(
              border: InputBorder.none,
              counterText: '',
              hintText: S.targetHint,
              hintStyle: t.bodyLarge?.copyWith(color: palette.textDim),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),

        if (typed.isNotEmpty) ...[
          const SizedBox(height: 14),
          if (found != null) ...[
            Text(
              S.fill(S.targetRouted, {'name': found.name}),
              style: t.bodyLarge,
            ),
            const SizedBox(height: 3),
            Text(
              S.fill(S.targetRoutedWhy, {'keyword': match!.keyword}),
              style: t.bodyMedium?.copyWith(color: palette.textDim),
            ),
            const SizedBox(height: 14),
            Press(
              primary: true,
              onTap: () => onStart(found),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.card),
                  color: palette.accent.withValues(alpha: 0.14),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Center(
                  child: Text(
                    S.targetGo,
                    style: t.titleLarge?.copyWith(color: palette.accent),
                  ),
                ),
              ),
            ),
          ] else
            // Not an apology and not an error. It says what will happen next,
            // which is that the list below does the choosing and the words are
            // kept either way.
            Text(
              S.targetUnknown,
              style: t.bodyMedium?.copyWith(color: palette.textDim),
            ),
        ],
      ],
    );
  }
}
