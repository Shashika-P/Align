import 'dart:convert';

import '../domain/key_value_store.dart';
import '../domain/plan.dart';

/// Versioned, atomic, namespaced storage for the v4 data (ARC-09, DR-01).
///
/// * **Namespaced.** Every key starts with `align4.`, so a v4 build cannot
///   overwrite a v3 key. v3 data is left exactly as found until WP5 migrates it.
/// * **Versioned.** Each value is a JSON envelope `{"v": 4, "d": {...}}`.
/// * **Atomic.** A write goes to `<name>.next`, then to `<name>`, then
///   `<name>.next` is removed. Whatever step is interrupted, a complete value
///   is still readable: the old one, or the new one from `.next`.
///
/// Pure Dart over the [KeyValueStore] port, so the interruption tests need no
/// device.
class V4Store {
  V4Store(this._base);

  static const prefix = 'align4.';
  static const formatVersion = 4;

  final KeyValueStore _base;

  /// The data of [name], or null when absent or unreadable.
  Map<String, dynamic>? read(String name) =>
      _parse(_base.getString('$prefix$name')) ??
      _parse(_base.getString('$prefix$name.next'));

  Future<void> write(String name, Map<String, dynamic> data) async {
    final payload = jsonEncode({'v': formatVersion, 'd': data});
    await _base.setString('$prefix$name.next', payload);
    await _base.setString('$prefix$name', payload);
    await _base.remove('$prefix$name.next');
  }

  Future<void> remove(String name) async {
    await _base.remove('$prefix$name');
    await _base.remove('$prefix$name.next');
  }

  static Map<String, dynamic>? _parse(String? raw) {
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final data = decoded['d'];
      return data is Map<String, dynamic> ? data : null;
    } on FormatException {
      return null;
    }
  }
}

/// DR-09: the most recent confirmed plan, one record.
class V4PlanStore implements PlanStore {
  V4PlanStore(this._store);

  static const _name = 'last_plan';

  final V4Store _store;

  @override
  Future<LastPlan?> load() async {
    final d = _store.read(_name);
    if (d == null) return null;
    final text = d['text'];
    final at = d['atMs'];
    if (text is! String || at is! int) return null;
    return LastPlan(text, at);
  }

  @override
  Future<void> save(LastPlan plan) =>
      _store.write(_name, {'text': plan.text, 'atMs': plan.atMs});
}

class V4Settings {
  const V4Settings({required this.version, required this.firstSessionDone});

  final int version;

  /// Whether a first session has ever finished. A boolean, not a count
  /// (FR-LED-09).
  final bool firstSessionDone;
}

/// DR-07: settings carry a version and migrate safely. Unknown keys are
/// ignored; a settings blob from a newer build is read but never overwritten.
class V4SettingsStore {
  V4SettingsStore(this._store);

  static const _name = 'settings';
  static const currentVersion = 1;

  final V4Store _store;

  Future<V4Settings> load() async {
    final d = _store.read(_name);
    final version = d?['version'];
    final done = d?['firstSessionDone'];
    return V4Settings(
      version: version is int ? version : currentVersion,
      firstSessionDone: done is bool ? done : false,
    );
  }

  Future<void> markFirstSessionDone() async {
    final now = await load();
    if (now.version > currentVersion) return;
    await _store.write(_name, {
      'version': currentVersion,
      'firstSessionDone': true,
    });
  }
}
