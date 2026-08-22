import 'dart:math';

enum AimState {
  /// Nothing has been placed on the target yet.
  waiting,

  /// A finger is down and inside the tolerance; the hold is accumulating.
  holding,

  /// The hold was interrupted. Quietly — this is not a miss, it is a restart.
  drifted,

  /// The hold completed. Release to send it.
  ready,

  /// Released after a completed hold.
  released,
}

class AimTrial {
  const AimTrial({
    required this.targetX,
    required this.targetY,
    required this.requiredHoldMs,
    required this.tolerance,
    required this.level,
    required this.isClosing,
  });

  final double targetX;
  final double targetY;

  /// How long the aim has to be still before the shot is allowed.
  final int requiredHoldMs;

  /// Normalised radius that counts as on-target.
  final double tolerance;

  final int level;
  final bool isClosing;
}

/// Aim and hold — the quiet-eye drill.
///
/// In aiming sports, the trainable variable is not accuracy but the length of
/// the final stable fixation before execution. Longer, earlier, steadier gaze
/// on the target precedes better outcomes across golf, basketball free throws,
/// darts and shooting, and it is one of the pre-performance-routine components
/// that shows up on its own in the meta-analysis.
///
/// A phone cannot see your eyes. It can ask you to place a finger on a target
/// and keep it still for the duration of a quiet eye, which is the same demand
/// on the same system: commit early, then stop moving.
///
/// Drift does not fail the trial. It restarts the hold, silently.
class AimHoldEngine {
  AimHoldEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int minLevel = 1;
  static const int maxLevel = 6;

  /// Quiet-eye durations in the literature run from a few hundred milliseconds
  /// up past a second and a half depending on the task. The ladder walks that
  /// range rather than inventing one.
  int holdMsFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 700 + (l - 1) * 180; // 700 → 1600
  }

  double toleranceFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 0.085 - (l - 1) * 0.008; // 0.085 → 0.045
  }

  AimTrial next(int level, {bool isClosing = false}) {
    final l = level.clamp(minLevel, maxLevel);
    return AimTrial(
      targetX: 0.22 + _random.nextDouble() * 0.56,
      targetY: 0.24 + _random.nextDouble() * 0.44,
      requiredHoldMs: holdMsFor(l),
      tolerance: toleranceFor(l),
      level: l,
      isClosing: isClosing,
    );
  }

  static bool withinTolerance(AimTrial t, double x, double y) {
    final dx = x - t.targetX;
    final dy = y - t.targetY;
    return sqrt(dx * dx + dy * dy) <= t.tolerance;
  }
}

/// Accumulates a hold. Pure state, so the whole behaviour is testable without
/// a finger.
class AimHold {
  AimHold(this.trial);

  final AimTrial trial;

  int _heldMs = 0;
  int _restarts = 0;
  AimState _state = AimState.waiting;

  AimState get state => _state;
  int get heldMs => _heldMs;
  int get restarts => _restarts;
  double get progress =>
      (_heldMs / trial.requiredHoldMs).clamp(0.0, 1.0).toDouble();

  /// Feed the current finger position and the milliseconds since the last call.
  /// Pass null for [x] when the finger is not down.
  void update(double? x, double? y, int dtMs) {
    if (x == null || y == null) {
      if (_state == AimState.holding) {
        _restarts++;
        _heldMs = 0;
      }
      if (_state != AimState.ready && _state != AimState.released) {
        _state = AimState.waiting;
      }
      return;
    }

    if (_state == AimState.ready || _state == AimState.released) return;

    if (!AimHoldEngine.withinTolerance(trial, x, y)) {
      if (_state == AimState.holding) {
        _restarts++;
        _heldMs = 0;
        _state = AimState.drifted;
      }
      return;
    }

    _heldMs += dtMs;
    _state = _heldMs >= trial.requiredHoldMs
        ? AimState.ready
        : AimState.holding;
  }

  /// Lifting the finger. True when the shot counts.
  bool release() {
    if (_state == AimState.ready) {
      _state = AimState.released;
      return true;
    }
    if (_state == AimState.holding || _state == AimState.drifted) {
      _restarts++;
      _heldMs = 0;
      _state = AimState.waiting;
    }
    return false;
  }
}
