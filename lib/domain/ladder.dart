/// The re-ask ladder (FR-LED-03, FR-LED-05, CON-04, CON-05; OD-12).
///
/// A fixed expanding ladder of six rungs. Pure functions of an entry and a
/// time: nothing is stored here, and nothing is fitted to a person. The
/// intervals are the v7 build's declared "steady" pace (2 days, doubling, held
/// at 60 days) recorded in `docs/UX_BASELINE.md` section 8. They are NOT
/// evidence-based (OD-05, FR-LED-03). The per-session cap is not here: it is
/// the AgeProfile's `reAskCap`.
library;

import 'ledger_entry.dart';

/// What happened to one asked item.
enum ReAskOutcome {
  /// The person marked "I remembered it".
  remembered,

  /// The person marked "I did not remember it".
  notRemembered,

  /// An attempt was typed and the original shown, with no mark.
  unmarked,

  /// The item was skipped (alone or through "skip these"); nothing was shown.
  skipped,
}

class Ladder {
  const Ladder._();

  static const int dayMs = Duration.millisecondsPerDay;
  static const int baseDays = 2;
  static const int capDays = 60;
  static const int maxRung = 6;

  /// The interval after an ask that leaves the entry on [rung]. Rungs outside
  /// 1..[maxRung] read as the nearest; the top rung holds at [capDays].
  static int gapMs(int rung) {
    final r = rung < 1 ? 1 : (rung > maxRung ? maxRung : rung);
    var days = baseDays;
    for (var i = 1; i < r; i++) {
      days *= 2;
    }
    return (days > capDays ? capDays : days) * dayMs;
  }

  /// When [e] is next eligible. A rung-1 entry that was never asked has empty
  /// dates and is due one rung-1 interval after it was written.
  static int dueMs(LedgerEntry e) =>
      e.nextEligibleMs ?? (e.lastAskedMs ?? e.createdAtMs) + gapMs(e.rung);

  /// The entry after an ask at [nowMs]. The rung rises only on `remembered`
  /// (CON-04) and resets only on `notRemembered`; an unmarked or skipped item
  /// holds its rung and is next eligible one current interval after today.
  static LedgerEntry apply(LedgerEntry e, ReAskOutcome o, int nowMs) {
    final rung = switch (o) {
      ReAskOutcome.remembered => e.rung >= maxRung ? maxRung : e.rung + 1,
      ReAskOutcome.notRemembered => 1,
      ReAskOutcome.unmarked || ReAskOutcome.skipped => e.rung,
    };
    return e.copyWith(
      rung: rung,
      lastAskedMs: nowMs,
      nextEligibleMs: nowMs + gapMs(rung),
      // Set only by a reset, cleared by every other ask (FR-LED-04).
      easierNext: o == ReAskOutcome.notRemembered,
    );
  }

  /// The items to ask this session, in the order to show them: the [cap]
  /// earliest-due entries (never [excludeId], the sentence on the re-entry card,
  /// FR-LED-08), then hardest rung first so the closing step ends on its easiest
  /// item, the new sentence (FR-CLS-06). The cap is applied here and counted
  /// nowhere.
  static List<LedgerEntry> select(
    Iterable<LedgerEntry> entries, {
    required int nowMs,
    required int cap,
    String? excludeId,
  }) {
    final due = [
      for (final e in entries)
        if (e.id != excludeId && dueMs(e) <= nowMs) e,
    ]..sort((a, b) {
        final byDue = dueMs(a).compareTo(dueMs(b));
        if (byDue != 0) return byDue;
        final byAge = a.createdAtMs.compareTo(b.createdAtMs);
        return byAge != 0 ? byAge : a.id.compareTo(b.id);
      });
    final asked = due.take(cap < 0 ? 0 : cap).toList();
    // List.sort is not stable, so the rung is broken by the order above.
    final order = {for (var i = 0; i < asked.length; i++) asked[i].id: i};
    asked.sort((a, b) {
      final byRung = b.rung.compareTo(a.rung);
      return byRung != 0 ? byRung : order[a.id]!.compareTo(order[b.id]!);
    });
    return asked;
  }

  /// The words that start the cue shown after a reset: half of them, rounded
  /// down, at least one, and always fewer than the whole sentence. A sentence
  /// of one word has no cue that reveals less, so it gets none and the ask uses
  /// the shorter question instead (FR-LED-04).
  static String? wordCue(String sentence) {
    final words = sentence.trim().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    if (words.length < 2) return null;
    final n = words.length ~/ 2;
    return words.take(n < 1 ? 1 : n).join(' ');
  }
}
