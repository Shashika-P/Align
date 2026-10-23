import 'package:flutter/services.dart';

import '../core/settings.dart';
import '../domain/cue_ports.dart';

/// Haptic cues through the platform, gated by the person's setting (EI-05).
/// Nothing above a heavy impact.
class HapticsAdapter implements HapticsPort {
  HapticsAdapter(this._settings);

  final Settings _settings;

  @override
  void pulse(CueHaptic haptic) {
    if (!_settings.hapticsOn) return;
    switch (haptic) {
      case CueHaptic.selection:
        HapticFeedback.selectionClick();
      case CueHaptic.light:
        HapticFeedback.lightImpact();
      case CueHaptic.medium:
        HapticFeedback.mediumImpact();
      case CueHaptic.heavy:
        HapticFeedback.heavyImpact();
    }
  }
}
