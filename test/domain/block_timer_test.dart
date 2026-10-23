import 'package:align/domain/block_timer.dart';
import 'package:flutter_test/flutter_test.dart';

/// FR-BLK-01, FR-BLK-05: the block is arithmetic on clock timestamps
/// (end = start + length). Nothing here counts ticks.
void main() {
  const start = 1700000000000;
  const minute = 60000;
  late final timer = BlockTimer.start(startMs: start, minutes: 45);

  test('the end is start plus the block length', () {
    expect(timer.startMs, start);
    expect(timer.endMs, start + 45 * minute);
  });

  test('at the start the whole block remains', () {
    expect(timer.remainingMs(start), 45 * minute);
    expect(timer.isOver(start), isFalse);
  });

  test('remaining time follows the clock, however it jumps', () {
    expect(timer.remainingMs(start + 10 * minute), 35 * minute);
    expect(timer.remainingMs(start + 44 * minute + 59000), 1000);
    expect(timer.isOver(start + 44 * minute + 59000), isFalse);
  });

  test('over at the end and after, and remaining never goes negative', () {
    expect(timer.isOver(start + 45 * minute), isTrue);
    expect(timer.remainingMs(start + 45 * minute), 0);
    expect(timer.remainingMs(start + 500 * minute), 0);
    expect(timer.isOver(start + 500 * minute), isTrue);
  });

  test('a clock set back never shows more than the block length', () {
    expect(timer.remainingMs(start - 10 * minute), 45 * minute);
    expect(timer.isOver(start - 10 * minute), isFalse);
  });
}
