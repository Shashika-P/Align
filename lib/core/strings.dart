/// Every user-visible string in the app, in one file.
///
/// UX rule 4: nothing here contains failure, score or streak vocabulary.
/// `test/copy_test.dart` scans this file and fails the build if it does.
/// The rule exists because the user opens this app on the days when they are
/// already telling themselves they are behind, and the app must not join in.
class S {
  // --- mood ---
  static const moodQuestion = "How's your head right now?";
  static const moodBuzzing = 'Buzzing';
  static const moodBuzzingHint = 'thoughts moving fast';
  static const moodFoggy = 'Foggy';
  static const moodFoggyHint = 'slow to get going';

  // --- phase 1 ---
  static const groundingHint = 'Tap at the top and the bottom of the breath.';
  static const groundingHintQuiet = 'Just follow it.';

  // --- phase 2 ---
  static const activationIntro = 'Watch the path.';
  static const activationRecall = 'Now trace it.';
  static const activationReplay = 'Watch it once more.';
  static const activationEase = "Let's take that one gently.";
  static const activationClosing = 'One more, easy.';
  static const activationNice = 'Yes.';

  // --- phase 3 ---
  static const handoffTitle = 'One thing.';
  static const handoffSubtitle = 'For the next {minutes} minutes.';
  static const handoffGoalHint = 'Finish chapter 4';
  static const handoffMoveTitle = 'First move?';
  static const handoffMoveHint = 'Open the book to page 82';
  static const handoffMoveWhy = 'The small one. The one that takes ten seconds.';
  static const handoffConfirm = "I'm ready";

  // --- lockout ---
  static const lockoutHeadline = 'Time to run.';
  static const lockoutSee = 'See you in {minutes}.';
  static const lockoutRemaining = '{minutes} left';
  static const lockoutExit = 'Something came up — end the block';
  static const lockoutFocusMode = 'Silence notifications';
  static const lockoutNothingHere = 'Nothing here until then.';

  // --- return ---
  static const returnQuestion = 'Did it land?';
  static const returnYes = 'Yes';
  static const returnNo = 'Not really';
  static const returnAfterYes = 'Good. Same again when you need it.';
  static const returnAfterNo = 'That happens. The next one is its own thing.';

  // --- settings ---
  static const settingsTitle = 'Align';
  static const settingsBlock = 'Block length';
  static const settingsSound = 'Sound';
  static const settingsHaptics = 'Vibration';
  static const settingsReduceMotion = 'Reduce motion';
  static const settingsAbout = 'About';
  static const aboutBody =
      'Three minutes to change gear, then a plan, then the phone goes down.\n\n'
      'Align does not block other apps. It only closes itself, so the one thing '
      'you can open right now is the one thing that will not help.\n\n'
      'No account. No internet. Nothing leaves this phone.';

  static String fill(String template, Map<String, String> values) {
    var out = template;
    values.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }
}
