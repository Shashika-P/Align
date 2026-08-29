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
import 'ui/mood_view.dart';
import 'ui/onboarding_screen.dart';
import 'ui/picker_screen.dart';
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

enum _Stage { firstRun, resume, picker, mood, running, why, cueAsk }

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
  _Stage _stage = _Stage.picker;
  Protocol? _protocol;
  Mood _mood = Mood.buzzing;

  /// What the person typed on the way in, if anything. Held for one protocol
  /// and handed to the hand-off; never persisted, because a target is about
  /// this hour and stale ones are worse than none.
  String _target = '';

  /// The one sentence, if any, this session will ask about. Chosen when the
  /// protocol starts and held for its duration, so it cannot change under the
  /// person mid-warm-up.
  LedgerEntry? _due;
  Timer? _resumeTimer;
  StreamSubscription<bool>? _widgetTaps;

  @override
  void initState() {
    super.initState();
    _widgetTaps = HomeShortcut.clicks.listen((_) => _openQuick());
    if (!widget.settings.seenFirstRun) {
      _stage = _Stage.firstRun;
      return;
    }
    // The resume card is armed synchronously so a cold open never flashes the
    // picker first. The widget check cannot be awaited here, so it lands a
    // frame or two later and outranks it: the tap already said what to do, and
    // the resume card's own timer has 1.5 seconds to run, so nothing has
    // started by the time the answer arrives.
    _armResume();
    unawaited(HomeShortcut.launchedFromWidget().then((fromWidget) {
      // Only while nothing has started yet. If the platform answer were ever
      // slow enough to arrive after the resume timer fired, honouring it would
      // yank someone out of a protocol that is already running.
      final waiting = _stage == _Stage.resume || _stage == _Stage.picker;
      if (fromWidget && waiting) _openQuick();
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
    _resumeTimer?.cancel();
    _begin(quick);
  }

  /// A cold open lands on what you did last, with a card in front of it for a
  /// second and a half. Do the same thing every day and you never see a list.
  void _armResume() {
    final lastId = widget.recents.lastProtocolId;
    final last = lastId == null ? null : widget.repository.byId(lastId);
    if (last == null) return;
    _protocol = last;
    _stage = _Stage.resume;
    _resumeTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted && _stage == _Stage.resume) _begin(last);
    });
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _widgetTaps?.cancel();
    super.dispose();
  }

  void _begin(Protocol p, [String target = '']) {
    _resumeTimer?.cancel();
    _target = target;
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
    setState(() {
      _protocol = p;
      // The opening question belongs to the study track. Someone opening the
      // cricket protocol ten minutes before they walk out already knows why
      // they are here, and asking would be one decision too many.
      _stage = p.track == Track.study ? _Stage.mood : _Stage.running;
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
    _haptics.close();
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
          : _Stage.picker;

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (_stage == _Stage.firstRun) {
      return OnboardingScreen(
        settings: widget.settings,
        onDone: () async {
          await widget.settings.markFirstRunSeen();
          if (!mounted) return;
          setState(() => _stage = _Stage.picker);
        },
      );
    }

    if (widget.lockout.isLocked) {
      return LockoutScreen(
        lockout: widget.lockout,
        settings: widget.settings,
        haptics: _haptics,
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
          setState(() => _stage = _cueIsDue ? _Stage.cueAsk : _Stage.picker);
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
          setState(() => _stage = _Stage.picker);
        },
      );
    }

    final protocol = _protocol;

    switch (_stage) {
      case _Stage.firstRun:
      case _Stage.why:
      case _Stage.cueAsk:
      case _Stage.picker:
        return PickerScreen(
          repository: widget.repository,
          recents: widget.recents,
          settings: widget.settings,
          ledger: widget.ledger,
          cue: widget.cue,
          nowMs: widget.clock.nowMillis(),
          router: widget.router,
          onChosen: _begin,
        );

      case _Stage.resume:
        return ResumeCard(
          protocol: protocol!,
          onChange: () {
            _resumeTimer?.cancel();
            setState(() => _stage = _Stage.picker);
          },
        );

      case _Stage.mood:
        return MoodView(
          palette: Palette.neutral,
          settings: widget.settings,
          onChosen: (mood) => setState(() {
            _mood = mood;
            _stage = _Stage.running;
          }),
          // The third answer does not start the protocol. It opens the door
          // directly, because the person who most needs the Reset is the one
          // any inference is most likely to misread.
          onWoundUp: _switchToReset,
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
          onLeave: () => setState(() => _stage = _Stage.picker),
          target: _target,
          open: widget.settings.openBlocks,
          reviewText: _due?.text ?? '',
          reviewWhen: _due == null
              ? ''
              : ledgerWhen(_due!.atMs, widget.clock.nowMillis()),
          onReviewed: _due == null ? null : _graded,
          spacedGap: FirstMoves.isSpacedGap(
            widget.recents.lastUsedAt(protocol.id),
            widget.clock.nowMillis(),
          ),
        );
    }
  }
}
