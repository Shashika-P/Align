/// The session as an explicit state machine (ARC-07).
///
/// Screens render a [FlowState] and send [FlowEvent]s; they hold no flow logic.
/// [SessionFlow.transition] is a pure function: no clock, no storage, no
/// widgets. What must happen outside (save the plan, leave the app) comes back
/// as [FlowEffect]s for the controller to carry out.
///
/// Start, Plan, the re-entry card (with its optional breathing offer), the
/// block, the re-asks (an ask and its reveal) and the closing step are
/// modelled. The re-ask queue is chosen outside and arrives with the event that
/// ends the block, so this function stays free of clocks and storage.
library;

import 'ladder.dart';
import 'ledger_entry.dart';
import 'plan.dart';
import 'reentry.dart';
import 'screen_spec.dart';

/// Why the block is on the paused screen. The two read slightly differently
/// (a pause is chosen, an interruption is not) and neither judges.
enum PauseReason { paused, interrupted }

class FlowState {
  const FlowState({
    required this.screen,
    this.planText = '',
    this.savedText,
    this.card,
    this.pauseReason,
    this.reAsks = const [],
    this.reAskIndex = 0,
  });

  factory FlowState.initial() => const FlowState(screen: ScreenId.start);

  final ScreenId screen;

  /// The plan in force: the pre-fill while on Plan, the confirmed text after.
  final String planText;

  /// The sentence just saved, shown once on Start. Null otherwise.
  final String? savedText;

  /// The re-entry card for this session, or null when there is none to show
  /// (a first session, FR-OPN-01). Decided at Begin; the machine only follows it.
  final ReentryCard? card;

  /// Set only on the paused screen.
  final PauseReason? pauseReason;

  /// The due sentences to ask this session, in the order to show them, and the
  /// place in that list. Empty outside the re-asks. In memory only; nothing
  /// here is stored or shown as a count (FR-LED-05, FR-LED-06).
  final List<LedgerEntry> reAsks;
  final int reAskIndex;

  LedgerEntry? get currentReAsk =>
      screen == ScreenId.reask || screen == ScreenId.reveal
          ? (reAskIndex < reAsks.length ? reAsks[reAskIndex] : null)
          : null;
}

sealed class FlowEvent {
  const FlowEvent();
}

/// Start to Plan, carrying the pre-filled first move.
class Begin extends FlowEvent {
  const Begin(this.prefill, {this.card});
  final String prefill;
  final ReentryCard? card;
}

class PlanConfirmed extends FlowEvent {
  const PlanConfirmed(this.text);
  final String text;
}

class PlanSkipped extends FlowEvent {
  const PlanSkipped();
}

class BlockFinished extends FlowEvent {
  const BlockFinished({this.reAsks = const []});

  /// The due sentences chosen for the closing step; empty when none are due.
  final List<LedgerEntry> reAsks;
}

/// The person pauses the block (FR-BLK-03). Only the block can be paused; the
/// opening phase cannot (CON-03).
class PauseBlock extends FlowEvent {
  const PauseBlock();
}

class ResumeBlock extends FlowEvent {
  const ResumeBlock();
}

/// End the block from the paused screen: on to the closing step, which works
/// at any block length.
class EndBlock extends FlowEvent {
  const EndBlock({this.reAsks = const []});
  final List<LedgerEntry> reAsks;
}

/// An attempt was typed for the sentence being asked (FR-CLS-05). The text is
/// never kept or compared; it only unlocks the reveal.
class AttemptSubmitted extends FlowEvent {
  const AttemptSubmitted(this.text);
  final String text;
}

/// This item is skipped: nothing is revealed and it is held.
class ReAskSkipped extends FlowEvent {
  const ReAskSkipped();
}

/// Skip every remaining re-ask and go to the new-sentence step.
class SkipThese extends FlowEvent {
  const SkipThese();
}

class MarkRemembered extends FlowEvent {
  const MarkRemembered();
}

class MarkNotRemembered extends FlowEvent {
  const MarkNotRemembered();
}

