import 'package:align/domain/block_timer.dart';
import 'package:flutter_test/flutter_test.dart';

/// FR-BLK-01, FR-BLK-03, FR-BLK-05: the block counts running time only. It is
/// arithmetic on clock timestamps; nothing here counts ticks, and paused time
/// never counts.
void main() {
  const start = 1700000000000;
  const minute = 60000;
  BlockTimer fresh() => BlockTimer.start(startMs: start, minutes: 45);

  test('a new block has the whole length to run and nothing counted', () {
    final t = fresh();
    expect(t.lengthMs, 45 * minute);
    expect(t.isRunning, isTrue);
    expect(t.countedAt(start), 0);
    expect(t.remainingMs(start), 45 * minute);
    expect(t.isOver(start), isFalse);
  });

  test('counted time follows the clock, however it jumps', () {
    final t = fresh();
    expect(t.countedAt(start + 10 * minute), 10 * minute);
    expect(t.remainingMs(start + 44 * minute + 59000), 1000);
    expect(t.isOver(start + 44 * minute + 59000), isFalse);
  });

  test('over at the length and after; counted never passes the length', () {
    final t = fresh();
    expect(t.isOver(start + 45 * minute), isTrue);
    expect(t.countedAt(start + 500 * minute), 45 * minute);
    expect(t.remainingMs(start + 500 * minute), 0);
  });

  test('a clock set back counts nothing, never a negative amount', () {
    final t = fresh();
    expect(t.countedAt(start - 10 * minute), 0);
    expect(t.fraction(start - 10 * minute), 0);
    expect(t.isOver(start - 10 * minute), isFalse);
  });

  group('pause and resume (FR-BLK-03)', () {
    test(
        'run 10 minutes, pause 30, resume: 10 minutes counted, same '
        'position', () {
      final running = fresh();
      final paused = running.pause(start + 10 * minute);
      expect(paused.isRunning, isFalse);
      final atPause = paused.fraction(start + 10 * minute);

      // 30 minutes pass while paused.
      expect(paused.countedAt(start + 40 * minute), 10 * minute);
      expect(paused.fraction(start + 40 * minute), atPause);

      final resumed = paused.resume(start + 40 * minute);
      expect(resumed.isRunning, isTrue);
      expect(resumed.countedAt(start + 40 * minute), 10 * minute);
      expect(resumed.fraction(start + 40 * minute), atPause);
      expect(resumed.remainingMs(start + 40 * minute), 35 * minute);
    });

    test('pausing neither ends nor extends the block', () {
      final paused = fresh().pause(start + 44 * minute);
      expect(paused.isOver(start + 999 * minute), isFalse);
      expect(paused.lengthMs, 45 * minute);
      final resumed = paused.resume(start + 999 * minute);
      expect(resumed.remainingMs(start + 999 * minute), 1 * minute);
      expect(resumed.isOver(start + 999 * minute + minute), isTrue);
    });

    test('pausing twice or resuming a running block changes nothing', () {
      final paused = fresh().pause(start + minute);
      expect(paused.pause(start + 5 * minute).countedAt(start), minute);
      final running = fresh();
      expect(
        running.resume(start + 5 * minute).countedAt(start + 6 * minute),
        6 * minute,
      );
    });
  });

  group('restore after a kill (FR-BLK-04)', () {
    test('a restored block is paused at the persisted position', () {
      final t =
          BlockTimer.restore(lengthMs: 45 * minute, countedMs: 12 * minute);
      expect(t.isRunning, isFalse);
      expect(t.countedAt(start + 9000 * minute), 12 * minute);
      expect(t.resume(start).countedAt(start + minute), 13 * minute);
    });

    test('a damaged snapshot cannot count past the length or below zero', () {
      expect(
        BlockTimer.restore(lengthMs: 100, countedMs: 999).countedAt(0),
        100,
      );
      expect(BlockTimer.restore(lengthMs: 100, countedMs: -5).countedAt(0), 0);
    });
  });
}
