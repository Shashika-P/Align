import 'dart:async';

import 'age_profile.dart';
import 'block_timer.dart';
import 'breath_pacer.dart';
import 'clock.dart';
import 'cue_ports.dart';
import 'cue_table.dart';
import 'ledger_entry.dart';
import 'plan.dart';
import 'reentry.dart';
import 'screen_spec.dart';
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
  BlockTimer? _block;
  CardTimer? _card;
  LastPlan? _lastPlan;

  /// The newest Ledger entry, for the re-entry card. Held in memory so a card
  /// is never decided by reading the store mid-flow.
  LedgerEntry? _latest;

  /// The breathing offer's clock: when it opened and the last phase cued.
  static const BreathPacer _pacer = BreathPacer();
  int? _breathStartMs;
  int _breathPhase = -1;
  final _out = StreamController<FlowState>.broadcast();

  FlowState get state => _state;
  Stream<FlowState> get states => _out.stream;

  /// Reads the last plan and the newest sentence. Call once before the first
  /// screen is shown.
  Future<void> load() async {
    _lastPlan = await _plans.load();
    final entries = await _ledger.load();
    _latest = entries.isEmpty ? null : entries.last;
  }

  /// The card needs a saved last plan and a closing sentence (FR-OPN-01,
  /// RMV-13). Without a saved plan there is no card, whatever the Ledger holds.
  ReentryCard? _cardForSession() {
    final latest = _latest;
    if (_lastPlan == null || latest == null) return null;
    return ReentryCard(sentence: latest.text, writtenAtMs: latest.createdAtMs);
  }

  Future<void> begin() => _dispatch(
        Begin(
          PlanRules.prefill(lastPlan: _lastPlan, neutralDefault: _neutral),
          card: _cardForSession(),
        ),
      );
  Future<void> confirmPlan(String text) => _dispatch(PlanConfirmed(text));
  Future<void> skipPlan() => _dispatch(const PlanSkipped());
  Future<void> finishBlock() => _dispatch(const BlockFinished());
  Future<void> saveSentence(String text) => _dispatch(SentenceSaved(text));
  Future<void> nothingComesToMind() => _dispatch(const NothingComesToMind());
  Future<void> skipClosing() => _dispatch(const ClosingSkipped());
  Future<void> skipReentry() => _dispatch(const ReentrySkipped());
  Future<void> openBreathing() => _dispatch(const OpenBreathing());

  /// The app was backgrounded or interrupted (FR-OPN-03). Called by the shell's
  /// lifecycle observer; the machine decides whether it matters.
  Future<void> interrupt() => _dispatch(const Interrupted());

  /// The block in progress, or null outside the block. In memory only: a
  /// killed app loses the block and opens on Start with no record.
  BlockTimer? get blockTimer => _block;

  /// The re-entry card's clock, or null outside the card.
  CardTimer? get cardTimer => _card;

  /// The clock's reading, for screens that draw progress.
  int nowMillis() => _clock.nowMillis();

  /// Ends the block when the clock says it is over. The screen calls this on
  /// each refresh; how often it does is of no consequence, because the answer
  /// comes from the clock and not from a count of calls.
  Future<void> checkBlock() async {
    final block = _block;
    if (_state.screen != ScreenId.block || block == null) return;
    if (block.isOver(_clock.nowMillis())) await finishBlock();
  }

  /// Ends the card when its ten seconds are up, like [checkBlock]: the answer
  /// is the clock's, so how often the screen asks changes nothing.
  Future<void> checkCard() async {
    final card = _card;
    if (_state.screen != ScreenId.reentry || card == null) return;
    if (card.isOver(_clock.nowMillis())) {
      await _dispatch(const CardElapsed());
    }
  }

  /// Cues each breath phase once, in the offer only (FR-OPN-05): the in-breath
  /// with a light pulse, the out-breath with a medium one. The phase comes from
  /// the clock, so a late call plays the phase it lands in and never a backlog.
  Future<void> checkBreath() async {
    final start = _breathStartMs;
    if (_state.screen != ScreenId.breathing || start == null) return;
    final phase = _pacer.phaseIndexAt(_clock.nowMillis() - start);
    if (phase <= _breathPhase) return;
    _breathPhase = phase;
    if (BreathPacer.isInhalePhase(phase)) {
      _audio.play(CueSound.breathIn);
      _haptics.pulse(CueHaptic.light);
    } else {
      _audio.play(CueSound.breathOut);
      _haptics.pulse(CueHaptic.medium);
    }
  }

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
        case SaveEntry(:final text, :final planSnapshot):
          final entry = LedgerEntry.create(
            createdAtMs: _clock.nowMillis(),
            text: text,
            planSnapshot: planSnapshot,
          );
          await _ledger.add(entry);
          _latest = entry;
        case LeaveApp():
          _onLeaveApp();
      }
    }

    _state = step.state;
    if (step.changed) {
      _block = step.state.screen == ScreenId.block
          ? BlockTimer.start(
              startMs: _clock.nowMillis(),
              minutes: profile.blockMinutes,
            )
          : null;
      _breathStartMs =
          step.state.screen == ScreenId.breathing ? _clock.nowMillis() : null;
      _breathPhase = -1;
      _card = step.state.screen == ScreenId.reentry
          ? CardTimer.start(startMs: _clock.nowMillis())
          : null;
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
