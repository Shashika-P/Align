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
  static const moodBuzzingHint = 'thoughts moving fast';
  static const moodFoggy = 'Foggy';
  static const moodFoggyHint = 'slow to get going';
  static const moodWound = 'Wound up';
  static const moodWoundHint = 'hard to settle';

  // --- picker ---
  static const pickerQuick = 'Quick ready';
  static const pickerStudy = 'Study';
  static const pickerSport = 'Sport';
  static const pickerRecent = 'Where you left off';
  static const pickerChange = 'Something else';
  static const pickerFirstRun = 'What are you getting ready for?';
  static const resumeStarting = 'Starting {name}';

  // --- continuity (v1.1) ---
  static const continuityLast = 'Last time: {plan}';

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
  static const handoffObstacleTitle = 'What will pull you away?';
  static const handoffObstacleHint = 'Checking my phone';
  static const handoffObstacleWhy = 'Naming it is most of the work.';
  static const handoffSubtitle = 'For the next {minutes} minutes.';
  static const handoffGoalHint = 'Finish chapter 4';
  static const handoffMoveTitle = 'First move?';
  static const handoffMoveHint = 'Open the book to page 82';
  static const handoffMoveWhy = 'The small one. The one that takes ten seconds.';
  static const handoffConfirm = 'I’m ready';

  // --- lockout ---
  static const lockoutHeadline = 'Time to run.';
  static const lockoutSee = 'See you in {minutes}.';
  static const lockoutRemaining = '{minutes} left';
  static const lockoutExit = 'Something came up — end the block';
  static const lockoutFocusMode = 'Silence notifications';
  static const lockoutNothingHere = 'Nothing here until then.';

  // --- return (v1.1 rewording) ---
  static const returnQuestion = 'How did that block go?';
  static const returnYes = 'It went';
  static const returnNo = 'Not really';
  static const returnSkip = 'Rather not say';
  static const returnAfterYes = 'Good. Same again when you need it.';
  static const returnAfterNo = 'That happens. The next one is its own thing.';
  static const returnAfterSkip = 'Fair enough.';

  // --- settings ---
  static const settingsTitle = 'Align';
  static const settingsBlock = 'Block length';
  static const settingsSound = 'Sound';
  static const settingsHaptics = 'Vibration';
  static const settingsReduceMotion = 'Reduce motion';
  static const settingsAbout = 'About';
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
