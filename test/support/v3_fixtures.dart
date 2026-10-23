import 'package:align/core/store.dart';
import 'package:align/data/v3_records.dart';

import 'v3_keys.dart';

/// Real-shaped v3 data for the WP5 migration tests. The sentence records use
/// the formats the legacy Ledger wrote (`test/ledger_v3_records_test.dart`):
/// v1, v2 and v3, newest first, joined by the ASCII record separator.
const day = 86400000;

/// The day the fixture was "migrated": a fixed instant, so every date the
/// migration writes is predictable.
const migrationMs = 1700600000000;

class ExpectedSentence {
  const ExpectedSentence(this.atMs, this.text);
  final int atMs;
  final String text;
}

/// What the person wrote, as the decoder reads it back (a `|` was stored as
/// `/` and a newline as a space by v3's `encode`; v1 kept its pipes).
const v3Sentences = <ExpectedSentence>[
  ExpectedSentence(1700500000000, 'Krebs: 2 ATP / 6 NADH, per glucose'),
  ExpectedSentence(1700400000000, '2024/the chain rule needs the inner part'),
  ExpectedSentence(1700300000000, 'Integration by parts: u dv'),
  ExpectedSentence(1700200000000, 'The integral was by parts'),
  ExpectedSentence(1700100000000, 'a|b|c'),
];

/// Records as stored: v3 (with held and due dates), v3 again, v2, v1, v1 with
/// pipes in the text. One junk record sits in the middle: it never was a
/// sentence and does not decode.
String v3LedgerValue() => [
      'v3|1700500000000|45|3|1701000000000|1700900000000|'
          'Krebs: 2 ATP / 6 NADH, per glucose',
      'v3|1700400000000|25|1|0|0|2024/the chain rule needs the inner part',
      'not a record at all',
      'v2|1700300000000|45|2|1700800000000|Integration by parts: u dv',
      '1700200000000|45|The integral was by parts',
      '1700100000000|30|a|b|c',
    ].join(V3LedgerEntry.separator);

/// A full v3 store: every key in `v3Fixture`, the multi-record ledger, extra
/// staircase and palette keys, and the last plan.
MemoryStore realShapedV3({String? ledger}) {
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
  s.setString('ledger_entries', ledger ?? v3LedgerValue());
  s.setString('sc_corsi', 'level:4');
  s.setString('sc_stroop', 'level:2');
  s.setString('palette', 'foggy');
  s.setString('mood', 'buzzing');
  return s;
}

/// `count` v3 sentences written one per day, newest first, all with the same
/// shape, for the tie-break test.
String manyV3Records(int count, {int firstAtMs = 1690000000000}) => [
      for (var i = count - 1; i >= 0; i--)
        'v3|${firstAtMs + i * day}|45|1|0|0|sentence number $i',
    ].join(V3LedgerEntry.separator);

/// Every key and value in [s], for before/after comparisons.
Map<String, Object?> snapshot(MemoryStore s) => {
      for (final k in s.keys.toList()..sort()) k: _valueOf(s, k),
    };

/// The value under [key] whatever its type; `MemoryStore` casts on read, so
/// each getter is tried in turn.
Object? _valueOf(MemoryStore s, String key) {
  for (final read in <Object? Function(String)>[
    s.getString,
    s.getInt,
    s.getBool,
  ]) {
    try {
      final v = read(key);
      if (v != null) return v;
    } on TypeError {
      // Not this type.
    }
  }
  return null;
}

/// Keys written by v3 that the migration must delete once the copy is verified.
/// Written out here, separately from `lib/data/v3_keys.dart`, so a key dropped
/// from the code list is caught.
const removedAfterMigration = <String>[
  'session_count',
  'protocol_use_count',
  'protocol_used_at',
  'last_protocol_id',
  'sc_go_no_go',
  'sc_corsi',
  'sc_stroop',
  'rt_history',
  'ledger_minutes',
  'ledger_blocks',
  'seen_first_run',
  'palette',
  'mood',
  'last_target',
  'last_target_at_ms',
  'last_recall',
  'last_recall_at_ms',
  'last_plan',
  'last_plan_at_ms',
  'ledger_entries',
];

/// Keys migrated data leaves alone because live code still reads them.
const keptAfterMigration = <String>[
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
];
