/// The v4 Ledger entry (DR-01, FR-LED-01).
///
/// One sentence the person wrote, with its date and the plan in force when it
/// was written. Every field is per-entry; nothing combines entries (CON-13).
/// A new entry sits on rung 1 and has not been asked, so `lastAskedMs` and
/// `nextEligibleMs` are empty. The rules that move the ladder fields are in
/// `ladder.dart`.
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
    this.easierNext = false,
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
    final easier = json['easierNext'];
    if (id is! String || text is! String || at is! int) return null;
    if (plan is! String || rung is! int) return null;
    if (asked != null && asked is! int) return null;
    if (next != null && next is! int) return null;
    // Absent in entries stored before WP4 (and so in migrated ones): false.
    if (easier != null && easier is! bool) return null;
    return LedgerEntry(
      id: id,
      text: text,
      createdAtMs: at,
      planSnapshot: plan,
      rung: rung,
      lastAskedMs: asked as int?,
      nextEligibleMs: next as int?,
      easierNext: easier == true,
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

  /// True only right after "I did not remember it": the next ask of this entry
  /// carries a cue that reveals less than the whole sentence (FR-LED-04). Any
  /// later ask clears it. One boolean per entry; not an aggregate.
  final bool easierNext;

  LedgerEntry copyWith({
    int? rung,
    int? lastAskedMs,
    int? nextEligibleMs,
    bool? easierNext,
  }) =>
      LedgerEntry(
        id: id,
        text: text,
        createdAtMs: createdAtMs,
        planSnapshot: planSnapshot,
        rung: rung ?? this.rung,
        lastAskedMs: lastAskedMs ?? this.lastAskedMs,
        nextEligibleMs: nextEligibleMs ?? this.nextEligibleMs,
        easierNext: easierNext ?? this.easierNext,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAtMs': createdAtMs,
        'planSnapshot': planSnapshot,
        'rung': rung,
        'lastAskedMs': lastAskedMs,
        'nextEligibleMs': nextEligibleMs,
        'easierNext': easierNext,
      };
}

/// Where the Ledger is kept. Implemented in `lib/data/`.
abstract class LedgerStore {
  /// Oldest first.
  Future<List<LedgerEntry>> load();
  Future<void> add(LedgerEntry entry);

  /// Replaces the stored entry with the same id (ladder state after a re-ask).
  /// Nothing happens when no entry has that id.
  Future<void> update(LedgerEntry entry);

  /// Removes the entry with this id, its text and ladder state with it
  /// (DR-04). Nothing happens when no entry has that id.
  Future<void> delete(String id);
}
