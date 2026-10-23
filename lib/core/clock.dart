import '../domain/clock.dart';

// The port lives in the domain now (ARC-02); this keeps the old import path.
export '../domain/clock.dart' show Clock;

/// Real clock. `elapsed()` counts from construction.
class SystemClock implements Clock {
  SystemClock() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  @override
  int nowMillis() => DateTime.now().millisecondsSinceEpoch;

  @override
  Duration elapsed() => _stopwatch.elapsed;

  void reset() {
    _stopwatch
      ..reset()
      ..start();
  }
}

/// Test clock. Advance it by hand.
class FakeClock implements Clock {
  FakeClock({int epochMillis = 1700000000000}) : _epoch = epochMillis;

  int _epoch;
  Duration _elapsed = Duration.zero;

  @override
  int nowMillis() => _epoch;

  @override
  Duration elapsed() => _elapsed;

  void advance(Duration d) {
    _elapsed += d;
    _epoch += d.inMilliseconds;
  }

  /// Move wall time only (simulates the user changing their device clock).
  void advanceWallOnly(Duration d) => _epoch += d.inMilliseconds;
}
