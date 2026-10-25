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

/// The screen lock (FR-BLK-02, FR-BLK-03). The only thing the app "locks" is its
/// own window: the immersive screen. The block holds it; the paused screen
/// releases it. Back-gesture handling stays the shell's (an exit event).
abstract class ScreenLockPort {
  void setImmersive(bool on);
}

/// What the daily cue asks the platform to show (FR-CUE-02, EI-01). The body is
/// the person's own last plan; the rest is fixed app text. The flags below are
/// requests, not guarantees: Android lets the person override the lock-screen
/// setting, so the OS decides what a locked screen shows.
class CuePayload {
  const CuePayload({
    required this.title,
    required this.body,
    required this.channelId,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;
  final String body;
  final String channelId;
  final String channelName;
  final String channelDescription;

  /// A low-importance channel: no sound, no vibration, no heads-up.
  bool get silent => true;

  /// Private lock-screen visibility is requested.
  bool get privateOnLockScreen => true;

  /// Inexact scheduling only; the app never holds the exact-alarm permission.
  bool get exactAlarm => false;
}

/// The daily cue (FR-CUE-01..03). The real adapter is `lib/platform/cue.dart`, the
/// only file that touches the notifications plugin.
abstract class NotificationsPort {
  /// Asks the OS for the notification permission. Called only after the person
  /// has picked a reminder time (EI-01).
  Future<bool> requestPermission();

  /// The device's UTC offset, in minutes, at [utcMs]. The domain uses it to
  /// find the next local time without knowing any time-zone database.
  int utcOffsetMinutesAt(int utcMs);

  /// Schedules one notification a day at [hour]:[minute] local time; [firstFireMs]
  /// is the next such instant (UTC milliseconds), already worked out.
  Future<void> schedule({
    required CuePayload payload,
    required int hour,
    required int minute,
    required int firstFireMs,
  });

  Future<void> cancel();
}
