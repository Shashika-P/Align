import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/clock.dart';
import '../core/haptics.dart';
import '../core/protocol_engine.dart';
import '../core/session.dart';
import '../core/settings.dart';
import '../core/theme.dart';
import '../grounding/breath_pacer.dart';
import '../grounding/tap_scorer.dart';
import '../handoff/intention.dart';
import '../lockout/lockout_service.dart';
import 'activation_view.dart';
import 'grounding_view.dart';
import 'handoff_view.dart';
import 'mood_view.dart';

/// Hosts the whole protocol. One ticker drives every phase, so the phases
/// cannot drift apart from each other.
class ProtocolScreen extends StatefulWidget {
  const ProtocolScreen({
    super.key,
    required this.clock,
    required this.settings,
    required this.lockout,
    required this.haptics,
    required this.onBlockStarted,
  });

  final Clock clock;
  final Settings settings;
  final LockoutService lockout;
  final Haptics haptics;
  final VoidCallback onBlockStarted;

  @override
  State<ProtocolScreen> createState() => _ProtocolScreenState();
}

class _ProtocolScreenState extends State<ProtocolScreen>
    with SingleTickerProviderStateMixin {
  late final ProtocolEngine _engine = ProtocolEngine(clock: widget.clock);
  late Ticker _ticker;

  BreathPacer? _pacer;
  TapScorer? _scorer;
  int _startSpan = 3;
  Phase _lastPhase = Phase.mood;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration _) {
    if (!mounted) return;
    final p = _engine.phase;
    if (p != _lastPhase) {
      if (_lastPhase == Phase.grounding) {
        // The only thing Phase 1's accuracy is ever used for.
        _startSpan = _scorer?.startingSpan() ?? 3;
      }
      _lastPhase = p;
    }
    // Phase 3 is not on a clock: once the prompt is up, the screen waits for
    // the person. Only grounding and activation are strictly timed.
    if (p == Phase.handoff || p == Phase.done) {
      if (_ticker.isActive) _ticker.stop();
      setState(() {});
      return;
    }
    setState(() {});
  }

  void _startProtocol(Mood mood) {
    setState(() {
      _engine.start(mood);
      _pacer = BreathPacer(mood);
      _scorer = TapScorer(_pacer!);
      _lastPhase = Phase.grounding;
    });
  }

  Future<void> _commit(Intention intention) async {
    await widget.lockout.begin(intention, widget.settings.blockMinutes);
    widget.onBlockStarted();
  }

  @override
  Widget build(BuildContext context) {
    final phase = _engine.phase;
    final palette = phase == Phase.mood
        ? Palette.neutral
        : Palette.of(_engine.mood);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: kFade,
          switchInCurve: kAlignCurve,
          switchOutCurve: kAlignCurve,
          child: _viewFor(phase, palette),
        ),
      ),
    );
  }

  Widget _viewFor(Phase phase, Palette palette) {
    switch (phase) {
      case Phase.mood:
        return MoodView(
          key: const ValueKey('mood'),
          palette: palette,
          settings: widget.settings,
          onChosen: _startProtocol,
        );
      case Phase.grounding:
        return GroundingView(
          key: const ValueKey('grounding'),
          palette: palette,
          pacer: _pacer!,
          scorer: _scorer!,
          haptics: _haptics,
          reduceMotion: _reduceMotion(context),
          elapsedMs: _engine.phaseElapsedMs,
          seam: _engine.seamOpacity,
        );
      case Phase.activation:
        return ActivationView(
          key: const ValueKey('activation'),
          palette: palette,
          mood: _engine.mood,
          startSpan: _startSpan,
          haptics: _haptics,
          phaseElapsedMs: () => _engine.phaseElapsedMs,
          seam: _engine.seamOpacity,
        );
      case Phase.handoff:
      case Phase.done:
        return HandoffView(
          key: const ValueKey('handoff'),
          palette: palette,
          blockMinutes: widget.settings.blockMinutes,
          onCommitted: _commit,
        );
    }
  }

  Haptics get _haptics => widget.haptics;

  bool _reduceMotion(BuildContext context) =>
      widget.settings.reduceMotion ||
      MediaQuery.maybeOf(context)?.disableAnimations == true;
}
