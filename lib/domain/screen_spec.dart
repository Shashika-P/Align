/// Declared screen specs (ARC-06).
///
/// Each screen lists its inputs (id, kind, skippable, pre-filled, required) and
/// its exits. The flow-walk test follows the real state machine through these
/// specs and fails above two required inputs on any path (CON-11); the screen
/// tests then fail when a real widget tree holds an input or exit that its
/// spec does not declare. Neither check is trusted without the other.
library;

/// Every screen a person can see. The machine names screens only by this enum,
/// so a screen that is not here cannot be navigated to.
enum ScreenId {
  start,
  plan,
  reentry,
  breathing,
  block,
  paused,
  reask,
  reveal,
  closing,
  settings,
  ledger,

  /// The About screen, reached from Settings only (FR-WHY-02).
  why,

  /// The first-run age picker, behind a flag that ships off (FR-AGE-03).
  agePicker,
}

/// The events a control can fire, by name. The machine owns their meaning.
enum FlowEventKind {
  begin,
  planConfirmed,
  planSkipped,
  blockFinished,
  pauseBlock,
  resumeBlock,
  endBlock,
  attemptSubmitted,
  reaskSkipped,
  skipThese,
  markRemembered,
  markNotRemembered,
  reaskNext,
  sentenceSaved,
  nothingComesToMind,
  closingSkipped,
  reentrySkipped,
  openBreathing,
  openSettings,
  openLedger,
  openWhy,
  chooseAgeBand,
  deleteAll,
  exit,
}

enum InputKind { text, button, link }

/// One input on a screen.
///
/// [required] means an input that counts against the two-interaction ceiling
/// (R1 before the work, R2 after): one the person cannot leave alone. It may
/// not also be [prefilled] or [skippable]. A [primary] action that only moves
/// on (the Start button) is not an interaction in the SRS sense and is not
/// counted; counting is conservative otherwise, every required input on a
/// visited screen counts whichever branch is taken.
class InputSpec {
  const InputSpec(
    this.id,
    this.kind, {
    this.fires,
    this.required = false,
    this.skippable = false,
    this.prefilled = false,
    this.primary = false,
  });

  final String id;
  final InputKind kind;

  /// The event this control fires; null for a field.
  final FlowEventKind? fires;
  final bool required;
  final bool skippable;
  final bool prefilled;
  final bool primary;
}

enum ExitKind {
  /// A visible control on the screen.
  control,

  /// The OS back gesture. Allowed on the root screen only: leaving it leaves
  /// the app.
  systemBack,
}

class ExitSpec {
  const ExitSpec(this.id, this.kind);

  final String id;
  final ExitKind kind;
}

class ScreenSpec {
  const ScreenSpec({
    required this.id,
    required this.widget,
    required this.inputs,
    required this.exits,
    this.root = false,
  });

  final ScreenId id;

  /// The name of the widget class in `lib/ui/session/` that draws this screen.
  final String widget;
  final List<InputSpec> inputs;
  final List<ExitSpec> exits;
  final bool root;

  /// Problems with the spec itself, independent of any walk.
  List<String> problems() {
    final out = <String>[];
    for (final i in inputs) {
      if (i.required && i.prefilled) {
        out.add('${id.name}.${i.id}: a pre-filled input cannot be required');
      }
      if (i.required && i.skippable) {
        out.add('${id.name}.${i.id}: a skippable input cannot be required');
      }
    }
    if (exits.isEmpty) out.add('${id.name}: no exit declared (INV-5)');
    for (final e in exits) {
      if (e.kind == ExitKind.systemBack && !root) {
        out.add('${id.name}.${e.id}: system back is the exit of the root only');
      }
    }
    return out;
  }
}

class ScreenSpecs {
  const ScreenSpecs._();

