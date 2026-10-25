import 'package:flutter/foundation.dart';

import '../domain/age_band.dart';
import '../domain/key_value_store.dart';

/// Persisted preferences (FR-SET-01): sound, vibration, reduced motion and the
/// age band. Deliberately short. It reads and writes through the store it is
/// given; the composition root hands it the layered settings store, which
/// writes only to the v4 namespace and falls back to a v3 value read-only.
class Settings extends ChangeNotifier implements AgeBandStore {
  Settings(this._store);

  final KeyValueStore _store;

  static const _kSound = 'sound_on';
  static const _kHaptics = 'haptics_on';
  static const _kReduceMotion = 'reduce_motion';
  static const _kAgeBand = 'age_band';
  static const _kAgePickerSeen = 'age_picker_seen';

  /// UX rule 7: half of studying happens where you cannot make noise.
  bool get soundOn => _store.getBool(_kSound) ?? false;

  bool get hapticsOn => _store.getBool(_kHaptics) ?? true;

  /// User override; the platform's own reduce-motion flag also applies.
  bool get reduceMotion => _store.getBool(_kReduceMotion) ?? false;

  /// The age band label, or null when none was chosen. Stored on the device
  /// only, and read by nothing that decides ability or access (FR-AGE-06).
  String? get ageBand => _store.getString(_kAgeBand);

  /// The picker has been shown (chosen from or left alone).
  bool get agePickerSeen => _store.getBool(_kAgePickerSeen) ?? false;

  Future<void> setSound(bool v) async {
    await _store.setBool(_kSound, v);
    notifyListeners();
  }

  Future<void> setHaptics(bool v) async {
    await _store.setBool(_kHaptics, v);
    notifyListeners();
  }

  Future<void> setReduceMotion(bool v) async {
    await _store.setBool(_kReduceMotion, v);
    notifyListeners();
  }

  @override
  Future<void> saveBand(String label) async {
    await _store.setString(_kAgeBand, label);
    notifyListeners();
  }

  @override
  Future<void> markPickerSeen() async {
    await _store.setBool(_kAgePickerSeen, true);
    notifyListeners();
  }
}
