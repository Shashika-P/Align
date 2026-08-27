import 'dart:async';

import 'package:flutter/material.dart';

import '../activation/corsi_engine.dart';
import '../core/haptics.dart';
import '../core/session.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'grid_painter.dart';

enum _Stage { pause, reveal, recall, feedback, closed }

/// Phase 2. Corsi block-tapping on a 4×4 grid.
///
/// Chosen over the N-back on purpose: N-back is used across cognitive
/// psychology as a *load* task — its job in an experiment is to consume working
/// memory so researchers can measure what breaks. We want the prefrontal cortex
/// online, not spent.
class ActivationView extends StatefulWidget {
  const ActivationView({
    super.key,
    required this.palette,
    required this.mood,
    required this.startSpan,
    required this.haptics,
    required this.phaseElapsedMs,
    required this.seam,
    this.slotMs = ProtocolTiming.activationMs,
  });

  final Palette palette;
  final Mood mood;
  final int startSpan;
  final Haptics haptics;
  final int Function() phaseElapsedMs;
  final double seam;

  /// How long this span slot runs. The closing trial is scheduled from the
  /// slot's own end, not from a fixed ninety seconds.
  final int slotMs;

  @override
  State<ActivationView> createState() => _ActivationViewState();
}

class _ActivationViewState extends State<ActivationView> {
  late final CorsiEngine _engine = CorsiEngine(
    startSpan: widget.startSpan,
    mood: widget.mood,
    closingAtMs: widget.slotMs - ProtocolTiming.closingTrialMs,
  );

  final List<Timer> _timers = [];
  _Stage _stage = _Stage.pause;
  CorsiTrial? _trial;
  int _litIndex = -1;
  final List<int> _taps = [];
  String _message = S.activationIntro;

  @override
  void initState() {
    super.initState();
    _after(700, _beginTrial);
  }

  @override
  void dispose() {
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

  void _beginTrial() {
    final trial = _engine.nextTrial(widget.phaseElapsedMs());
    _reveal(trial, message: trial.isClosing ? S.activationClosing : S.activationIntro);
  }

  void _beginReplay() {
    final trial = _engine.current!;
    _reveal(trial, message: S.activationReplay);
  }

  void _reveal(CorsiTrial trial, {required String message}) {
    setState(() {
      _trial = trial;
      _taps.clear();
      _stage = _Stage.reveal;
      _litIndex = -1;
      _message = message;
    });

    final on = widget.mood.revealCellMs;
    final gap = widget.mood.revealGapMs;
    var t = 350;
    for (var i = 0; i < trial.cells.length; i++) {
      _after(t, () {
        widget.haptics.tick();
        setState(() => _litIndex = i);
      });
      _after(t + on, () => setState(() => _litIndex = -1));
      t += on + gap;
    }
    _after(t + 150, () {
      setState(() {
        _stage = _Stage.recall;
        _message = S.activationRecall;
      });
    });
  }

  void _onCell(int cell) {
    if (_stage != _Stage.recall) return;
    final trial = _trial!;
    widget.haptics.cell();
    setState(() => _taps.add(cell));
    if (_taps.length < trial.cells.length) return;

    final outcome = _engine.submit(List<int>.from(_taps));

    if (outcome == TrialOutcome.cleared) {
      widget.haptics.settle();
      setState(() {
        _stage = _Stage.feedback;
        _message = S.activationNice;
      });
      if (trial.isClosing) {
        // Nothing follows the closing trial. The phase ends on a win and then
        // simply rests until the hand-off. INV-3.
        _after(900, () => setState(() => _stage = _Stage.closed));
      } else {
        _after(800, _beginTrial);
      }
      return;
    }

    if (outcome == TrialOutcome.watchAgain) {
      setState(() {
        _stage = _Stage.feedback;
        _message = S.activationReplay;
      });
      if (trial.isClosing) {
        _after(900, () => setState(() => _stage = _Stage.closed));
      } else {
        _after(900, _beginReplay);
      }
      return;
    }

    // Settle: step down and carry on. Nothing on screen marks it as a loss,
    // because it is not one — the ladder simply found its level.
    setState(() {
      _stage = _Stage.feedback;
      _message = S.activationEase;
    });
    _after(900, _beginTrial);
  }

  @override
  Widget build(BuildContext context) {
    final trial = _trial;
    final lit = <int>{};
    if (_stage == _Stage.reveal && trial != null && _litIndex >= 0) {
      lit.add(trial.cells[_litIndex]);
    }

    return Opacity(
      opacity: widget.seam,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 44,
            child: AnimatedSwitcher(
              duration: kFade,
              child: Text(
                _stage == _Stage.closed ? '' : _message,
                key: ValueKey(_message + _stage.name),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: 28),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 600),
            curve: kAlignCurve,
            opacity: _stage == _Stage.closed ? 0.25 : 1,
            child: LayoutBuilder(
              builder: (context, c) {
                final side = c.maxWidth * 0.82;
                return SizedBox(
                  width: side,
                  height: side,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      final cell = GridPainter.cellAt(d.localPosition, side);
                      if (cell != null) _onCell(cell);
                    },
                    child: CustomPaint(
                      painter: GridPainter(
                        palette: widget.palette,
                        lit: lit,
                        tapped: _taps.toSet(),
                        dimmed: _stage == _Stage.reveal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 44),
        ],
      ),
    );
  }
}
