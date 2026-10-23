/// The locked block's clock arithmetic (FR-BLK-01, FR-BLK-03, FR-BLK-05).
///
/// The block counts running time only: a position, not a deadline. Whatever
/// refreshes the screen, how often and whether it is late, the answer is the
/// same because it comes from the clock. Paused time is never counted, so
/// pausing neither ends nor extends the block, and a clock set back counts
/// nothing rather than a negative amount.
///
/// The record behind a kill is a BlockSnapshot (block_state.dart); a timer
/// restored from one starts paused at the persisted position.
library;

class BlockTimer {
  const BlockTimer._(this.lengthMs, this.countedMs, this.runningSinceMs);

  factory BlockTimer.start({required int startMs, required int minutes}) =>
      BlockTimer._(minutes * 60000, 0, startMs);

  /// A block read back after a kill: paused at [countedMs]. A damaged value is
  /// held inside the block rather than trusted.
  factory BlockTimer.restore({
    required int lengthMs,
    required int countedMs,
  }) =>
      BlockTimer._(lengthMs, countedMs.clamp(0, lengthMs), null);

  /// The whole block, in running milliseconds.
  final int lengthMs;

  /// Running time banked before the current run.
  final int countedMs;

  /// When the current run began, or null while paused.
  final int? runningSinceMs;

  bool get isRunning => runningSinceMs != null;

  /// Running time at [nowMs], never below zero and never past the length.
  int countedAt(int nowMs) {
    final since = runningSinceMs;
    final run = since == null ? 0 : (nowMs - since).clamp(0, lengthMs);
    return (countedMs + run).clamp(0, lengthMs);
  }

  int remainingMs(int nowMs) => lengthMs - countedAt(nowMs);

  bool isOver(int nowMs) => countedAt(nowMs) >= lengthMs;

  /// How much of the block has run, from 0 to 1.
  double fraction(int nowMs) =>
      lengthMs == 0 ? 1.0 : countedAt(nowMs) / lengthMs;

  /// The same position, no longer running. Pausing a paused block is a no-op.
  BlockTimer pause(int nowMs) =>
      isRunning ? BlockTimer._(lengthMs, countedAt(nowMs), null) : this;

  /// Running again from the same position. Resuming a running block is a no-op.
  BlockTimer resume(int nowMs) =>
      isRunning ? this : BlockTimer._(lengthMs, countedMs, nowMs);
}
