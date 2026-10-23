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
const legacyTimeViolators = <String>{};

const legacyTimeCeiling = 0;

/// Keys of the untagged legacy string table `S` (ARC-04). Empty since WP6: the
/// table is gone and every string is in the tagged registry.
const legacyStringKeys = <String>{};

const legacyStringCeiling = 0;

/// Files with a denylisted identifier (CON-10). Empty since WP6: the cue
/// dropped the plugin's iOS options (Android only, CON-20).
const legacyIdentifierViolators = <String>{};

const legacyIdentifierCeiling = 0;

/// Legacy files that `lib/main.dart` still reaches through the new code,
/// because the new code reuses them: the theme, the settings
/// reader, the audio service, the quiet background and the
/// press effect. Everything else in the legacy tree must be unreachable
/// (WP1a). `session.dart` left the list in WP1b with Mood; the rest go as their users
/// are replaced. A file listed here that is no longer reachable must be removed
/// from the list.
const legacyReachableAllowed = <String>{
  'lib/core/audio.dart',
  'lib/core/haptics.dart',
  'lib/core/motion.dart',
  'lib/core/settings.dart',
  'lib/core/theme.dart',
  'lib/ui/fx/atmosphere.dart',
  'lib/ui/fx/effects.dart',
};

const legacyReachableCeiling = 7;
