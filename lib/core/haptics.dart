import 'dart:async';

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

  /// The second, smaller inhale of a cyclic sigh — the part that does the work,
  /// so it gets its own mark rather than sharing the inhale's.
  void sighTop() {
    if (_settings.hapticsOn) HapticFeedback.selectionClick();
    _audio?.sighTop();
  }

  /// A cell lighting, a tap landing, a beat passing.
  void tick() {
    if (_settings.hapticsOn) HapticFeedback.selectionClick();
    _audio?.tick();
  }

  /// A grid cell being chosen. Warmer than a tick, because the person did it.
  void cell() {
    if (_settings.hapticsOn) HapticFeedback.selectionClick();
    _audio?.cell();
  }

  /// A trial completed. Still light — this is not a reward, and if it feels
  /// like one the person will want to stay for another.
  void settle() {
    if (_settings.hapticsOn) HapticFeedback.lightImpact();
    _audio?.settle();
  }

  /// The lights going out. The one genuinely percussive moment in the app, and
  /// it is percussive because a start signal that is soft is not a start
  /// signal.
  void lightsOut() {
    if (_settings.hapticsOn) HapticFeedback.mediumImpact();
    _audio?.lightsOut();
  }

  /// The plan committed. The largest sound the app makes, once per session.
  void commit() {
    if (_settings.hapticsOn) HapticFeedback.heavyImpact();
    _audio?.commit();
  }

  /// A protocol beginning, and a block ending. Both are doors opening.
  ///
  /// This used to be sound only. In v6 the warm-up requires no taps at all, so
  /// every state change has to announce itself in both channels — with nothing
  /// asked of the person, silence and stillness together read as a frozen app.
  void enter() {
    if (_settings.hapticsOn) HapticFeedback.mediumImpact();
    _audio?.enter();
  }

  /// The door closing. Once per session, and the only flourish in the app.
  ///
  /// Two medium pulses ninety milliseconds apart: a latch, not a buzz. It is
  /// the moment the phone is supposed to go down, and it is worth being the one
  /// thing Align does that somebody could describe to a friend.
  void latch() {
    _audio?.close();
    if (!_settings.hapticsOn) return;
    HapticFeedback.mediumImpact();
    Timer(const Duration(milliseconds: 90), HapticFeedback.mediumImpact);
  }

  /// A block beginning, or the app closing itself. Sound only — see [latch] for
  /// the paired version used at the one moment that earns it.
  void close() => _audio?.close();
}
