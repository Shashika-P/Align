import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../core/haptics.dart';
import '../core/session.dart';
import '../core/first_moves.dart';
import '../core/session_plan.dart';
import '../core/session_shape.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../grounding/breath_pacer.dart';
import '../lockout/lockout_service.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import 'grounding_view.dart' show BreathPainter;

enum _Reentry { quiet, offered, breathing, sentence }

/// The black screen.
///
/// Align does not block other apps and never claims to. What it does is remove
/// itself: for the length of the block there is no round to play, no menu, no
/// settings. The one app you can open right now is the one that will not help.
///
/// INV-5: the exit is always here, in plain words, with no guilt copy. An app
/// that traps its user is hostile, and a trap gets uninstalled the first time
/// real life happens.
///
/// **The re-entry.** Studying fails at minute eighteen, not minute zero — and
/// the moment someone picks up the phone mid-block and opens *this* app rather
/// than a feed is the highest-intent moment in the whole product. Spending it
/// on a countdown wastes it. So one thing is offered, twice per block at most:
/// twenty seconds of breathing, then their own sentence read back, then
/// straight back to black. No new content, no decision, nothing to consume.
/// Re-reading one's own concrete plan is the documented route to clearing
/// attention residue, and it is the only engagement this app can honestly want.
class LockoutScreen extends StatefulWidget {
  const LockoutScreen({
    super.key,
    required this.lockout,
    required this.settings,
    required this.haptics,
    required this.onEnded,
    this.moveSet = MoveSets.recall,
  });

  final LockoutService lockout;
  final Settings settings;

  /// Which method this block is running. Declared per protocol, and carried
  /// into the block so the instruction on screen matches the one agreed at the
  /// door.
  final String moveSet;
  final Haptics haptics;
  final VoidCallback onEnded;

  @override
  State<LockoutScreen> createState() => _LockoutScreenState();
}

