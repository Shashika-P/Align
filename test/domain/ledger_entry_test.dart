import 'package:align/domain/ledger_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/aggregate_denylist.dart';

/// DR-01, FR-LED-01, NFR-TST-06: the v4 Ledger entry holds exactly the listed
/// fields, all per-entry, none an aggregate. The ladder rules are in
/// `ladder_test.dart`; `easierNext` is the one boolean WP4 added (FR-LED-04).
void main() {
  const fields = {
    'id',
    'text',
    'createdAtMs',
    'planSnapshot',
    'rung',
    'lastAskedMs',
    'nextEligibleMs',
    'easierNext',
  };

  LedgerEntry make() => LedgerEntry.create(
        createdAtMs: 1700000000000,
        text: 'the chain rule',
        planSnapshot: 'read chapter two',
      );

  test('a new entry carries the sentence, its date and the plan snapshot', () {
    final e = make();
    expect(e.text, 'the chain rule');
    expect(e.createdAtMs, 1700000000000);
    expect(e.planSnapshot, 'read chapter two');
    expect(e.id, isNotEmpty);
  });

  test('a new entry sits on rung 1 and has not been asked yet', () {
    final e = make();
    expect(e.rung, 1);
    expect(e.lastAskedMs, isNull);
  });

  test('the serialised keys are the DR-01 fields, no more', () {
    expect(make().toJson().keys.toSet(), fields);
  });

  test('no serialised key is on the aggregate denylist', () {
    expect(aggregateKeys(make().toJson().keys), isEmpty);
  });

  test('the denylist bites on a seeded aggregate', () {
    expect(aggregateKeys([...fields, 'entryCount']), ['entryCount']);
  });

  test('an entry round-trips through JSON unchanged', () {
    final e = make();
    final back = LedgerEntry.fromJson(e.toJson())!;
    expect(back.id, e.id);
    expect(back.text, e.text);
    expect(back.createdAtMs, e.createdAtMs);
    expect(back.planSnapshot, e.planSnapshot);
    expect(back.rung, e.rung);
    expect(back.lastAskedMs, e.lastAskedMs);
    expect(back.nextEligibleMs, e.nextEligibleMs);
  });

  test('easierNext is false for a new entry and survives a round trip', () {
    expect(make().easierNext, isFalse);
    final set = make().copyWith(easierNext: true);
    expect(LedgerEntry.fromJson(set.toJson())!.easierNext, isTrue);
    expect(LedgerEntry.fromJson(make().toJson())!.easierNext, isFalse);
  });

  test('an entry stored without easierNext reads as false (migrated data)', () {
    final old = make().toJson()..remove('easierNext');
    expect(old.containsKey('easierNext'), isFalse);
    final back = LedgerEntry.fromJson(old)!;
    expect(back.easierNext, isFalse);
    expect(back.text, 'the chain rule');
  });

  test('a non-boolean easierNext reads as no entry', () {
    final bad = make().toJson()..['easierNext'] = 'yes';
    expect(LedgerEntry.fromJson(bad), isNull);
  });

  test('malformed JSON reads as no entry rather than throwing', () {
    expect(LedgerEntry.fromJson(const {'text': 5}), isNull);
    expect(LedgerEntry.fromJson(const {}), isNull);
  });

  test('two entries written at different times have different ids', () {
    final a = make();
    final b = LedgerEntry.create(
      createdAtMs: 1700000000001,
      text: 'x',
      planSnapshot: 'y',
    );
    expect(a.id, isNot(b.id));
  });
}