/// On to the next item (or the new-sentence step) without marking.
class ReAskNext extends FlowEvent {
  const ReAskNext();
}

class SentenceSaved extends FlowEvent {
  const SentenceSaved(this.text);
  final String text;
}

class NothingComesToMind extends FlowEvent {
  const NothingComesToMind();
}

class ClosingSkipped extends FlowEvent {
  const ClosingSkipped();
}

/// The card is skipped with one tap (FR-OPN-04).
class ReentrySkipped extends FlowEvent {
  const ReentrySkipped();
}

/// The card's ten seconds have passed (FR-OPN-01).
class CardElapsed extends FlowEvent {
  const CardElapsed();
}

class OpenBreathing extends FlowEvent {
  const OpenBreathing();
}

/// The app was backgrounded or interrupted. It ends the opening phase [OD-01]
/// with no resume and no record (FR-OPN-03); elsewhere it is not this
/// machine's concern yet (the block's interruption is WP3).
class Interrupted extends FlowEvent {
  const Interrupted();
}

class OpenSettings extends FlowEvent {
  const OpenSettings();
}

/// Settings to the Ledger screen (FR-LED-07).
class OpenLedger extends FlowEvent {
  const OpenLedger();
}

/// Settings to the About screen (FR-WHY-02).
class OpenWhy extends FlowEvent {
  const OpenWhy();
}

/// A band was picked on the age picker (FR-AGE-04).
class AgeBandChosen extends FlowEvent {
  const AgeBandChosen(this.label);
  final String label;
}

/// The person confirmed "delete all data" in Settings (DR-05).
class DeleteAll extends FlowEvent {
  const DeleteAll();
}

/// Leave the current screen. At Start this leaves the app.
class Exit extends FlowEvent {
  const Exit();
}

sealed class FlowEffect {
  const FlowEffect();
}

/// Replace the last-plan record (DR-09).
class SaveLastPlan extends FlowEffect {
  const SaveLastPlan(this.text);
  final String text;
}

/// Write one Ledger entry (FR-LED-01), with the plan in force as its snapshot.
class SaveEntry extends FlowEffect {
  const SaveEntry(this.text, this.planSnapshot);
  final String text;
  final String planSnapshot;
}

/// An asked item's ladder state changes with [outcome] (FR-LED-03). The
/// controller applies it with the clock's time and writes the entry.
class AskOutcome extends FlowEffect {
  const AskOutcome(this.entry, this.outcome);
  final LedgerEntry entry;
  final ReAskOutcome outcome;
}

class LeaveApp extends FlowEffect {
  const LeaveApp();
}

/// Keep the chosen age band (FR-AGE-04). A label only, never a date.
class SaveAgeBand extends FlowEffect {
  const SaveAgeBand(this.label);
  final String label;
}

/// The picker has been shown, so it is not shown again (FR-AGE-04). Written
/// whether or not a band was chosen.
class MarkAgePickerSeen extends FlowEffect {
  const MarkAgePickerSeen();
}

/// Erase everything the app stores (DR-05). The controller carries it out and
/// forgets what it held in memory.
class EraseAll extends FlowEffect {
  const EraseAll();
}

class FlowStep {
  const FlowStep(this.before, this.state, [this.effects = const []]);

  final FlowState before;
  final FlowState state;
  final List<FlowEffect> effects;

  /// True when the screen changed. A step that does not change the screen and
  /// has no effect is an event that did not apply.
  bool get changed => before.screen != state.screen;
}

class SessionFlow {
  const SessionFlow._();