class _LockoutScreenState extends State<LockoutScreen>
    with SingleTickerProviderStateMixin {
  static const _focusChannel = MethodChannel('align/focus');

  /// Two breath cycles at six a minute.
  static const int _breatheMs = 20000;
  static const int _sentenceMs = 4500;
  static const int _maxReentries = 2;

  final BreathPacer _pacer = BreathPacer(Mood.buzzing, windowMs: _breatheMs);
  final Stopwatch _reentryClock = Stopwatch();
  final List<Timer> _timers = [];
  Ticker? _ticker;
  Timer? _tick;

  bool _justArrived = true;
  _Reentry _reentry = _Reentry.quiet;
  int _reentriesUsed = 0;

  late final bool _open = widget.lockout.isOpen;

  /// An open block has no segments to divide, so it gets an even pulse
  /// instead — one every sixteen minutes, silent, for as long as it runs.
  ///
  /// This is the part that serves the person the mode was built for. Losing
  /// track of elapsed time is the documented cost of working without a clock,
  /// and a regular external mark is the cheapest correction there is: it says
  /// *time is passing* without saying *time is running out*.
  static const int _openMarkMs = 16 * 60 * 1000;

  late final SessionShape _shape =
      SessionShape.forMinutes(widget.lockout.blockMinutes);

  /// The method the person agreed to at the door, so a glance mid-block says
  /// what to be *doing* rather than only how long is left.
  ///
  /// This is the whole of "no user guidance": a timer tells somebody the hour
  /// is passing, which they can feel. An instruction tells them what to do with
  /// it, which is the thing they came for.
  late final SessionPlan _plan = SessionPlan.forSet(
    widget.moveSet,
    _shape.segments.first.minutes,
  );

  PlanStep? get _step =>
      _plan.stepAt((widget.lockout.elapsedMs() / 60000).floor());
  int _lastSegment = -1;
  bool _breakDismissed = false;

  @override
  void initState() {
    super.initState();
    // The headline holds for six seconds, then the screen settles into the
    // quiet countdown. Nothing else ever happens here on its own.
    _after(6000, () => setState(() => _justArrived = false));
    _lastSegment = _currentSegmentOrdinal();
    // Every five seconds rather than twenty: a segment mark that lands a
    // quarter of a minute late is not a mark, it is a rumour.
    _tick = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      if (!widget.lockout.isLocked) {
        _tick?.cancel();
        widget.onEnded();
        return;
      }
      _checkSegmentBoundary();
      if (_reentry == _Reentry.quiet) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _ticker?.dispose();
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  void _after(int ms, VoidCallback fn) {
    final t = Timer(Duration(milliseconds: ms), () {
      if (mounted) fn();
    });
    _timers.add(t);
  }

  int _currentSegmentOrdinal() {
    // An open block has no shape to be at a position in, so the ordinal is
    // simply how many sixteen-minute marks have gone by. Same mechanism, same
    // single silent pulse, no end to count towards.
    if (_open) return widget.lockout.elapsedMs() ~/ _openMarkMs;
    final seg = _shape.segmentAt(widget.lockout.elapsedMs());
    if (seg == null) return -1;
    return _shape.segments.indexOf(seg);
  }

  /// One silent pulse when a segment ends. No screen, no sound, nothing to
  /// read — the whole point of a proximal mark is that it costs nothing to
  /// receive while you are working.
  void _checkSegmentBoundary() {
    final now = _currentSegmentOrdinal();
    if (now == _lastSegment || now < 0) return;
    _lastSegment = now;
    _breakDismissed = false;
    widget.haptics.tick();
    setState(() {});
  }

  void _onScreenTap() {
    if (_reentry != _Reentry.quiet) return;
    if (_reentriesUsed >= _maxReentries) return;
    setState(() => _reentry = _Reentry.offered);
    // The offer does not linger. If it is not wanted, the screen goes back to
    // being nothing, which is its job.
    _after(5000, () {
      if (_reentry == _Reentry.offered) {
        setState(() => _reentry = _Reentry.quiet);
      }
    });
  }

  void _startReentry() {
    _reentriesUsed++;
    _reentryClock
      ..reset()
      ..start();
    setState(() => _reentry = _Reentry.breathing);
    _ticker ??= createTicker((_) {
      if (mounted && _reentry == _Reentry.breathing) setState(() {});
    });
    _ticker!.start();

    _after(_breatheMs, () {
      _ticker?.stop();
      setState(() => _reentry = _Reentry.sentence);
    });
    _after(_breatheMs + _sentenceMs, () {
      setState(() => _reentry = _Reentry.quiet);
    });
  }

  Future<void> _openFocusSettings() async {
    // Optional handoff to the OS: the actual silencing is done by the system,
    // with the user's own consent, where it belongs. Align asks for no
    // permissions of its own.
    try {
      await _focusChannel.invokeMethod<void>('openDoNotDisturb');
    } on PlatformException {
      // Not available on this device. Nothing to say about it.
    } on MissingPluginException {
      // Platform side not wired up. Same.
    }
  }

  Future<void> _endEarly() async {
    await widget.lockout.endEarly();
    widget.onEnded();
  }

  /// The work is finished. Not the same event as abandoning it: this one earns
  /// the closing question, and the block is recorded at what it actually took.
  Future<void> _finishOpen() async {
    widget.haptics.close();
    await widget.lockout.finishNow();
    widget.onEnded();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final left = widget.lockout.remaining();
    final minutes = (left.inSeconds / 60).ceil();

    return Scaffold(
      backgroundColor: Colors.black,
      // The block screen is the one place that stays nearly black: a person
      // glancing at their phone mid-study should find nothing here worth
      // looking at for a second time.
      body: Atmosphere(
        palette: Palette.neutral,
        energy: _reentry == _Reentry.breathing ? 0.35 : 0.0,
        reduceMotion: widget.settings.reduceMotion,
        child: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onScreenTap,
          child: _reentry == _Reentry.breathing
              ? _breathing(t)
              : _reentry == _Reentry.sentence
                  ? _sentence(t)
                  : (_activeBreak != null && !_breakDismissed)
                      ? _breakCard(t, _activeBreak!)
                      : _open
                          ? _openQuiet(t)
                          : _quiet(t, minutes),
        ),
        ),
      ),
    );
  }

  Segment? get _activeBreak {
    if (_open) return null;
    final seg = _shape.segmentAt(widget.lockout.elapsedMs());
    return (seg != null && seg.isBreak) ? seg : null;
  }

  /// Only blocks of fifty minutes or more have one of these, and even then it
  /// is offered rather than imposed. Short breaks are well evidenced for how
  /// people *feel* — vigor and fatigue both moved — but the performance effect
  /// on cognitive tasks came out slightly negative, so a break here is long
  /// enough to be a break or it does not appear at all.
  Widget _breakCard(TextTheme t, Segment seg) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.blockBreakTitle, style: t.displaySmall),
          const SizedBox(height: 10),
          Text(
            S.fill(S.blockBreakBody, {'minutes': '${seg.minutes}'}),
            style: t.bodyLarge?.copyWith(color: Palette.neutral.textDim),
          ),
          const SizedBox(height: 30),
          Press(
            onTap: () => setState(() => _breakDismissed = true),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(S.blockBreakSkip, style: t.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }

  Widget _breathing(TextTheme t) {
    final ms = _reentryClock.elapsedMilliseconds;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: BreathPainter(
              value: _pacer.valueAt(ms),
              palette: Palette.buzzing,
              reduceMotion: widget.settings.reduceMotion,
              ripples: const [],
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.78),
          child: Text(S.reentryBreathe, style: t.bodyMedium),
        ),
      ],
    );
  }

  Widget _sentence(TextTheme t) {
    final held = widget.lockout.heldIntention();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Their own words, nothing added.
          Text(held.sentence, style: t.displaySmall),
          if (held.hasObstacle) ...[
            const SizedBox(height: 20),
            Text(
              held.obstacleSentence,
              style: t.bodyLarge?.copyWith(color: Palette.neutral.textDim),
            ),
          ],
          const SizedBox(height: 26),
          Text(
            S.reentryBack,
            style: t.bodyMedium?.copyWith(color: const Color(0xFF5A6169)),
          ),
        ],
      ),
    );
  }

  Widget _quiet(TextTheme t, int minutes) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 900),
            switchInCurve: kAlignCurve,
            switchOutCurve: kAlignCurve,
            child: _justArrived
                ? Column(
                    key: const ValueKey('headline'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.lockoutHeadline, style: t.displaySmall),
                      const SizedBox(height: 10),
                      Text(
                        S.fill(S.lockoutSee, {'minutes': _phrase(minutes)}),
                        style: t.bodyLarge?.copyWith(
                          color: Palette.neutral.textDim,
                        ),
                      ),
                    ],
                  )
                : Column(
                    key: const ValueKey('quiet'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.fill(S.lockoutRemaining, {
                          'minutes': _phrase(minutes),
                        }),
                        style: t.displaySmall?.copyWith(
                          color: Palette.neutral.textDim,
                        ),
                      ),
                      if (_shape.workSegmentCount > 1) ...[
                        const SizedBox(height: 8),
                        // One distal goal becomes three proximal ones, for the
                        // cost of a single line nobody has to read.
                        Text(
                          S.fill(S.blockSegment, {
                            'n': '${_workOrdinal()}',
                            'total': '${_shape.workSegmentCount}',
                          }),
                          style: t.labelSmall,
                        ),
                      ],
                      const SizedBox(height: 14),
                      // What to be doing, not just how long is left. The one
                      // line somebody actually needs when they glance at a
                      // phone mid-session.
                      if (_step != null) ...[
                        Text(
                          S.fill(S.blockStepLabel, {
                            'n': '${_plan.indexOf(_step!)}',
                            'total': '${_plan.steps.length}',
                          }),
                          style: t.labelSmall,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _step!.text,
                          style: t.bodyLarge?.copyWith(
                            color: const Color(0xFF8A939D),
                          ),
                        ),
                      ] else
                        Text(
                          S.lockoutNothingHere,
                          style: t.bodyMedium?.copyWith(
                            color: const Color(0xFF41474F),
                          ),
                        ),
                    ],
                  ),
          ),
          const Spacer(),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 500),
            curve: kAlignCurve,
            opacity: _reentry == _Reentry.offered ? 1 : 0,
            child: IgnorePointer(
              ignoring: _reentry != _Reentry.offered,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Press(
                  onTap: _startReentry,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      S.reentryOffer,
                      style: t.titleLarge?.copyWith(
                        color: Palette.buzzing.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Press(
              onTap: _openFocusSettings,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  S.lockoutFocusMode,
                  style: t.bodyMedium?.copyWith(color: const Color(0xFF6E767F)),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Press(
              onTap: _endEarly,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  S.lockoutExit,
                  style: t.bodyMedium?.copyWith(color: const Color(0xFF5A6169)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// The block that has no end, so it counts up instead of down.
  ///
  /// Three deliberate differences from the timed screen:
  ///
  /// * **The number goes up.** A number going down is a deadline; a number
  ///   going up is a record of what has already been done. It is the same
  ///   information and it is not the same message.
  /// * **There is a way to finish.** "It is done" is not the same event as
  ///   "something came up": it ends the block properly, so the closing
  ///   question still fires and the Ledger still gets its sentence. Both are
  ///   on screen, and the finishing one is the one written in full.
  /// * **Past two hours it says something, once.** Not a warning and not a
  ///   limit — a note that there is no prize for longer, which is the only
  ///   honest thing to say to somebody who has lost the afternoon.
  Widget _openQuiet(TextTheme t) {
    final mins = widget.lockout.elapsedMinutes;
    final long = mins >= 120;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 900),
            switchInCurve: kAlignCurve,
            switchOutCurve: kAlignCurve,
            child: _justArrived
                ? Column(
                    key: const ValueKey('open-headline'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.lockoutHeadline, style: t.displaySmall),
                      const SizedBox(height: 10),
                      Text(
                        S.openJustStarted,
                        style: t.bodyLarge?.copyWith(
                          color: Palette.neutral.textDim,
                        ),
                      ),
                    ],
                  )
                : Column(
                    key: const ValueKey('open-quiet'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mins < 1
                            ? S.openStillGoing
                            : S.fill(S.openElapsed, {
                                'minutes': _phrase(mins),
                              }),
                        style: t.displaySmall?.copyWith(
                          color: Palette.neutral.textDim,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        long ? S.openLong : S.lockoutNothingHere,
                        style: t.bodyMedium?.copyWith(
                          color: const Color(0xFF41474F),
                        ),
                      ),
                    ],
                  ),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerLeft,
            child: Press(
              onTap: _finishOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  S.openDone,
                  style: t.titleLarge?.copyWith(color: Palette.buzzing.accent),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Press(
              onTap: _endEarly,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  S.lockoutExit,
                  style: t.bodyMedium?.copyWith(color: const Color(0xFF5A6169)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  int _workOrdinal() {
    final seg = _shape.segmentAt(widget.lockout.elapsedMs());
    return seg == null ? _shape.workSegmentCount : _shape.workIndexOf(seg);
  }

  String _phrase(int minutes) {
    if (minutes <= 1) return 'a minute';
    if (minutes < 60) return '$minutes minutes';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h hour${h > 1 ? 's' : ''}' : '${h}h ${m}m';
  }
}
