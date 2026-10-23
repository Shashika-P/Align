import 'package:flutter/services.dart';

import '../domain/cue_ports.dart';

/// The block's whole lock: the immersive screen, with the system bars hidden.
/// Released on the paused screen, held again on resume (FR-BLK-03, CON-02).
///
/// It locks nothing but this app's own window, and asks for no permission.
class ScreenLockAdapter implements ScreenLockPort {
  @override
  void setImmersive(bool on) {
    SystemChrome.setEnabledSystemUIMode(
      on ? SystemUiMode.immersive : SystemUiMode.edgeToEdge,
    );
  }
}
