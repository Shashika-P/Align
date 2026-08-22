import 'dart:math' as math;

import 'occlusion.dart' show BallPoint;

/// Head–target coupling.
///
/// The other half of what elite batters do: they *turn with the ball*, keeping
/// head-ball alignment tight (2.4° against 3.7° for club players) so the ball
/// stays in a constant direction relative to the head through the shot.
///
/// A phone cannot move a ball through your peripheral vision. It can, however,
/// measure whether you are pointing it at something — which is head coupling,
/// directly. Hold the phone up and keep it aimed at the target by turning your
/// head and shoulders, not your thumbs.
///
/// Where the gyroscope is unavailable this degrades to a thumb-tracking
/// version. That is a weaker drill and it is honest about being the fallback,
/// but a drill that silently fails on a third of Android devices is worse.
class PursuitEngine {
  PursuitEngine({this.tolerance = 0.13, this.periodMs = 5200});

  /// Normalised distance that counts as "on it". Generous, per the same
  /// enhanced-expectancies logic as the occlusion band.
  final double tolerance;

  /// One full figure of the path.
  final int periodMs;

  int _samples = 0;
  int _within = 0;
  double _errorSum = 0;

  /// A slow Lissajous figure: smooth, closed, and not predictable enough to be
  /// anticipated from memory within a single drill.
  BallPoint targetAt(int elapsedMs) {
    final t = (elapsedMs % periodMs) / periodMs * 2 * math.pi;
    final x = 0.5 + 0.34 * math.sin(t);
    final y = 0.45 + 0.24 * math.sin(2 * t + math.pi / 3);
    return BallPoint(x, y);
  }

  /// Feed the current aim point. Call once per frame.
  void sample(int elapsedMs, double aimX, double aimY) {
    final target = targetAt(elapsedMs);
    final dx = aimX - target.x;
    final dy = aimY - target.y;
    final d = math.sqrt(dx * dx + dy * dy);
    _samples++;
    _errorSum += d;
    if (d <= tolerance) _within++;
  }

  int get samples => _samples;

  /// The only number this drill produces, and it is never shown as a
  /// percentage — it picks which of three warm sentences appears at the end.
  double get holdFraction => _samples == 0 ? 0 : _within / _samples;

  double get meanError => _samples == 0 ? 0 : _errorSum / _samples;

  void reset() {
    _samples = 0;
    _within = 0;
    _errorSum = 0;
  }
}

/// Turns gyroscope rotation rates into an aim point.
///
/// Pure maths so it can be tested without a device. Rotation rates arrive in
/// radians per second; they are integrated into an angular offset, scaled to
/// screen space, and pulled gently back toward centre so that drift — which is
/// inevitable with an uncalibrated consumer gyro — never strands the aim point
/// off-screen mid-drill.
class HeadAim {
  HeadAim({
    this.radiansPerScreen = 0.62,
    this.recentrePerSecond = 0.22,
    this.limit = 0.62,
  });

  /// How far you must turn to sweep the aim point across the screen.
  final double radiansPerScreen;

  /// Fraction of the offset pulled back to centre each second.
  final double recentrePerSecond;

  /// Maximum offset from centre, so the point cannot leave the world.
  final double limit;

  double _x = 0.5;
  double _y = 0.45;

  double get x => _x;
  double get y => _y;

  /// [yawRate] and [pitchRate] in rad/s, [dt] in seconds.
  void integrate(double yawRate, double pitchRate, double dt) {
    if (dt <= 0 || dt > 0.5) return; // ignore stalls and first frames
    _x -= yawRate * dt / radiansPerScreen;
    _y -= pitchRate * dt / radiansPerScreen;

    final decay = (recentrePerSecond * dt).clamp(0.0, 1.0);
    _x += (0.5 - _x) * decay;
    _y += (0.45 - _y) * decay;

    _x = _x.clamp(0.5 - limit, 0.5 + limit);
    _y = _y.clamp(0.45 - limit, 0.45 + limit);
  }

  /// The thumb fallback writes straight through.
  void set(double x, double y) {
    _x = x.clamp(0.0, 1.0);
    _y = y.clamp(0.0, 1.0);
  }

  void reset() {
    _x = 0.5;
    _y = 0.45;
  }
}
