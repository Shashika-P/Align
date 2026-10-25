import 'dart:convert';

import 'package:align/domain/key_value_store.dart';
import '../support/memory_store.dart';
import 'package:align/data/migration_v3_to_v4.dart';
import 'package:align/data/v3_records.dart';
import 'package:align/data/v4_ledger_store.dart';
import 'package:align/data/v4_store.dart';
import 'package:align/domain/ladder.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/aggregate_denylist.dart';
import '../support/fakes.dart';
import '../support/v3_fixtures.dart';

/// WP5: DR-02, DR-03, DR-08, FR-LED-09, ARC-09, NFR-TST-06. Every test runs on
/// in-memory fixtures; the migration is never run on real data.
void main() {
  MigrationV3ToV4 migrator(KeyValueStore s) =>
      MigrationV3ToV4(s, clock: StepClock(migrationMs));

  Future<List<LedgerEntry>> v4Entries(MemoryStore s) =>
      V4LedgerStore(V4Store(s)).load();

  /// Walks every map key in the JSON of [raw].
  Iterable<String> jsonKeys(Object? node) sync* {
    if (node is Map) {
      for (final e in node.entries) {
        yield e.key as String;
        yield* jsonKeys(e.value);
      }
    } else if (node is List) {
      for (final item in node) {
        yield* jsonKeys(item);
      }
    }
  }

  group('every sentence and date survives (DR-02)', () {
    test('all five fixture sentences are in v4 with their dates', () async {
      final store = realShapedV3();
      final result = await migrator(store).run();
      expect(result, MigrationResult.migrated);

      final entries = await v4Entries(store);
      expect(entries, hasLength(v3Sentences.length));
      for (final want in v3Sentences) {
        final hit = entries.where((e) => e.createdAtMs == want.atMs);
        expect(hit, hasLength(1), reason: 'date ${want.atMs}');
        expect(hit.single.text, want.text);
      }
    });

    test('unmapped v3 state starts on rung 1 with the rung-1 interval',
        () async {
      final store = realShapedV3();
      await migrator(store).run();
      for (final e in await v4Entries(store)) {
        expect(e.rung, 1);
        expect(e.planSnapshot, isEmpty, reason: 'prompts then show the date');
        expect(e.lastAskedMs, isNull);
        expect(e.nextEligibleMs, migrationMs + Ladder.gapMs(1));
        expect(e.nextEligibleMs, migrationMs + 2 * day);
        expect(e.easierNext, isFalse);
      }
    });

    test('two sentences with the same date keep distinct ids', () async {
      final store = realShapedV3(
        ledger: [
          'v3|1700500000000|45|1|0|0|first',
          'v3|1700500000000|45|1|0|0|second',
        ].join(V3LedgerEntry.separator),
      );
      await migrator(store).run();
      final entries = await v4Entries(store);
      expect(entries.map((e) => e.text), unorderedEquals(['first', 'second']));
      expect(entries.map((e) => e.id).toSet(), hasLength(2));
    });

    test('entries a v4 build already saved are kept, not duplicated', () async {
      final store = realShapedV3();
      final mine = LedgerEntry.create(
        createdAtMs: 1700550000000,
        text: 'written on the v4 build',
        planSnapshot: 'a plan',
      );
      await V4LedgerStore(V4Store(store)).add(mine);
      await migrator(store).run();
      final entries = await v4Entries(store);
      expect(entries, hasLength(v3Sentences.length + 1));
      expect(entries.where((e) => e.id == mine.id), hasLength(1));
      expect(
        entries.firstWhere((e) => e.id == mine.id).planSnapshot,
        'a plan',
      );
    });

    test('the v3 last plan becomes the v4 last plan, unless one exists',
        () async {
      final fresh = realShapedV3();
      await migrator(fresh).run();
      final plan = (await V4PlanStore(V4Store(fresh)).load())!;
      expect(plan.text, 'close the book and write what I remember');
      expect(plan.atMs, 1700000000000);

      final had = realShapedV3();
      await V4PlanStore(V4Store(had)).save(const LastPlan('newer plan', 5));
      await migrator(had).run();
      expect((await V4PlanStore(V4Store(had)).load())!.text, 'newer plan');
    });
  });

  group('what the migration deletes (DR-02, DR-08, FR-LED-09)', () {
    test(
        'every aggregate, palette, Mood, staircase, router and onboarding '
        'key is gone', () async {
      final store = realShapedV3();
      for (final k in removedAfterMigration) {
        expect(store.keys, contains(k), reason: 'fixture must hold $k first');
      }
      await migrator(store).run();
      for (final k in removedAfterMigration) {
        expect(store.keys, isNot(contains(k)), reason: k);
      }
    });

    test('keys that live code still reads are untouched', () async {
      final store = realShapedV3();
      final before = snapshot(store);
      await migrator(store).run();
      for (final k in keptAfterMigration) {
        expect(snapshot(store)[k], before[k], reason: k);
      }
    });

    test('nothing is left but kept v3 keys and the v4 namespace', () async {
      final store = realShapedV3();
      await migrator(store).run();
      final stray = store.keys.where(
        (k) => !k.startsWith('align4.') && !keptAfterMigration.contains(k),
      );
      expect(stray, isEmpty);
    });

    test(
        'with no sentences, aggregates are still removed and no ledger is '
        'written', () async {
      final store = MemoryStore();
      await store.setInt('session_count', 4);
      await store.setInt('ledger_blocks', 4);
      await store.setInt('ledger_minutes', 180);
      await migrator(store).run();
      expect(store.keys, isNot(contains('session_count')));
      expect(store.keys, isNot(contains('ledger_blocks')));
      expect(store.keys, isNot(contains('ledger_minutes')));
      expect(store.keys, isNot(contains('align4.ledger')));
    });
  });

  group('idempotent (DR-02)', () {
    test('a second run changes nothing and writes nothing', () async {
      final store = realShapedV3();
      await migrator(store).run();
      final after = snapshot(store);

      final watched = ObservedStore(store);
      final again = await migrator(watched).run();
      expect(again, MigrationResult.nothingToDo);
      expect(watched.writes, 0);
      expect(snapshot(store), after);
    });

    test('a sentence deleted after migrating does not come back', () async {
      final store = realShapedV3();
      await migrator(store).run();
      final ledger = V4LedgerStore(V4Store(store));
      final gone = (await ledger.load()).first;
      await ledger.delete(gone.id);
      await migrator(store).run();
      expect((await ledger.load()).where((e) => e.id == gone.id), isEmpty);
    });

    test('a fresh install has nothing to do and writes nothing', () async {
      final watched = ObservedStore();
      expect(await migrator(watched).run(), MigrationResult.nothingToDo);
      expect(watched.writes, 0);
      expect(watched.keys, isEmpty);
    });
  });

  group('an interrupted run leaves v3 readable at every write (DR-03)', () {
    test('the clean run has enough write steps to be worth interrupting',
        () async {
      final watched = ObservedStore(realShapedV3());
      await migrator(watched).run();
      expect(watched.writes, greaterThan(15));
    });

    test(
        'failing after each write: sentences recoverable, v3 untouched until '
        'the copy is verified, no half-written v4, the retry finishes',
        () async {
      final clean = realShapedV3();
      final cleanCounter = ObservedStore(clean);
      await migrator(cleanCounter).run();
      final steps = cleanCounter.writes;
      final cleanFinal = snapshot(clean);

      for (var k = 1; k <= steps; k++) {
        final store = realShapedV3();
        final original = snapshot(store);
        final flaky = ObservedStore(store)..failOnWrite = k;
        await expectLater(
          migrator(flaky).run(),
          throwsA(isA<StateError>()),
          reason: 'write $k',
        );

        final entries = await v4Entries(store);
        final v3Texts = V3LedgerEntry.decodeAll(
          store.getString('ledger_entries'),
        ).map((e) => e.text);
        final recoverable = {...entries.map((e) => e.text), ...v3Texts};
        for (final want in v3Sentences) {
          expect(recoverable, contains(want.text), reason: 'k=$k ${want.text}');
        }

        final verified = store.getString('align4.migration') != null;
        if (!verified) {
          // Nothing of v3 may have changed before the copy was verified.
          final v3Only = snapshot(store)
            ..removeWhere((key, _) => key.startsWith('align4.'));
          expect(
            v3Only,
            original,
            reason: 'v3 changed before verification at k=$k',
          );
          expect(
            entries.isEmpty || entries.length == v3Sentences.length,
            isTrue,
            reason: 'half a ledger at k=$k',
          );
        }

        // Next launch: the migration runs again on a healthy store.
        await migrator(store).run();
        expect(snapshot(store), cleanFinal, reason: 'retry after k=$k');
      }
    });
  });

  group(
      'a failed run is silent but safe, and the next launch retries '
      '(ruling 3)', () {
    test(
        'runSafely swallows a thrown write, leaves every v3 key unchanged '
        'and writes no v4 data', () async {
      final store = realShapedV3();
      final original = snapshot(store);
      final flaky = ObservedStore(store)..failOnWrite = 1;

      final result = await migrator(flaky).runSafely();

      expect(result, MigrationResult.failed);
      expect(snapshot(store), original);
      expect(store.keys.where((k) => k.startsWith('align4.')), isEmpty);

      // The next launch retries and succeeds.
      expect(await migrator(store).runSafely(), MigrationResult.migrated);
      expect(await v4Entries(store), hasLength(v3Sentences.length));
    });

    test('a copy that does not read back leaves v3 untouched and no marker',
        () async {
      final store = realShapedV3();
      final original = snapshot(store);
      final dropping = _DroppingStore(store, dropPrefix: 'align4.ledger');

      final result = await migrator(dropping).run();

      expect(result, MigrationResult.verificationFailed);
      expect(snapshot(store), original);
      expect(store.keys, isNot(contains('align4.migration')));

      expect(await migrator(store).run(), MigrationResult.migrated);
      expect(await v4Entries(store), hasLength(v3Sentences.length));
    });
  });

  group('migrated entries all fall due together (ruling 2)', () {
    Future<List<LedgerEntry>> fifty() async {
      final store = realShapedV3(ledger: manyV3Records(50));
      await migrator(store).run();
      return v4Entries(store);
    }

    test('50 entries share one next-eligible date; nothing is staggered',
        () async {
      final entries = await fifty();
      expect(entries, hasLength(50));
      expect(entries.map((e) => e.nextEligibleMs).toSet(), {
        migrationMs + 2 * day,
      });
    });

    test('with a cap of 2 the two oldest are asked first, in any input order',
        () async {
      final entries = await fifty();
      const now = migrationMs + 2 * day;
      for (final input in [entries, entries.reversed.toList()]) {
        final asked = Ladder.select(input, nowMs: now, cap: 2);
        expect(asked.map((e) => e.text), [
          'sentence number 0',
          'sentence number 1',
        ]);
      }
      expect(Ladder.select(entries, nowMs: now - 1, cap: 2), isEmpty);
    });
  });

  group('the final v4 schema holds no aggregate (CON-13, NFR-TST-06)', () {
    test('no stored v4 key or field name is on the denylist', () async {
      final store = realShapedV3();
      await migrator(store).run();
      await V4PlanStore(V4Store(store)).save(const LastPlan('x', 1));
      await V4SettingsStore(V4Store(store)).markFirstSessionDone();

      final names = <String>[];
      for (final key in store.keys.where((k) => k.startsWith('align4.'))) {
        names.add(key.substring('align4.'.length));
        names.addAll(jsonKeys(jsonDecode(store.getString(key)!)));
      }
      expect(names, isNotEmpty);
      expect(aggregateKeys(names), isEmpty);
    });

    test('the sentences keep only per-entry fields', () async {
      final store = realShapedV3();
      await migrator(store).run();
      final entry = ((jsonDecode(store.getString('align4.ledger')!)
              as Map<String, dynamic>)['d'] as Map<String, dynamic>)['entries']
          as List<dynamic>;
      expect((entry.first as Map<String, dynamic>).keys.toSet(), {
        'id',
        'text',
        'createdAtMs',
        'planSnapshot',
        'rung',
        'lastAskedMs',
        'nextEligibleMs',
        'easierNext',
      });
    });
  });
}

/// A store that silently ignores writes to keys with [dropPrefix], to play a
/// copy that does not read back as written.
class _DroppingStore implements KeyValueStore {
  _DroppingStore(this.inner, {required this.dropPrefix});

  final MemoryStore inner;
  final String dropPrefix;

  @override
  bool? getBool(String key) => inner.getBool(key);
  @override
  int? getInt(String key) => inner.getInt(key);
  @override
  String? getString(String key) => inner.getString(key);
  @override
  Future<void> setBool(String key, bool value) async {
    if (!key.startsWith(dropPrefix)) await inner.setBool(key, value);
  }

  @override
  Future<void> setInt(String key, int value) async {
    if (!key.startsWith(dropPrefix)) await inner.setInt(key, value);
  }

  @override
  Future<void> setString(String key, String value) async {
    if (!key.startsWith(dropPrefix)) await inner.setString(key, value);
  }

  @override
  Future<void> remove(String key) => inner.remove(key);

  @override
  Set<String> get keys => inner.keys;
}
