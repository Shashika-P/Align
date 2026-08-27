import 'dart:async';

import 'package:flutter/material.dart';

import 'core/audio.dart';
import 'core/clock.dart';
import 'core/first_moves.dart';
import 'core/haptics.dart';
import 'core/ledger.dart';
import 'core/protocol.dart';
import 'core/recents.dart';
import 'core/session.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'handoff/intention.dart';
import 'lockout/lockout_service.dart';
import 'ui/lockout_screen.dart';
import 'ui/mood_view.dart';
import 'ui/onboarding_screen.dart';
import 'ui/picker_screen.dart';
import 'ui/protocol_runner.dart';
import 'ui/return_view.dart';

class AlignApp extends StatelessWidget {
  const AlignApp({
    super.key,
    required this.clock,
    required this.settings,
    required this.recents,
    required this.ledger,
    required this.lockout,
    required this.repository,
    required this.audio,
  });

  final Clock clock;
  final Settings settings;
  final Recents recents;
  final Ledger ledger;
  final LockoutService lockout;
  final ProtocolRepository repository;
  final AudioService audio;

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
      audio: audio,
    ),
  );
}

enum _Stage { firstRun, resume, picker, mood, running }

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
    required this.audio,
  });

  final Clock clock;
  final Settings settings;
  final Recents recents;
  final Ledger ledger;
  final LockoutService lockout;
  final ProtocolRepository repository;
  final AudioService audio;

  @override
  State<AlignRoot> createState() => _AlignRootState();
}

class _AlignRootState extends State<AlignRoot> {
  late final Haptics _haptics = Haptics(widget.settings, widget.audio);
  _Stage _stage = _Stage.picker;
  Protocol? _protocol;
  Mood _mood = Mood.buzzing;
  Timer? _resumeTimer;

  @override
  void initState() {
    super.initState();
    if (!widget.settings.seenFirstRun) {
      _stage = _Stage.firstRun;
      return;
    }
    _armResume();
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
    super.dispose();
  }

  void _begin(Protocol p) {
    _resumeTimer?.cancel();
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
      // Which question the block earns at the end. Declared per protocol,
      // because recall is not the right closing question for every subject.
      closingKind: _protocol?.closingKind ?? 'recall',
    );
    _haptics.close();
    if (mounted) setState(() {});
  }

  /// The block finished and something (or nothing) was retrieved. Both go to
  /// the Ledger: the block counts either way, the sentence only if there is one.
  Future<void> _recorded(String recall) async {
    final now = widget.clock.nowMillis();
    await widget.recents.setLastRecall(recall, now);
    await widget.ledger.record(
      text: recall,
      minutes: widget.settings.blockMinutes,
      nowMs: now,
    );
  }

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
        onEnded: _refresh,
      );
    }
    if (widget.lockout.hasClosingQuestion) {
      return ReturnView(
        lockout: widget.lockout,
        onAnswered: _refresh,
        onRecalled: _recorded,
      );
    }

    final protocol = _protocol;

    switch (_stage) {
      case _Stage.firstRun:
      case _Stage.picker:
        return PickerScreen(
          repository: widget.repository,
          recents: widget.recents,
          settings: widget.settings,
          ledger: widget.ledger,
          nowMs: widget.clock.nowMillis(),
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
          spacedGap: FirstMoves.isSpacedGap(
            widget.recents.lastUsedAt(protocol.id),
            widget.clock.nowMillis(),
          ),
        );
    }
  }
}
