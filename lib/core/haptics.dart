import 'package:flutter/services.dart';

/// Touch feedback for controls (EI-05).
///
/// The cue haptics that go with a state change run through `HapticsAdapter`;
/// this class is only the answer to a finger on a control. Leaf widgets read a
/// static so they need no instance through six constructors; `main.dart`
/// mirrors the person's setting into [enabled].
///
///   * **Nothing above `lightImpact`.** These are cues, not rewards.
///   * **Nothing plays that the person did not cause.**
///
/// Every tappable thing in the app fires [tap]. The weight varies with what
/// was touched: a selection click for a chip or a row, a light impact for a
/// primary button. A medium impact on every control would be exhausting within
/// a minute; the rule is that nothing is silent, not that everything is heavy.
class Haptics {
  const Haptics._();

  static bool enabled = true;

  static void tap() {
    if (enabled) HapticFeedback.selectionClick();
  }

  static void tapPrimary() {
    if (enabled) HapticFeedback.lightImpact();
  }
}
