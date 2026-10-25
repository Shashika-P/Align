/// The v1 to v3 Ledger record formats, kept so the WP5 migration can read what
/// older builds wrote. Moved here from the removed `core/ledger.dart` (the data layer may
/// not import `core`); the decoding is unchanged.
library;

/// One sentence as a v1, v2 or v3 build stored it.
class V3LedgerEntry {
  const V3LedgerEntry({
    required this.atMs,
    required this.text,
    required this.minutes,
    this.successes = 1,
    this.dueMs = 0,
    this.heldMs = 0,
  });

  final int atMs;
  final String text;
  final int minutes;

  /// How many times this sentence has been retrieved, counting the moment it
  /// was written. A per-entry counter; the migration does not carry it over.
  final int successes;

  /// When it was next due. Zero means "never scheduled" (entries before v5.3).
  /// Not carried over: migrated entries start on rung 1.
  final int dueMs;

  /// When this sentence was last retrieved successfully. Zero means never.
  final int heldMs;

  /// How long this sentence survived: written on one day, still there on
  /// another. Null until it has been held at least once. A per-entry fact.
  int? get heldDays {
    if (heldMs <= 0 || heldMs <= atMs) return null;
    return ((heldMs - atMs) / 86400000).floor();
  }

  V3LedgerEntry copyWith({int? successes, int? dueMs, int? heldMs}) =>
      V3LedgerEntry(
        atMs: atMs,
        text: text,
        minutes: minutes,
        successes: successes ?? this.successes,
        dueMs: dueMs ?? this.dueMs,
        heldMs: heldMs ?? this.heldMs,
      );

  /// `v3|atMs|minutes|successes|dueMs|heldMs|text`
  ///
  /// The version tag is first and is not optional. The v1 format put the text
  /// at index 2 and joined any remaining fields back into it, so appending
  /// numbers after the text is unparseable and inserting them before it would
  /// silently misread any old sentence that happened to begin with digits and
  /// a pipe. A leading token cannot be confused with either.
  String encode() {
    final clean = text.replaceAll('|', '/').replaceAll('\n', ' ');
    return 'v3|$atMs|$minutes|$successes|$dueMs|$heldMs|$clean';
  }

  static V3LedgerEntry? decode(String raw) {
    final parts = raw.split('|');
    if (parts.length >= 7 && parts[0] == 'v3') {
      final at = int.tryParse(parts[1]);
      final mins = int.tryParse(parts[2]);
      final ok = int.tryParse(parts[3]);
      final due = int.tryParse(parts[4]);
      final held = int.tryParse(parts[5]);
      if (at == null ||
          mins == null ||
          ok == null ||
          due == null ||
          held == null) {
        return null;
      }
      return V3LedgerEntry(
        atMs: at,
        minutes: mins,
        successes: ok,
        dueMs: due,
        heldMs: held,
        text: parts.sublist(6).join('|'),
      );
    }
    // v2, from anybody who used 5.3 through 6.0. Its entries carry a review
    // schedule but no held date.
    if (parts.length >= 6 && parts[0] == 'v2') {
      final at = int.tryParse(parts[1]);
      final mins = int.tryParse(parts[2]);
      final ok = int.tryParse(parts[3]);
      final due = int.tryParse(parts[4]);
      if (at == null || mins == null || ok == null || due == null) return null;
      return V3LedgerEntry(
        atMs: at,
        minutes: mins,
        successes: ok,
        dueMs: due,
        text: parts.sublist(5).join('|'),
      );
    }
    // v1, still on the phone of anybody who used a build before 5.3.
    if (parts.length < 3) return null;
    final at = int.tryParse(parts[0]);
    final mins = int.tryParse(parts[1]);
    if (at == null || mins == null) return null;
    return V3LedgerEntry(
      atMs: at,
      minutes: mins,
      text: parts.sublist(2).join('|'),
    );
  }

  /// ASCII record separator between records in the `ledger_entries` value.
  static const separator = '\u001e';

  /// Every record that decodes, in stored order (newest first). Records that do
  /// not decode are skipped, so one bad record cannot hide the rest.
  static List<V3LedgerEntry> decodeAll(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    return [
      for (final part in raw.split(separator))
        if (decode(part) case final entry?) entry,
    ];
  }
}
