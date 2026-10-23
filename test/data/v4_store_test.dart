import 'package:align/core/store.dart';
import 'package:align/data/v3_read_only_store.dart';
import 'package:align/data/v4_store.dart';
import 'package:align/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/aggregate_denylist.dart';
import '../support/fakes.dart';
import '../support/v3_keys.dart';

MemoryStore seededV3() {
  final s = MemoryStore();
  v3Fixture.forEach((k, v) {
    switch (v) {
      case final int i:
        s.setInt(k, i);
      case final bool b:
        s.setBool(k, b);
      case final String t:
        s.setString(k, t);
    }
  });
  return s;
}

Object? read(MemoryStore s, String key, Object sample) => switch (sample) {
      int _ => s.getInt(key),
      bool _ => s.getBool(key),
      _ => s.getString(key),
    };

void main() {
  group('namespace (ARC-09)', () {
    test('a v4 build run over a v3 store leaves every v3 key unchanged',
        () async {
      final inner = seededV3();
      final store = ObservedStore(inner);
      final v4 = V4Store(store);
      final plans = V4PlanStore(v4);
      final settings = V4SettingsStore(v4);

      await plans.save(const LastPlan('read chapter two', 5));
      await plans.load();
      await settings.markFirstSessionDone();
      await settings.load();
      await plans.save(const LastPlan('and chapter three', 6));

      v3Fixture.forEach((key, value) {
        expect(read(inner, key, value), value, reason: 'v3 key $key changed');
      });
      expect(store.keysTouched, isNotEmpty);
      expect(
        store.keysTouched.where((k) => !k.startsWith('align4.')),
        isEmpty,
        reason: 'every v4 write is in the align4. namespace',
      );
    });

    test('the v4 last plan is not the v3 last_plan key', () async {
      final inner = seededV3();
      final plans = V4PlanStore(V4Store(inner));
      expect(await plans.load(), isNull, reason: 'v3 plan is not read as v4');
    });

    test('v3 is read-only through V3ReadOnlyStore', () async {
      final inner = seededV3();
      final ro = V3ReadOnlyStore(inner);
      expect(ro.getInt('block_minutes'), 45);
      expect(ro.getBool('haptics_on'), isTrue);
      expect(ro.getString('review_pace'), 'steady');
      expect(
        () => ro.setInt('block_minutes', 90),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => ro.setBool('sound_on', true),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => ro.setString('last_plan', 'x'),
        throwsA(isA<AssertionError>()),
      );
      expect(() => ro.remove('ledger_entries'), throwsA(isA<AssertionError>()));
      expect(inner.getInt('block_minutes'), 45);
      expect(inner.getString('ledger_entries'), isNotNull);
    });
  });

  group('last plan (DR-09)', () {
    test('one record, replaced on each save', () async {
      final inner = MemoryStore();
      final plans = V4PlanStore(V4Store(inner));
      expect(await plans.load(), isNull);
      await plans.save(const LastPlan('first', 1));
      await plans.save(const LastPlan('second', 2));
      final p = (await plans.load())!;
      expect(p.text, 'second');
      expect(p.atMs, 2);
    });
  });

  group('atomic writes (ARC-09)', () {
    for (var k = 1; k <= 3; k++) {
      test('a write interrupted at step $k leaves a readable value', () async {
        final inner = MemoryStore();
        final good = V4PlanStore(V4Store(inner));
        await good.save(const LastPlan('old plan', 1));

        final flaky = ObservedStore(inner)..failOnWrite = k;
        try {
          await V4PlanStore(V4Store(flaky)).save(const LastPlan('new plan', 2));
        } on StateError {
          // the interruption
        }

        final after = await V4PlanStore(V4Store(inner)).load();
        expect(after, isNotNull, reason: 'never lost');
        expect(['old plan', 'new plan'], contains(after!.text));
      });
    }

    test('an interrupted first-ever write leaves nothing half-written',
        () async {
      for (var k = 1; k <= 3; k++) {
        final inner = MemoryStore();
        final flaky = ObservedStore(inner)..failOnWrite = k;
        try {
          await V4PlanStore(V4Store(flaky)).save(const LastPlan('new', 2));
        } on StateError {
          // the interruption
        }
        final after = await V4PlanStore(V4Store(inner)).load();
        expect(after == null || after.text == 'new', isTrue, reason: 'k=$k');
      }
    });

    test('unreadable data reads as nothing, not as a crash', () async {
      final inner = MemoryStore();
      await inner.setString('align4.last_plan', '{not json');
      expect(await V4PlanStore(V4Store(inner)).load(), isNull);
    });

    test('a damaged value falls back to the finished copy', () async {
      final inner = MemoryStore();
      await inner.setString('align4.last_plan', '{broken');
      await inner.setString(
        'align4.last_plan.next',
        '{"v":4,"d":{"text":"kept","atMs":9}}',
      );
      expect((await V4PlanStore(V4Store(inner)).load())!.text, 'kept');
    });
  });

  group('schema (DR-01, NFR-TST-06)', () {
    test('serialised keys are exactly the DR-01 items', () async {
      final inner = MemoryStore();
      final v4 = V4Store(inner);
      await V4PlanStore(v4).save(const LastPlan('x', 1));
      await V4SettingsStore(v4).markFirstSessionDone();
      expect(v4.read('last_plan')!.keys.toSet(), {'text', 'atMs'});
      expect(
        v4.read('settings')!.keys.toSet(),
        {'version', 'firstSessionDone'},
      );
    });

    test('no persisted key is an aggregate', () async {
      final store = ObservedStore();
      final v4 = V4Store(store);
      await V4PlanStore(v4).save(const LastPlan('x', 1));
      await V4SettingsStore(v4).markFirstSessionDone();
      final keys = {
        ...store.keysTouched,
        ...v4.read('last_plan')!.keys,
        ...v4.read('settings')!.keys,
      };
      expect(aggregateKeys(keys), isEmpty);
    });

    test('the denylist catches seeded aggregates', () {
      expect(
        aggregateKeys([
          'session_count',
          'totalMinutes',
          'avgScore',
          'longest_run',
          'ledger_blocks',
          'protocol_use_count',
        ]),
        hasLength(6),
      );
      expect(aggregateKeys(['firstSessionDone', 'atMs', 'text']), isEmpty);
    });
  });

  group('settings are versioned (DR-07)', () {
    test('no stored settings load as defaults', () async {
      final s = await V4SettingsStore(V4Store(MemoryStore())).load();
      expect(s.version, V4SettingsStore.currentVersion);
      expect(s.firstSessionDone, isFalse);
    });

    test('version n-1 loads and is migrated on the next write', () async {
      final inner = MemoryStore();
      await inner.setString(
        'align4.settings',
        '{"v":4,"d":{"version":0,"firstSessionDone":true}}',
      );
      final store = V4SettingsStore(V4Store(inner));
      expect((await store.load()).firstSessionDone, isTrue);
      await store.markFirstSessionDone();
      expect(
        V4Store(inner).read('settings')!['version'],
        V4SettingsStore.currentVersion,
      );
    });

    test(
        'a future version loads without error, unknown keys ignored, and is '
        'never written down', () async {
      final inner = MemoryStore();
      const raw =
          '{"v":4,"d":{"version":99,"firstSessionDone":true,"newThing":1}}';
      await inner.setString('align4.settings', raw);
      final store = V4SettingsStore(V4Store(inner));
      expect((await store.load()).firstSessionDone, isTrue);
      await store.markFirstSessionDone();
      expect(inner.getString('align4.settings'), raw);
    });
  });
}
