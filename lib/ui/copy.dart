/// The tagged strings registry (ARC-04, FR-CPY-02).
///
/// Every user-visible string of the v4 app is an entry here: its text and the
/// permitted-statement tag it belongs to. The kinds are defined in
/// `docs/COPY_STATEMENTS.md`, which is the source of truth for the copy-lint
/// (`test/support/copy_lint.dart`). A string without a tag does not compile,
/// and a tag the lint does not allow fails the build.
///
/// The untagged legacy table is gone (WP6): there is nowhere else for a string
/// to live.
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
  const CopyEntry(this.key, this._text, this.tag);

  final String key;
  final String _text;
  final PsTag tag;

  /// The words shown. [Copy.debugTransform] is a test seam (a long
  /// pseudo-locale, NFR-I18N-02); it is null in the app.
  String get text => Copy.debugTransform?.call(_text) ?? _text;
}

class Copy {
  const Copy._();

  /// Test seam: when set, every registry string is passed through it. Never set
  /// outside tests.
  static String Function(String text)? debugTransform;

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

  // Re-asks (FR-CLS-05, FR-LED-04). The prompt templates are filled with one
  // entry's own date and the plan saved with it (PS-01); nothing here counts
  // or lists what is due (FR-LED-06).
  static const reaskPromptPlan = CopyEntry(
    'reask.promptPlan',
    'On {date} you planned: {plan}',
    PsTag.ps01,
  );
  static const reaskPromptDate = CopyEntry(
    'reask.promptDate',
    'On {date} you wrote a sentence.',
    PsTag.ps01,
  );
  static const reaskAsk = CopyEntry(
    'reask.ask',
    'Write the sentence as far as you remember it.',
    PsTag.ps03,
  );

  /// The shorter question, after a reset (FR-LED-04).
  static const reaskAskShort = CopyEntry(
    'reask.askShort',
    'Write what you remember, even a few words.',
    PsTag.ps03,
  );
  static const reaskCue = CopyEntry(
    'reask.cue',
    'It began: {cue}',
    PsTag.ps01,
  );
  static const reaskAttempt =
      CopyEntry('reask.attempt', 'Show it', PsTag.label);
  static const reaskSkip = CopyEntry('reask.skip', 'Skip', PsTag.label);
  static const reaskSkipThese =
      CopyEntry('reask.skipThese', 'Skip these', PsTag.label);
  static const reaskBack = CopyEntry('reask.back', 'Back', PsTag.label);
  static const revealLead = CopyEntry(
    'reveal.lead',
    'This is what you wrote.',
    PsTag.ps01,
  );
  static const revealRemembered =
      CopyEntry('reveal.remembered', 'I remembered it', PsTag.ps08);
  static const revealNotRemembered =
      CopyEntry('reveal.notRemembered', 'I did not remember it', PsTag.ps08);
  static const revealNext = CopyEntry('reveal.next', 'Next', PsTag.label);

  // Settings (FR-SET-01): the Ledger link, the reminder time, sound, vibration,
  // reduce motion, the About link and data deletion; nothing else.
  static const settingsTitle =
      CopyEntry('settings.title', 'Settings', PsTag.label);
  static const settingsPrivacy = CopyEntry(
    'settings.privacy',
    'Everything stays on this device. This app has no internet access.',
    PsTag.ps05,
  );
  static const settingsBack = CopyEntry('settings.back', 'Back', PsTag.label);
  static const settingsLedger =
      CopyEntry('settings.ledger', 'Your sentences', PsTag.label);
  static const settingsAbout =
      CopyEntry('settings.about', 'About this app', PsTag.label);
  static const settingsSound =
      CopyEntry('settings.sound', 'Sound', PsTag.label);
  static const settingsHaptics =
      CopyEntry('settings.haptics', 'Vibration', PsTag.label);
  static const settingsReduceMotion =
      CopyEntry('settings.reduceMotion', 'Reduce motion', PsTag.label);

  // The reminder (FR-CUE-01): chosen by the person, once. The explanation says
  // what is sent and nothing about what the lock screen shows.
  static const settingsCue = CopyEntry('settings.cue', 'Reminder', PsTag.label);
  static const settingsCueOff =
      CopyEntry('settings.cueOff', 'Off', PsTag.label);
  static const settingsCueExplain = CopyEntry(
    'settings.cueExplain',
    'One quiet reminder a day, at the time you pick. It shows your last '
        'first move.',
    PsTag.ps09,
  );
  static const settingsCueSet =
      CopyEntry('settings.cueSet', 'Remind me at {time}.', PsTag.ps09);
  static const settingsMigration = CopyEntry(
    'settings.migration',
    'Your earlier sentences are still on this device. '
        'Opening the app again will retry moving them.',
    PsTag.ps05,
  );

  // A time of day, filled with an hour (1-12) and two-digit minutes.
  static const timeAm = CopyEntry('time.am', '{hour}:{minute} am', PsTag.ps09);
  static const timePm = CopyEntry('time.pm', '{hour}:{minute} pm', PsTag.ps09);

  // The notification itself (FR-CUE-02). The body is the person's own last
  // plan and is not a registry string; nothing here says it is hidden.
  static const cueTitle =
      CopyEntry('cue.title', 'Your first move', PsTag.label);
  static const cueChannelName =
      CopyEntry('cue.channelName', 'Reminder', PsTag.label);
  static const cueChannelDescription = CopyEntry(
    'cue.channelDescription',
    'One quiet reminder a day, at the time you chose.',
    PsTag.ps09,
  );

