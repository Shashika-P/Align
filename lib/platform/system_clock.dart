import '../domain/clock.dart';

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
