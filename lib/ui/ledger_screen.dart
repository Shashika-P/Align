import 'package:flutter/material.dart';

import 'package:flutter/rendering.dart';

import '../core/ledger.dart';
import '../core/motion.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import 'ledger_export.dart';

/// Everything you were able to say at the end of a block, newest first.
///
/// Read `lib/core/ledger.dart` before changing anything here. The short version:
/// this is Duolingo's investment mechanic pointed at output instead of
/// attendance. There is no streak, no chart, no average and no goal, and the
/// moment one of those appears this screen has become the thing it exists to
/// replace.
class LedgerScreen extends StatelessWidget {
  const LedgerScreen({
    super.key,
    required this.ledger,
    required this.nowMs,
  });

  final Ledger ledger;
  final int nowMs;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const palette = Palette.neutral;
    final entries = ledger.entries();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        reduceMotion: reduce,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Press(
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Text(S.pickerBack, style: t.bodyMedium),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 12, 28, 22),
                child: Arrive(
                  reduceMotion: reduce,
                  child: Text(S.ledgerTitle, style: t.displaySmall),
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Text(S.ledgerEmpty, style: t.bodyLarge),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
                        itemCount: entries.length,
                        itemBuilder: (context, i) => Arrive(
                          delay: Motion.stagger(i),
                          reduceMotion: reduce,
                          child: _Entry(
                            entry: entries[i],
                            nowMs: nowMs,
                            palette: palette,
                          ),
                        ),
                      ),
              ),
              if (ledger.blocks > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Hairline(palette: palette),
                      const SizedBox(height: 14),
                      if (entries.isNotEmpty) ...[
                        Press(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LedgerPreview(
                                ledger: ledger,
                                nowMs: nowMs,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Text(
                              S.exportShare,
                              style: t.bodyLarge?.copyWith(
                                color: palette.accent,
                              ),
                            ),
                          ),
                        ),
                      ],
                      // The only two numbers in the app, in the smallest type
                      // on the screen, at the bottom, where a number belongs
                      // when it is a fact rather than a target.
                      Text(
                        S.fill(S.ledgerTally, {
                          'blocks': '${ledger.blocks}',
                          'time': _time(ledger.minutes),
                        }),
                        style: t.labelSmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _time(int minutes) {
    if (minutes < 90) return '$minutes minutes';
    final h = minutes ~/ 60;
    return h < 48 ? '$h hours' : '${h ~/ 24} days of it';
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.nowMs,
    required this.palette,
  });

  final LedgerEntry entry;
  final int nowMs;
  final Palette palette;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final held = entry.heldDays;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_when(entry.atMs, nowMs), style: t.labelSmall),
          const SizedBox(height: 7),
          // Their words, in the same size the app uses for its own headlines.
          // Nothing about the typography says these are a log.
          Text(entry.text, style: t.titleLarge),

          // The record: how long this one has survived. Per entry, never
          // aggregated — there is no total, no average and no longest anywhere
          // on this screen. An aggregate is a number to optimise, and a number
          // to optimise is the thing the Ledger was built to avoid.
          if (held != null) ...[
            const SizedBox(height: 6),
            Text(
              S.fill(S.ledgerHeld, {'days': '$held'}),
              style: t.bodyMedium?.copyWith(
                color: palette.accent.withValues(alpha: 0.75),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _when(int atMs, int nowMs) => ledgerWhen(atMs, nowMs);
}


/// What the share sheet will actually send, at the size it will send it.
///
/// A preview rather than a silent capture, because an export that leaves the
/// phone without the person having seen it is a small betrayal — and because
/// they will want to check which six sentences made the cut.
class LedgerPreview extends StatefulWidget {
  const LedgerPreview({super.key, required this.ledger, required this.nowMs});

  final Ledger ledger;
  final int nowMs;

  @override
  State<LedgerPreview> createState() => _LedgerPreviewState();
}

class _LedgerPreviewState extends State<LedgerPreview> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    await LedgerExport.share(
      boundaryKey: _cardKey,
      entryCount: widget.ledger.entries().length,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const palette = Palette.neutral;

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Press(
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      child: Text(S.pickerBack, style: t.bodyMedium),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _cardKey,
                      child: LedgerCard(
                        entries: widget.ledger.entries(),
                        blocks: widget.ledger.blocks,
                        minutes: widget.ledger.minutes,
                        nowMs: widget.nowMs,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 16, 28, 28),
                child: Press(
                  enabled: !_busy,
                  onTap: _share,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Radii.card),
                      color: palette.accent.withValues(alpha: 0.12),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        S.exportShare,
                        style: t.titleLarge?.copyWith(color: palette.accent),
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
}
