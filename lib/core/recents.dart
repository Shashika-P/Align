import 'store.dart';

/// What the app remembers between sessions. Deliberately four values.
///
/// This is the whole of the v1.1 "continuity line": above the opening question
/// the app shows *Last time: open the book to page 82.* That is not a
/// statistic and it is not a streak — it is the thread picked back up, which
/// is the unfinished-goal pull rather than loss aversion. It is also the
/// cheapest thing in the roadmap that makes the app feel like it knows you.
class Recents {
  Recents(this._store);

  final KeyValueStore _store;

  static const _kProtocol = 'last_protocol_id';
  static const _kPlan = 'last_plan';
  static const _kPlanAt = 'last_plan_at_ms';
  static const _kUseCount = 'protocol_use_count';

  /// Shown for a week, then it is no longer continuity, it is nagging.
  static const int planFreshnessMs = 7 * 24 * 60 * 60 * 1000;

  static const _kSessions = 'session_count';

  /// How many hand-offs this person has completed.
  ///
  /// Used for one thing: the obstacle field appears from the fourth session
  /// onward. For the first three the ritual is still forming, and a third
  /// field would be one demand too many at exactly the moment the habit is
  /// most fragile. It is progressive disclosure, not a level.
  int get sessionCount => _store.getInt(_kSessions) ?? 0;

  bool get showObstacleField => sessionCount >= 3;

  Future<void> countSession() =>
      _store.setInt(_kSessions, sessionCount + 1);

  String? get lastProtocolId => _store.getString(_kProtocol);

  Future<void> setLastProtocol(String id) async {
    await _store.setString(_kProtocol, id);
    final counts = _counts();
    counts[id] = (counts[id] ?? 0) + 1;
    await _store.setString(
      _kUseCount,
      counts.entries.map((e) => '${e.key}:${e.value}').join(','),
    );
  }

  Future<void> setLastPlan(String plan, int nowMs) async {
    await _store.setString(_kPlan, plan);
    await _store.setInt(_kPlanAt, nowMs);
  }

  static const _kRecall = 'last_recall';
  static const _kRecallAt = 'last_recall_at_ms';
  static const _kUsedAt = 'protocol_used_at';

  /// What the person retrieved at the end of the last block.
  ///
  /// This is the feedback half of the only two interventions that have been
  /// shown to change study behaviour: reduce the effort, then show the person
  /// what it produced *for them*. It is not a score and there is no history —
  /// one line, from the last block, shown once.
  Future<void> setLastRecall(String recall, int nowMs) async {
    await _store.setString(_kRecall, recall);
    await _store.setInt(_kRecallAt, nowMs);
  }

  String? lastRecallIfFresh(int nowMs) {
    final r = _store.getString(_kRecall);
    final at = _store.getInt(_kRecallAt);
    if (r == null || r.trim().isEmpty || at == null) return null;
    if (nowMs - at > planFreshnessMs) return null;
    return r.trim();
  }

  /// When each protocol was last run, so the app can tell a same-day repeat
  /// from a genuine gap. Distributed practice is one of only two techniques
  /// rated high utility, and a gap is exactly when it becomes the best
  /// available move.
  int? lastUsedAt(String protocolId) {
    final raw = _store.getString(_kUsedAt);
    if (raw == null) return null;
    for (final part in raw.split(',')) {
      final bits = part.split(':');
      if (bits.length == 2 && bits[0] == protocolId) return int.tryParse(bits[1]);
    }
    return null;
  }

  Future<void> markUsed(String protocolId, int nowMs) async {
    final raw = _store.getString(_kUsedAt) ?? '';
    final entries = <String, int>{};
    for (final part in raw.split(',')) {
      final bits = part.split(':');
      if (bits.length == 2) {
        final v = int.tryParse(bits[1]);
        if (v != null) entries[bits[0]] = v;
      }
    }
    entries[protocolId] = nowMs;
    await _store.setString(
      _kUsedAt,
      entries.entries.map((e) => '${e.key}:${e.value}').join(','),
    );
  }

  static const _kTarget = 'last_target';
  static const _kTargetAt = 'last_target_at_ms';

  /// What the person said they were working on, if it is recent enough to
  /// still be true.
  ///
  /// This is what makes the start field pre-filled rather than empty, which is
  /// what makes "press Begin and nothing else" the common path. It replaced a
  /// resume card that started a protocol on its own after a second and a half —
  /// same continuity, no ambush.
  ///
  /// It expires on the same clock as the plan: a target from last Tuesday is
  /// worse than an empty field, because a wrong pre-fill has to be deleted
  /// before it can be replaced.
  String? lastTargetIfFresh(int nowMs) {
    final target = _store.getString(_kTarget);
    final at = _store.getInt(_kTargetAt);
    if (target == null || target.trim().isEmpty || at == null) return null;
    if (nowMs - at > planFreshnessMs) return null;
    return target.trim();
  }

  Future<void> setLastTarget(String target, int nowMs) async {
    await _store.setString(_kTarget, target.trim());
    await _store.setInt(_kTargetAt, nowMs);
  }

  /// The continuity line, or null when there is nothing recent enough to say.
  String? lastPlanIfFresh(int nowMs) {
    final plan = _store.getString(_kPlan);
    final at = _store.getInt(_kPlanAt);
    if (plan == null || plan.trim().isEmpty || at == null) return null;
    if (nowMs - at > planFreshnessMs) return null;
    return plan.trim();
  }

  /// Protocol ids, most-used first. Drives the middle of the picker.
  List<String> mostUsed({int limit = 3}) {
    final counts = _counts().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return counts.take(limit).map((e) => e.key).toList();
  }

  Map<String, int> _counts() {
    final raw = _store.getString(_kUseCount);
    final out = <String, int>{};
    if (raw == null || raw.isEmpty) return out;
    for (final part in raw.split(',')) {
      final bits = part.split(':');
      if (bits.length != 2) continue;
      final n = int.tryParse(bits[1]);
      if (n != null) out[bits[0]] = n;
    }
    return out;
  }

  /// Per-drill staircase state, so the app is calibrated to a person by their
  /// third session and stays that way.
  Map<String, dynamic> staircaseFor(String drillId) {
    final raw = _store.getString('sc_$drillId');
    if (raw == null) return const {};
    final out = <String, dynamic>{};
    for (final part in raw.split(',')) {
      final bits = part.split(':');
      if (bits.length != 2) continue;
      final n = int.tryParse(bits[1]);
      if (n != null) out[bits[0]] = n;
    }
    return out;
  }

  Future<void> saveStaircase(String drillId, Map<String, int> state) =>
      _store.setString(
        'sc_$drillId',
        state.entries.map((e) => '${e.key}:${e.value}').join(','),
      );

  String? reactionHistory() => _store.getString('rt_history');
  Future<void> saveReactionHistory(String encoded) =>
      _store.setString('rt_history', encoded);
}
