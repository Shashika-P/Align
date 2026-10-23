/// The locked block's clock arithmetic (FR-BLK-01, FR-BLK-05).
///
/// The block is two timestamps, not a count of ticks: whatever refreshes the
/// screen, how often and whether it is late, the answer is the same because it
/// comes from the clock. The block lives in memory only; a killed app loses it
/// and opens on Start with no record (pause and recovery are WP3).
library;

class BlockTimer {
  const BlockTimer._(this.startMs, this.endMs);

  factory BlockTimer.start({required int startMs, required int minutes}) =>
      BlockTimer._(startMs, startMs + minutes * 60000);

  final int startMs;
  final int endMs;

  /// Time left at [nowMs], from zero to the whole block. A clock set back
  /// before the start shows the whole block rather than more than it.
  int remainingMs(int nowMs) => (endMs - nowMs).clamp(0, endMs - startMs);

  bool isOver(int nowMs) => nowMs >= endMs;
}
