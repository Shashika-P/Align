/// The v4 Ledger entry (DR-01, FR-LED-01).
///
/// One sentence the person wrote, with its date and the plan in force when it
/// was written. Every field is per-entry; nothing combines entries (CON-13).
/// The ladder fields are data only here: a new entry sits on rung 1 and has not
/// been asked. The rules that move them are WP4's, and the first interval is
/// theirs to set, so `nextEligibleMs` stays empty until then.
library;

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.text,
    required this.createdAtMs,
    required this.planSnapshot,
    required this.rung,
    required this.lastAskedMs,
    required this.nextEligibleMs,
  });

  factory LedgerEntry.create({
    required int createdAtMs,
    required String text,
    required String planSnapshot,
  }) =>
      LedgerEntry(
        // The write time is unique per entry: two sentences cannot close in
        // the same millisecond.
        id: 'e$createdAtMs',
        text: text,
        createdAtMs: createdAtMs,
        planSnapshot: planSnapshot,
        rung: 1,
        lastAskedMs: null,
        nextEligibleMs: null,
      );

  /// Null when the data is not a whole entry, so one bad record cannot stop the
  /// rest from loading.
  static LedgerEntry? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final text = json['text'];
    final at = json['createdAtMs'];
    final plan = json['planSnapshot'];
    final rung = json['rung'];
    final asked = json['lastAskedMs'];
    final next = json['nextEligibleMs'];
    if (id is! String || text is! String || at is! int) return null;
    if (plan is! String || rung is! int) return null;
    if (asked != null && asked is! int) return null;
    if (next != null && next is! int) return null;
    return LedgerEntry(
      id: id,
      text: text,
      createdAtMs: at,
      planSnapshot: plan,
      rung: rung,
      lastAskedMs: asked as int?,
      nextEligibleMs: next as int?,
    );
  }

  final String id;
  final String text;
  final int createdAtMs;

  /// The plan text in force when the sentence was written (OD-16).
  final String planSnapshot;
  final int rung;
  final int? lastAskedMs;
  final int? nextEligibleMs;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAtMs': createdAtMs,
        'planSnapshot': planSnapshot,
        'rung': rung,
        'lastAskedMs': lastAskedMs,
        'nextEligibleMs': nextEligibleMs,
      };
}

/// Where the Ledger is kept. Implemented in `lib/data/`.
abstract class LedgerStore {
  /// Oldest first.
  Future<List<LedgerEntry>> load();
  Future<void> add(LedgerEntry entry);
}
