import 'package:align/core/store.dart';
import 'package:align/data/v4_block_store.dart';
import 'package:align/data/v4_store.dart';
import 'package:align/domain/block_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/aggregate_denylist.dart';
import '../support/fakes.dart';
import '../support/v3_keys.dart';

/// DR-01 "block state": state, counted time, position and plan snapshot, in the
/// v4 namespace only (ARC-09).
void main() {
  const snap = BlockSnapshot(
    state: BlockRunState.running,
    countedMs: 600000,
    lengthMs: 2700000,
    planSnapshot: 'read chapter two',
  );

  V4BlockStore storeOver(MemoryStore inner) => V4BlockStore(V4Store(inner));

  test('nothing stored reads as no block', () async {
    expect(await storeOver(MemoryStore()).load(), isNull);
  });

  test('a snapshot round-trips in each state', () async {
    for (final state in BlockRunState.values) {
      final inner = MemoryStore();
      final s = storeOver(inner);
      await s.save(
        BlockSnapshot(
          state: state,
          countedMs: 5,
          lengthMs: 10,
          planSnapshot: 'p',
        ),
      );
      final back = (await s.load())!;
      expect(back.state, state);
      expect(back.countedMs, 5);
      expect(back.lengthMs, 10);
      expect(back.planSnapshot, 'p');
    }
  });

  test('one record: a second save replaces the first', () async {
    final s = storeOver(MemoryStore());
    await s.save(snap);
    await s.save(
      const BlockSnapshot(
        state: BlockRunState.paused,
        countedMs: 900000,
        lengthMs: 2700000,
        planSnapshot: 'read chapter two',
      ),
    );
    expect((await s.load())!.countedMs, 900000);
  });

  test('clear removes it', () async {
    final s = storeOver(MemoryStore());
    await s.save(snap);
    await s.clear();
    expect(await s.load(), isNull);
  });

  test('junk or a partial record reads as nothing, not a crash', () async {
    final inner = MemoryStore();
    await inner.setString('align4.block', '{not json');
    expect(await storeOver(inner).load(), isNull);
    await inner.setString(
      'align4.block',
      '{"v":4,"d":{"state":"running","countedMs":1}}',
    );
    expect(await storeOver(inner).load(), isNull);
    await inner.setString(
      'align4.block',
      '{"v":4,"d":{"state":"sulking","countedMs":1,"lengthMs":2,"plan":"p"}}',
    );
    expect(await storeOver(inner).load(), isNull);
  });

  for (var k = 1; k <= 3; k++) {
    test('a write interrupted at step $k leaves a readable record', () async {
      final inner = MemoryStore();
      await storeOver(inner).save(snap);
      final flaky = ObservedStore(inner)..failOnWrite = k;
      try {
        await V4BlockStore(V4Store(flaky)).save(
          const BlockSnapshot(
            state: BlockRunState.paused,
            countedMs: 1,
            lengthMs: 2700000,
            planSnapshot: 'x',
          ),
        );
      } on StateError {
        // the interruption
      }
      expect(await storeOver(inner).load(), isNotNull);
    });
  }

  test('only the DR-01 block items are stored, and none is an aggregate',
      () async {
    final observed = ObservedStore();
    final v4 = V4Store(observed);
    await V4BlockStore(v4).save(snap);
    final keys = v4.read('block')!.keys.toSet();
    expect(keys, {'state', 'countedMs', 'lengthMs', 'plan'});
    expect(aggregateKeys(keys), isEmpty);
    // FR-BLK-06: no break is scheduled, so nothing about one is stored.
    expect(keys.any((k) => k.toLowerCase().contains('break')), isFalse);
    expect(
      observed.keysTouched.where((k) => !k.startsWith('align4.')),
      isEmpty,
    );
  });

  test('v3 keys are neither read as a block nor changed', () async {
    final inner = MemoryStore();
    v3Fixture.forEach((k, v) {
      switch (v) {
        case final int i:
          inner.setInt(k, i);
        case final bool b:
          inner.setBool(k, b);
        case final String t:
          inner.setString(k, t);
      }
    });
    final s = storeOver(inner);
    expect(await s.load(), isNull, reason: 'v3 lock_* keys are not a block');
    await s.save(snap);
    await s.clear();
    expect(inner.getInt('lock_until_ms'), 1700002700000);
    expect(inner.getString('lock_goal'), 'calculus');
    expect(inner.getBool('lock_open'), false);
  });
}
