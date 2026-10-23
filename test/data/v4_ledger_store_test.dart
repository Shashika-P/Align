import 'package:align/core/store.dart';
import 'package:align/data/v4_ledger_store.dart';
import 'package:align/data/v4_store.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/aggregate_denylist.dart';
import '../support/fakes.dart';
import '../support/v3_keys.dart';

/// DR-01, ARC-09, NFR-TST-06 on the stored v4 Ledger.
void main() {
  LedgerEntry entry(int at, String text) => LedgerEntry.create(
        createdAtMs: at,
        text: text,
        planSnapshot: 'read chapter two',
      );

  test('an empty store loads no entries', () async {
    final s = V4LedgerStore(V4Store(MemoryStore()));
    expect(await s.load(), isEmpty);
  });

  test('entries round-trip through the KeyValueStore, oldest first', () async {
    final base = MemoryStore();
    final s = V4LedgerStore(V4Store(base));
    await s.add(entry(1, 'one'));
    await s.add(entry(2, 'two'));
    final back = await V4LedgerStore(V4Store(base)).load();
    expect(back.map((e) => e.text), ['one', 'two']);
    expect(back.first.planSnapshot, 'read chapter two');
  });

  test(
      'every key written is in the align4. namespace and v3 keys are left '
      'alone', () async {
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
    final observed = ObservedStore(inner);
    await V4LedgerStore(V4Store(observed)).add(entry(1, 'one'));
    expect(observed.keysTouched, isNotEmpty);
    expect(
      observed.keysTouched.where((k) => !k.startsWith('align4.')),
      isEmpty,
    );
    v3Fixture.forEach((k, v) {
      final now = switch (v) {
        int _ => inner.getInt(k),
        bool _ => inner.getBool(k),
        _ => inner.getString(k),
      };
      expect(now, v, reason: 'v3 key $k changed');
    });
  });

  test('no stored key or serialised field is an aggregate (CON-13)', () async {
    final observed = ObservedStore();
    final s = V4LedgerStore(V4Store(observed));
    await s.add(entry(1, 'one'));
    await s.add(entry(2, 'two'));
    expect(aggregateKeys(observed.keysTouched), isEmpty);
    for (final e in await s.load()) {
      expect(aggregateKeys(e.toJson().keys), isEmpty);
    }
  });

  test('a write interrupted at any step leaves the earlier entries readable',
      () async {
    for (var failAt = 1; failAt <= 3; failAt++) {
      final observed = ObservedStore();
      final s = V4LedgerStore(V4Store(observed));
      await s.add(entry(1, 'first'));
      observed.failOnWrite = observed.writes + failAt;
      await expectLater(s.add(entry(2, 'second')), throwsStateError);
      observed.failOnWrite = null;
      final texts = (await s.load()).map((e) => e.text).toList();
      expect(texts.first, 'first', reason: 'interrupted at write $failAt');
      expect(texts.length, inInclusiveRange(1, 2));
    }
  });

  test('update replaces one entry by id and keeps the rest and their order',
      () async {
    final base = MemoryStore();
    final s = V4LedgerStore(V4Store(base));
    await s.add(entry(1, 'one'));
    await s.add(entry(2, 'two'));
    final first = (await s.load()).first;
    await s.update(first.copyWith(rung: 3, easierNext: true));
    final back = await V4LedgerStore(V4Store(base)).load();
    expect(back.map((e) => e.text), ['one', 'two']);
    expect(back.first.rung, 3);
    expect(back.first.easierNext, isTrue);
    expect(back.last.rung, 1);
  });

  test('update of an unknown id writes nothing', () async {
    final observed = ObservedStore();
    final s = V4LedgerStore(V4Store(observed));
    await s.add(entry(1, 'one'));
    final writes = observed.writes;
    await s.update(entry(9, 'ghost'));
    expect(observed.writes, writes);
  });

  test('an unreadable blob reads as an empty ledger', () async {
    final base = MemoryStore();
    await base.setString('align4.ledger', 'not json');
    expect(await V4LedgerStore(V4Store(base)).load(), isEmpty);
  });
}
