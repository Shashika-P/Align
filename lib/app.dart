import 'dart:async';

import 'package:flutter/material.dart';

import 'core/audio.dart';
import 'core/clock.dart';
import 'core/cue.dart';
import 'core/first_moves.dart';
import 'core/home_shortcut.dart';
import 'core/haptics.dart';
import 'core/intent_router.dart';
import 'core/ledger.dart';
import 'core/protocol.dart';
import 'core/recents.dart';
import 'core/review.dart';
import 'core/session.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'handoff/intention.dart';
import 'lockout/lockout_service.dart';
import 'ui/cue_ask.dart';
import 'ui/lockout_screen.dart';
import 'ui/onboarding_screen.dart';
import 'ui/start_screen.dart';
import 'ui/protocol_runner.dart';
import 'ui/return_view.dart';
import 'ui/why_screen.dart';

class AlignApp extends StatelessWidget {
  const AlignApp({
    super.key,
    required this.clock,
    required this.settings,
    required this.recents,
    required this.ledger,
    required this.lockout,
    required this.repository,
    required this.router,
    required this.audio,
    required this.cue,
  });

  final Clock clock;
  final Settings settings;
  final Recents recents;
  final Ledger ledger;
  final LockoutService lockout;
  final ProtocolRepository repository;
  final IntentRouter router;
  final AudioService audio;
  final DailyCue cue;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Align',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    // Text scaling is honoured up to 1.3. Beyond that the timed drills stop
    // fitting on a phone, and a grid that has to scroll is a grid that cannot
    // be traced. Everything outside the drills scales the whole way.
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: media.textScaler.clamp(
            minScaleFactor: 0.85,
            maxScaleFactor: 1.3,
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
    home: AlignRoot(
      clock: clock,
      settings: settings,
      recents: recents,
      ledger: ledger,
      lockout: lockout,
      repository: repository,
      router: router,
      audio: audio,
      cue: cue,
    ),
  );
}

/// v6: five states, and two of the old ones are gone for good.
///
/// `resume` started a protocol on its own after 1.5 seconds — the app taking an
/// action nobody asked for, which was the most confusing thing it did. `mood`
/// asked three questions before anybody had done anything, requiring
/// introspection at the exact moment somebody is trying to escape it. The start
/// field remembers instead of resuming, and the mood question became an offer
/// inside the breath phase.
enum _Stage { firstRun, start, running, why, cueAsk }

/// Decides what a cold open shows.
///
/// The order matters: the first run wins once, then a block in progress, then
/// the closing question, then the protocol you used last. The picker only
/// appears when there is nothing to resume or you asked for it.
class AlignRoot extends StatefulWidget {
  const AlignRoot({
    super.key,
    required this.clock,
    required this.settings,
    required this.recents,
    required this.ledger,
    required this.lockout,
    required this.repository,
    required this.router,
    required this.audio,
    required this.cue,
  });

  final Clock clock;
  final Settings settings;
  final Recents recents;
  final Ledger ledger;
  final LockoutService lockout;
  final ProtocolRepository repository;
  final IntentRouter router;
  final AudioService audio;
  final DailyCue cue;

  @override
  State<AlignRoot> createState() => _AlignRootState();
}

class _AlignRootState extends State<AlignRoot> {
  late final Haptics _haptics = Haptics(widget.settings, widget.audio);
  _Stage _stage = _Stage.start;
  Protocol? _protocol;
  /// The breath pacer's starting tempo. No longer asked for.
  ///
  /// The mood question existed to set this and to offer the Reset. Both turned
  /// out to be answerable without asking: the pacer converges on the person's
  /// own rhythm within two cycles, and `ResetSignal` already infers "wound up"
  /// from breath jitter and reaction variability *during* the protocol — real
  /// measurements, taken while they are here, rather than a self-report taken
  /// before they have done anything.
  ///
  /// Asking somebody to introspect at the moment introspection is what they are
  /// trying to escape was never going to produce a better answer than watching
  /// their thumb.
  static const Mood _mood = Mood.buzzing;

  /// What the person typed on the way in, if anything. Held for one protocol
  /// and handed to the hand-off; never persisted, because a target is about
  /// this hour and stale ones are worse than none.
  String _target = '';

