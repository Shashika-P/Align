import '../core/clock.dart';
import '../core/store.dart';
import '../handoff/intention.dart';

/// Align locks *itself* out for the length of the study block.
///
/// It cannot and will not block other apps: that needs accessibility or
/// usage-stats permissions, which carry real privacy weight and a special Play
/// Store declaration. We do not ask for them, and the store listing does not
/// pretend otherwise.
///
/// What this buys is still worth having. The one app you can open right now is
/// the one that doesn't help you, and it's gone.
///
/// INV-5: there is always a working exit. An app that traps the user is
/// hostile, and a trap gets uninstalled the first time real life happens.
class LockoutService {
  LockoutService({required KeyValueStore store, required Clock clock})
    : _store = store,
      _clock = clock;

  final KeyValueStore _store;
  final Clock _clock;

  static const _kUntil = 'lock_until_ms';
  static const _kSetAt = 'lock_set_at_ms';
  static const _kGoal = 'lock_goal';
  static const _kMove = 'lock_first_move';
  static const _kObstacle = 'lock_obstacle';
  static const _kClosing = 'lock_closing_kind';
  static const _kAskLanded = 'ask_did_it_land';
  static const _kOpen = 'lock_open';

  /// The longest an open block may run before it closes itself.
  ///
  /// Not a target and never shown as one. It exists because "until it's done"
  /// has to survive somebody falling asleep, and because an unbounded lock is a
  /// battery drain and a trap. Four hours is past any plausible sitting.
  static const int openCeilingMinutes = 240;

  /// Start a block of [minutes], holding the plan for the return screen.
  ///
  /// When [open] is true the block has no declared end. It is bounded by
  /// [openCeilingMinutes] so that `isLocked` can still terminate, but nothing
  /// counts down and the person ends it by saying the work is done.
  Future<void> begin(
    Intention intention,
    int minutes, {
    String closingKind = 'recall',
    bool open = false,
  }) async {
    final now = _clock.nowMillis();
    await _store.setBool(_kOpen, open);
    await _store.setInt(_kSetAt, now);
    await _store.setInt(
      _kUntil,
      now + (open ? openCeilingMinutes : minutes) * 60 * 1000,
    );
    await _store.setString(_kGoal, intention.goal);
    await _store.setString(_kMove, intention.firstMove);
    await _store.setString(_kObstacle, intention.obstacle);
    await _store.setString(_kClosing, closingKind);
    await _store.setBool(_kAskLanded, true);
  }

  bool get isLocked => remaining() > Duration.zero;

  /// This block ends when the person says it does, not when a clock says so.
  bool get isOpen => _store.getBool(_kOpen) ?? false;

  /// How long this block was set for. Recovered from the stored bounds rather
  /// than stored again, so there is one source of truth.
  int get blockMinutes {
    final until = _store.getInt(_kUntil);
    final setAt = _store.getInt(_kSetAt);
    if (until == null || setAt == null) return 45;
    return ((until - setAt) / 60000).round().clamp(1, openCeilingMinutes);
  }

  /// Whole minutes since an open block started. Counting *up*, which is the
  /// whole distinction: a number going down is a deadline, a number going up
  /// is a record of what you have done.
  int get elapsedMinutes => (elapsedMs() / 60000).floor();

  /// Milliseconds since the block began, clamped at its length.
  int elapsedMs() {
    final setAt = _store.getInt(_kSetAt);
    final until = _store.getInt(_kUntil);
    if (setAt == null || until == null) return 0;
    final now = _clock.nowMillis();
    if (now < setAt) return 0;
    return (now - setAt).clamp(0, until - setAt);
  }

  /// Time left in the block. Zero when there is none.
  Duration remaining() {
    final until = _store.getInt(_kUntil);
    final setAt = _store.getInt(_kSetAt);
    if (until == null || setAt == null) return Duration.zero;
    final now = _clock.nowMillis();

    // If wall time has moved backwards past when the block was set, the device
    // clock changed. Fail open rather than hold someone hostage to a timezone.
    if (now < setAt) return Duration.zero;

    final left = until - now;
    return left > 0 ? Duration(milliseconds: left) : Duration.zero;
  }

  /// The plan, held for the block so the re-entry can read it back and the
  /// return screen can name it. Dropped entirely once the block is answered.
  Intention heldIntention() => Intention(
    goal: _store.getString(_kGoal) ?? '',
    firstMove: _store.getString(_kMove) ?? '',
    obstacle: _store.getString(_kObstacle) ?? '',
  );

  /// "It's done." Ends an open block *properly*: the closing question still
  /// fires, and `blockMinutes` then reports what the block actually took.
  ///
  /// Distinct from [endEarly] on purpose. Finishing the work and abandoning it
  /// are different events and only one of them has a sentence worth asking for.
  Future<void> finishNow() async {
    await _store.setInt(_kUntil, _clock.nowMillis());
  }

  /// "Something came up." One tap, no friction, no guilt copy.
  Future<void> endEarly() async {
    await _store.remove(_kUntil);
    await _store.remove(_kSetAt);
    await _store.remove(_kOpen);
    await _store.setBool(_kAskLanded, false);
  }

  /// Which closing question this block earned. Recall for most material;
  /// something else where the recall evidence does not reach. See
  /// `docs/LEARNING_LAYER.md`.
  String get closingKind => _store.getString(_kClosing) ?? 'recall';

  /// True once the block has run its course and the closing question is due.
  /// A protocol whose closing kind is "none" still passes through here — the
  /// return screen finishes it silently rather than asking.
  bool get hasClosingQuestion =>
      (_store.getBool(_kAskLanded) ?? false) && !isLocked;

  /// Close out the block. Nothing is stored beyond the one line the person
  /// retrieved — no history, no chart, no streak. UX rule 3.
  ///
  /// The old version of this asked "did it land?", which put a verdict on the
  /// person at the one moment they were most likely to be tired of themselves.
  /// The closing question is now about the material instead, which is both
  /// kinder and the higher-value question: post-testing beat pre-testing
  /// (d = 0.74 against 0.35) in a direct comparison, so the retrieval belongs
  /// at the end of the block rather than the start.
  Future<void> finishReturn() async {
    await _store.setBool(_kAskLanded, false);
    await _store.remove(_kUntil);
    await _store.remove(_kSetAt);
    await _store.remove(_kGoal);
    await _store.remove(_kMove);
    await _store.remove(_kObstacle);
    await _store.remove(_kClosing);
    await _store.remove(_kOpen);
  }
}
