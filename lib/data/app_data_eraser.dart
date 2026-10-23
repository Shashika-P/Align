import '../domain/data_eraser.dart';
import '../domain/key_value_store.dart';
import 'migration_v3_to_v4.dart' show MigrationMarker;
import 'v3_keys.dart';
import 'v4_store.dart';

/// "Delete all data" (DR-05): removes every key the app owns, so the next
/// launch is a first session with default settings.
///
/// Owned means the whole `align4.` namespace (every name, the migration marker
/// and half-written `.next` copies included) and every key v3 ever wrote,
/// whether the migration removes it or keeps it (`V3Keys`). It works from the
/// keys actually present, so a name from a newer build is erased too. A key
/// that is not the app's own is left alone.
class AppDataEraser implements DataEraser {
  AppDataEraser(this._store);

  final KeyValueStore _store;

  @override
  Future<void> eraseAll() async {
    final owned = [
      for (final key in _store.keys)
        if (key.startsWith(V4Store.prefix) || V3Keys.isV3Key(key)) key,
    ];
    // An interrupted erase must not let deleted sentences come back. The
    // migration would re-import any v3 sentence it finds when its marker is
    // missing, so the v3 sentences go first and the marker goes last.
    int rank(String key) => key == V3Keys.ledgerEntries
        ? 0
        : key.startsWith(MigrationMarker.storeKey)
            ? 2
            : 1;
    owned.sort((a, b) => rank(a).compareTo(rank(b)));
    for (final key in owned) {
      await _store.remove(key);
    }
  }
}
