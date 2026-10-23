/// Sound, haptics and notification ports (ARC-02, EI-04, EI-05, CON-17).
///
/// The domain says *what* happened ("a door opened"); an adapter decides how a
/// phone expresses it. Real adapters are in `lib/platform/`; fakes are in
/// `test/support/fakes.dart`.
library;

/// Cue sounds. The audio adapter mixes with other audio and never requests
/// audio focus (EI-04).
enum CueSound { enter, commit, close, settle, tick, breathIn, breathOut }

/// Cue haptics. Nothing above a heavy impact; these are cues, not rewards.
enum CueHaptic { selection, light, medium, heavy }

abstract class AudioPort {
  void play(CueSound sound);
}

abstract class HapticsPort {
  void pulse(CueHaptic haptic);
}

/// The daily cue. The interface and its fake exist in WP1a; the adapter and
/// the behaviour (FR-CUE-*) arrive in WP6.
abstract class NotificationsPort {
  Future<void> schedule({
    required int hour,
    required int minute,
    required String body,
  });

  Future<void> cancel();
}
