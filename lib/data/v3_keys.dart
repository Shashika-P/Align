/// Every key the v3 build wrote, grouped by what WP5 does with it (DR-02,
/// DR-05, DR-08). The one place in `lib/` that names them; a test fails when
/// any other file does.
library;

class V3Keys {
  const V3Keys._();

  /// The sentences, all versions, joined by [V3LedgerEntry.separator].
  static const ledgerEntries = 'ledger_entries';

  static const lastPlan = 'last_plan';
  static const lastPlanAt = 'last_plan_at_ms';

  /// Deleted by the migration once the v4 copy is verified (FR-LED-09, DR-02,
  /// DR-08, RMV-04, RMV-08, RMV-16, RMV-17, RMV-18). Aggregates, removed
  /// features' state, the onboarding flag and subject-label state. The last-plan
  /// pair is read first and carried into v4.
  static const removed = <String>{
    'ledger_blocks', // count of finished blocks
    'ledger_minutes', // "Total minutes committed"
    'session_count',
    'protocol_use_count',
    'protocol_used_at',
    'last_protocol_id',
    'rt_history',
    'seen_first_run', // the onboarding flag
    'last_target',
    'last_target_at_ms',
    'last_recall',
    'last_recall_at_ms',
    lastPlan,
    lastPlanAt,
  };

  /// Keys whose names are not fixed: staircase state per drill, and any
  /// palette or Mood key (none is written by v3; removed defensively).
  static const removedPrefixes = <String>['sc_', 'palette', 'mood'];

  /// Not touched by the migration: settings read them as starting values until
  /// the person changes one (WP6 writes settings to the v4 namespace instead).
  /// "Delete all data" erases them.
  static const kept = <String>{
    'block_minutes',
    'sound_on',
    'haptics_on',
    'reduce_motion',
    'seen_why',
    'review_pace',
    'open_blocks',
    'cue_asked',
    'cue_hour',
    'cue_minute',
    'cue_on',
    'lock_until_ms',
    'lock_set_at_ms',
    'lock_goal',
    'lock_first_move',
    'lock_obstacle',
    'lock_closing_kind',
    'ask_did_it_land',
    'lock_open',
  };

  static bool isRemovedKey(String key) =>
      removed.contains(key) || removedPrefixes.any(key.startsWith);

  /// True for any v3 key this app ever wrote.
  static bool isV3Key(String key) =>
      key == ledgerEntries || kept.contains(key) || isRemovedKey(key);
}
