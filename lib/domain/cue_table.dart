import 'cue_ports.dart';
import 'screen_spec.dart';

/// Which sound and haptic announce a state change (CON-17). The third cue, the
/// visual one, is the screen changing.
class Cue {
  const Cue(this.sound, this.haptic);

  final CueSound sound;
  final CueHaptic haptic;
}

class CueTable {
  const CueTable._();

  /// The person is back on the paused screen after an interruption or a kill.
  /// The interruption itself is silent (the app was away); this announces what
  /// they now see (CON-17).
  static const Cue returned = Cue(CueSound.settle, CueHaptic.light);

  /// The next re-ask item on the same screen: nothing else changes but the
  /// sentence asked, and it is still a state change (CON-17).
  static const Cue nextItem = Cue(CueSound.tick, CueHaptic.selection);

  /// The cue for moving from [from] to [to], or null when nothing changed.
  static Cue? forTransition(ScreenId from, ScreenId to) {
    if (from == to) return null;
    return switch ((from, to)) {
      (ScreenId.start, ScreenId.plan) => const Cue(
          CueSound.enter,
          CueHaptic.medium,
        ),
      // The plan committed: the largest cue the app makes, once per session.
      (ScreenId.plan, ScreenId.block) ||
      (ScreenId.plan, ScreenId.reentry) =>
        const Cue(
          CueSound.commit,
          CueHaptic.heavy,
        ),
      // Ending from the paused screen closes the block like finishing it.
      (ScreenId.paused, ScreenId.closing) => const Cue(
          CueSound.close,
          CueHaptic.medium,
        ),
      // The card ending is the start of the block.
      (ScreenId.reentry, ScreenId.block) ||
      (ScreenId.breathing, ScreenId.block) =>
        const Cue(
          CueSound.enter,
          CueHaptic.medium,
        ),
      (ScreenId.block, ScreenId.closing) ||
      (ScreenId.block, ScreenId.reask) ||
      (ScreenId.paused, ScreenId.reask) =>
        const Cue(
          CueSound.close,
          CueHaptic.medium,
        ),
      (ScreenId.start, ScreenId.settings) ||
      (ScreenId.settings, ScreenId.start) =>
        const Cue(
          CueSound.tick,
          CueHaptic.selection,
        ),
      // Leaving a screen for Start.
      (_, ScreenId.start) => const Cue(CueSound.settle, CueHaptic.light),
      _ => const Cue(CueSound.tick, CueHaptic.selection),
    };
  }
}
