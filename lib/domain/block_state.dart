/// The block as it is kept on the device (DR-01 "block state"): its state, how
/// much has run, how long it is, and the plan it began with. One record,
/// replaced on every write and removed when the block ends.
library;

enum BlockRunState {
  running,

  /// The person paused it (FR-BLK-03).
  paused,

  /// The app was backgrounded or interrupted (FR-BLK-04).
  interrupted,
}

/// How often a running block is written down (FR-BLK-04).
///
/// **Not evidence-based**, a plain trade between writes and loss: the block is
/// checkpointed every 15 s of counted running time, from the once-a-second
/// check the screen already makes. A killed process therefore loses at most 15 s
/// plus that check (about 16 s) of the running block. Pausing and interruption
/// write immediately, so they lose nothing.
class BlockCheckpoint {
  const BlockCheckpoint._();

  static const int intervalMs = 15000;
}

class BlockSnapshot {
  const BlockSnapshot({
    required this.state,
    required this.countedMs,
    required this.lengthMs,
    required this.planSnapshot,
  });

  final BlockRunState state;
  final int countedMs;
  final int lengthMs;

  /// The plan text in force when the block began; it becomes the Ledger
  /// entry's snapshot if the closing sentence is saved (OD-16).
  final String planSnapshot;

  /// Whether the values can be trusted: a damaged record opens on Start.
  bool get isSound => lengthMs > 0 && countedMs >= 0 && countedMs <= lengthMs;

  Map<String, dynamic> toJson() => {
        'state': state.name,
        'countedMs': countedMs,
        'lengthMs': lengthMs,
        'plan': planSnapshot,
      };

  /// Null when the data is not a whole snapshot.
  static BlockSnapshot? fromJson(Map<String, dynamic> json) {
    final name = json['state'];
    final counted = json['countedMs'];
    final length = json['lengthMs'];
    final plan = json['plan'];
    if (name is! String || counted is! int || length is! int) return null;
    if (plan is! String) return null;
    final state = BlockRunState.values.where((s) => s.name == name);
    if (state.isEmpty) return null;
    return BlockSnapshot(
      state: state.first,
      countedMs: counted,
      lengthMs: length,
      planSnapshot: plan,
    );
  }
}

/// Where the block is kept. Implemented in `lib/data/`.
abstract class BlockStore {
  Future<BlockSnapshot?> load();
  Future<void> save(BlockSnapshot snapshot);
  Future<void> clear();
}
