import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'store.dart';

/// One notification a day, at a time the person picked, carrying their own
/// last plan and nothing else.
///
/// This is the largest retention lever Align has and the easiest one to ruin.
/// The rules it obeys, all of them non-negotiable:
///
///   * **Opt-in.** Never asked before someone has finished a block, so the
///     question arrives after the app has been useful rather than before.
///   * **Their time, not ours.** Duolingo personalises send time to each user's
///     own practice window and treats notifications as a *finite trust budget*.
///     A poorly-timed reminder does not merely fail — it accelerates uninstalls
///     and OS-level mutes.
///   * **Their words.** The body is the last thing they wrote. Not a slogan,
///     not a nudge, not a guilt line. If there is nothing to say, nothing is
///     sent.
///   * **Exactly one per day. Never two.** No badge, no "you have not opened
///     Align in three days", no streak warning, no re-engagement campaign.
///     The moment a second notification exists, Align has become one of the
///     apps it was built to replace.
///   * **Silent.** It is a cue, not an alert.
///
/// It is also, structurally, an implementation intention: a specific cue bound
/// to a specific action, which is the same mechanism the app spends three
/// minutes teaching. A generic re-engagement push is not.
class DailyCue {
  DailyCue(this._store);

  final KeyValueStore _store;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _kAsked = 'cue_asked';
  static const _kHour = 'cue_hour';
  static const _kMinute = 'cue_minute';
  static const _kOn = 'cue_on';

  static const int _id = 1;
  static const _channelId = 'align_cue';

  bool _ready = false;

  /// Whether the question has ever been put. Asked once, ever.
  bool get hasBeenAsked => _store.getBool(_kAsked) ?? false;
  bool get isOn => (_store.getBool(_kOn) ?? false) && hour != null;
  int? get hour => _store.getInt(_kHour);
  int? get minute => _store.getInt(_kMinute);

  /// Asked after the **second** finished block, not the first.
  ///
  /// The first block already earns one unprompted screen — the explanation in
  /// `why_screen.dart` — and stacking a permissions-shaped question behind it
  /// turns the reward for finishing into a queue. Waiting one more block also
  /// puts the question to somebody who has already come back once without
  /// being asked, which is the only person whose yes means anything: a cue
  /// accepted by someone who never returns is a notification nobody wanted.
  bool shouldAsk({required int blocksCompleted}) =>
      !hasBeenAsked && blocksCompleted >= 2;

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
    } catch (_) {
      // No notification support on this device or platform side not wired.
      // The app is complete without it.
      _ready = false;
    }
  }

  /// Ask the OS. Returns false if the person says no, which is a normal answer
  /// and is never asked about again.
  Future<bool> requestPermission() async {
    await _init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        return await ios.requestPermissions(alert: true, badge: false, sound: false) ??
            false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<void> markAsked() => _store.setBool(_kAsked, true);

  /// Turn it on for [hour]:[minute] local, and schedule the first one.
  Future<void> enable(int hour, int minute, {String? plan}) async {
    await _store.setBool(_kAsked, true);
    await _store.setBool(_kOn, true);
    await _store.setInt(_kHour, hour);
    await _store.setInt(_kMinute, minute);
    await reschedule(plan: plan);
  }

  Future<void> disable() async {
    await _store.setBool(_kOn, false);
    await _init();
    try {
      await _plugin.cancel(_id);
    } catch (_) {
      // Cancelling something that was never scheduled is not an event.
    }
  }

  /// Re-arm with the newest plan. Called after every commit, so the cue always
  /// carries the most recent thing the person actually wrote.
  Future<void> reschedule({String? plan}) async {
    if (!isOn) return;
    final body = (plan ?? _store.getString('last_plan') ?? '').trim();
    // Nothing of theirs to say means nothing gets sent. A cue with a slogan in
    // it is an advertisement.
    if (body.isEmpty) return;

    await _init();
    try {
      await _plugin.cancel(_id);
      await _plugin.zonedSchedule(
        _id,
        // The title is deliberately not a call to action.
        'Last time',
        body,
        _nextInstance(hour!, minute!),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'Daily cue',
            channelDescription:
                'One silent reminder a day, at a time you chose, carrying '
                'your own last plan.',
            importance: Importance.low,
            priority: Priority.low,
            playSound: false,
            enableVibration: false,
            showWhen: false,
          ),
          iOS: DarwinNotificationDetails(
            presentSound: false,
            presentBadge: false,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // iOS only, and wall-clock is the right reading for a daily cue: the
        // person chose "7pm", not "this many seconds from now". Absolute time
        // would drift the reminder by an hour across a DST change and by
        // several if they travelled.
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.wallClockTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Scheduling failed — permissions revoked, exact-alarm policy, an OEM
      // with opinions. Nothing to tell anybody.
    }
  }

  static tz.TZDateTime _nextInstance(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }
}
