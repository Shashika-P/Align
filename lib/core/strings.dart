/// Every user-visible string in the app, in one file.
///
/// UX rule 4: nothing here contains failure, score or streak vocabulary.
/// `test/copy_test.dart` scans this file and fails the build if it does.
/// The rule exists because the person opens this app on the days when they are
/// already telling themselves they are behind, and the app must not join in.
///
/// Two further bans arrived with the Sport track:
///   INV-6  no global comparison. No norm, percentile or leaderboard figure
///          appears beside anyone's own result.
///   INV-7  no performance claim. Align prepares; it does not train. The words
///          *train, improve your, faster reflexes, sharper, boost, enhance
///          your* are banned outright — the evidence that perceptual drills
///          transfer to real sporting performance does not support them, and
///          claiming otherwise is the dopamine mistake in a tracksuit.
class S {
  // --- picker (kept for the Ledger and Settings screens until WP5/WP6) ---
  static const pickerBack = 'Back';

  // --- the closing retrieval (return screen; WP3/WP4 replace it) ---
  static const closingRecallTitle = 'Without looking.';
  static const closingRecallBody =
      'One thing you can say now that you could not an hour ago.';
  static const closingRecallHint = 'A sentence is plenty';
  static const closingStuckTitle = 'One line.';
  static const closingStuckBody = 'Which step did you get stuck on?';
  static const closingStuckHint = 'So next time starts there';
  static const closingSkip = 'Nothing comes to mind';
  static const closingDone = 'That is the part that stays.';

  // --- hand-off ---
  static const handoffConfirm = 'I’m ready';

  // --- the ledger ---
  static const ledgerTitle = 'What you have kept';
  static const ledgerOpen = 'What you have kept';
  static const ledgerEmpty =
      'This fills up with whatever you can say at the end of a block. Nothing '
      'here is counted, compared, or taken away.';
  static const ledgerTally = '{blocks} blocks · {time}';
  /// Per entry, never aggregated. The rule that keeps this a record rather
  /// than a score: there is no total, no average and no longest. An aggregate
  /// is a number to optimise, and a number to optimise is the thing this screen
  /// was built to avoid.
  static const ledgerHeld = 'still there {days} days later';

  static const ledgerClear = 'Clear what you have kept';
  static const settingsClearSure = 'Tap again and it is gone';
  static const ledgerToday = 'today';
  static const ledgerYesterday = 'yesterday';
  static const ledgerDaysAgo = '{n} days ago';
  static const ledgerWeeksAgo = '{n} weeks ago';

  // --- the daily cue ---
  static const cueTitle = 'What time do you usually try to study?';
  static const cueBody =
      'One reminder a day at that time, carrying whatever you last wrote. '
      'Nothing else, ever.';
  static const cueNotNow = 'No reminders';
  static const cueAnother = 'Another time';
  static const cueSet = 'Set for {time}';
  static const settingsCue = 'Daily reminder';
  static const settingsCueOff = 'Off';

  // --- the export ---
  static const exportTitle = 'What I kept';
  static const exportShare = 'Share this';
  static const exportFooter = 'Align';

  // --- settings ---
  static const settingsTitle = 'Align';
  static const settingsBlock = 'Block length';
  static const settingsSound = 'Sound';
  static const settingsHaptics = 'Vibration';
  static const settingsReduceMotion = 'Reduce motion';
  // --- the target field: say it, do not find it in a list ---
  //
  // Twenty-two protocols is a good library and a bad menu. The question is
  // deliberately about the work rather than about the app: "Which warm-up?"
  // asks somebody to know how Align is organised, and "What are you about to
  // work on?" asks them something they already know the answer to.

