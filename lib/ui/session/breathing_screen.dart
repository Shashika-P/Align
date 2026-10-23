import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/breath_pacer.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The optional breathing offer (FR-OPN-05): a slow pace to follow, one line of
/// instruction and a way back. Nothing is asked of the person and nothing is
/// measured; it runs until they go back.
///
/// The ticker only redraws. Its elapsed time is the animation's own clock, not
/// a reading of the app's [Clock], and nothing is decided from it.
class BreathingScreen extends StatefulWidget {
  const BreathingScreen({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with SingleTickerProviderStateMixin {
  static const BreathPacer _pacer = BreathPacer();
  late final Ticker _ticker;
  final ValueNotifier<int> _elapsedMs = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _ticker =
        createTicker((elapsed) {
      _elapsedMs.value = elapsed.inMilliseconds;
      widget.controller.checkBreath();
    })
      ..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _elapsedMs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    return SessionFrame(
      reduceMotion: widget.reduceMotion,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Copy.breathingInstruction.text,
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: _elapsedMs,
                builder: (context, ms, _) => Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _BreathPainter(
                          // Reduced motion keeps the circle still; the words
                          // alone carry the pace.
                          value: widget.reduceMotion ? 0.6 : _pacer.valueAt(ms),
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, 0.52),
                      child: Text(
                        _pacer.isInhaling(ms)
                            ? Copy.breathingIn.text
                            : Copy.breathingOut.text,
                        style: t.titleLarge?.copyWith(color: p.textDim),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: SpecControl(
                id: 'breathing.exit',
                child: TextLink(
                  label: Copy.breathingBack.text,
                  onTap: () => widget.controller.exit(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreathPainter extends CustomPainter {
  const _BreathPainter({required this.value});

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    const p = Palette.neutral;
    final center = Offset(size.width / 2, size.height * 0.40);
    final maxR = (size.shortestSide) * 0.29;
    final r = maxR * (0.44 + 0.56 * value);
    canvas.drawCircle(
      center,
      r,
      Paint()..color = p.accentDim.withValues(alpha: 0.34 + 0.34 * value),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = p.accent.withValues(alpha: 0.45 + 0.45 * value),
    );
  }

  @override
  bool shouldRepaint(covariant _BreathPainter old) => old.value != value;
}
