import '../domain/ledger_entry.dart';
import 'v4_store.dart';

/// STUB (WP1b tests-first): throws until the implementation lands.
class V4LedgerStore implements LedgerStore {
  V4LedgerStore(this._store);

  // ignore: unused_field
  final V4Store _store;

  @override
  Future<List<LedgerEntry>> load() => throw UnimplementedError('load');

  @override
  Future<void> add(LedgerEntry entry) => throw UnimplementedError('add');
}
