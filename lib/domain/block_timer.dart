/// The locked block's clock arithmetic (FR-BLK-01, FR-BLK-05).
library;

/// STUB (WP1b tests-first): every member throws until the implementation lands.
class BlockTimer {
  // ignore: unused_element
  const BlockTimer._(this.startMs, this.endMs);

  factory BlockTimer.start({required int startMs, required int minutes}) =>
      throw UnimplementedError('BlockTimer.start');

  final int startMs;
  final int endMs;

  int remainingMs(int nowMs) => throw UnimplementedError('remainingMs');

  bool isOver(int nowMs) => throw UnimplementedError('isOver');
}