  static const Map<ScreenId, ScreenSpec> all = {
    ScreenId.start: ScreenSpec(
      id: ScreenId.start,
      widget: 'StartScreen',
      root: true,
      inputs: [
        InputSpec(
          'start.begin',
          InputKind.button,
          fires: FlowEventKind.begin,
          primary: true,
        ),
        InputSpec(
          'start.settings',
          InputKind.link,
          fires: FlowEventKind.openSettings,
        ),
      ],
      exits: [ExitSpec('start.back', ExitKind.systemBack)],
    ),
    ScreenId.plan: ScreenSpec(
      id: ScreenId.plan,
      widget: 'PlanScreen',
      inputs: [
        InputSpec('plan.field', InputKind.text, prefilled: true),
        // R1. The one control that commits the first move.
        InputSpec(
          'plan.confirm',
          InputKind.button,
          fires: FlowEventKind.planConfirmed,
          required: true,
          primary: true,
        ),
        InputSpec(
          'plan.skip',
          InputKind.link,
          fires: FlowEventKind.planSkipped,
          skippable: true,
        ),
      ],
      exits: [ExitSpec('plan.back', ExitKind.control)],
    ),
    // The opening phase [OD-01] in v1: a card that asks for nothing (FR-OPN-01).
    // It ends by itself, so nothing here is required; skip is one tap.
    ScreenId.reentry: ScreenSpec(
      id: ScreenId.reentry,
      widget: 'ReentryScreen',
      inputs: [
        InputSpec(
          'reentry.skip',
          InputKind.link,
          fires: FlowEventKind.reentrySkipped,
          skippable: true,
        ),
        InputSpec(
          'reentry.breathe',
          InputKind.link,
          fires: FlowEventKind.openBreathing,
        ),
      ],
      exits: [ExitSpec('reentry.exit', ExitKind.control)],
    ),
    // The optional breathing offer (FR-OPN-05). Its one control is the exit.
    ScreenId.breathing: ScreenSpec(
      id: ScreenId.breathing,
      widget: 'BreathingScreen',
      inputs: [],
      exits: [ExitSpec('breathing.exit', ExitKind.control)],
    ),
    ScreenId.block: ScreenSpec(
      id: ScreenId.block,
      widget: 'BlockScreen',
      inputs: [
        InputSpec(
          'block.pause',
          InputKind.link,
          fires: FlowEventKind.pauseBlock,
        ),
        InputSpec(
          'block.finish',
          InputKind.button,
          fires: FlowEventKind.blockFinished,
          primary: true,
        ),
      ],
      exits: [ExitSpec('block.exit', ExitKind.control)],
    ),
    // Paused by the person, interrupted, or restored after a kill (FR-BLK-03,
    // FR-BLK-04). Nothing here is required; resume is the primary action and
    // end leaves for the closing step.
    ScreenId.paused: ScreenSpec(
      id: ScreenId.paused,
      widget: 'PausedScreen',
      inputs: [
        InputSpec(
          'paused.resume',
          InputKind.button,
          fires: FlowEventKind.resumeBlock,
          primary: true,
        ),
        InputSpec(
          'paused.end',
          InputKind.link,
          fires: FlowEventKind.endBlock,
        ),
      ],
      exits: [ExitSpec('paused.exit', ExitKind.control)],
    ),
    // A due sentence asked again (FR-CLS-05, SC-03 step 5). Nothing here is
    // required: the attempt can be left, the item skipped, or every remaining
    // item skipped at once. The original is not on this screen.
    ScreenId.reask: ScreenSpec(
      id: ScreenId.reask,
      widget: 'ReaskScreen',
      inputs: [
        InputSpec('reask.field', InputKind.text),
        InputSpec(
          'reask.attempt',
          InputKind.button,
          fires: FlowEventKind.attemptSubmitted,
          primary: true,
        ),
        InputSpec(
          'reask.skip',
          InputKind.link,
          fires: FlowEventKind.reaskSkipped,
          skippable: true,
        ),
        InputSpec(
          'reask.skipThese',
          InputKind.link,
          fires: FlowEventKind.skipThese,
          skippable: true,
        ),
      ],
      exits: [ExitSpec('reask.exit', ExitKind.control)],
    ),
    // The original, shown after an attempt (SC-03 step 6). Marking is optional.
    ScreenId.reveal: ScreenSpec(
      id: ScreenId.reveal,
      widget: 'RevealScreen',
      inputs: [
        InputSpec(
          'reveal.remembered',
          InputKind.button,
          fires: FlowEventKind.markRemembered,
        ),
        InputSpec(
          'reveal.notRemembered',
          InputKind.button,
          fires: FlowEventKind.markNotRemembered,
        ),
        InputSpec(
          'reveal.next',
          InputKind.link,
          fires: FlowEventKind.reaskNext,
          skippable: true,
          primary: true,
        ),
        InputSpec(
          'reveal.skipThese',
          InputKind.link,
          fires: FlowEventKind.skipThese,
          skippable: true,
        ),
      ],
      exits: [ExitSpec('reveal.exit', ExitKind.control)],
    ),
    ScreenId.closing: ScreenSpec(
      id: ScreenId.closing,
      widget: 'ClosingScreen',
      inputs: [
        InputSpec('closing.field', InputKind.text),
        // R2. Saving needs text, so a person who writes nothing is not made to
        // save anything: "nothing comes to mind" and skip are always there.
        InputSpec(
          'closing.save',
          InputKind.button,
          fires: FlowEventKind.sentenceSaved,
          required: true,
          primary: true,
        ),
        InputSpec(
          'closing.nothing',
          InputKind.button,
          fires: FlowEventKind.nothingComesToMind,
        ),
        InputSpec(
          'closing.skip',
          InputKind.link,
          fires: FlowEventKind.closingSkipped,
          skippable: true,
        ),
      ],
      exits: [ExitSpec('closing.exit', ExitKind.control)],
    ),
    // Settings, final (FR-SET-01): the Ledger link, the reminder time, sound,
    // vibration, reduce motion, the About link and data deletion. Nothing is
    // required. A reminder time is the opt-in (FR-CUE-01); the controls that
    // change a stored choice fire no flow event. Deleting is two steps on the
    // screen: the first control asks, the confirm control deletes, keep leaves
    // it (only the first is on the screen until it is tapped).
    ScreenId.settings: ScreenSpec(
      id: ScreenId.settings,
      widget: 'SettingsScreen',
      inputs: [
        InputSpec(
          'settings.ledger',
          InputKind.link,
          fires: FlowEventKind.openLedger,
        ),
        InputSpec(
          'settings.why',
          InputKind.link,
          fires: FlowEventKind.openWhy,
        ),
        InputSpec('settings.cue.0800', InputKind.button),
        InputSpec('settings.cue.1200', InputKind.button),
        InputSpec('settings.cue.1600', InputKind.button),
        InputSpec('settings.cue.1900', InputKind.button),
        InputSpec('settings.cue.2100', InputKind.button),
        InputSpec('settings.cue.off', InputKind.button),
        InputSpec('settings.sound', InputKind.button),
        InputSpec('settings.haptics', InputKind.button),
        InputSpec('settings.reduceMotion', InputKind.button),
        InputSpec('settings.deleteAll', InputKind.link),
        InputSpec(
          'settings.deleteConfirm',
          InputKind.link,
          fires: FlowEventKind.deleteAll,
        ),
        InputSpec('settings.deleteKeep', InputKind.button, skippable: true),
      ],
      exits: [ExitSpec('settings.back', ExitKind.control)],
    ),
    // The person's own sentences (FR-LED-07): sentence, date and the plan saved
    // with it, newest first. Deleting one is two steps on the screen, as in
    // Settings, and stays on this screen. Nothing is required.
    ScreenId.ledger: ScreenSpec(
      id: ScreenId.ledger,
      widget: 'LedgerScreen',
      inputs: [
        InputSpec('ledger.delete', InputKind.link),
        InputSpec('ledger.deleteConfirm', InputKind.link),
        InputSpec('ledger.deleteKeep', InputKind.button, skippable: true),
      ],
      exits: [ExitSpec('ledger.back', ExitKind.control)],
    ),
    // The About screen (FR-WHY-01, FR-WHY-02): audited sentences and one exit,
    // at the top. Never on a required path.
    ScreenId.why: ScreenSpec(
      id: ScreenId.why,
      widget: 'WhyScreen',
      inputs: [],
      exits: [ExitSpec('why.exit', ExitKind.control)],
    ),
    // The first-run age picker (FR-AGE-03, FR-AGE-04). Behind a flag that ships
    // off. Nothing is required: no option is preselected, choosing is optional
    // and skip leaves with nothing stored.
    ScreenId.agePicker: ScreenSpec(
      id: ScreenId.agePicker,
      widget: 'AgePickerScreen',
      inputs: [
        InputSpec(
          'agePicker.band.1315',
          InputKind.button,
          fires: FlowEventKind.chooseAgeBand,
          skippable: true,
        ),
        InputSpec(
          'agePicker.band.1618',
          InputKind.button,
          fires: FlowEventKind.chooseAgeBand,
          skippable: true,
        ),
        InputSpec(
          'agePicker.band.19plus',
          InputKind.button,
          fires: FlowEventKind.chooseAgeBand,
          skippable: true,
        ),
      ],
      exits: [ExitSpec('agePicker.skip', ExitKind.control)],
    ),
  };
}
