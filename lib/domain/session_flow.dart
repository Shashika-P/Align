/// The session as an explicit state machine (ARC-07).
///
/// Screens render a [FlowState] and send [FlowEvent]s; they hold no flow logic.
/// [SessionFlow.transition] is a pure function: no clock, no storage, no
/// widgets. What must happen outside (save the plan, leave the app) comes back
/// as [FlowEffect]s for the controller to carry out.
///
/// Start, Plan, the re-entry card (with its optional breathing offer), the
/// block and the closing step are modelled; pause and re-asks are later work
/// packages and are not modelled yet.
library;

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
  const BlockFinished();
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
  const EndBlock();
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

class LeaveApp extends FlowEffect {
  const LeaveApp();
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
          BlockFinished() => to(ScreenId.closing),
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
          EndBlock() => to(ScreenId.closing),
          Exit() => to(ScreenId.start),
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
          Exit() => to(ScreenId.start),
          _ => stay(),
        };
    }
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
