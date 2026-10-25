import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/reentry.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The re-entry card (FR-OPN-01, FR-OPN-02): the last closing sentence with
/// its age, and the plan just confirmed. It asks for nothing, claims nothing
/// and ends by itself after ten seconds; skip is one tap.
///
/// A [Ticker] wakes the screen once a second to redraw the progress line and
/// ask the controller whether the clock has reached the end, as the block
/// screen does. The answer is timestamp arithmetic, never a count of wake-ups.
class ReentryScreen extends StatefulWidget {
  const ReentryScreen({
    super.key,
    required this.controller,
    required this.card,
    required this.planText,
    required this.reduceMotion,
  });

  final SessionController controller;
  final ReentryCard card;
  final String planText;
  final bool reduceMotion;

  @override
  State<ReentryScreen> createState() => _ReentryScreenState();
}

class _ReentryScreenState extends State<ReentryScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  int _lastSecond = -1;
  double _filled = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (elapsed.inSeconds == _lastSecond) return;
      _lastSecond = elapsed.inSeconds;
      final timer = widget.controller.cardTimer;
      if (timer != null) {
        setState(
          () => _filled = timer.fraction(widget.controller.nowMillis()),
        );
      }
      widget.controller.checkCard();
    })
      ..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  String _age(int days) => switch (days) {
        0 => Copy.reentryWroteToday.text,
        1 => Copy.reentryWroteYesterday.text,
        _ => Copy.reentryWroteDays.text.replaceFirst('{days}', '$days'),
      };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    final days = widget.card.daysSince(widget.controller.nowMillis());
    return SessionFrame(
      reduceMotion: widget.reduceMotion,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpecControl(
              id: 'reentry.exit',
              child: TextLink(
                label: Copy.reentryBack.text,
                onTap: () => widget.controller.exit(),
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: _filled,
              minHeight: 2,
              color: p.accent.withValues(alpha: 0.5),
              backgroundColor: p.stroke,
            ),
            const Spacer(),
            Text(
              Copy.reentryTitle.text,
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 10),
            Text(widget.card.sentence, style: t.titleLarge),
            const SizedBox(height: 6),
            Text(
              _age(days),
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 32),
            Text(
              Copy.planTitle.text,
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 10),
            Text(widget.planText, style: t.titleLarge),
            const Spacer(),
            Text(
              Copy.reentryTiming.text,
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SpecControl(
                    id: 'reentry.skip',
                    child: TextLink(
                      label: Copy.reentrySkip.text,
                      onTap: () => widget.controller.skipReentry(),
                    ),
                  ),
                  SpecControl(
                    id: 'reentry.breathe',
                    child: TextLink(
                      label: Copy.reentryBreathe.text,
                      onTap: () => widget.controller.openBreathing(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
