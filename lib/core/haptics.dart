import 'package:flutter/services.dart';

import 'settings.dart';

/// Haptics carry tempo, not feedback.
///
/// UX rule 6: nothing above `mediumImpact`. In Phase 1 the pulse is doing real
/// work — it lets the pacing land with the phone face-down in a palm, and it
/// lets the user close their eyes without losing the beat.
class Haptics {
  Haptics(this._settings);

  final Settings _settings;

  /// Bottom of the exhale. The heavier of the two, like a resting heartbeat.
  void breathTrough() {
    if (!_settings.hapticsOn) return;
    HapticFeedback.mediumImpact();
  }

  /// Top of the inhale.
  void breathPeak() {
    if (!_settings.hapticsOn) return;
    HapticFeedback.lightImpact();
  }

  /// A cell lighting up, or being tapped.
  void tick() {
    if (!_settings.hapticsOn) return;
    HapticFeedback.selectionClick();
  }

  /// A sequence completed. Still light — this is not a reward, and if it feels
  /// like one the user will want to stay for another.
  void settle() {
    if (!_settings.hapticsOn) return;
    HapticFeedback.lightImpact();
  }
}
