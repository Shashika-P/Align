import 'package:shared_preferences/shared_preferences.dart';

/// Tiny key-value abstraction so every persistence path is testable without a
/// platform channel. There is no network, no account and no analytics in this
/// app — this is the entire storage layer.
abstract class KeyValueStore {
  int? getInt(String key);
  String? getString(String key);
  bool? getBool(String key);
  Future<void> setInt(String key, int value);
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, bool value);
  Future<void> remove(String key);
}

class MemoryStore implements KeyValueStore {
  final Map<String, Object> _m = {};

  @override
  bool? getBool(String key) => _m[key] as bool?;
  @override
  int? getInt(String key) => _m[key] as int?;
  @override
  String? getString(String key) => _m[key] as String?;
  @override
  Future<void> setBool(String key, bool value) async => _m[key] = value;
  @override
  Future<void> setInt(String key, int value) async => _m[key] = value;
  @override
  Future<void> setString(String key, String value) async => _m[key] = value;
  @override
  Future<void> remove(String key) async => _m.remove(key);
}

class PrefsStore implements KeyValueStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsStore> open() async =>
      PrefsStore(await SharedPreferences.getInstance());

  @override
  bool? getBool(String key) => _prefs.getBool(key);
  @override
  int? getInt(String key) => _prefs.getInt(key);
  @override
  String? getString(String key) => _prefs.getString(key);
  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  @override
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);
  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
