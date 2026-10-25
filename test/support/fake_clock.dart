import 'package:align/domain/clock.dart';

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
