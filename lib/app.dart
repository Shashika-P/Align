import 'dart:async';

import 'package:flutter/material.dart';

import 'core/clock.dart';
import 'core/first_moves.dart';
import 'core/haptics.dart';
import 'core/protocol.dart';
import 'core/recents.dart';
import 'core/session.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'handoff/intention.dart';
import 'lockout/lockout_service.dart';
import 'ui/lockout_screen.dart';
import 'ui/mood_view.dart';
import 'ui/picker_screen.dart';
import 'ui/protocol_runner.dart';
import 'ui/return_view.dart';

class AlignApp extends StatelessWidget {
  const AlignApp({
    super.key,
    required this.clock,
    required this.settings,
    required this.recents,
    required this.lockout,
    required this.repository,
  });

  final Clock clock;
  final Settings settings;
  final Recents recents;
  final LockoutService lockout;
  final ProtocolRepository repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Align',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: AlignRoot(
      clock: clock,
      settings: settings,
      recents: recents,
      lockout: lockout,
      repository: repository,
    ),
  );
}

enum _Stage { resume, picker, mood, running }

/// Decides what a cold open shows.
///
/// The order matters: a block in progress wins over everything, then the one
/// return question, then the protocol you used last. The picker only appears
/// when there is nothing to resume or you asked for it.
class AlignRoot extends StatefulWidget {
  const AlignRoot({
    super.key,
    required this.clock,
    required this.settings,
    required this.recents,
    required this.lockout,
    required this.repository,
  });

  final Clock clock;
  final Settings settings;
  final Recents recents;
  final LockoutService lockout;
  final ProtocolRepository repository;

  @override
  State<AlignRoot> createState() => _AlignRootState();
}

class _AlignRootState extends State<AlignRoot> {
  late final Haptics _haptics = Haptics(widget.settings);
  _Stage _stage = _Stage.picker;
  Protocol? _protocol;
  Mood _mood = Mood.buzzing;
  Timer? _resumeTimer;

  @override
  void initState() {
    super.initState();
    final lastId = widget.recents.lastProtocolId;
    final last = lastId == null ? null : widget.repository.byId(lastId);
    if (last != null) {
      _protocol = last;
      _stage = _Stage.resume;
      _resumeTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted && _stage == _Stage.resume) _begin(last);
      });
    }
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
      // cricket protocol in the ten minutes before they walk out already knows
      // why they are here, and asking would be one decision too many.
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
    if (mounted) setState(() {});
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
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
        onRecalled: (recall) =>
            widget.recents.setLastRecall(recall, widget.clock.nowMillis()),
      );
    }

    final protocol = _protocol;

    switch (_stage) {
      case _Stage.resume:
        return ResumeCard(
          protocol: protocol!,
          onChange: () {
            _resumeTimer?.cancel();
            setState(() => _stage = _Stage.picker);
          },
        );

      case _Stage.picker:
        return PickerScreen(
          repository: widget.repository,
          recents: widget.recents,
          settings: widget.settings,
          nowMs: widget.clock.nowMillis(),
          onChosen: _begin,
        );

      case _Stage.mood:
        return Scaffold(
          backgroundColor: Palette.neutral.background,
          body: SafeArea(
            child: MoodView(
              palette: Palette.neutral,
              settings: widget.settings,
              onChosen: (mood) => setState(() {
                _mood = mood;
                _stage = _Stage.running;
              }),
              // The third answer does not start the protocol. It opens the
              // door directly, because the person who most needs the Reset is
              // the person any inference is most likely to misread.
              onWoundUp: _switchToReset,
            ),
          ),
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
