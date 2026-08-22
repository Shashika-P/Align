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
  static const _kAskLanded = 'ask_did_it_land';

  /// Start a block of [minutes], holding the plan for the return screen.
  Future<void> begin(Intention intention, int minutes) async {
    final now = _clock.nowMillis();
    await _store.setInt(_kSetAt, now);
    await _store.setInt(_kUntil, now + minutes * 60 * 1000);
    await _store.setString(_kGoal, intention.goal);
    await _store.setString(_kMove, intention.firstMove);
    await _store.setString(_kObstacle, intention.obstacle);
    await _store.setBool(_kAskLanded, true);
  }

  bool get isLocked => remaining() > Duration.zero;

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

  /// "Something came up." One tap, no friction, no guilt copy.
  Future<void> endEarly() async {
    await _store.remove(_kUntil);
    await _store.remove(_kSetAt);
    await _store.setBool(_kAskLanded, false);
  }

  /// True once the block has run its course and the return question is due.
  bool get shouldAskDidItLand =>
      (_store.getBool(_kAskLanded) ?? false) && !isLocked;

  /// Answer the single return question. Nothing is stored beyond this — no
  /// history, no chart, no streak. UX rule 3.
  ///
  /// [landed] is null when the person chose "rather not say". All three
  /// answers do exactly the same thing, which is the point: the question is a
  /// report on the block, not a verdict on the person.
  Future<void> answerDidItLand(bool? landed) async {
    await _store.setBool(_kAskLanded, false);
    await _store.remove(_kUntil);
    await _store.remove(_kSetAt);
    await _store.remove(_kGoal);
    await _store.remove(_kMove);
    await _store.remove(_kObstacle);
  }
}
