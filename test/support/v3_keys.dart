/// Every key the v3/v7 build writes (docs/UX_BASELINE.md section 9 and the
/// lock, settings and cue keys). A v4 build must leave all of them as it found
/// them until WP5 migrates them (ARC-09).
library;

const v3Fixture = <String, Object>{
  // Ledger and review schedule
  'ledger_entries': 'v3|1700000000000|45|2|1700500000000|1700400000000|a '
      'sentence I wrote',
  'ledger_blocks': 12,
  'ledger_minutes': 540,
  // Recents
  'session_count': 12,
  'protocol_use_count': 'study_standard:9,quick_ready:3',
  'protocol_used_at': 'study_standard:1700000000000',
  'last_protocol_id': 'study_standard',
  'last_target': 'calculus past paper',
  'last_target_at_ms': 1700000000000,
  'last_plan': 'close the book and write what I remember',
  'last_plan_at_ms': 1700000000000,
  'last_recall': 'the chain rule',
  'last_recall_at_ms': 1700000000000,
  'sc_go_no_go': 'level:3',
  'rt_history': '240,260,255',
  // Lock state
  'lock_until_ms': 1700002700000,
  'lock_set_at_ms': 1700000000000,
  'lock_goal': 'calculus',
  'lock_first_move': 'write what I remember',
  'lock_obstacle': '',
  'lock_closing_kind': 'recall',
  'ask_did_it_land': true,
  'lock_open': false,
  // Settings
  'block_minutes': 45,
  'sound_on': false,
  'haptics_on': true,
  'reduce_motion': false,
  'seen_first_run': true,
  'seen_why': true,
  'review_pace': 'steady',
  'open_blocks': false,
  // Cue
  'cue_asked': true,
  'cue_hour': 19,
  'cue_minute': 0,
  'cue_on': true,
};
