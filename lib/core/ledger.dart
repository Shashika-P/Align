import 'review.dart';
import 'strings.dart';
import 'store.dart';

/// "3 days ago". Lives here rather than in a screen because two screens now
/// say it and they must not drift apart.
String ledgerWhen(int atMs, int nowMs) {
  const day = 24 * 60 * 60 * 1000;
  final days = ((nowMs - atMs) / day).floor();
  if (days <= 0) return S.ledgerToday;
  if (days == 1) return S.ledgerYesterday;
  if (days < 14) return S.fill(S.ledgerDaysAgo, {'n': '$days'});
  return S.fill(S.ledgerWeeksAgo, {'n': '${(days / 7).floor()}'});
}

class LedgerEntry {
  const LedgerEntry({
    required this.atMs,
    required this.text,
    required this.minutes,
    this.successes = 1,
    this.dueMs = 0,
    this.heldMs = 0,
  });

  final int atMs;
  final String text;
  final int minutes;

  /// How many times this sentence has been retrieved, counting the moment it
  /// was written. Writing it down *was* a retrieval, and a successful one, so
  /// nothing here ever starts at zero.
  final int successes;

  /// When it should next be asked about. Zero means "never scheduled", which
  /// is what every entry written before v5.3 looks like.
  final int dueMs;

  /// When this sentence was last retrieved successfully. Zero means never —
  /// which is every entry that has been written but not yet asked about.
  ///
  /// This is the one number the app was missing, and it is the one the evidence
  /// says matters most. Carpenter's review of five ways to get students to
  /// actually *use* retrieval practice found that telling them it works is not
  /// enough, and that letting them experience it working is not enough either.
  /// What works is **individualised feedback showing concrete learning
  /// benefit** — and the concrete benefit here is the span between [atMs] and
  /// this, in the person's own words, about their own material.
  final int heldMs;

  /// How long this sentence has survived: written on one day, still there on
  /// another. Null until it has been held at least once.
  ///
  /// **A fact about the person, not a claim about the app.** That distinction
  /// is what lets this exist alongside INV-7: "Align makes you sharper" is a
  /// performance claim and stays banned; "you wrote this nineteen days ago and
  /// it is still there" is their own record.
  int? get heldDays {
    if (heldMs <= 0 || heldMs <= atMs) return null;
    return ((heldMs - atMs) / 86400000).floor();
  }

  LedgerEntry copyWith({int? successes, int? dueMs, int? heldMs}) => LedgerEntry(
    atMs: atMs,
    text: text,
    minutes: minutes,
    successes: successes ?? this.successes,
    dueMs: dueMs ?? this.dueMs,
    heldMs: heldMs ?? this.heldMs,
  );

  /// `v3|atMs|minutes|successes|dueMs|heldMs|text`
  ///
  /// The version tag is first and is not optional. The v1 format put the text
  /// at index 2 and joined any remaining fields back into it, so appending
  /// numbers after the text is unparseable and inserting them before it would
  /// silently misread any old sentence that happened to begin with digits and
  /// a pipe. A leading token cannot be confused with either — which is why
  /// adding a sixth field for v3 was a two-line change rather than a migration.
  String encode() {
    final clean = text.replaceAll('|', '/').replaceAll('\n', ' ');
    return 'v3|$atMs|$minutes|$successes|$dueMs|$heldMs|$clean';
  }

  static LedgerEntry? decode(String raw) {
    final parts = raw.split('|');
    if (parts.length >= 7 && parts[0] == 'v3') {
      final at = int.tryParse(parts[1]);
      final mins = int.tryParse(parts[2]);
      final ok = int.tryParse(parts[3]);
      final due = int.tryParse(parts[4]);
      final held = int.tryParse(parts[5]);
      if (at == null || mins == null || ok == null || due == null ||
          held == null) {
        return null;
      }
      return LedgerEntry(
        atMs: at,
        minutes: mins,
        successes: ok,
        dueMs: due,
        heldMs: held,
        text: parts.sublist(6).join('|'),
      );
    }
    // v2, from anybody who used 5.3 through 6.0. Its entries carry a review
    // schedule but no held date, so they show no span until the next time they
    // are actually retrieved — which is honest: the app does not know when they
    // were last held, and inventing a date would be inventing the evidence.
    if (parts.length >= 6 && parts[0] == 'v2') {
      final at = int.tryParse(parts[1]);
      final mins = int.tryParse(parts[2]);
      final ok = int.tryParse(parts[3]);
      final due = int.tryParse(parts[4]);
      if (at == null || mins == null || ok == null || due == null) return null;
      return LedgerEntry(
        atMs: at,
        minutes: mins,
        successes: ok,
        dueMs: due,
        text: parts.sublist(5).join('|'),
      );
    }
    // v1, still on the phone of anybody who used a build before 5.3.
    if (parts.length < 3) return null;
    final at = int.tryParse(parts[0]);
    final mins = int.tryParse(parts[1]);
    if (at == null || mins == null) return null;
    return LedgerEntry(
      atMs: at,
      minutes: mins,
      text: parts.sublist(2).join('|'),
    );
  }
}