  /// The one sentence, if any, this session will ask about. Chosen when the
  /// protocol starts and held for its duration, so it cannot change under the
  /// person mid-warm-up.
  LedgerEntry? _due;
  StreamSubscription<bool>? _widgetTaps;

  @override
  void initState() {
    super.initState();
    _widgetTaps = HomeShortcut.clicks.listen((_) => _openQuick());
    if (!widget.settings.seenFirstRun) {
      _stage = _Stage.firstRun;
      return;
    }
    // A cold open lands on the start screen and waits. Nothing runs until
    // somebody presses Begin — the widget tap below is the one exception, and
    // it is an explicit instruction rather than a timer.
    unawaited(HomeShortcut.launchedFromWidget().then((fromWidget) {
      if (fromWidget && _stage == _Stage.start) _openQuick();
    }));
  }

  /// The widget's whole promise: one tap, straight into Quick Ready.
  ///
  /// Never during a block — a widget tap mid-block must not throw away the
  /// lockout — and never in front of the closing question, which is the one
  /// screen in the app that is holding something the person has not written
  /// down yet.
  void _openQuick() {
    if (!mounted) return;
    if (widget.lockout.isLocked || widget.lockout.hasClosingQuestion) return;
    final quick = widget.repository.byId('quick_ready');
    if (quick == null) return;
    _begin(quick);
  }

  @override
  void dispose() {
    _widgetTaps?.cancel();
    super.dispose();
  }

  void _begin(Protocol p, [String target = '']) {
    _target = target;
    if (target.isNotEmpty) {
      widget.recents.setLastTarget(target, widget.clock.nowMillis());
    }
    // One item, not a queue. `Ledger.due` already caps by pace; taking the
    // first of that means the warm-up never grows a second question.
    //
    // Never on the sport track. Asking a cricketer about the Krebs cycle four
    // minutes before they walk out to bat is not spaced retrieval, it is the
    // app failing to read the room.
    final ready = p.track == Track.sport
        ? const <LedgerEntry>[]
        : widget.ledger.due(
            widget.clock.nowMillis(),
            widget.settings.reviewPace,
          );
    _due = ready.isEmpty ? null : ready.first;
    widget.recents.setLastProtocol(p.id);
    widget.recents.markUsed(p.id, widget.clock.nowMillis());
    _haptics.enter();
    setState(() {
      _protocol = p;
      // Straight in. The mood question used to sit here and it asked somebody
      // to introspect before they had done anything — three options, at the
      // exact moment introspection is what they are trying to escape. The
      // breath phase now carries the same escape as an offer instead.
      _stage = _Stage.running;
    });
  }

  /// The answer goes straight to the schedule. Nothing is shown, nothing is
  /// counted, and the person is already looking at their first move.
  Future<void> _graded(bool remembered) async {
    final entry = _due;
    if (entry == null) return;
    await widget.ledger.grade(
      entry: entry,
      remembered: remembered,
      nowMs: widget.clock.nowMillis(),
      pace: widget.settings.reviewPace,
    );
  }

  void _switchToReset() {
    final reset = widget.repository.byId('reset');
    if (reset == null) return;
    setState(() {
      _protocol = reset;
      _stage = _Stage.running;
    });
  }

  Future<void> _commit(Intention intention) async {
    final plan = intention.firstMove.trim().isNotEmpty
        ? intention.firstMove.trim()
        : intention.goal.trim();
    await widget.recents.setLastPlan(plan, widget.clock.nowMillis());
    await widget.lockout.begin(
      intention,
      widget.settings.blockMinutes,
      open: widget.settings.openBlocks,
      // Which question the block earns at the end. Declared per protocol,
      // because recall is not the right closing question for every subject.
      closingKind: _protocol?.closingKind ?? 'recall',
    );
    // The latch: two medium pulses ninety milliseconds apart. Once per session,
    // and the only flourish in the app — it is the moment the phone is supposed
    // to go down, and it is worth being the one thing Align does that somebody
    // could describe to a friend.
    _haptics.latch();
    // The home screen and the cue both carry the newest plan, so neither ever
    // shows something the person has already moved on from.
    await HomeShortcut.push(line: plan, label: 'ALIGN');
    await widget.cue.reschedule(plan: plan);
    if (mounted) setState(() {});
  }

