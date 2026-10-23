import '../domain/block_state.dart';
import 'v4_store.dart';

/// DR-01 "block state": one record in the v4 namespace, versioned and written
/// atomically through [V4Store]. Nothing here touches a v3 key.
class V4BlockStore implements BlockStore {
  V4BlockStore(this._store);

  static const _name = 'block';

  final V4Store _store;

  @override
  Future<BlockSnapshot?> load() async {
    final d = _store.read(_name);
    return d == null ? null : BlockSnapshot.fromJson(d);
  }

  @override
  Future<void> save(BlockSnapshot snapshot) =>
      _store.write(_name, snapshot.toJson());

  @override
  Future<void> clear() => _store.remove(_name);
}
