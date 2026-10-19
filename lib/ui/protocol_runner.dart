import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/haptics.dart';
import '../core/protocol.dart';
import '../core/recents.dart';
import '../core/session.dart';
import '../core/settings.dart';
import '../core/motion.dart';
import '../core/phase_guide.dart';
import '../core/staircase.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../drills/aim_hold.dart';
import '../drills/cyclic_sigh.dart';
import '../drills/go_no_go.dart';
import '../drills/multi_object.dart';
import '../drills/occlusion.dart';
import '../grounding/breath_pacer.dart';
import '../grounding/tap_scorer.dart';
import '../handoff/intention.dart';
import 'activation_view.dart';
import 'drills/aim_hold_view.dart';
import 'drills/cyclic_sigh_view.dart';
import 'drills/go_no_go_view.dart';
import 'drills/lights_out_view.dart';
import 'drills/mot_view.dart';
import 'drills/occlusion_view.dart';
import 'drills/pursuit_view.dart';
import 'drills/tempo_view.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import 'grounding_view.dart';
import 'plan_screen.dart';
import 'review_view.dart';

/// Runs any protocol.
///
/// One ticker drives every slot, so the slots cannot drift apart from each
/// other, and the same guarantee that used to apply to the three fixed phases
/// now applies to whatever the JSON declares: the timed portion runs exactly
/// as long as it says, and cannot be paused, skipped or extended.
///
/// The intention slot is the exception, as it always was — once the prompt is
/// up the screen waits for the person. Rushing someone who is typing their
/// plan would undo the plan.
class ProtocolRunner extends StatefulWidget {
  const ProtocolRunner({
    super.key,
    required this.protocol,
    required this.settings,
    required this.recents,
    required this.haptics,
    required this.mood,
    required this.onCommitted,
    required this.onSwitchToReset,
    required this.onLeave,
    this.target = '',
    this.open = false,
    this.reviewText = '',
    this.reviewWhen = '',
    this.reviewSpanDays = 0,
    this.onReviewed,
    this.spacedGap = false,
  });

  final Protocol protocol;
  final Settings settings;
  final Recents recents;
  final Haptics haptics;
  final Mood mood;
  final Future<void> Function(Intention) onCommitted;
  final VoidCallback onSwitchToReset;

  /// INV-5 says there is always a working exit. Until now the protocol itself
  /// did not have one — three minutes with no way out is a trap, however
  /// short.
  final VoidCallback onLeave;

  /// True when this protocol was last run two or more days ago.
  final bool spacedGap;

  /// What the person typed on the way in. Carried, not re-asked.
  final String target;

  /// This block will end when the work does. Changes what the hand-off asks.
  final bool open;

  /// A sentence from an earlier day that the schedule says is due, if any.
  final String reviewText;
  final String reviewWhen;
  final Future<void> Function(bool remembered)? onReviewed;

  /// Days between the reviewed sentence being written and today.
  final int reviewSpanDays;

  @override
  State<ProtocolRunner> createState() => _ProtocolRunnerState();
}

