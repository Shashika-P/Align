import 'dart:async';

import 'age_band.dart';
import 'age_profile.dart';
import 'block_state.dart';
import 'block_timer.dart';
import 'breath_pacer.dart';
import 'clock.dart';
import 'cue_ports.dart';
import 'cue_service.dart';
import 'cue_table.dart';
import 'data_eraser.dart';
import 'ladder.dart';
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
    required BlockStore blocks,
    required DataEraser eraser,
    required ScreenLockPort lock,
    required Clock clock,
    required AudioPort audio,
    required HapticsPort haptics,
    required this.profile,
    required String neutralDefaultPlan,
    required void Function() onLeaveApp,
    CueService? cue,
    AgeBandStore? ageBands,
    bool startOnAgePicker = false,
  })  : _plans = plans,
        _ledger = ledger,
        _blocks = blocks,
        _eraser = eraser,
        _lock = lock,
        _clock = clock,
        _audio = audio,
        _haptics = haptics,
        _neutral = neutralDefaultPlan,
        _onLeaveApp = onLeaveApp,
        _cue = cue,
        _ageBands = ageBands,
        _state = startOnAgePicker
            ? const FlowState(screen: ScreenId.agePicker)
            : FlowState.initial();

  final PlanStore _plans;
  final LedgerStore _ledger;
  final BlockStore _blocks;
  final DataEraser _eraser;
  final ScreenLockPort _lock;
  final Clock _clock;
  final AudioPort _audio;
  final HapticsPort _haptics;
  final String _neutral;
  final void Function() _onLeaveApp;

  /// The daily cue, kept current with each confirmed plan and cancelled when
  /// all data is deleted (FR-CUE-02, DR-05). Null where there is no reminder.
  final CueService? _cue;

  /// Where a chosen age band is kept; null where the picker does not exist.
  final AgeBandStore? _ageBands;

  /// Session length, wording and the re-ask cap. Read by the screens that need
  /// them; nothing here asks the person for any of it.
  final AgeProfile profile;

  FlowState _state;
  BlockTimer? _block;
  CardTimer? _card;
  LastPlan? _lastPlan;

  /// The newest Ledger entry, for the re-entry card. Held in memory so a card
  /// is never decided by reading the store mid-flow.
  LedgerEntry? _latest;

  /// The entry whose sentence the re-entry card showed this session. It is
  /// left out of this session's re-asks (FR-LED-08) and eligible again in the
  /// next one.
  String? _cardEntryId;

  /// Counted time at the last write of the running block, for the checkpoint.
  int _savedCountedMs = 0;

  /// The paused screen is on show after an interruption or a restore and has
  /// not been announced yet (the interruption itself is silent).
  bool _returnPending = false;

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
    await _restoreBlock();
    _lock.setImmersive(_state.screen != ScreenId.paused);
  }

  /// A block left behind by a killed process comes back paused at its last
  /// written position (FR-BLK-04). Nothing is counted for the time the app was
  /// dead, and nothing is recorded until the closing step is saved.
  Future<void> _restoreBlock() async {
    final snap = await _blocks.load();
    if (snap == null) return;
    if (!snap.isSound) {
      await _blocks.clear();
      return;
    }
    _block = BlockTimer.restore(
      lengthMs: snap.lengthMs,
      countedMs: snap.countedMs,
    );
    _savedCountedMs = snap.countedMs;
    _state = FlowState(
      screen: ScreenId.paused,
      planText: snap.planSnapshot,
      pauseReason: snap.state == BlockRunState.paused
          ? PauseReason.paused
          : PauseReason.interrupted,
    );
    _returnPending = true;
  }

  /// The card needs a saved last plan and a closing sentence (FR-OPN-01,
  /// RMV-13). Without a saved plan there is no card, whatever the Ledger holds.
  ReentryCard? _cardForSession() {
    final latest = _latest;
    if (_lastPlan == null || latest == null) return null;
    return ReentryCard(sentence: latest.text, writtenAtMs: latest.createdAtMs);
  }

  Future<void> begin() {
    _cardEntryId = null;
    return _begin();
  }

  Future<void> _begin() => _dispatch(
        Begin(
          PlanRules.prefill(lastPlan: _lastPlan, neutralDefault: _neutral),
          card: _cardForSession(),
        ),
      );
  Future<void> confirmPlan(String text) => _dispatch(PlanConfirmed(text));
  Future<void> skipPlan() => _dispatch(const PlanSkipped());
  Future<void> finishBlock() async =>
      _dispatch(BlockFinished(reAsks: await _dueReAsks()));
  Future<void> saveSentence(String text) => _dispatch(SentenceSaved(text));
  Future<void> nothingComesToMind() => _dispatch(const NothingComesToMind());
  Future<void> skipClosing() => _dispatch(const ClosingSkipped());
  Future<void> skipReentry() => _dispatch(const ReentrySkipped());
  Future<void> openBreathing() => _dispatch(const OpenBreathing());
  Future<void> pauseBlock() => _dispatch(const PauseBlock());
  Future<void> resumeBlock() => _dispatch(const ResumeBlock());
  Future<void> endBlock() async =>
      _dispatch(EndBlock(reAsks: await _dueReAsks()));

  Future<void> submitAttempt(String text) => _dispatch(AttemptSubmitted(text));
  Future<void> skipReAsk() => _dispatch(const ReAskSkipped());
  Future<void> skipTheseReAsks() => _dispatch(const SkipThese());
  Future<void> markRemembered() => _dispatch(const MarkRemembered());
  Future<void> markNotRemembered() => _dispatch(const MarkNotRemembered());
  Future<void> nextReAsk() => _dispatch(const ReAskNext());

  /// The sentences to ask at the end of this block: the cap's worth of the
  /// earliest due, without the one the card showed. Read from the store at the
  /// end of the block, so what was written in between is honoured. The cap is
  /// the profile's; nothing counts what was left (FR-LED-05, FR-LED-06).
  Future<List<LedgerEntry>> _dueReAsks() async => Ladder.select(
        await _ledger.load(),
        nowMs: _clock.nowMillis(),
        cap: profile.reAskCap,
        excludeId: _cardEntryId,
      );

  /// The app was backgrounded or interrupted (FR-OPN-03, FR-BLK-04). Called by
  /// the shell's lifecycle observer; the machine decides whether it matters.
  /// It is silent: the person is away, and the paused screen is announced when
  /// they are back ([announceReturn]).
  Future<void> interrupt() => _dispatch(const Interrupted());

  /// Announces the paused screen once, after an interruption or a restore, with
  /// a sound and a haptic through the usual ports (CON-17).
  Future<void> announceReturn() async {
    if (!_returnPending || _state.screen != ScreenId.paused) return;
    _returnPending = false;
    _audio.play(CueTable.returned.sound);
    _haptics.pulse(CueTable.returned.haptic);
  }

  /// The block in progress or paused, or null outside it. The record behind it
  /// is written to the v4 block store and read back after a kill.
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
    final now = _clock.nowMillis();
    if (block.isOver(now)) {
      await finishBlock();
    } else if (block.countedAt(now) - _savedCountedMs >=
        BlockCheckpoint.intervalMs) {
      await _saveBlock(BlockRunState.running);
    }
  }

  Future<void> _saveBlock(BlockRunState state) async {
    final block = _block;
    if (block == null) return;
    final counted = block.countedAt(_clock.nowMillis());
    await _blocks.save(
      BlockSnapshot(
        state: state,
        countedMs: counted,
        lengthMs: block.lengthMs,
        planSnapshot: _state.planText,
      ),
    );
    _savedCountedMs = counted;
  }

  /// Keeps the block's clock and its stored record in step with the screen the
  /// machine has moved to.
  Future<void> _followBlock(ScreenId from, FlowState to) async {
    final now = _clock.nowMillis();
    final next = to.screen;
    if (next == ScreenId.block) {
      _block = from == ScreenId.paused
          ? _block?.resume(now)
          : BlockTimer.start(startMs: now, minutes: profile.blockMinutes);
      if (from != ScreenId.paused) _savedCountedMs = 0;
      await _saveBlock(BlockRunState.running);
    } else if (next == ScreenId.paused) {
      _block = _block?.pause(now);
      final interrupted = to.pauseReason == PauseReason.interrupted;
      await _saveBlock(
        interrupted ? BlockRunState.interrupted : BlockRunState.paused,
      );
      _returnPending = interrupted;
    } else if (from == ScreenId.block || from == ScreenId.paused) {
      // Finished, ended or left: nothing to restore.
      _block = null;
      await _blocks.clear();
    }
    if (from == ScreenId.paused && next != ScreenId.paused) {
      _returnPending = false;
    }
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
  Future<void> openLedger() => _dispatch(const OpenLedger());
  Future<void> openWhy() => _dispatch(const OpenWhy());
  Future<void> chooseAgeBand(String label) => _dispatch(AgeBandChosen(label));
  Future<void> deleteAllData() => _dispatch(const DeleteAll());

  /// The person's sentences, oldest first, for the Ledger screen (FR-LED-07).
  Future<List<LedgerEntry>> ledgerEntries() => _ledger.load();

  /// Deletes one sentence and its ladder state (DR-04). It stays gone from the
  /// re-entry card and from the next re-asks; the change is cued like any other
  /// (CON-17).
  Future<void> deleteEntry(String id) async {
    await _ledger.delete(id);
    final remaining = await _ledger.load();
    _latest = remaining.isEmpty ? null : remaining.last;
    if (_cardEntryId == id) _cardEntryId = null;
    _audio.play(CueTable.nextItem.sound);
    _haptics.pulse(CueTable.nextItem.haptic);
  }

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
          // The cue carries the newest plan.
          await _cue?.refresh();
        case SaveEntry(:final text, :final planSnapshot):
          final entry = LedgerEntry.create(
            createdAtMs: _clock.nowMillis(),
            text: text,
            planSnapshot: planSnapshot,
          );
          await _ledger.add(entry);
          _latest = entry;
        case AskOutcome(:final entry, :final outcome):
          await _ledger.update(
            Ladder.apply(entry, outcome, _clock.nowMillis()),
          );
        case SaveAgeBand(:final label):
          await _ageBands?.saveBand(label);
        case MarkAgePickerSeen():
          await _ageBands?.markPickerSeen();
        case LeaveApp():
          _onLeaveApp();
        case EraseAll():
          await _eraser.eraseAll();
          // The stored choice went with the data; the pending notification
          // is the platform's, so it is cancelled too.
          await _cue?.cancelAll();
          // Nothing is carried in memory: the next session is a first one.
          _lastPlan = null;
          _latest = null;
          _cardEntryId = null;
          _block = null;
          _card = null;
          _savedCountedMs = 0;
          _returnPending = false;
      }
    }

    _state = step.state;
    if (step.state.screen == ScreenId.reentry && step.changed) {
      _cardEntryId = _latest?.id;
    }
    if (!step.changed && !identical(step.state, before)) {
      // The same screen with a new item: still a state change, so still cued.
      _audio.play(CueTable.nextItem.sound);
      _haptics.pulse(CueTable.nextItem.haptic);
      _out.add(_state);
    }
    if (step.changed) {
      await _followBlock(before.screen, step.state);
      _lock.setImmersive(step.state.screen != ScreenId.paused);
      _breathStartMs =
          step.state.screen == ScreenId.breathing ? _clock.nowMillis() : null;
      _breathPhase = -1;
      _card = step.state.screen == ScreenId.reentry
          ? CardTimer.start(startMs: _clock.nowMillis())
          : null;
      // An interruption happens while the person is away, so it is silent; the
      // return is announced by [announceReturn].
      final cue = event is Interrupted
          ? null
          : CueTable.forTransition(before.screen, step.state.screen);
      if (cue != null) {
        _audio.play(cue.sound);
        _haptics.pulse(cue.haptic);
      }
      _out.add(_state);
    }
  }

  Future<void> dispose() => _out.close();
}
