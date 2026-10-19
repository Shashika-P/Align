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
  // --- opening question ---
  static const moodQuestion = 'How’s your head right now?';
  static const moodBuzzing = 'Buzzing';
  static const moodFoggy = 'Foggy';

  // --- v6: the start screen ---
  //
  // One field and one button. The field is pre-filled with last time's answer,
  // so the common case is pressing Begin and nothing else. Begin works on an
  // empty field too — being stalled at the door is the opposite of the job.
  static const startTitle = 'What are you working on?';
  static const startHint = 'Calculus past paper';
  static const startBegin = 'Begin';
  static const startLibrary = 'Pick a warm-up instead';

  /// What the router chose, stated once, quietly, under the field. It is a
  /// confirmation and not a question — the protocol is never a decision the
  /// person has to make.
  static const startRoutedTo = '{name} · {minutes}';

  // --- v7: guidance. Every phase says what it is, how long, and why ---
  //
  // Maister: uncertain waits feel longer than known finite ones, and
  // unexplained waits feel longer than explained ones. Nielsen puts the
  // threshold at ten seconds — past that, attention is lost without a
  // percent-done indicator and a time estimate. Align's phases ran twenty to
  // forty seconds with neither, which is the whole of "I am dumbfounded
  // waiting there".
  static const phaseSettle = 'Settling';
  static const phaseSettleWhy =
      'Slow breathing drops your heart rate. It is the fastest way to change '
      'gear.';
  static const phaseSighWhy =
      'Two breaths in, one long one out. It takes the edge off quickly.';
  static const phaseWake = 'Waking up';
  static const phaseWakeWhy = 'A few quick reactions to shake off the slow start.';
  static const phaseHold = 'Holding';
  static const phaseHoldWhy =
      'Holding a short sequence wakes up working memory.';
  static const phaseGoNoGoWhy =
      'Going on one signal and holding on another sets up stopping power.';
  static const phaseTrack = 'Tracking';
  static const phaseTrackWhy =
      'Following something with your eyes settles them before play.';
  static const phaseReadWhy =
      'Reading it early is the part that matters in the middle.';
  static const phaseTempo = 'Timing';
  static const phaseTempoWhy = 'Matching a rhythm settles your timing.';
  static const phaseAim = 'Aiming';
  static const phaseAimWhy = 'A steady hold before a steady shot.';
  static const phasePlan = 'Your plan';
  static const phasePlanWhy =
      'One method for the next stretch, so you are not deciding at the desk.';

  /// Always present, always the same size. A phase somebody cannot leave is a
  /// phase they resent, and the ones that matter are short enough that nobody
  /// needs to.
  static const phaseSkip = 'Skip';
  static const phaseSeconds = '{s}s';

  // --- v7: the method for the hour ---
  static const planMethodTitle = 'Here is the hour';
  static const planMethodStart = 'Start';
  static const planStepMinutes = '{n} min';
  static const blockStepLabel = 'Step {n} of {total}';

  // --- v6: the plan ---
  static const planSubtitle = 'For the next {minutes} minutes.';
  static const planWhy = 'The small one. The one that takes ten seconds.';
  static const planAnother = 'Another';
  static const planObstacleOffer = '…and what might pull me away';

  static const libraryTitle = 'The warm-ups';

  // --- picker ---
  static const pickerStudy = 'Study';
  static const pickerSport = 'Sport';
  static const pickerBack = 'Back';

  // --- continuity (v1.1) ---

  /// The personalised feedback loop. Carpenter's review found that telling
  /// students a technique works does not change what they do — but showing
  /// them what it produced for them does. This line is that, and it is the
  /// only evidence the app ever offers.
  static const continuityRecall = 'Last time you finished with: {recall}';

  // --- first moves ---
  static const movesLabel = 'Or take one of these';
  static const movesIllusion = 'Reading it again feels like more than it is.';

  // --- the closing retrieval ---
  static const closingRecallTitle = 'Without looking.';
  static const closingRecallBody =
      'One thing you can say now that you could not an hour ago.';
  static const closingRecallHint = 'A sentence is plenty';
  static const closingStuckTitle = 'One line.';
  static const closingStuckBody = 'Which step did you get stuck on?';
  static const closingStuckHint = 'So next time starts there';
  static const closingSkip = 'Nothing comes to mind';
  static const closingDone = 'That is the part that stays.';

  // --- breath ---
  static const groundingHint = 'Tap at the top and the bottom of the breath.';

  // --- span path ---
  static const activationIntro = 'Watch the path.';
  static const activationRecall = 'Now trace it.';
  static const activationReplay = 'Watch it once more.';
  static const activationEase = 'Let’s take that one gently.';
  static const activationClosing = 'One more, easy.';
  static const activationNice = 'Yes.';

  // --- lights out ---
  static const lightsIntro = 'Wait for the lights to go out.';
  static const lightsEarly = 'Before the lights. Wait for it.';
  static const lightsGuess = 'That one was a guess — nobody sees that fast.';
  static const lightsGood = 'Clean.';
  static const lightsQuickForYou = 'Quicker than your own usual.';
  static const lightsMissed = 'Take the next one.';
  static const lightsUnit = 'ms';

  // --- occlusion ---
  static const occlusionIntro = 'Watch it out of the hand.';
  static const occlusionPredict = 'Where does it arrive?';
  static const occlusionGood = 'Read it well.';
  static const occlusionLineRight = 'Line was right.';
  static const occlusionTimingRight = 'Timing was right.';
  static const occlusionAgain = 'Again.';
  static const occlusionClosing = 'One more, gently.';

  // --- pursuit / head coupling ---
  static const pursuitIntroGyro =
      'Hold the phone up. Keep it pointed at the ball by turning — not with '
      'your thumb.';
  static const pursuitIntroTouch = 'Keep your finger on the ball.';
  static const pursuitHeld = 'You stayed with it.';
  static const pursuitMost = 'Most of the way with it.';
  static const pursuitSettles = 'It settles quickly.';

  // --- cyclic sigh / reset ---
  static const sighInOne = 'In';
  static const sighInTwo = 'And a little more';
  static const sighOut = 'Out, slowly';
  static const sighIntro = 'Two breaths in, one long one out.';
  static const resetOffer = 'Let’s take the long way in.';

  // --- go / no-go ---
  static const goNoGoIntro = 'Go on the filled circle. Hold on the hollow one.';
  static const goNoGoWent = 'Yes, that one.';
  static const goNoGoHeld = 'Good hold.';
  static const goNoGoWentOnHold = 'That one was for holding.';
  static const goNoGoStayed = 'That one was to go.';
  static const goNoGoClosing = 'One more, go on it.';

  // --- multiple object tracking ---
  static const motIntro = 'Keep these ones.';
  static const motMove = 'Follow them.';
  static const motPick = 'Which ones were marked?';
  static const motAll = 'All of them.';
  static const motSome = 'You had {n} of them.';
  static const motClosing = 'One more, fewer to hold.';

  // --- tempo ---
  static const tempoIntro = 'Tap with it.';
  static const tempoLoose = 'It comes together as you go.';
  static const tempoClose = 'Mostly with it.';
  static const tempoTight = 'Right on it.';

  // --- aim and hold ---
  static const aimIntro = 'A finger on the target, and keep it still.';
  static const aimHolding = 'Hold.';
  static const aimReady = 'Now let go.';
  static const aimSent = 'Sent.';
  static const aimDrift = 'Settle, and start it again.';
  static const aimClosing = 'One more, a shorter hold.';

  // --- the re-entry ---
  static const reentryOffer = 'Twenty seconds?';
  static const reentryBreathe = 'Two breaths.';
  static const reentryBack = 'Back to it.';

  // --- hand-off ---
  static const handoffTitle = 'One thing.';
  static const handoffObstacleHint = 'Checking my phone';
  static const handoffObstacleWhy = 'Naming it is most of the work.';
  static const handoffMoveTitle = 'First move?';
  // Not "open the book to page 82" any more. That was a cue for rereading —
  // rated low utility, and the thing people already do too much of.
  static const handoffMoveHint = 'Write down what I already remember';
  static const handoffConfirm = 'I’m ready';

  /// INV-5, applied to the protocol itself. Three minutes with no way out is
  /// a trap, however short a one.
  static const leaveProtocol = 'Not now';

  // --- lockout ---
  static const lockoutHeadline = 'Time to run.';
  static const lockoutSee = 'See you in {minutes}.';
  static const lockoutRemaining = '{minutes} left';
  static const lockoutExit = 'Something came up — end the block';
  static const lockoutFocusMode = 'Silence notifications';
  static const lockoutNothingHere = 'Nothing here until then.';

  // --- the shape of a block ---
  //
  // A 45-minute block with one goal at the end of it is a distal goal, and
  // distal goals lost badly to proximal ones in the experiment this is built
  // on. These lines turn one goal into three.
  static const blockSegment = '{n} of {total}';

  static const blockBreakTitle = 'Break.';
  static const blockBreakBody =
      '{minutes} minutes. Away from the screen if you can manage it.';
  static const blockBreakSkip = 'Keep going instead';

  // --- return: the closing retrieval ---
  //
  // This replaced "Did it land?" outright. That question put a verdict on the
  // person at the moment they were most likely to be tired of themselves, and
  // it produced nothing. This one is about the material, and what it produces
  // is the only evidence the app ever shows anybody.

  // --- first run ---
  //
  // Not a carousel. One screen, two switches, one button, and then the
  // protocol — which is the actual onboarding, because the protocol explains
  // itself faster than any screen describing it could.
  static const onboardTitle = 'Three minutes, then you start.';
  static const onboardBody =
      'Align gets you ready for the thing you are about to do, then closes '
      'itself so you can go and do it.';
  static const onboardSoundWhy =
      'Ten quiet tones. They mix with whatever you are already playing.';
  static const onboardHapticsWhy =
      'Keeps the tempo when the screen is face down.';
  static const onboardStart = 'Begin';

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
  static const handoffDoneTitle = 'What does done look like?';
  static const handoffDoneHint = 'The three integrals are worked';
  static const handoffDoneWhy =
      'Name the finish line and you will know when you have crossed it.';
  static const handoffOpenSubtitle = 'For as long as it takes.';

  // Counting *up*, not down. A number going down is a deadline; a number going
  // up is a record of what you have already done.
  static const openElapsed = '{minutes} in';
  static const openJustStarted = 'No clock on this one.';
  static const openDone = 'It is done — close it out';
  static const openStillGoing = 'Still going?';
  static const openLong =
      'You have been at this a while. There is no prize for longer.';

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

  static const reviewGoneMove = 'Say back: {text}';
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
