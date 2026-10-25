/// Time source (CON-16, NFR-PRF-02). Injected everywhere, so every timed
/// behaviour is testable with a hand-driven clock and no real-time `await`.
///
/// This is the port. `SystemClock` lives in `platform/system_clock.dart`; tests use `StepClock` (`test/support/fakes.dart`)
/// and implement it; the old import path keeps working.
abstract class Clock {
  /// Milliseconds since epoch. Used for persistence.
  int nowMillis();

  /// Monotonic-ish elapsed time since the clock was created.
  Duration elapsed();
}
