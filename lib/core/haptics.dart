import 'package:flutter/services.dart';

import 'audio.dart';
import 'settings.dart';

/// Touch and sound, fired together.
///
/// These were two systems and are now one, because they are one thing: a cue
/// arriving in a body. Every call site already held a `Haptics`, so folding the
/// sound pack in here gave the whole app audio without changing a single drill
/// signature — and, more importantly, it makes it impossible to add a haptic
/// later and forget the tone that belongs with it.
///
/// The rules both halves obey:
///
///   * **Nothing above `mediumImpact`.** These are cues, not rewards.
///   * **Sound is off by default and mixed, never exclusive.** See
///     `lib/core/audio.dart` — Align must not silence someone's music.
///   * **Nothing plays that the person did not cause or the protocol did not
///     schedule.** No idle chimes, no attention-getting.
class Haptics {
  Haptics(this._settings, [this._audio]) {
    enabled = _settings.hapticsOn;
    _settings.addListener(() => enabled = _settings.hapticsOn);
  }

  /// Mirrored as a static so leaf widgets — a chip, a row, a button — can
  /// answer the finger without being handed a whole Haptics instance through
  /// six constructors.
  ///
  /// Every tappable thing in the app fires [tap]. The *weight* varies with what
  /// was touched: a selection click for a chip or a row, a light impact for a
  /// primary button. A medium impact on every control would be exhausting
  /// within a minute — the rule is that nothing is silent, not that everything
  /// is heavy.
  static bool enabled = true;

  static void tap() {
    if (enabled) HapticFeedback.selectionClick();
  }

  static void tapPrimary() {
    if (enabled) HapticFeedback.lightImpact();
  }

  final Settings _settings;
  final AudioService? _audio;

  /// Bottom of the exhale. The heavier of the two, like a resting heartbeat,
  /// under a long low pad.
  void breathTrough() {
    if (_settings.hapticsOn) HapticFeedback.mediumImpact();
    _audio?.breathOut();
  }

  /// Top of the inhale.
  void breathPeak() {
    if (_settings.hapticsOn) HapticFeedback.lightImpact();
    _audio?.breathIn();
  }
}
