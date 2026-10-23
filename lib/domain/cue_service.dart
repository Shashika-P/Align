import 'clock.dart';
import 'cue_ports.dart';
import 'cue_schedule.dart';
import 'key_value_store.dart';
import 'plan.dart';

/// The fixed texts of the cue. They come from the tagged registry through the
/// composition root, so the domain holds no copy of its own.
class CueTexts {
  const CueTexts({
    required this.title,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;
  final String channelName;
  final String channelDescription;
}

/// The daily cue (FR-CUE-01..03, EI-01, OD-14).
///
/// * **Opt-in.** Nothing here ever asks the OS for the notification permission
///   except [optIn], which the person triggers by picking a time in Settings.
/// * **Their words only.** The body is the last *plan*; this class has no way
///   to read the Ledger, so a closing sentence cannot reach a notification.
/// * **One a day, silent, inexact.** See [CuePayload].
/// * **A no stays a no.** Declining records the answer and nothing asks again
///   unless the person comes back to the setting and picks a time.
///
/// State lives under the plain names `cue_on`, `cue_hour`, `cue_minute` and
/// `cue_asked`, in whatever store the composition root hands over (the layered
/// settings store, which writes only to the v4 namespace).
class CueService {
  CueService({
    required KeyValueStore store,
    required NotificationsPort notifications,
    required PlanStore plans,
    required Clock clock,
    required CueTexts texts,
  })  : _store = store,
        _notifications = notifications,
        _plans = plans,
        _clock = clock,
        _texts = texts;

  final KeyValueStore _store;
  final NotificationsPort _notifications;
  final PlanStore _plans;
  final Clock _clock;
  final CueTexts _texts;

  static const _kOn = 'cue_on';
  static const _kHour = 'cue_hour';
  static const _kMinute = 'cue_minute';
  static const _kAsked = 'cue_asked';

  /// One channel for the one notification.
  static const channelId = 'align_cue';

  bool get isOn => (_store.getBool(_kOn) ?? false) && hour != null;
  int? get hour => _store.getInt(_kHour);
  int? get minute => _store.getInt(_kMinute);

  /// The person was asked and said no, and has not chosen a time since.
  bool get declined => (_store.getBool(_kAsked) ?? false) && !isOn;

  /// The person picked [hour]:[minute]. Asks the OS for permission now (and
  /// only now), then schedules. Returns whether the cue is on.
  Future<bool> optIn(int hour, int minute) async {
    final granted = await _notifications.requestPermission();
    await _store.setBool(_kAsked, true);
    if (!granted) {
      await _store.setBool(_kOn, false);
      return false;
    }
    await _store.setInt(_kHour, hour);
    await _store.setInt(_kMinute, minute);
    await _store.setBool(_kOn, true);
    await refresh();
    return true;
  }

  Future<void> turnOff() async {
    await _store.setBool(_kOn, false);
    await _notifications.cancel();
  }

  /// Re-arms the cue with the newest plan. Called after every confirmed plan,
  /// so the cue always carries the most recent thing the person planned. With
  /// no plan text there is nothing of theirs to say, and nothing is sent.
  Future<void> refresh() async {
    if (!isOn) return;
    final plan = (await _plans.load())?.text.trim() ?? '';
    await _notifications.cancel();
    if (plan.isEmpty) return;
    final h = hour!;
    final m = minute!;
    await _notifications.schedule(
      payload: CuePayload(
        title: _texts.title,
        body: plan,
        channelId: channelId,
        channelName: _texts.channelName,
        channelDescription: _texts.channelDescription,
      ),
      hour: h,
      minute: m,
      firstFireMs: CueSchedule.nextFireMs(
        nowMs: _clock.nowMillis(),
        hour: h,
        minute: m,
        offsetMinutesAt: _notifications.utcOffsetMinutesAt,
      ),
    );
  }

  /// Cancels whatever is pending, without touching the stored choice. "Delete
  /// all data" erases the choice itself.
  Future<void> cancelAll() => _notifications.cancel();
}