/// What you have actually done, in your own words.
///
/// This is the one place Align keeps a history, and adding it was a reversal —
/// earlier versions said no history at all, on the grounds that a history
/// becomes a chart and a chart becomes a streak.
///
/// The reversal is deliberate and the reasoning is specific. Duolingo's streak
/// works because it manufactures **investment**: something accumulates that you
/// would lose by stopping. That mechanic is enormously effective and it is also
/// the exact thing that produced the shame findings in `docs/PRE_MORTEM.md`,
/// because what accumulates there is *attendance*.
///
/// So the Ledger accumulates the other thing. Not days attended — **sentences
/// you were able to write down at the end of an hour's work**. It is the same
/// psychological engine pointed at the output instead of the ritual, and it is
/// the only form of it that survives this product's own rules:
///
///   * **No streak.** A gap costs nothing and breaks nothing.
///   * **No chart, no average, no goal.** There is no number to optimise, so
///     there is no number to fall behind on.
///   * **Nothing to lose.** Entries are never removed for inactivity.
///   * **Nothing shared.** It never leaves the phone, and there is nobody to
///     compare it to — INV-6.
///
/// If a future release adds a graph to this screen, it has become the thing it
/// was built to avoid.
class Ledger {
  Ledger(this._store);

  final KeyValueStore _store;

  static const _kEntries = 'ledger_entries';
  static const _kBlocks = 'ledger_blocks';
  static const _kMinutes = 'ledger_minutes';

  /// ASCII record separator. Not a comma, not a newline — both of those turn
  /// up inside a sentence somebody wrote about the Krebs cycle.
  static const _sep = '\u001e';

  /// Sixty is roughly two months of daily use and a few kilobytes of storage.
  /// Beyond that the oldest fall off, which is also how memory works.
  static const int capacity = 60;

  /// Every block that reached its end, whether or not anything was retrieved.
  int get blocks => _store.getInt(_kBlocks) ?? 0;

  /// Total minutes committed. Not shown as a headline — it appears once, in
  /// small type, under the entries.
  int get minutes => _store.getInt(_kMinutes) ?? 0;

  List<LedgerEntry> entries() {
    final raw = _store.getString(_kEntries);
    if (raw == null || raw.isEmpty) return const [];
    return raw
        .split(_sep)
        .map(LedgerEntry.decode)
        .whereType<LedgerEntry>()
        .toList()
      ..sort((a, b) => b.atMs.compareTo(a.atMs));
  }

  bool get isEmpty => entries().isEmpty && blocks == 0;

  /// Record a finished block. [text] may be empty — coming up with nothing is
  /// a normal outcome, and the block still counts.
  Future<void> record({
    required String text,
    required int minutes,
    required int nowMs,
  }) async {
    await _store.setInt(_kBlocks, blocks + 1);
    await _store.setInt(_kMinutes, this.minutes + minutes);

    final clean = text.trim();
    if (clean.isEmpty) return;

    final kept = entries().take(capacity - 1).toList();
    final updated = [
      LedgerEntry(atMs: nowMs, text: clean, minutes: minutes),
      ...kept,
    ];
    await _store.setString(
      _kEntries,
      updated.map((e) => e.encode()).join(_sep),
    );
  }

  /// The handful of sentences worth asking about right now, most-overdue
  /// first, capped by the pace the person chose.
  ///
  /// **The cap is the feature.** Everything past it silently waits, and no
  /// screen anywhere counts what is waiting. A backlog is a monument to having
  /// stopped, and this is the audience that quits on seeing one.
  ///
  /// Entries written before v5.3 have `dueMs == 0`; they are scheduled from
  /// when they were written rather than being dumped on somebody all at once
  /// the first time they open the new build.
  List<LedgerEntry> due(int nowMs, ReviewPace pace) {
    if (!pace.isOn) return const [];
    final schedule = ReviewSchedule(pace);
    final ready = <LedgerEntry>[];
    for (final e in entries()) {
      if (schedule.isRetired(e.successes)) continue;
      final dueAt = e.dueMs > 0
          ? e.dueMs
          : e.atMs + schedule.gapMsAfter(e.successes);
      if (dueAt <= nowMs) ready.add(e);
    }
    ready.sort((a, b) {
      final aDue = a.dueMs > 0 ? a.dueMs : a.atMs;
      final bDue = b.dueMs > 0 ? b.dueMs : b.atMs;
      return aDue.compareTo(bDue);
    });
    return ready.take(pace.maxPerSession).toList();
  }

  /// Record how a retrieval went and put the item back in the queue.
  ///
  /// Nothing is deleted on a miss and nothing is scored on a hit. The entry
  /// keeps its original text and date — this is a schedule, not a report card.
  Future<void> grade({
    required LedgerEntry entry,
    required bool remembered,
    required int nowMs,
    required ReviewPace pace,
  }) async {
    if (!pace.isOn) return;
    final schedule = ReviewSchedule(pace);
    final updated = entry.copyWith(
      // The date of the retrieval, not a count of them. This is what makes the
      // span sayable: written on one day, still there on this one.
      heldMs: remembered ? nowMs : entry.heldMs,
      successes: schedule.nextSuccesses(
        successes: entry.successes,
        remembered: remembered,
      ),
      dueMs: schedule.nextDueMs(
        nowMs: nowMs,
        successes: entry.successes,
        remembered: remembered,
      ),
    );
    final all = entries()
        .map((e) => e.atMs == entry.atMs && e.text == entry.text ? updated : e)
        .toList();
    await _store.setString(_kEntries, all.map((e) => e.encode()).join(_sep));
  }

  /// Wipes it. Offered in settings, because a private record nobody can delete
  /// is not private.
  Future<void> clear() async {
    await _store.remove(_kEntries);
    await _store.remove(_kBlocks);
    await _store.remove(_kMinutes);
  }
}