  // The About screen (FR-WHY-01). Every sentence is a permitted kind and is
  // listed in docs/WHY_AUDIT.md; a test holds the two together.
  static const whyTitle = CopyEntry('why.title', 'About this app', PsTag.label);
  static const whyClose = CopyEntry('why.close', 'Back', PsTag.label);
  static const whyPlan = CopyEntry(
    'why.plan',
    'You choose one first move, work in a timed block, then write one '
        'sentence.',
    PsTag.ps02,
  );
  static const whyAsks = CopyEntry(
    'why.asks',
    'A sentence you wrote earlier can be asked again later. You can skip any '
        'of them.',
    PsTag.ps02,
  );
  static const whyLimits = CopyEntry(
    'why.limits',
    'This app locks only itself. It does not block other apps.',
    PsTag.ps04,
  );
  static const whyPrivacy = CopyEntry(
    'why.privacy',
    'Everything stays on this device. This app has no internet access.',
    PsTag.ps05,
  );
  static const whySkip = CopyEntry(
    'why.skip',
    'You can skip a step or leave at any time.',
    PsTag.ps02,
  );

  // The age picker (FR-AGE-04), behind a flag that ships off.
  static const ageTitle = CopyEntry('age.title', 'Your age group', PsTag.label);
  static const agePurpose = CopyEntry(
    'age.purpose',
    'This sets wording and length. It is saved only on this device.',
    PsTag.ps06,
  );
  static const ageBand1315 = CopyEntry('age.band1315', '13-15', PsTag.label);
  static const ageBand1618 = CopyEntry('age.band1618', '16-18', PsTag.label);
  static const ageBand19Plus =
      CopyEntry('age.band19plus', '19 and over', PsTag.label);
  static const ageSkip = CopyEntry('age.skip', 'Skip', PsTag.label);

  // The film-strip export (OD-07), kept as plain labels.
  static const exportTitle =
      CopyEntry('export.title', 'What I kept', PsTag.label);
  static const exportShare =
      CopyEntry('export.share', 'Share this', PsTag.label);
  static const exportFooter = CopyEntry('export.footer', 'Align', PsTag.label);

  // Data deletion (DR-05): two steps on the screen, the first asks, the second
  // deletes. Plain words; nothing here says what the person did or did not do.
  static const settingsDeleteAll =
      CopyEntry('settings.deleteAll', 'Delete all data', PsTag.label);
  static const settingsDeleteAsk = CopyEntry(
    'settings.deleteAsk',
    'Delete everything this app has saved on this device? '
        'This cannot be undone.',
    PsTag.ps05,
  );
  static const settingsDeleteConfirm =
      CopyEntry('settings.deleteConfirm', 'Delete it all', PsTag.label);
  static const settingsDeleteKeep =
      CopyEntry('settings.deleteKeep', 'Keep it', PsTag.label);

  // The Ledger screen (FR-LED-07): the person's own sentences, nothing
  // combined, nothing counted. Per-entry facts only (CON-13).
  static const ledgerTitle =
      CopyEntry('ledger.title', 'Your sentences', PsTag.label);
  static const ledgerBack = CopyEntry('ledger.back', 'Back', PsTag.label);
  static const ledgerEmpty =
      CopyEntry('ledger.empty', 'No sentences saved yet.', PsTag.ps01);
  static const ledgerPlan =
      CopyEntry('ledger.plan', 'You planned: {plan}', PsTag.ps01);
  static const ledgerDelete = CopyEntry('ledger.delete', 'Delete', PsTag.label);
  static const ledgerDeleteAsk = CopyEntry(
    'ledger.deleteAsk',
    'Delete this sentence? This cannot be undone.',
    PsTag.ps05,
  );
  static const ledgerDeleteConfirm =
      CopyEntry('ledger.deleteConfirm', 'Delete it', PsTag.label);
  static const ledgerDeleteKeep =
      CopyEntry('ledger.deleteKeep', 'Keep it', PsTag.label);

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
    reaskPromptPlan,
    reaskPromptDate,
    reaskAsk,
    reaskAskShort,
    reaskCue,
    reaskAttempt,
    reaskSkip,
    reaskSkipThese,
    reaskBack,
    revealLead,
    revealRemembered,
    revealNotRemembered,
    revealNext,
    closingExit,
    closingPrompt,
    closingSave,
    closingNothing,
    closingSkip,
    startSaved,
    settingsTitle,
    settingsPrivacy,
    settingsBack,
    settingsLedger,
    settingsAbout,
    settingsSound,
    settingsHaptics,
    settingsReduceMotion,
    settingsCue,
    settingsCueOff,
    settingsCueExplain,
    settingsCueSet,
    settingsMigration,
    timeAm,
    timePm,
    cueTitle,
    cueChannelName,
    cueChannelDescription,
    whyTitle,
    whyClose,
    whyPlan,
    whyAsks,
    whyLimits,
    whyPrivacy,
    whySkip,
    ageTitle,
    agePurpose,
    ageBand1315,
    ageBand1618,
    ageBand19Plus,
    ageSkip,
    exportTitle,
    exportShare,
    exportFooter,
    settingsDeleteAll,
    settingsDeleteAsk,
    settingsDeleteConfirm,
    settingsDeleteKeep,
    ledgerTitle,
    ledgerBack,
    ledgerEmpty,
    ledgerPlan,
    ledgerDelete,
    ledgerDeleteAsk,
    ledgerDeleteConfirm,
    ledgerDeleteKeep,
  ];

  /// Fills `{name}` placeholders in a registry template.
  static String fill(String template, Map<String, String> values) {
    var out = template;
    values.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }

  /// A time of day as the person reads it, like "7:00 pm".
  static String timeOfDay(int hour, int minute) => fill(
        hour < 12 ? timeAm.text : timePm.text,
        {
          'hour': '${hour % 12 == 0 ? 12 : hour % 12}',
          'minute': minute.toString().padLeft(2, '0'),
        },
      );
}
