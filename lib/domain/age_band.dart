/// The age bands the first-run picker offers (FR-AGE-04). A band is a label that
/// is stored on the device and nothing else: no engine reads it, no file
/// branches on it (FR-AGE-06). It is never a birthdate.
enum AgeBand {
  thirteenToFifteen('13-15', '1315'),
  sixteenToEighteen('16-18', '1618'),
  nineteenAndOver('19 and over', '19plus');

  const AgeBand(this.label, this.specSuffix);

  /// What is shown, and what is stored.
  final String label;

  /// The tail of the screen-spec id for this option.
  final String specSuffix;

  static AgeBand? fromLabel(String? label) {
    for (final b in values) {
      if (b.label == label) return b;
    }
    return null;
  }
}

/// Where a chosen band, and the fact that the picker has been shown, are saved.
abstract class AgeBandStore {
  Future<void> saveBand(String label);
  Future<void> markPickerSeen();
}
