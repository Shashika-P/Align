import '../domain/key_value_store.dart';
import 'v3_read_only_store.dart';

/// The settings store: writes go to the v4 namespace only, reads fall back to
/// the v3 key of the same name (ARC-09, DR-07).
///
/// A person who set sound, vibration, reduced motion or a reminder time in the
/// v3 build keeps those choices as the starting values, and the v3 keys are
/// never written, changed or removed here. They go when the person deletes all
/// data, like every other key the app owns.
///
/// Every key is `align4.s.<name>`; the first write also records
/// `align4.s.version` so a later build can tell which shape it is reading.
class LayeredSettingsStore implements KeyValueStore {
  LayeredSettingsStore(KeyValueStore base)
      : _base = base,
        _v3 = V3ReadOnlyStore(base);

  static const prefix = 'align4.s.';
  static const version = 1;

  final KeyValueStore _base;

  /// The v3 values, through a view that cannot write.
  final V3ReadOnlyStore _v3;

  String _v4(String key) => '$prefix$key';

  Future<void> _stamp() async {
    if (_base.getInt('${prefix}version') == null) {
      await _base.setInt('${prefix}version', version);
    }
  }

  @override
  bool? getBool(String key) => _base.getBool(_v4(key)) ?? _v3.getBool(key);

  @override
  int? getInt(String key) => _base.getInt(_v4(key)) ?? _v3.getInt(key);

  @override
  String? getString(String key) =>
      _base.getString(_v4(key)) ?? _v3.getString(key);

  @override
  Future<void> setBool(String key, bool value) async {
    await _stamp();
    await _base.setBool(_v4(key), value);
  }

  @override
  Future<void> setInt(String key, int value) async {
    await _stamp();
    await _base.setInt(_v4(key), value);
  }

  @override
  Future<void> setString(String key, String value) async {
    await _stamp();
    await _base.setString(_v4(key), value);
  }

  /// Removes the v4 value only; a v3 value of the same name is not the
  /// settings store's to delete.
  @override
  Future<void> remove(String key) => _base.remove(_v4(key));

  @override
  Set<String> get keys => _base.keys;
}
