/// The tagged strings registry (ARC-04, FR-CPY-02).
///
/// Every user-visible string of the v4 app is an entry here: its text and the
/// permitted-statement tag it belongs to. The kinds are defined in
/// `docs/COPY_STATEMENTS.md`, which is the source of truth for the copy-lint
/// (`test/support/copy_lint.dart`). A string without a tag does not compile,
/// and a tag the lint does not allow fails the build.
///
/// `lib/core/strings.dart` (class `S`) is the legacy table. It is untagged,
/// frozen, and may only shrink; nothing new goes there.
///
/// Pure Dart on purpose: the lint reads this file without a Flutter binding.
library;

/// Permitted-statement kinds (PS-01..PS-09) plus `label` for plain control
/// labels. PS-10 (research statements) is deliberately absent: it is
/// prohibited unless the owner rules otherwise.
enum PsTag {
  /// The person's own record.
  ps01('ps01'),

  /// What a step is, how long, how to skip.
  ps02('ps02'),

  /// The method as an instruction, no outcome.
  ps03('ps03'),

  /// The tool's limits.
  ps04('ps04'),

  /// Privacy facts.
  ps05('ps05'),

  /// Why the picker asks.
  ps06('ps06'),

  /// Breathing instruction, no effect claimed.
  ps07('ps07'),

  /// Neutral recall marking.
  ps08('ps08'),

  /// Reminders chosen by the person.
  ps09('ps09'),

  /// A plain control label: at most three words, not a sentence.
  label('label');

  const PsTag(this.id);

  final String id;
}

class CopyEntry {
  const CopyEntry(this.key, this.text, this.tag);

  final String key;
  final String text;
  final PsTag tag;
}

class Copy {
  const Copy._();

  // Start
  static const startBegin = CopyEntry('start.begin', 'Begin', PsTag.label);
  static const startSettings =
      CopyEntry('start.settings', 'Settings', PsTag.label);

  // Plan
  static const planTitle =
      CopyEntry('plan.title', 'Your first move', PsTag.label);
  static const planConfirm = CopyEntry('plan.confirm', 'Begin', PsTag.label);
  static const planSkip = CopyEntry('plan.skip', 'Skip', PsTag.label);

  /// The one neutral default first move (FR-PLN-02): step one of the existing
  /// recall method, an instruction with no outcome (PS-03).
  static const planNeutralDefault = CopyEntry(
    'plan.neutralDefault',
    'Close everything. Write what you already remember.',
    PsTag.ps03,
  );

  // Re-entry card (FR-OPN-01, FR-OPN-02). The days line is a template: the
  // screen fills {days}, which is one entry's own age (PS-01).
  static const reentryTitle =
      CopyEntry('reentry.title', 'Last time', PsTag.label);
  static const reentryTiming = CopyEntry(
    'reentry.timing',
    'About 10 seconds. You can skip this.',
    PsTag.ps02,
  );
  static const reentryWroteToday =
      CopyEntry('reentry.wroteToday', 'You wrote this today.', PsTag.ps01);
  static const reentryWroteYesterday = CopyEntry(
    'reentry.wroteYesterday',
    'You wrote this yesterday.',
    PsTag.ps01,
  );
  static const reentryWroteDays = CopyEntry(
    'reentry.wroteDays',
    'You wrote this {days} days ago.',
    PsTag.ps01,
  );
  static const reentrySkip = CopyEntry('reentry.skip', 'Skip', PsTag.label);
  static const reentryBack = CopyEntry('reentry.back', 'Back', PsTag.label);
  static const reentryBreathe =
      CopyEntry('reentry.breathe', 'Breathe slowly', PsTag.label);

  // Breathing offer (FR-OPN-05): instruction only, no effect claimed (PS-07).
  static const breathingInstruction = CopyEntry(
    'breathing.instruction',
    'Here is a slow breathing pace to follow. Skip any time.',
    PsTag.ps07,
  );
  static const breathingIn = CopyEntry('breathing.in', 'In', PsTag.label);
  static const breathingOut = CopyEntry('breathing.out', 'Out', PsTag.label);
  static const breathingBack =
      CopyEntry('breathing.back', 'Back to it', PsTag.label);

  // Block
  static const blockStatement = CopyEntry(
    'block.statement',
    'This app locks only itself. It does not block other apps.',
    PsTag.ps04,
  );
  static const blockFinish = CopyEntry('block.finish', 'Finish', PsTag.label);
  static const blockExit = CopyEntry('block.exit', 'Exit', PsTag.label);
  static const blockPause = CopyEntry('block.pause', 'Pause', PsTag.label);

  // Paused, interrupted or restored (FR-BLK-03, FR-BLK-04): neutral, no time
  // number, no verdict.
  static const pausedByPerson = CopyEntry(
    'paused.byPerson',
    'Paused. Your place is kept.',
    PsTag.ps02,
  );
  static const pausedInterrupted = CopyEntry(
    'paused.interrupted',
    'You were away. Your place is kept.',
    PsTag.ps02,
  );
  static const pausedResume = CopyEntry('paused.resume', 'Resume', PsTag.label);
  static const pausedEnd = CopyEntry('paused.end', 'End block', PsTag.label);
  static const pausedExit = CopyEntry('paused.exit', 'Exit', PsTag.label);

  // Closing
  static const closingExit = CopyEntry('closing.exit', 'Back', PsTag.label);
  static const closingPrompt = CopyEntry(
    'closing.prompt',
    'Write one sentence about what you worked on.',
    PsTag.ps03,
  );
  static const closingSave = CopyEntry('closing.save', 'Save', PsTag.label);
  static const closingNothing = CopyEntry(
    'closing.nothing',
    'Nothing comes to mind',
    PsTag.ps02,
  );
  static const closingSkip = CopyEntry('closing.skip', 'Skip', PsTag.label);
  static const startSaved = CopyEntry(
    'start.saved',
    'Saved on this device.',
    PsTag.ps05,
  );

  // Settings (placeholder until WP6)
  static const settingsTitle =
      CopyEntry('settings.title', 'Settings', PsTag.label);
  static const settingsPrivacy = CopyEntry(
    'settings.privacy',
    'Everything stays on this device. This app has no internet access.',
    PsTag.ps05,
  );
  static const settingsBack = CopyEntry('settings.back', 'Back', PsTag.label);

  // Plan exit
  static const planBack = CopyEntry('plan.back', 'Back', PsTag.label);

  static const all = <CopyEntry>[
    startBegin,
    startSettings,
    planTitle,
    planConfirm,
    planSkip,
    planBack,
    planNeutralDefault,
    reentryTitle,
    reentryTiming,
    reentryWroteToday,
    reentryWroteYesterday,
    reentryWroteDays,
    reentrySkip,
    reentryBack,
    reentryBreathe,
    breathingInstruction,
    breathingIn,
    breathingOut,
    breathingBack,
    blockStatement,
    blockFinish,
    blockExit,
    blockPause,
    pausedByPerson,
    pausedInterrupted,
    pausedResume,
    pausedEnd,
    pausedExit,
    closingExit,
    closingPrompt,
    closingSave,
    closingNothing,
    closingSkip,
    startSaved,
    settingsTitle,
    settingsPrivacy,
    settingsBack,
  ];
}
