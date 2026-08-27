import 'store.dart';

class LedgerEntry {
  const LedgerEntry({required this.atMs, required this.text, required this.minutes});

  final int atMs;
  final String text;
  final int minutes;

  String encode() =>
      '$atMs|$minutes|${text.replaceAll('|', '/').replaceAll('\n', ' ')}';

  static LedgerEntry? decode(String raw) {
    final parts = raw.split('|');
    if (parts.length < 3) return null;
    final at = int.tryParse(parts[0]);
    final mins = int.tryParse(parts[1]);
    if (at == null || mins == null) return null;
    return LedgerEntry(
      atMs: at,
      minutes: mins,
      text: parts.sublist(2).join('|'),
    );
  }
}

/// What you have actually done, in your own words.
///
/// This is the one place Align keeps a history, and adding it was a reversal —
/// earlier versions said no history at all, on the grounds that a history
/// becomes a chart and a chart becomes a streak.
///
/// The reversal is deliberate and the reasoning is specific. Duolingo's streak
/// works because it manufactures **investment**: something accumulates that you
/// would lose by stopping. That mechanic is enormously effective and it is also
/// the exact thing that produced the shame findings in `docs/PRE_MORTEM.md`,
/// because what accumulates there is *attendance*.
///
/// So the Ledger accumulates the other thing. Not days attended — **sentences
/// you were able to write down at the end of an hour's work**. It is the same
/// psychological engine pointed at the output instead of the ritual, and it is
/// the only form of it that survives this product's own rules:
///
///   * **No streak.** A gap costs nothing and breaks nothing.
///   * **No chart, no average, no goal.** There is no number to optimise, so
///     there is no number to fall behind on.
///   * **Nothing to lose.** Entries are never removed for inactivity.
///   * **Nothing shared.** It never leaves the phone, and there is nobody to
///     compare it to — INV-6.
///
/// If a future release adds a graph to this screen, it has become the thing it
/// was built to avoid.
class Ledger {
  Ledger(this._store);

  final KeyValueStore _store;

  static const _kEntries = 'ledger_entries';
  static const _kBlocks = 'ledger_blocks';
  static const _kMinutes = 'ledger_minutes';

  /// ASCII record separator. Not a comma, not a newline — both of those turn
  /// up inside a sentence somebody wrote about the Krebs cycle.
  static const _sep = '\u001e';

  /// Sixty is roughly two months of daily use and a few kilobytes of storage.
  /// Beyond that the oldest fall off, which is also how memory works.
  static const int capacity = 60;

  /// Every block that reached its end, whether or not anything was retrieved.
  int get blocks => _store.getInt(_kBlocks) ?? 0;

  /// Total minutes committed. Not shown as a headline — it appears once, in
  /// small type, under the entries.
  int get minutes => _store.getInt(_kMinutes) ?? 0;

  List<LedgerEntry> entries() {
    final raw = _store.getString(_kEntries);
    if (raw == null || raw.isEmpty) return const [];
    return raw
        .split(_sep)
        .map(LedgerEntry.decode)
        .whereType<LedgerEntry>()
        .toList()
      ..sort((a, b) => b.atMs.compareTo(a.atMs));
  }

  bool get isEmpty => entries().isEmpty && blocks == 0;

  /// Record a finished block. [text] may be empty — coming up with nothing is
  /// a normal outcome, and the block still counts.
  Future<void> record({
    required String text,
    required int minutes,
    required int nowMs,
  }) async {
    await _store.setInt(_kBlocks, blocks + 1);
    await _store.setInt(_kMinutes, this.minutes + minutes);

    final clean = text.trim();
    if (clean.isEmpty) return;

    final kept = entries().take(capacity - 1).toList();
    final updated = [
      LedgerEntry(atMs: nowMs, text: clean, minutes: minutes),
      ...kept,
    ];
    await _store.setString(
      _kEntries,
      updated.map((e) => e.encode()).join(_sep),
    );
  }

  /// Wipes it. Offered in settings, because a private record nobody can delete
  /// is not private.
  Future<void> clear() async {
    await _store.remove(_kEntries);
    await _store.remove(_kBlocks);
    await _store.remove(_kMinutes);
  }
}