  static FlowStep transition(FlowState s, FlowEvent e) {
    FlowStep stay() => FlowStep(s, s);
    FlowStep to(
      ScreenId id, {
      String? plan,
      ReentryCard? card,
      PauseReason? reason,
    }) =>
        FlowStep(
          s,
          FlowState(
            screen: id,
            planText: plan ?? s.planText,
            // The card belongs to one session; Start drops it.
            card: id == ScreenId.start ? null : (card ?? s.card),
            pauseReason: reason,
          ),
        );

    switch (s.screen) {
      case ScreenId.start:
        return switch (e) {
          Begin(:final prefill, :final card) =>
            to(ScreenId.plan, plan: prefill, card: card),
          OpenSettings() => to(ScreenId.settings),
          Exit() => FlowStep(s, s, const [LeaveApp()]),
          _ => stay(),
        };
      case ScreenId.plan:
        return switch (e) {
          PlanConfirmed(:final text) => _confirm(s, text),
          PlanSkipped() => to(ScreenId.block),
          Exit() => to(ScreenId.start),
          _ => stay(),
        };
      case ScreenId.reentry:
        return switch (e) {
          ReentrySkipped() || CardElapsed() => to(ScreenId.block),
          OpenBreathing() => to(ScreenId.breathing),
          Interrupted() => to(ScreenId.plan),
          Exit() => to(ScreenId.start),
          _ => stay(),
        };
      case ScreenId.breathing:
        return switch (e) {
          // The offer is part of the opening phase: leaving it carries on to
          // the block, and an interruption ends the phase like any other.
          Exit() => to(ScreenId.block),
          Interrupted() => to(ScreenId.plan),
          _ => stay(),
        };
      case ScreenId.block:
        return switch (e) {
          BlockFinished(:final reAsks) => _closeBlock(s, reAsks),
          PauseBlock() => to(ScreenId.paused, reason: PauseReason.paused),
          // Only here is an interruption this machine's business beyond the
          // opening phase: the block freezes and waits (FR-BLK-04).
          Interrupted() => to(ScreenId.paused, reason: PauseReason.interrupted),
          Exit() => to(ScreenId.start),
          _ => stay(),
        };
      case ScreenId.paused:
        return switch (e) {
          ResumeBlock() => to(ScreenId.block),
          EndBlock(:final reAsks) => _closeBlock(s, reAsks),
          Exit() => to(ScreenId.start),
          _ => stay(),
        };
      case ScreenId.reask:
        return switch (e) {
          AttemptSubmitted(:final text) => _reveal(s, text),
          ReAskSkipped() => _advance(s, ReAskOutcome.skipped),
          SkipThese() => _skipThese(s, ReAskOutcome.skipped),
          Exit() => _leaveReAsks(s, ReAskOutcome.skipped),
          _ => stay(),
        };
      case ScreenId.reveal:
        return switch (e) {
          MarkRemembered() => _advance(s, ReAskOutcome.remembered),
          MarkNotRemembered() => _advance(s, ReAskOutcome.notRemembered),
          ReAskNext() => _advance(s, ReAskOutcome.unmarked),
          // The original is already shown, so this item counts as answered
          // without a mark; the rest are skipped and reveal nothing.
          SkipThese() => _skipThese(s, ReAskOutcome.unmarked),
          Exit() => _leaveReAsks(s, ReAskOutcome.unmarked),
          _ => stay(),
        };
      case ScreenId.closing:
        return switch (e) {
          SentenceSaved(:final text) => _save(s, text),
          // Neither writes anything: no record, no flag, no counter (DR-06).
          NothingComesToMind() || ClosingSkipped() => to(ScreenId.start),
          Exit() => to(ScreenId.start),
          _ => stay(),
        };
      case ScreenId.settings:
        return switch (e) {
          OpenLedger() => to(ScreenId.ledger),
          OpenWhy() => to(ScreenId.why),
          // Everything is erased and the next screen is a fresh Start: no
          // saved note, no plan, no card (DR-05).
          DeleteAll() => FlowStep(s, FlowState.initial(), const [EraseAll()]),
          Exit() => to(ScreenId.start),
          _ => stay(),
        };
      case ScreenId.ledger:
        return switch (e) {
          Exit() => to(ScreenId.settings),
          _ => stay(),
        };
      case ScreenId.why:
        return switch (e) {
          Exit() => to(ScreenId.settings),
          _ => stay(),
        };
      case ScreenId.agePicker:
        // Choosing and leaving alone both go on to Start; only the first stores
        // a band. Either way the picker has been shown.
        return switch (e) {
          AgeBandChosen(:final label) =>
            FlowStep(s, FlowState.initial(), [
              SaveAgeBand(label),
              const MarkAgePickerSeen(),
            ]),
          Exit() => FlowStep(s, FlowState.initial(), const [MarkAgePickerSeen()]),
          _ => stay(),
        };
    }
  }

