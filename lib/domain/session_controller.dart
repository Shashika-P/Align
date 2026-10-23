import 'dart:async';

import 'age_profile.dart';
import 'clock.dart';
import 'cue_ports.dart';
import 'cue_table.dart';
import 'block_timer.dart';
import 'ledger_entry.dart';
import 'plan.dart';
import 'session_flow.dart';

/// Runs the session: applies events to the state machine, carries out its
/// effects, and announces each state change (CON-17).
///
/// Everything it touches is a port, so one composition root injects the real
/// adapters and the tests inject fakes (ARC-02). It has no `Timer` and no
/// `DateTime.now()`; time comes from the [Clock].
class SessionController {
  SessionController({
    required PlanStore plans,
    required LedgerStore ledger,
    required Clock clock,
    required AudioPort audio,
    required HapticsPort haptics,
    required this.profile,
    required String neutralDefaultPlan,
    required void Function() onLeaveApp,
  })  : _plans = plans,
        _ledger = ledger,
        _clock = clock,
        _audio = audio,
        _haptics = haptics,
        _neutral = neutralDefaultPlan,
        _onLeaveApp = onLeaveApp;

  final PlanStore _plans;
  // ignore: unused_field
  final LedgerStore _ledger;
  final Clock _clock;
  final AudioPort _audio;
  final HapticsPort _haptics;
  final String _neutral;
  final void Function() _onLeaveApp;

  /// Session length, wording and the re-ask cap. Read by the screens that need
  /// them; nothing here asks the person for any of it.
  final AgeProfile profile;

  FlowState _state = FlowState.initial();
  LastPlan? _lastPlan;
  final _out = StreamController<FlowState>.broadcast();

  FlowState get state => _state;
  Stream<FlowState> get states => _out.stream;

  /// Reads the last plan. Call once before the first screen is shown.
  Future<void> load() async {
    _lastPlan = await _plans.load();
  }

  Future<void> begin() => _dispatch(
        Begin(PlanRules.prefill(lastPlan: _lastPlan, neutralDefault: _neutral)),
      );
  Future<void> confirmPlan(String text) => _dispatch(PlanConfirmed(text));
  Future<void> skipPlan() => _dispatch(const PlanSkipped());
  Future<void> finishBlock() => _dispatch(const BlockFinished());
  Future<void> saveSentence(String text) => _dispatch(SentenceSaved(text));
  Future<void> nothingComesToMind() => _dispatch(const NothingComesToMind());
  Future<void> skipClosing() => _dispatch(const ClosingSkipped());

  /// STUB: the block in progress, or null outside the block.
  BlockTimer? get blockTimer => throw UnimplementedError('blockTimer');

  /// STUB: ends the block when the clock says it is over.
  Future<void> checkBlock() => throw UnimplementedError('checkBlock');

  Future<void> closingDone() => _dispatch(const ClosingDone());
  Future<void> openSettings() => _dispatch(const OpenSettings());
  Future<void> exit() => _dispatch(const Exit());

  Future<void> _dispatch(FlowEvent event) async {
    final before = _state;
    final step = SessionFlow.transition(before, event);

    for (final effect in step.effects) {
      switch (effect) {
        case SaveLastPlan(:final text):
          final plan = LastPlan(text, _clock.nowMillis());
          await _plans.save(plan);
          _lastPlan = plan;
        case SaveEntry():
          throw UnimplementedError('SaveEntry');
        case LeaveApp():
          _onLeaveApp();
      }
    }

    _state = step.state;
    if (step.changed) {
      final cue = CueTable.forTransition(before.screen, step.state.screen);
      if (cue != null) {
        _audio.play(cue.sound);
        _haptics.pulse(cue.haptic);
      }
      _out.add(_state);
    }
  }

  Future<void> dispose() => _out.close();
}