  // --- blocks that end when the work does ---
  //
  // "Until it's done" is a vague goal, and vague goals lose to specific ones.
  // So choosing it does not remove the question, it changes it: not how long,
  // but what *done* looks like. Naming the finish line is the whole feature —
  // without it this is just an app with the timer taken out.
  static const settingsUntilDone = 'Until it is done';
  static const settingsBlockWhy =
      'A length, or no length. Either way the block ends and the phone goes '
      'down.';
  // Counting *up*, not down. A number going down is a deadline; a number going
  // up is a record of what you have already done.
  // --- spaced retrieval of the person's own sentences ---
  //
  // Two answers, neither of them scored. "Not any more" is the more useful of
  // the two and the copy is careful not to imply otherwise: an item that has
  // gone is an item the app now knows what to do with, which is the whole
  // point of asking.
  static const reviewTitle = 'Still there?';
  static const reviewWhy = 'From {when}. Say it before you look.';
  static const reviewYes = 'Yes';
  static const reviewNo = 'Not any more';
  /// The concrete learning benefit, stated as a fact about the person.
  ///
  /// Carpenter's review found that telling students retrieval works does not
  /// change what they do, and that letting them experience it working does not
  /// either — but that **individualised feedback showing concrete learning
  /// benefit** does. This line is that feedback, and it is the whole of it.
  ///
  /// It survives INV-7 because of one distinction the invariants never drew:
  /// a claim about the app is a claim; a record of what the person did is not.
  /// Align is not mentioned, no mechanism is credited, and nothing is compared
  /// to anybody.
  static const reviewSpan =
      'You wrote that {days} days ago, and it is still there.';

  /// For the same day, where a span would be silly.
  static const reviewSpanFirst = 'That is one you have kept.';

  static const reviewGoneWhy =
      'That is the best first move you have. It comes back faster the second '
      'time.';

  static const settingsReview = 'Ask about older sentences';
  static const reviewSettingWhy =
      'One line you wrote on an earlier day, offered while you decide what to '
      'do first. Nothing ever piles up.';
  static const paceOff = 'Never';
  static const paceLight = 'Now and then';
  static const paceSteady = 'Steady';
  static const paceThorough = 'Often';
  static const paceOffWhy = 'The Ledger stays a record.';
  static const paceLightWhy = 'One, on long gaps.';
  static const paceSteadyWhy = 'Up to two, gaps that widen.';
  static const paceThoroughWhy =
      'Up to three, shorter gaps. For a course with an exam at the end.';

  static const settingsAbout = 'About';
  static const settingsWhy = 'Read why this works';

  // --- why it works: offered once, after a block has been finished ---
  //
  // Placed *after* the experience on purpose. Told first, this is a claim
  // somebody has to take on trust and skip past to reach the app. Told after
  // an hour they actually got through, it is an explanation of something they
  // have already felt — and an explanation is the part people screenshot.
  //
  // The last two sentences of `whyThree` are the ones that keep INV-7. The
  // honest account of Align is that it moved a cost, not that it changed
  // anybody, and the moment the app starts implying otherwise it has joined
  // the category it was written against.
  static const whyTitle = 'The switch you did not make';
  static const whyKicker = 'Two minutes of reading, offered once.';

  static const whyOneLabel = 'the switch';
  static const whyOne =
      'Moving between two kinds of task is not a decision, it is a '
      'reconfiguration. Rogers and Monsell timed it: even when people knew '
      'the switch was coming and were given time to prepare, the first '
      'stretch after it stayed slower than the rest. That cost is usually '
      'paid inside the first ten minutes of studying, while you are already '
      'trying to work.';

  static const whyTwoLabel = 'the residue';
  static const whyTwo =
      'Leroy named the other half of it. Part of your attention stays with '
      'the previous task, particularly when you left that task unfinished, '
      'so opening a book straight after a phone is not a beginning. It is a '
      'second task running on whatever capacity the first one did not give '
      'back.';

  static const whyThreeLabel = 'the three minutes';
  static const whyThree =
      'The warm-up moved that reconfiguration to before the hour instead of '
      'inside it, and the sentence you wrote gave the first minute somewhere '
      'to go. Nothing about you changed. The switch happened somewhere it '
      'cost less.';

  static const whyFooter =
      'That is the whole idea. There is nothing else here to unlock.';
  static const whyClose = 'Back';

  static const aboutBody =
      'Three minutes to change gear, then a plan, then the phone goes down.\n\n'
      'Align does not block other apps. It only closes itself, so the one '
      'thing you can open right now is the one thing that will not help.\n\n'
      'The sport modes are a warm-up, the same way a few throw-downs before an '
      'innings are a warm-up. They get you ready for the next hour. They are '
      'not practice and they do not stand in for it.\n\n'
      'No account. No internet. Nothing leaves this phone.';

  static String fill(String template, Map<String, String> values) {
    var out = template;
    values.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }
}
