import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The locked block (FR-BLK-01, FR-BLK-02, FR-BLK-05): the plain statement of
/// the lock's limits (PS-04), a way to finish and a way out.
///
/// A [Ticker] wakes the screen once a second and asks the controller whether
/// the clock has reached the end. The ticker only prompts the question; the
/// answer is timestamp arithmetic, so a late or skipped wake-up changes nothing
/// but how soon the block is noticed to be over. No number is shown, only a
/// thin line that fills.
class BlockScreen extends StatefulWidget {
  const BlockScreen({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  State<BlockScreen> createState() => _BlockScreenState();
}

class _BlockScreenState extends State<BlockScreen>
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
      final timer = widget.controller.blockTimer;
      if (timer != null) {
        final whole = timer.endMs - timer.startMs;
        final left = timer.remainingMs(widget.controller.nowMillis());
        setState(() => _filled = whole == 0 ? 1 : 1 - left / whole);
      }
      widget.controller.checkBlock();
    })
      ..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    return SessionFrame(
      reduceMotion: widget.reduceMotion,
      black: true,
      energy: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            LinearProgressIndicator(
              value: _filled,
              minHeight: 2,
              color: p.accent.withValues(alpha: 0.5),
              backgroundColor: p.stroke,
            ),
            const Spacer(),
            Text(
              Copy.blockStatement.text,
              style: t.bodyLarge?.copyWith(color: p.textDim),
            ),
            const Spacer(),
            SpecControl(
              id: 'block.finish',
              child: PrimaryButton(
                label: Copy.blockFinish.text,
                onTap: () => widget.controller.finishBlock(),
              ),
            ),
            const SizedBox(height: 10),
            SpecControl(
              id: 'block.exit',
              child: TextLink(
                label: Copy.blockExit.text,
                onTap: () => widget.controller.exit(),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
