import '../domain/clock.dart';
import '../domain/key_value_store.dart';
import '../domain/ladder.dart';
import '../domain/ledger_entry.dart';
import '../domain/plan.dart';
import 'v3_keys.dart';
import 'v3_records.dart';
import 'v4_ledger_store.dart';
import 'v4_store.dart';

/// What a run of the v3 to v4 migration did.
enum MigrationResult {
  /// No v3 data and no earlier run: nothing was written.
  nothingToDo,

  /// The sentences were copied, verified, and the old keys removed.
  migrated,

  /// An earlier run was interrupted after the copy was verified; this run
  /// finished removing the old keys.
  finishedCleanup,

  /// The v4 copy did not read back as written; v3 was left untouched and what
  /// this run wrote to v4 was taken out again.
  verificationFailed,

  /// A write threw; v3 was left readable and the next launch retries. Settings
  /// and the Ledger screen say so ([MigrationResultNotice.sentencesNotMoved]).
  failed,
}

extension MigrationResultNotice on MigrationResult {
  /// True when the person's earlier sentences are still where v3 kept them: a
  /// write failed or the copy did not read back. Settings and the Ledger screen
  /// say so, and the next launch tries again.
  bool get sentencesNotMoved =>
      this == MigrationResult.failed ||
      this == MigrationResult.verificationFailed;
}

/// The record that says the v4 copy was written and verified (DR-03). It is
/// written after the check and before anything of v3 is removed, so a run that
/// is interrupted while removing keys finishes the removal and never copies the
/// sentences a second time, which would bring back one the person has since
/// deleted.
class MigrationMarker {
  const MigrationMarker._();

  static const name = 'migration';
  static const storeKey = '${V4Store.prefix}$name';
}

/// Moves v3 data to v4 on the first launch of the v4 build (DR-02, DR-03,
/// FR-LED-09, DR-08, ARC-09).
///
/// In order, and in these steps only:
///
///  1. Finish any half-written v4 record (a `.next` copy left by a crash).
///  2. Copy every v3 sentence and its date into the v4 Ledger, merged with any
///     sentences a v4 build already saved. Where v3 state cannot be mapped to a
///     rung the entry starts on rung 1, next eligible one rung-1 interval after
///     the migration date, with no plan snapshot (so prompts show the date).
///     Every migrated entry therefore falls due the same day; the selection's
///     tie-break (oldest first, then id) decides which are asked first.
///  3. Carry the v3 last plan over, unless v4 already has one.
///  4. Read the v4 copy back and compare it with what was meant to be written.
///     If it does not match, stop: v3 has not been touched.
///  5. Write the marker.
///  6. Remove the aggregate and legacy keys, then the v3 sentences last.
///
/// No v3 key is changed or removed before step 5. A failure at any write leaves
/// v3 readable and v4 either as it was or complete; the next launch runs it
/// again. Once the marker exists only step 6 runs.
class MigrationV3ToV4 {
  MigrationV3ToV4(this._store, {required Clock clock}) : _clock = clock;

  final KeyValueStore _store;
  final Clock _clock;

  late final V4Store _v4 = V4Store(_store);

  /// Runs the migration. Throws when a write fails; [runSafely] does not.
  Future<MigrationResult> run() async {
    await _heal();

    if (_v4.read(MigrationMarker.name) != null) {
      return await _removeV3() ? MigrationResult.finishedCleanup : _nothing;
    }

    final keys = _store.keys;
    final hasV3 =
        keys.contains(V3Keys.ledgerEntries) || keys.any(V3Keys.isRemovedKey);
    if (!hasV3) return _nothing;

    final migrated = _migratedEntries();
    final ledger = V4LedgerStore(_v4);
    final existing = await ledger.load();
    final existingIds = {for (final e in existing) e.id};
    final fresh = [
      for (final e in migrated)
        if (!existingIds.contains(e.id)) e,
    ];
    if (fresh.isNotEmpty) {
      final merged = [...existing, ...fresh]..sort(_oldestFirst);
      await _v4.write('ledger', {
        'entries': [for (final e in merged) e.toJson()],
      });
    }

    final planStore = V4PlanStore(_v4);
    final carried = _carriedPlan();
    LastPlan? written;
    if (carried != null && await planStore.load() == null) {
      await planStore.save(carried);
      written = carried;
    }

    if (!await _verify(migrated, written)) {
      // Put v4 back as this run found it, so nothing half-done stays behind.
      if (fresh.isNotEmpty) {
        if (existing.isEmpty) {
          await _v4.remove('ledger');
        } else {
          await _v4.write('ledger', {
            'entries': [for (final e in existing) e.toJson()],
          });
        }
      }
      if (written != null) await _v4.remove('last_plan');
      return MigrationResult.verificationFailed;
    }

    await _v4.write(MigrationMarker.name, {'from': 3});
    await _removeV3();
    return MigrationResult.migrated;
  }

