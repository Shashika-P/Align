import 'dart:math';

/// A point on the ball's path, in normalised screen coordinates.
/// x: 0 = left edge, 1 = right edge. y: 0 = release, 1 = the arrival line.
class BallPoint {
  const BallPoint(this.x, this.y);
  final double x;
  final double y;
}

class OcclusionJudgement {
  const OcclusionJudgement({
    required this.correct,
    required this.timingErrorMs,
    required this.lateralError,
    required this.timingOk,
    required this.lateralOk,
  });

  final bool correct;

  /// Signed. Negative means early.
  final int timingErrorMs;
  final double lateralError;
  final bool timingOk;
  final bool lateralOk;
}

/// One delivery.
class OcclusionTrial {
  const OcclusionTrial({
    required this.startX,
    required this.bounceX,
    required this.arriveX,
    required this.flightMs,
    required this.visibleMs,
    required this.bounceAtMs,
    required this.hasBounce,
    required this.level,
    required this.isClosing,
  });

  final double startX;
  final double bounceX;
  final double arriveX;
  final int flightMs;

  /// How long the ball is on screen before the occluder takes it.
  final int visibleMs;
  final int bounceAtMs;
  final bool hasBounce;
  final int level;
  final bool isClosing;

  /// Where the pitch mark sits, as a fraction of the way to the batter.
  static const double bounceY = 0.66;

  bool isVisible(int t) => t <= visibleMs;

  /// True when the occluder hides the ball *before* it pitches — the point at
  /// which the drill stops being about tracking and starts being about
  /// predicting, which is the thing elite batters actually do.
  bool get occludesBeforeBounce => hasBounce && visibleMs < bounceAtMs;

  BallPoint positionAt(int t) {
    final clamped = t.clamp(0, flightMs);
    if (!hasBounce) {
      final p = clamped / flightMs;
      // Slight acceleration toward the batter, no direction change.
      final y = pow(p, 1.18).toDouble();
      final x = startX + (arriveX - startX) * p;
      return BallPoint(x, y);
    }

    if (clamped <= bounceAtMs) {
      final p = clamped / bounceAtMs;
      final y = bounceY * pow(p, 1.22).toDouble();
      final x = startX + (bounceX - startX) * p;
      return BallPoint(x, y);
    }

    final p = (clamped - bounceAtMs) / (flightMs - bounceAtMs);
    // Off the pitch the ball slows a little and changes line. Both are the
    // information the batter is predicting from.
    final y = bounceY + (1 - bounceY) * pow(p, 0.86).toDouble();
    final x = bounceX + (arriveX - bounceX) * p;
    return BallPoint(x, y);
  }
}

/// Temporal occlusion — the standard method in sports expertise research, and
/// the correct form of "warm up your eye before batting."
///
/// Elite batters do not smoothly track the ball. Eye-tracking of elite versus
/// club players found that elites couple head rotation to the ball (2.4° vs
/// 3.7° alignment), make **two predictive saccades** — one to the bounce point
/// and one to bat–ball contact — and keep their gaze *ahead* of the ball for
/// 30.5% of its flight, against 8.2% for club players.
///
/// So the trained behaviour is prediction, not pursuit. Hide the ball; ask
/// where and when it arrives.
class OcclusionEngine {
  OcclusionEngine({Random? random, this.hasBounce = true})
    : _random = random ?? Random();

  final Random _random;

  /// Cricket pitches; a tennis serve or a baseball does not.
  final bool hasBounce;

  static const int minLevel = 1;
  static const int maxLevel = 7;

  /// Generous on purpose. In the motor-learning experiments behind OPTIMAL
  /// theory, novices putting to a *larger* success circle outperformed a
  /// small-circle group on later transfer, with an identical task — only the
  /// definition of success differed. This band is that larger circle, and the
  /// staircase moves the occluder instead.
  static const int timingBandMs = 120;
  static const double lateralBand = 0.13;

  /// Flight time shortens as the level rises.
  int flightMsFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 1750 - (l - 1) * 120; // 1750 → 1030
  }

  /// The fraction of flight the ball stays visible.
  double visibleFractionFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 0.74 - (l - 1) * 0.075; // 0.74 → 0.29
  }

  OcclusionTrial next(int level, {bool isClosing = false}) {
    final l = level.clamp(minLevel, maxLevel);
    final flight = flightMsFor(l);
    final visible = (flight * visibleFractionFor(l)).round();

    final startX = 0.42 + _random.nextDouble() * 0.16;
    final bounceAt = hasBounce
        ? (flight * (0.54 + _random.nextDouble() * 0.12)).round()
        : flight;

    final bounceX = hasBounce
        ? (startX + (_random.nextDouble() - 0.5) * 0.30).clamp(0.12, 0.88)
        : startX;

    // Off the seam. Small, but it is the whole reason the bounce point has to
    // be read rather than assumed.
    final deviation = (_random.nextDouble() - 0.5) * (hasBounce ? 0.26 : 0.42);
    final arriveX = (bounceX + deviation).clamp(0.08, 0.92);

    return OcclusionTrial(
      startX: startX,
      bounceX: bounceX.toDouble(),
      arriveX: arriveX.toDouble(),
      flightMs: flight,
      visibleMs: visible,
      bounceAtMs: bounceAt,
      hasBounce: hasBounce,
      level: l,
      isClosing: isClosing,
    );
  }

  /// Judge a tap made [tapMs] after release at normalised x [tapX].
  OcclusionJudgement judge(OcclusionTrial trial, int tapMs, double tapX) {
    final dt = tapMs - trial.flightMs;
    final dx = tapX - trial.arriveX;
    final timingOk = dt.abs() <= timingBandMs;
    final lateralOk = dx.abs() <= lateralBand;
    return OcclusionJudgement(
      correct: timingOk && lateralOk,
      timingErrorMs: dt,
      lateralError: dx,
      timingOk: timingOk,
      lateralOk: lateralOk,
    );
  }
}
