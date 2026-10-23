import '../domain/ledger_entry.dart';
import 'v4_store.dart';

/// DR-01: the Ledger as one versioned, atomically written record under the
/// `align4.` namespace. The whole list is rewritten on each add, which keeps the
/// write atomic and is small: one sentence per session.
class V4LedgerStore implements LedgerStore {
  V4LedgerStore(this._store);

  static const _name = 'ledger';

  final V4Store _store;

  @override
  Future<List<LedgerEntry>> load() async {
    final raw = _store.read(_name)?['entries'];
    if (raw is! List) return [];
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>)
          if (LedgerEntry.fromJson(item) case final entry?) entry,
    ];
  }

  @override
  Future<void> add(LedgerEntry entry) async {
    await _write([...await load(), entry]);
  }

  @override
  Future<void> update(LedgerEntry entry) async {
    final all = await load();
    if (!all.any((e) => e.id == entry.id)) return;
    await _write([for (final e in all) e.id == entry.id ? entry : e]);
  }

  @override
  Future<void> delete(String id) async {
    final all = await load();
    if (!all.any((e) => e.id == id)) return;
    await _write([
      for (final e in all)
        if (e.id != id) e,
    ]);
  }

  Future<void> _write(List<LedgerEntry> all) => _store.write(_name, {
        'entries': [for (final e in all) e.toJson()],
      });
}
