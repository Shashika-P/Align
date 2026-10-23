/// The session as an explicit state machine (ARC-07).
///
/// Screens render a [FlowState] and send [FlowEvent]s; they hold no flow logic.
/// [SessionFlow.transition] is a pure function: no clock, no storage, no
/// widgets. What must happen outside (save the plan, leave the app) comes back
/// as [FlowEffect]s for the controller to carry out.
///
/// Start, Plan, the block and the closing step are modelled; the re-entry
/// card, pause and re-asks are later work packages and are not modelled yet.
library;

import 'plan.dart';
import 'screen_spec.dart';

class FlowState {
  const FlowState({
    required this.screen,
    this.planText = '',
    this.savedText,
  });

  factory FlowState.initial() => const FlowState(screen: ScreenId.start);

  final ScreenId screen;

  /// The plan in force: the pre-fill while on Plan, the confirmed text after.
  final String planText;

  /// The sentence just saved, shown once on Start. Null otherwise.
  final String? savedText;
}

sealed class FlowEvent {
  const FlowEvent();
}

/// Start to Plan, carrying the pre-filled first move.
class Begin extends FlowEvent {
  const Begin(this.prefill);
  final String prefill;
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
    FlowStep to(ScreenId id, {String? plan}) =>
        FlowStep(s, FlowState(screen: id, planText: plan ?? s.planText));

    switch (s.screen) {
      case ScreenId.start:
        return switch (e) {
          Begin(:final prefill) => to(ScreenId.plan, plan: prefill),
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
      case ScreenId.block:
        return switch (e) {
          BlockFinished() => to(ScreenId.closing),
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
      FlowState(screen: ScreenId.block, planText: text),
      [SaveLastPlan(text)],
    );
  }
}
