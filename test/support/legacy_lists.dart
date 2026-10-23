/// Frozen lists for legacy code, generated at the start of WP1a.
///
/// They exist so the enforcing tests can be switched on before the legacy
/// files are removed. The rules for this file:
///   * a list only shrinks; its ceiling constant is the size today;
///   * a listed file or key that no longer violates must be removed from the
///     list (the tests fail until it is);
///   * a new violator or a new key is never added here: fix it, or put the
///     string in the tagged registry.
library;

/// Files that call `DateTime.now()` or construct a `Timer` (NFR-PRF-02).
const legacyTimeViolators = <String>{
  'lib/core/cue.dart',
  'lib/core/haptics.dart',
  'lib/ui/return_view.dart',
};

const legacyTimeCeiling = 3;

/// Keys of the untagged legacy string table `S` (ARC-04). Empty at WP6.
const legacyStringKeys = <String>{
  'aboutBody',
  'closingDone',
  'closingRecallBody',
  'closingRecallHint',
  'closingRecallTitle',
  'closingSkip',
  'closingStuckBody',
  'closingStuckHint',
  'closingStuckTitle',
  'cueAnother',
  'cueBody',
  'cueNotNow',
  'cueSet',
  'cueTitle',
  'exportFooter',
  'exportShare',
  'exportTitle',
  'handoffConfirm',
  'ledgerClear',
  'ledgerDaysAgo',
  'ledgerEmpty',
  'ledgerHeld',
  'ledgerOpen',
  'ledgerTally',
  'ledgerTitle',
  'ledgerToday',
  'ledgerWeeksAgo',
  'ledgerYesterday',
  'paceLight',
  'paceLightWhy',
  'paceOff',
  'paceOffWhy',
  'paceSteady',
  'paceSteadyWhy',
  'paceThorough',
  'paceThoroughWhy',
  'pickerBack',
  'reviewGoneWhy',
  'reviewNo',
  'reviewSettingWhy',
  'reviewSpan',
  'reviewSpanFirst',
  'reviewTitle',
  'reviewWhy',
  'reviewYes',
  'settingsAbout',
  'settingsBlock',
  'settingsBlockWhy',
  'settingsClearSure',
  'settingsCue',
  'settingsCueOff',
  'settingsHaptics',
  'settingsReduceMotion',
  'settingsReview',
  'settingsSound',
  'settingsTitle',
  'settingsUntilDone',
  'settingsWhy',
  'whyClose',
  'whyFooter',
  'whyKicker',
  'whyOne',
  'whyOneLabel',
  'whyThree',
  'whyThreeLabel',
  'whyTitle',
  'whyTwo',
  'whyTwoLabel',
};

const legacyStringCeiling = 68;

/// Files with a denylisted identifier (CON-10). `cue.dart` names the
/// notification plugin's own iOS options (`presentBadge`,
/// `requestBadgePermission`), both set to false. WP6 rewrites the cue and drops
/// the iOS block (Android only, CON-20).
const legacyIdentifierViolators = <String>{
  'lib/core/cue.dart',
};

const legacyIdentifierCeiling = 1;

/// Legacy files that `lib/main.dart` still reaches through the new code,
/// because the new code reuses them: the theme, the settings
/// reader and its review pace, the audio service, the quiet background and the
/// press effect. Everything else in the legacy tree must be unreachable
/// (WP1a). `session.dart` left the list in WP1b with Mood; the rest go as their users
/// are replaced. A file listed here that is no longer reachable must be removed
/// from the list.
const legacyReachableAllowed = <String>{
  'lib/core/audio.dart',
  'lib/core/haptics.dart',
  'lib/core/motion.dart',
  'lib/core/review.dart',
  'lib/core/settings.dart',
  'lib/core/theme.dart',
  'lib/ui/fx/atmosphere.dart',
  'lib/ui/fx/effects.dart',
};

const legacyReachableCeiling = 8;
