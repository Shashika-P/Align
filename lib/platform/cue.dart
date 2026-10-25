import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/clock.dart';
import '../domain/cue_ports.dart';
import 'local_zone.dart';

/// The notifications adapter (ARC-02, EI-01): the only file that touches
/// `flutter_local_notifications`. What to send, and when it is first due, is
/// decided in `domain/cue_service.dart`; this file only carries it out.
///
/// What it does, and what it deliberately does not:
///
///   * **Android only** (CON-20). No iOS options.
///   * **One silent channel.** Low importance, no sound, no vibration, no
///     badge-style extras.
///   * **Private lock-screen visibility is requested.** That is a request: the
///     person can override it in system settings and some devices ignore it, so
///     the OS decides what a locked screen shows. The plugin has no field for
///     an app-written public version, so none is sent and nothing here says one
///     exists.
///   * **Inexact, repeating daily at the local wall-clock time.** No exact-alarm
///     permission, no alarm-clock mode.
///   * **The permission is asked for only when [requestPermission] is called,**
///     which the cue service does after the person has picked a time.
class AndroidNotifications implements NotificationsPort {
  AndroidNotifications(this._clock);

  final Clock _clock;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _id = 1;

  bool _ready = false;
  tz.Location? _zone;

  @override
  int utcOffsetMinutesAt(int utcMs) =>
      DateTime.fromMillisecondsSinceEpoch(utcMs).timeZoneOffset.inMinutes;

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    try {
      tzdata.initializeTimeZones();
      // The local zone is set, not assumed: `tz.local` stays UTC until it is.
      final zone = LocalZone.resolve(
        offsetMinutesAt: utcOffsetMinutesAt,
        nowMs: _clock.nowMillis(),
      );
      tz.setLocalLocation(zone);
      _zone = zone;
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
    } catch (_) {
      // No notification support on this device or the platform side is not
      // wired. The app is complete without it.
      _ready = false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> schedule({
    required CuePayload payload,
    required int hour,
    required int minute,
    required int firstFireMs,
  }) async {
    await _init();
    final zone = _zone;
    if (zone == null) return;
    try {
      await _plugin.cancel(_id);
      await _plugin.zonedSchedule(
        _id,
        payload.title,
        payload.body,
        tz.TZDateTime.fromMillisecondsSinceEpoch(zone, firstFireMs),
        NotificationDetails(
          android: AndroidNotificationDetails(
            payload.channelId,
            payload.channelName,
            channelDescription: payload.channelDescription,
            importance: Importance.low,
            priority: Priority.low,
            playSound: false,
            enableVibration: false,
            showWhen: false,
            visibility: NotificationVisibility.private,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // Wall-clock reading: the person chose "7 pm", not a number of seconds.
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.wallClockTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Scheduling failed: permission revoked, an OEM restriction. Nothing the
      // person can act on from here.
    }
  }

  @override
  Future<void> cancel() async {
    await _init();
    try {
      await _plugin.cancel(_id);
    } catch (_) {
      // Cancelling something that was never scheduled is not an event.
    }
  }
}
