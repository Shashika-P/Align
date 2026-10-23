/// Compile-time feature flags, listed in one place (CLAUDE.md, architecture
/// rules). A flagged-off feature has tests in both states.
///
/// **agePicker** (FR-AGE-03..05, RMV-11, OD-04): the first-run age picker.
/// Ships OFF. It adds a decision the person did not ask for and a Play
/// declaration, and no evidence supports different defaults per band, so it
/// stays off unless user testing says otherwise.
///
/// *Removal criterion (FR-AGE-05).* Remove the picker (its screen, this flag,
/// the band setting and its tests) if OQ-015 shows testers notice no difference
/// between bands, or if the picker causes abandonment (CR-013). *Owner:* the
/// product owner. *Review point:* after the first moderated round (OD-06),
/// before any decision to enable it (OD-04). The same text is in
/// `docs/AGE_PICKER.md`.
class Flags {
  const Flags({this.agePicker = false});

  /// What ships. Built with `--dart-define=ALIGN_AGE_PICKER=true` only for the
  /// OQ-015 test round; the default is off.
  static const shipped =
      Flags(agePicker: bool.fromEnvironment('ALIGN_AGE_PICKER'));

  final bool agePicker;

  /// Every flag, with what it switches.
  static const Map<String, String> all = {
    'agePicker': 'The first-run age picker (FR-AGE-03). Off.',
  };

  /// Every flag has a way out.
  static const Map<String, String> removalCriterion = {
    'agePicker': 'Remove the picker if OQ-015 shows testers notice no '
        'difference between bands, or if it causes abandonment. Owner: the '
        'product owner. Review point: after the first moderated round (OD-06), '
        'before any decision to enable it (OD-04).',
  };

  /// Whether the app opens on the picker: the flag is on, no band has been
  /// chosen and the picker has not been shown before.
  bool showsPickerAtLaunch({required String? band, required bool seen}) =>
      agePicker && band == null && !seen;
}