  /// The block finished and something (or nothing) was retrieved. Both go to
  /// the Ledger: the block counts either way, the sentence only if there is one.
  Future<void> _recorded(String recall) async {
    final now = widget.clock.nowMillis();
    await widget.recents.setLastRecall(recall, now);
    await widget.ledger.record(
      text: recall,
      minutes: widget.lockout.blockMinutes,
      nowMs: now,
    );
    if (recall.trim().isNotEmpty) {
      await HomeShortcut.push(line: recall.trim(), label: 'LAST TIME');
      await widget.cue.reschedule(plan: recall.trim());
    }
  }

  /// Asked once, after a block has actually been finished — never before, so
  /// the question arrives after the app has been useful rather than instead of
  /// being useful.
  bool get _cueIsDue =>
      widget.cue.shouldAsk(blocksCompleted: widget.ledger.blocks);

  /// Offered once, unprompted, after the first block anybody finishes.
  ///
  /// It takes precedence over the cue question, and the cue waits a block
  /// because of it. The reward for finishing an hour should be an explanation,
  /// not a queue of two things the app wants.
  bool get _whyIsDue => !widget.settings.seenWhy && widget.ledger.blocks >= 1;

  /// Whichever screen the finished block has earned, in order.
  _Stage get _afterBlock => _whyIsDue
      ? _Stage.why
      : _cueIsDue
          ? _Stage.cueAsk
          : _Stage.start;

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (_stage == _Stage.firstRun) {
      return OnboardingScreen(
        settings: widget.settings,
        onDone: () async {
          await widget.settings.markFirstRunSeen();
          if (!mounted) return;
          setState(() => _stage = _Stage.start);
        },
      );
    }

    if (widget.lockout.isLocked) {
      return LockoutScreen(
        lockout: widget.lockout,
        settings: widget.settings,
        haptics: _haptics,
        moveSet: _protocol?.moveSet ?? MoveSets.recall,
        onEnded: _refresh,
      );
    }
    if (widget.lockout.hasClosingQuestion) {
      return ReturnView(
        lockout: widget.lockout,
        onAnswered: () {
          if (!mounted) return;
          setState(() => _stage = _afterBlock);
        },
        onRecalled: _recorded,
      );
    }

    if (_stage == _Stage.why) {
      return WhyScreen(
        reduceMotion: widget.settings.reduceMotion,
        onDone: () async {
          await widget.settings.markWhySeen();
          if (!mounted) return;
          setState(() => _stage = _cueIsDue ? _Stage.cueAsk : _Stage.start);
        },
      );
    }

    if (_stage == _Stage.cueAsk) {
      return CueAsk(
        cue: widget.cue,
        lastPlan: widget.recents.lastRecallIfFresh(widget.clock.nowMillis()) ??
            widget.recents.lastPlanIfFresh(widget.clock.nowMillis()),
        onDone: () {
          if (!mounted) return;
          setState(() => _stage = _Stage.start);
        },
      );
    }

    final protocol = _protocol;

    switch (_stage) {
      case _Stage.firstRun:
      case _Stage.why:
      case _Stage.cueAsk:
      case _Stage.start:
        return StartScreen(
          repository: widget.repository,
          router: widget.router,
          recents: widget.recents,
          settings: widget.settings,
          ledger: widget.ledger,
          nowMs: widget.clock.nowMillis(),
          onBegin: _begin,
        );

      case _Stage.running:
        return ProtocolRunner(
          protocol: protocol!,
          settings: widget.settings,
          recents: widget.recents,
          haptics: _haptics,
          mood: _mood,
          onCommitted: _commit,
          onSwitchToReset: _switchToReset,
          onLeave: () => setState(() => _stage = _Stage.start),
          target: _target,
          open: widget.settings.openBlocks,
          reviewText: _due?.text ?? '',
          reviewWhen: _due == null
              ? ''
              : ledgerWhen(_due!.atMs, widget.clock.nowMillis()),
          reviewSpanDays: _due == null
              ? 0
              : ((widget.clock.nowMillis() - _due!.atMs) / 86400000).floor(),
          onReviewed: _due == null ? null : _graded,
          spacedGap: FirstMoves.isSpacedGap(
            widget.recents.lastUsedAt(protocol.id),
            widget.clock.nowMillis(),
          ),
        );
    }
  }
}
