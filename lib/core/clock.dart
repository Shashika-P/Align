/// Time source. Injected everywhere so the 180-second protocol can be verified
/// deterministically in tests without a single real-time `await`.
abstract class Clock {
  /// Milliseconds since epoch. Used for lockout persistence.
  int nowMillis();

  /// Monotonic-ish elapsed time for the protocol itself.
  Duration elapsed();
}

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
