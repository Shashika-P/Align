import 'package:flutter/foundation.dart';

import 'review.dart';
import 'store.dart';

/// Persisted preferences. Deliberately short.
class Settings extends ChangeNotifier {
  Settings(this._store);

  final KeyValueStore _store;

  static const _kBlock = 'block_minutes';
  static const _kSound = 'sound_on';
  static const _kHaptics = 'haptics_on';
  static const _kReduceMotion = 'reduce_motion';
  static const _kSeenFirstRun = 'seen_first_run';
  static const _kSeenWhy = 'seen_why';
  static const _kReviewPace = 'review_pace';

  static const blockOptions = [25, 45, 50, 90];

  /// 45 minutes: long enough to get somewhere, short enough to agree to.
  int get blockMinutes => _store.getInt(_kBlock) ?? 45;

  /// UX rule 7: half of studying happens where you cannot make noise.
  bool get soundOn => _store.getBool(_kSound) ?? false;

  bool get hapticsOn => _store.getBool(_kHaptics) ?? true;

  /// User override; the platform's own reduce-motion flag also applies.
  bool get reduceMotion => _store.getBool(_kReduceMotion) ?? false;

  /// The first-run screen is shown once, ever. There is no "replay the tour".
  bool get seenFirstRun => _store.getBool(_kSeenFirstRun) ?? false;

  Future<void> markFirstRunSeen() async {
    await _store.setBool(_kSeenFirstRun, true);
    notifyListeners();
  }

  /// The explanation screen is offered once, unprompted, after a block has
  /// actually been finished. After that it stays in settings and is never
  /// pushed at anybody again.
  bool get seenWhy => _store.getBool(_kSeenWhy) ?? false;

  Future<void> markWhySeen() async {
    await _store.setBool(_kSeenWhy, true);
    notifyListeners();
  }

  Future<void> setBlockMinutes(int m) async {
    await _store.setInt(_kBlock, m);
    notifyListeners();
  }

  Future<void> setSound(bool v) async {
    await _store.setBool(_kSound, v);
    notifyListeners();
  }

  Future<void> setHaptics(bool v) async {
    await _store.setBool(_kHaptics, v);
    notifyListeners();
  }

  Future<void> setReduceMotion(bool v) async {
    await _store.setBool(_kReduceMotion, v);
    notifyListeners();
  }

  /// How often the app asks about a sentence you wrote on an earlier day.
  ///
  /// Four choices including off, and the choice is the point twice over. It
  /// sets a real schedule — a taught course with an exam at the end of it
  /// wants shorter gaps than a long reading project — and offering it at all
  /// is autonomy support, which Wulf & Lewthwaite's OPTIMAL framework finds
  /// improves performance and retention on its own, including when the choice
  /// is incidental to the task.
  ReviewPace get reviewPace =>
      ReviewPace.fromName(_store.getString(_kReviewPace));

  Future<void> setReviewPace(ReviewPace p) async {
    await _store.setString(_kReviewPace, p.name);
    notifyListeners();
  }
}
