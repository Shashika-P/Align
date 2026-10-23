import '../domain/key_value_store.dart';

/// A view of the v3 store that cannot change it (ARC-09).
///
/// The v4 app still reads a few v3 settings (sound, haptics, reduced motion,
/// the reminder) as starting values, through `LayeredSettingsStore`. Handing it
/// this view for the v3 side means no code path can write a v3 key: in a debug
/// build a write fails loudly, in a release build it is ignored. Only the WP5
/// migration and "delete all data" change v3 keys, and they hold the real store.
class V3ReadOnlyStore implements KeyValueStore {
  V3ReadOnlyStore(this._inner);

  final KeyValueStore _inner;

  @override
  bool? getBool(String key) => _inner.getBool(key);

  @override
  int? getInt(String key) => _inner.getInt(key);

  @override
  String? getString(String key) => _inner.getString(key);

  @override
  Future<void> setBool(String key, bool value) => _refuse(key);

  @override
  Future<void> setInt(String key, int value) => _refuse(key);

  @override
  Future<void> setString(String key, String value) => _refuse(key);

  @override
  Future<void> remove(String key) => _refuse(key);

  @override
  Set<String> get keys => _inner.keys;

  Future<void> _refuse(String key) {
    assert(false, 'v3 data is read-only until the WP5 migration: "$key"');
    return Future<void>.value();
  }
}