  /// The block is over: the due re-asks come first, hardest rung first, and
  /// the new-sentence step follows them (FR-CLS-06).
  static FlowStep _closeBlock(FlowState s, List<LedgerEntry> reAsks) =>
      FlowStep(
        s,
        FlowState(
          screen: reAsks.isEmpty ? ScreenId.closing : ScreenId.reask,
          planText: s.planText,
          card: s.card,
          reAsks: reAsks,
        ),
      );

  /// An attempt unlocks the original. Empty text stays: skip is the way to
  /// leave the item alone (FR-CLS-04).
  static FlowStep _reveal(FlowState s, String raw) {
    if (s.currentReAsk == null || PlanRules.sanitize(raw).isEmpty) {
      return FlowStep(s, s);
    }
    return FlowStep(
      s,
      FlowState(
        screen: ScreenId.reveal,
        planText: s.planText,
        card: s.card,
        reAsks: s.reAsks,
        reAskIndex: s.reAskIndex,
      ),
    );
  }

  static FlowStep _advance(FlowState s, ReAskOutcome outcome) {
    final item = s.currentReAsk;
    if (item == null) return FlowStep(s, s);
    final next = s.reAskIndex + 1;
    final done = next >= s.reAsks.length;
    return FlowStep(
      s,
      FlowState(
        screen: done ? ScreenId.closing : ScreenId.reask,
        planText: s.planText,
        card: s.card,
        reAsks: done ? const [] : s.reAsks,
        reAskIndex: done ? 0 : next,
      ),
      [AskOutcome(item, outcome)],
    );
  }

  /// One tap: the current item gets [current], every later one is held, and
  /// the next screen is the new-sentence step.
  static FlowStep _skipThese(FlowState s, ReAskOutcome current) {
    final item = s.currentReAsk;
    if (item == null) return FlowStep(s, s);
    return FlowStep(
      s,
      FlowState(screen: ScreenId.closing, planText: s.planText, card: s.card),
      [
        AskOutcome(item, current),
        for (final later in s.reAsks.skip(s.reAskIndex + 1))
          AskOutcome(later, ReAskOutcome.skipped),
      ],
    );
  }

  /// Leaving with the exit control holds every item still to come exactly as
  /// "skip these" does (rung unchanged, asked today, next ask one current
  /// interval away), reveals nothing, and goes to Start. [current] is how the
  /// item on show counts: skipped on the ask, answered without a mark on the
  /// reveal, where the original is already shown.
  static FlowStep _leaveReAsks(FlowState s, ReAskOutcome current) {
    final item = s.currentReAsk;
    final start = FlowState(screen: ScreenId.start, planText: s.planText);
    if (item == null) return FlowStep(s, start);
    return FlowStep(s, start, [
      AskOutcome(item, current),
      for (final later in s.reAsks.skip(s.reAskIndex + 1))
        AskOutcome(later, ReAskOutcome.skipped),
    ]);
  }

  /// FR-CLS-02: only text is an answer. Empty text stays on the step, where
  /// the person can use "nothing comes to mind" or skip.
  static FlowStep _save(FlowState s, String raw) {
    final text = PlanRules.sanitize(raw);
    if (text.isEmpty) return FlowStep(s, s);
    return FlowStep(
      s,
      FlowState(
        screen: ScreenId.start,
        planText: s.planText,
        savedText: text,
      ),
      [SaveEntry(text, s.planText)],
    );
  }

  static FlowStep _confirm(FlowState s, String raw) {
    final clean = PlanRules.sanitize(raw);
    final text = clean.isEmpty ? s.planText : clean;
    return FlowStep(
      s,
      FlowState(
        screen: s.card == null ? ScreenId.block : ScreenId.reentry,
        planText: text,
        card: s.card,
      ),
      [SaveLastPlan(text)],
    );
  }
}
