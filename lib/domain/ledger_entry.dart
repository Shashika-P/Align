/// The v4 Ledger entry (DR-01, FR-LED-01).
library;

/// STUB (WP1b tests-first): the constructors and methods throw until the
/// implementation lands.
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
      throw UnimplementedError('LedgerEntry.create');

  static LedgerEntry? fromJson(Map<String, dynamic> json) =>
      throw UnimplementedError('LedgerEntry.fromJson');

  final String id;
  final String text;
  final int createdAtMs;
  final String planSnapshot;
  final int rung;
  final int? lastAskedMs;
  final int? nextEligibleMs;

  Map<String, dynamic> toJson() => throw UnimplementedError('toJson');
}

abstract class LedgerStore {
  Future<List<LedgerEntry>> load();
  Future<void> add(LedgerEntry entry);
}
