/// Tiny key-value port (ARC-02). Every persistence path goes through it, so it
/// is testable without a platform channel. There is no network, no account and
/// no analytics in this app: this is the entire storage layer.
///
/// `PrefsStore` and `MemoryStore` (in `core/store.dart`) implement it, and that
/// file still exports this name for the legacy code.
abstract class KeyValueStore {
  int? getInt(String key);
  String? getString(String key);
  bool? getBool(String key);
  Future<void> setInt(String key, int value);
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, bool value);
  Future<void> remove(String key);
}
