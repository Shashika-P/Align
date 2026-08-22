import 'dart:math';

import 'occlusion.dart' show BallPoint;

class Dot {
  const Dot({
    required this.x0,
    required this.y0,
    required this.vx,
    required this.vy,
    required this.isTarget,
  });

  final double x0;
  final double y0;
  final double vx;
  final double vy;
  final bool isTarget;

  /// Position at [ms], reflecting off the walls. Deterministic, so a trial can
  /// be replayed exactly and tested without a screen.
  BallPoint at(int ms) => BallPoint(
    _bounce(x0 + vx * ms / 1000),
    _bounce(y0 + vy * ms / 1000),
  );

  /// Fold the coordinate back into [0.06, 0.94] as many times as needed.
  static double _bounce(double v) {
    const lo = 0.06;
    const hi = 0.94;
    const span = hi - lo;
    var t = (v - lo) % (2 * span);
    if (t < 0) t += 2 * span;
    return lo + (t <= span ? t : 2 * span - t);
  }
}

class MotTrial {
  const MotTrial({
    required this.dots,
    required this.showTargetsMs,
    required this.moveMs,
    required this.level,
    required this.isClosing,
  });

  final List<Dot> dots;

  /// How long the targets are marked before everything starts moving.
  final int showTargetsMs;

  /// How long they move before you have to point them out.
  final int moveMs;

  final int level;
  final bool isClosing;

  int get targetCount => dots.where((d) => d.isTarget).length;
  Set<int> get targetIndices => {
    for (var i = 0; i < dots.length; i++)
      if (dots[i].isTarget) i,
  };
}

/// Multiple object tracking.
///
/// A handful of identical dots; some are marked, then the marks vanish and
/// everything moves. Point out the ones that were marked.
///
/// This is divided attention rather than sharp attention — the thing an
/// invasion sport asks of you when there are nine other people on the pitch and
/// only three of them matter. It is deliberately not a speed task: nothing here
/// is timed, because hurrying is not the skill.
class MotEngine {
  MotEngine({Random? random, this.dotCount = 8}) : _random = random ?? Random();

  final Random _random;
  final int dotCount;

  static const int minLevel = 1;
  static const int maxLevel = 5;

  /// Typical adult capacity for this task sits around three or four objects,
  /// so the ladder tops out at five rather than pretending otherwise.
  int targetsFor(int level) => (level.clamp(minLevel, maxLevel) + 1).clamp(2, 5);

  double speedFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 0.075 + (l - 1) * 0.022; // normalised units per second
  }

  int moveMsFor(int level) {
    final l = level.clamp(minLevel, maxLevel);
    return 4200 + (l - 1) * 350;
  }

  MotTrial next(int level, {bool isClosing = false}) {
    final l = level.clamp(minLevel, maxLevel);
    final targets = targetsFor(l);
    final speed = speedFor(l);
    final dots = <Dot>[];

    for (var i = 0; i < dotCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      dots.add(
        Dot(
          x0: 0.12 + _random.nextDouble() * 0.76,
          y0: 0.12 + _random.nextDouble() * 0.76,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed,
          isTarget: i < targets,
        ),
      );
    }
    dots.shuffle(_random);

    return MotTrial(
      dots: dots,
      showTargetsMs: 1600,
      moveMs: moveMsFor(l),
      level: l,
      isClosing: isClosing,
    );
  }

  /// All of them, or none. A partial answer is not a partial track.
  bool judge(MotTrial trial, Set<int> chosen) =>
      chosen.length == trial.targetCount &&
      chosen.difference(trial.targetIndices).isEmpty;

  /// How many they got, for the feedback line only. It names what went right
  /// and never what went wrong.
  int matched(MotTrial trial, Set<int> chosen) =>
      chosen.intersection(trial.targetIndices).length;
}