class _ProtocolRunnerState extends State<ProtocolRunner>
    with SingleTickerProviderStateMixin {
  final Stopwatch _clock = Stopwatch();
  late final Ticker _ticker;

  final PersonalMedian _reaction = PersonalMedian();
  final Map<String, Staircase> _staircases = {};
  BreathPacer? _pacer;
  TapScorer? _scorer;
  int _premature = 0;
  bool _resetOffered = false;

  /// The review step sits immediately before the plan, inside the warm-up.
  /// Null until answered; `_reviewDone` flips once, so the step is passed
  /// through rather than repeated.
  bool? _reviewAnswer;
  bool _reviewDone = false;
  bool _resetDismissed = false;

  @override
  void initState() {
    super.initState();
    _reaction.restore(widget.recents.reactionHistory());
    widget.haptics.enter();
    _clock.start();
    _ticker = createTicker((_) {
      if (!mounted) return;
      if (_isIntentionSlot) {
        if (_ticker.isActive) _ticker.stop();
      }
      setState(() {});
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _persist();
    super.dispose();
  }

  void _persist() {
    widget.recents.saveReactionHistory(_reaction.encode());
    for (final entry in _staircases.entries) {
      widget.recents.saveStaircase(entry.key, entry.value.toJson());
    }
  }

  /// Seconds skipped past. An offset rather than a mutable clock, so the
  /// protocol's own arithmetic — slot index, slot start, remaining — keeps
  /// working untouched.
  int _skipMs = 0;

  int get _elapsed => _clock.elapsedMilliseconds + _skipMs;

  /// Past this phase, now. Always available, because a phase somebody cannot
  /// leave is a phase they resent — and every one of them is short enough that
  /// skipping costs nothing worth protecting.
  void _skipPhase() {
    if (_isIntentionSlot) return;
    widget.haptics.settle();
    setState(() => _skipMs += _slotRemaining.clamp(0, _slot.ms));
  }

  int get _slotIndex =>
      widget.protocol.slotIndexAt(_elapsed) ?? widget.protocol.slots.length - 1;

  DrillSlot get _slot => widget.protocol.slots[_slotIndex];

  int get _slotElapsed => _elapsed - widget.protocol.slotStartMs(_slotIndex);

  int get _slotRemaining => _slot.ms - _slotElapsed;

  bool get _isIntentionSlot => _slot.drillId == DrillIds.intention;

  Palette get _palette => widget.protocol.track == Track.sport
      ? Palette.sport
      : Palette.of(widget.mood);

  /// How loud the room should be for the drill that is running. The breathing
  /// slots sit at zero; the reaction drills lift the background a little. It is
  /// not a mode change and nobody will point at it — it is the difference
  /// between a screen that has one temperature and a screen that has two.
  double get _energy => switch (_slot.drillId) {
    DrillIds.cyclicSigh => 0.0,
    DrillIds.breathPacer => 0.08,
    DrillIds.intention => 0.15,
    DrillIds.pursuitHead => 0.45,
    DrillIds.spanPath || DrillIds.multiObject || DrillIds.aimHold => 0.55,
    DrillIds.occlusion => 0.7,
    DrillIds.lightsOut || DrillIds.goNoGo => 0.95,
    _ => 0.35,
  };

  bool get _reduceMotion =>
      widget.settings.reduceMotion ||
      (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

  Staircase _staircase(String drillId, {required int min, required int max, required int start}) {
    return _staircases.putIfAbsent(drillId, () {
      final s = Staircase(min: min, max: max, start: start);
      s.restore(widget.recents.staircaseFor(drillId));
      return s;
    });
  }

  /// Two agreeing signals earn a door, never a diagnosis. The app does not say
  /// the person is stressed — it cannot know, and saying so would be both a
  /// health claim and a way to make them more so.
  bool get _shouldOfferReset {
    if (_resetDismissed || widget.protocol.isRestorative) return false;
    final signal = ResetSignal(
      breathJitterMs: _scorer?.jitter,
      reactionCv: _reaction.coefficientOfVariation,
      prematureCount: _premature,
    );
    return signal.shouldOfferReset;
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    if (_shouldOfferReset && !_resetOffered) _resetOffered = true;

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        energy: _energy,
        reduceMotion: _reduceMotion,
        child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: Motion.screen,
                switchInCurve: Motion.settle,
                switchOutCurve: Motion.exit,
                // Crossing over rather than out-then-in: the old slot is still
                // leaving while the new one arrives, which is what stops a
                // three-minute protocol feeling like five separate screens.
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.center,
                  children: [...previous, if (current != null) current],
                ),
                child: _viewForSlot(palette),
              ),
            ),
            // v7: the guidance band. Name, countdown, progress, reason, exit.
            //
            // Maister's two laws in one widget: uncertain waits feel longer
            // than known finite ones, and unexplained waits feel longer than
            // explained ones. This protocol used to show none of the four.
            if (!_isIntentionSlot)
              Positioned(
                top: 10,
                left: 24,
                right: 24,
                child: _Guidance(
                  guide: PhaseGuide.forDrill(_slot.drillId),
                  secondsLeft: (_slotRemaining / 1000).ceil(),
                  progress: _slot.ms <= 0
                      ? 0
                      : (_slotElapsed / _slot.ms).clamp(0.0, 1.0),
                  palette: palette,
                  onSkip: _skipPhase,
                ),
              ),

            // INV-5. Small, dim, always there, and it costs nothing to take.
            Positioned(
              bottom: 2,
              left: 4,
              child: Press(
                onTap: widget.onLeave,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Text(
                    S.leaveProtocol,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.textDim.withValues(alpha: 0.42),
                    ),
                  ),
                ),
              ),
            ),
            if (_resetOffered && !_isIntentionSlot)
              Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                child: Center(
                  child: TextButton(
                    onPressed: () {
                      setState(() => _resetDismissed = true);
                      widget.onSwitchToReset();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: palette.textDim,
                    ),
                    child: Text(
                      S.resetOffer,
                      style: Theme.of(context).textTheme.bodyMedium,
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

  Widget _viewForSlot(Palette palette) {
    final slot = _slot;
    final key = ValueKey('${widget.protocol.id}_$_slotIndex');

    switch (slot.drillId) {
      case DrillIds.breathPacer:
        _pacer ??= BreathPacer(
          slot.param<int>('exhaleMs', 6000) > slot.param<int>('inhaleMs', 4000)
              ? Mood.buzzing
              : Mood.foggy,
          windowMs: slot.ms,
        );
        _scorer ??= TapScorer(_pacer!);
        return GroundingView(
          key: key,
          palette: palette,
          pacer: _pacer!,
          scorer: _scorer!,
          haptics: widget.haptics,
          reduceMotion: _reduceMotion,
          elapsedMs: _slotElapsed,
          seam: _seam(slot),
        );

      case DrillIds.cyclicSigh:
        return CyclicSighView(
          key: key,
          palette: palette,
          haptics: widget.haptics,
          elapsedMs: _slotElapsed,
          reduceMotion: _reduceMotion,
        );

      case DrillIds.spanPath:
        final sc = _staircase(DrillIds.spanPath, min: 3, max: 4, start: 3);
        return ActivationView(
          key: key,
          palette: palette,
          mood: widget.mood,
          startSpan: _scorer?.startingSpan() ?? sc.level,
          haptics: widget.haptics,
          phaseElapsedMs: () => _slotElapsed,
          seam: _seam(slot),
          slotMs: slot.ms,
        );

      case DrillIds.lightsOut:
        return LightsOutView(
          key: key,
          palette: palette,
          haptics: widget.haptics,
          median: _reaction,
          remainingMs: () => _slotRemaining,
          onPremature: () => _premature++,
          trials: slot.param<int>('trials', 5),
        );

      case DrillIds.occlusion:
        final sc = _staircase(
          DrillIds.occlusion,
          min: OcclusionEngine.minLevel,
          max: OcclusionEngine.maxLevel,
          start: 2,
        );
        return OcclusionView(
          key: key,
          palette: palette,
          haptics: widget.haptics,
          staircase: sc,
          remainingMs: () => _slotRemaining,
          bounce: slot.param<bool>('bounce', true),
        );

      case DrillIds.goNoGo:
        final sc = _staircase(
          DrillIds.goNoGo,
          min: GoNoGoEngine.minLevel,
          max: GoNoGoEngine.maxLevel,
          start: 2,
        );
        return GoNoGoView(
          key: key,
          palette: palette,
          haptics: widget.haptics,
          staircase: sc,
          median: _reaction,
          remainingMs: () => _slotRemaining,
          feints: slot.param<bool>('feints', false),
        );

      case DrillIds.multiObject:
        final sc = _staircase(
          DrillIds.multiObject,
          min: MotEngine.minLevel,
          max: MotEngine.maxLevel,
          start: 2,
        );
        return MotView(
          key: key,
          palette: palette,
          haptics: widget.haptics,
          staircase: sc,
          remainingMs: () => _slotRemaining,
        );

      case DrillIds.tempoSync:
        return TempoView(
          key: key,
          palette: palette,
          haptics: widget.haptics,
          elapsedMs: _slotElapsed,
          durationMs: slot.ms,
          bpm: slot.param<int>('bpm', 120),
        );

      case DrillIds.aimHold:
        final sc = _staircase(
          DrillIds.aimHold,
          min: AimHoldEngine.minLevel,
          max: AimHoldEngine.maxLevel,
          start: 2,
        );
        return AimHoldView(
          key: key,
          palette: palette,
          haptics: widget.haptics,
          staircase: sc,
          remainingMs: () => _slotRemaining,
        );

      case DrillIds.pursuitHead:
        return PursuitView(
          key: key,
          palette: palette,
          elapsedMs: _slotElapsed,
          durationMs: slot.ms,
          preferGyro: slot.param<bool>('gyro', true),
        );

      case DrillIds.intention:
      default:
        // The review is the last beat of the warm-up, not a card on the plan.
        // On the study track, retrieving your own material *is* the activation
        // this phase exists for — same purpose, same thirty seconds, and in the
        // domain the next hour is actually in.
        if (widget.reviewText.isNotEmpty && !_reviewDone) {
          return ReviewView(
            key: const ValueKey('review'),
            palette: palette,
            text: widget.reviewText,
            when: widget.reviewWhen,
            spanDays: widget.reviewSpanDays,
            answered: _reviewAnswer,
            onAnswer: (remembered) async {
              if (_reviewAnswer != null) return;
              setState(() => _reviewAnswer = remembered);
              widget.haptics.tick();
              await widget.onReviewed?.call(remembered);
              // The answer holds on screen for a moment before the plan
              // arrives. A screen that vanishes the instant you touch it reads
              // as a mis-tap rather than as an answer.
              Timer(const Duration(milliseconds: 1400), () {
                if (mounted) setState(() => _reviewDone = true);
              });
            },
          );
        }
        return PlanScreen(
          key: key,
          palette: palette,
          blockMinutes: widget.settings.blockMinutes,
          showObstacle: widget.recents.showObstacleField,
          moveSet: widget.protocol.moveSet,
          spacedGap: widget.spacedGap,
          target: widget.target,
          open: widget.open,
          // A sentence that has gone is the best opening move there is, and
          // nothing else in the app knows what has actually been lost.
          presetMove: _reviewAnswer == false
              ? S.fill(S.reviewGoneMove, {'text': widget.reviewText})
              : null,
          onCommitted: (intention) async {
            _persist();
            widget.haptics.commit();
            await widget.recents.countSession();
            await widget.onCommitted(intention);
          },
        );
    }
  }

  /// Cross-fade at each slot seam, so nothing ever cuts.
  double _seam(DrillSlot slot) {
    const seam = 800;
    if (_slotElapsed < seam) return _slotElapsed / seam;
    final left = slot.ms - _slotElapsed;
    if (left < seam) return (left / seam).clamp(0.0, 1.0);
    return 1;
  }
}

/// The band at the top of every warm-up phase.
///
/// Four pieces of information the protocol never gave anybody:
///
/// * **What this is** — one word, so a spatial task stops reading as a puzzle
///   the app declined to explain.
/// * **How long is left** — Nielsen's threshold is ten seconds; past that,
///   attention is lost without a time estimate, and these phases run twenty to
///   forty.
/// * **How far through** — a determinate bar. Myers (1985) found 86% of people
///   preferred a percent-done indicator even when it shortened nothing. They
///   were not asking for speed, they were asking to know.
/// * **Why** — one sentence. Unexplained waits feel longer than explained ones,
///   and an explained instruction is one somebody will actually follow.
///
/// And a way past it, at the same size as everything else here.
class _Guidance extends StatelessWidget {
  const _Guidance({
    required this.guide,
    required this.secondsLeft,
    required this.progress,
    required this.palette,
    required this.onSkip,
  });

  final PhaseGuide? guide;
  final int secondsLeft;
  final double progress;
  final Palette palette;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final g = guide;
    if (g == null) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(g.label, style: t.labelSmall),
            Text(
              S.fill(S.phaseSeconds, {'s': '${secondsLeft < 0 ? 0 : secondsLeft}'}),
              style: t.labelSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Determinate, never indeterminate. A bar that does not say where it is
        // tells somebody only that they are waiting, which they knew.
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 2,
            backgroundColor: palette.stroke.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(
              palette.accent.withValues(alpha: 0.55),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                g.why,
                style: t.bodyMedium?.copyWith(
                  color: palette.textDim.withValues(alpha: 0.75),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Press(
              onTap: onSkip,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                child: Text(
                  S.phaseSkip,
                  style: t.bodyMedium?.copyWith(color: palette.textDim),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