  /// Like [run], for the app's start-up: a failure leaves v3 as it was and the
  /// next launch tries again. Nothing is shown to the person.
  Future<MigrationResult> runSafely() async {
    try {
      return await run();
    } on Object {
      return MigrationResult.failed;
    }
  }

  static const _nothing = MigrationResult.nothingToDo;

  static int _oldestFirst(LedgerEntry a, LedgerEntry b) {
    final byDate = a.createdAtMs.compareTo(b.createdAtMs);
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }

  /// A crash between the two writes of a v4 record leaves `<name>.next`.
  /// Rewriting the readable value makes the record whole again.
  Future<void> _heal() async {
    final pending = [
      for (final key in _store.keys)
        if (key.startsWith(V4Store.prefix) && key.endsWith('.next')) key,
    ]..sort();
    for (final key in pending) {
      final name = key.substring(
        V4Store.prefix.length,
        key.length - '.next'.length,
      );
      final data = _v4.read(name);
      if (data == null) {
        await _v4.remove(name);
      } else {
        await _v4.write(name, data);
      }
    }
  }

  /// Every v3 sentence as a v4 entry, oldest first. Ids come from the sentence's
  /// own date, so a second attempt produces the same ids; two sentences with
  /// one date are told apart by a suffix, in stored order.
  List<LedgerEntry> _migratedEntries() {
    final records = V3LedgerEntry.decodeAll(
      _store.getString(V3Keys.ledgerEntries),
    );
    // v3 stores newest first, so of two sentences with one date the one stored
    // later is the older. Oldest first, ties broken by that position, so a
    // suffix always goes on the later sentence (List.sort is not stable).
    final indexed = [for (var i = 0; i < records.length; i++) (i, records[i])]
      ..sort((a, b) {
        final byDate = a.$2.atMs.compareTo(b.$2.atMs);
        return byDate != 0 ? byDate : b.$1.compareTo(a.$1);
      });
    final firstDue = _clock.nowMillis() + Ladder.gapMs(1);
    final seen = <String, int>{};
    return [
      for (final (_, r) in indexed)
        LedgerEntry(
          id: _idFor(r.atMs, seen),
          text: r.text,
          createdAtMs: r.atMs,
          planSnapshot: '',
          rung: 1,
          lastAskedMs: null,
          nextEligibleMs: firstDue,
        ),
    ];
  }

  static String _idFor(int atMs, Map<String, int> seen) {
    final base = 'm$atMs';
    final n = (seen[base] ?? 0) + 1;
    seen[base] = n;
    return n == 1 ? base : '$base-$n';
  }

  LastPlan? _carriedPlan() {
    final text = _store.getString(V3Keys.lastPlan);
    if (text == null || text.trim().isEmpty) return null;
    return LastPlan(
      text,
      _store.getInt(V3Keys.lastPlanAt) ?? _clock.nowMillis(),
    );
  }

  Future<bool> _verify(List<LedgerEntry> migrated, LastPlan? plan) async {
    final stored = {
      for (final e in await V4LedgerStore(_v4).load()) e.id: e,
    };
    for (final want in migrated) {
      final got = stored[want.id];
      if (got == null ||
          got.text != want.text ||
          got.createdAtMs != want.createdAtMs) {
        return false;
      }
    }
    if (plan != null) {
      final got = await V4PlanStore(_v4).load();
      if (got == null || got.text != plan.text || got.atMs != plan.atMs) {
        return false;
      }
    }
    return true;
  }

  /// Removes the aggregate and legacy keys, then the v3 sentences. True when
  /// anything was removed.
  Future<bool> _removeV3() async {
    final keys = _store.keys;
    final legacy = [
      for (final key in keys)
        if (V3Keys.isRemovedKey(key)) key,
    ]..sort();
    for (final key in legacy) {
      await _store.remove(key);
    }
    final hadSentences = keys.contains(V3Keys.ledgerEntries);
    if (hadSentences) await _store.remove(V3Keys.ledgerEntries);
    return legacy.isNotEmpty || hadSentences;
  }
}
