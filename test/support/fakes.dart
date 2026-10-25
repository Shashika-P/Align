import 'package:align/domain/key_value_store.dart';
import 'memory_store.dart';
import 'package:align/domain/block_state.dart';
import 'package:align/domain/clock.dart';
import 'package:align/domain/cue_ports.dart';
import 'package:align/domain/data_eraser.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';

/// Fakes for the ports (ARC-02). Each records what it was asked to do, so a
/// test can say "one sound, one haptic, nothing written".
class FakeAudio implements AudioPort {
  final List<CueSound> played = [];

  @override
  void play(CueSound sound) => played.add(sound);
}

class FakeHaptics implements HapticsPort {
  final List<CueHaptic> pulsed = [];

  @override
  void pulse(CueHaptic haptic) => pulsed.add(haptic);
}

/// One call to `schedule`, as the port received it.
class ScheduledCue {
  const ScheduledCue(this.payload, this.hour, this.minute, this.firstFireMs);

  final CuePayload payload;
  final int hour;
  final int minute;
  final int firstFireMs;
}

/// The notifications port (EI-01). Defaults to a device in Asia/Colombo,
/// UTC+05:30 with no DST, and a person who allows notifications.
class FakeNotifications implements NotificationsPort {
  final List<ScheduledCue> scheduled = [];
  int cancelled = 0;
  int permissionRequests = 0;
  bool grant = true;
  int Function(int utcMs) offsetAt = (_) => 330;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  int utcOffsetMinutesAt(int utcMs) => offsetAt(utcMs);

  @override
  Future<void> schedule({
    required CuePayload payload,
    required int hour,
    required int minute,
    required int firstFireMs,
  }) async =>
      scheduled.add(ScheduledCue(payload, hour, minute, firstFireMs));

  @override
  Future<void> cancel() async => cancelled++;
}

/// A clock that only moves when told to.
class StepClock implements Clock {
  StepClock([this._now = 1700000000000]);

  int _now;

  void advance(Duration d) => _now += d.inMilliseconds;

  @override
  int nowMillis() => _now;

  @override
  Duration elapsed() => Duration.zero;
}

class InMemoryPlanStore implements PlanStore {
  InMemoryPlanStore([this.current]);

  LastPlan? current;
  int writes = 0;

  @override
  Future<LastPlan?> load() async => current;

  @override
  Future<void> save(LastPlan plan) async {
    writes++;
    current = plan;
  }
}

/// A store that counts writes and can fail on the Nth one (to interrupt a
/// write half way).
class ObservedStore implements KeyValueStore {
  ObservedStore([MemoryStore? inner]) : inner = inner ?? MemoryStore();

  final MemoryStore inner;
  int writes = 0;

  /// Every key that was written or removed, in order.
  final List<String> keysTouched = [];

  /// When set, the write with this 1-based number throws before it lands.
  int? failOnWrite;

  void _write(String key) {
    writes++;
    if (failOnWrite == writes) throw StateError('interrupted write $writes');
    keysTouched.add(key);
  }

  @override
  bool? getBool(String key) => inner.getBool(key);
  @override
  int? getInt(String key) => inner.getInt(key);
  @override
  String? getString(String key) => inner.getString(key);
  @override
  Future<void> setBool(String key, bool value) async {
    _write(key);
    await inner.setBool(key, value);
  }

  @override
  Future<void> setInt(String key, int value) async {
    _write(key);
    await inner.setInt(key, value);
  }

  @override
  Future<void> setString(String key, String value) async {
    _write(key);
    await inner.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    _write(key);
    await inner.remove(key);
  }

  @override
  Set<String> get keys => inner.keys;
}

class InMemoryBlockStore implements BlockStore {
  BlockSnapshot? current;
  int writes = 0;
  int clears = 0;

  @override
  Future<BlockSnapshot?> load() async => current;

  @override
  Future<void> save(BlockSnapshot snapshot) async {
    writes++;
    current = snapshot;
  }

  @override
  Future<void> clear() async {
    clears++;
    current = null;
  }
}

/// Records whether the app was asked to hold the immersive lock (CON-02).
class FakeScreenLock implements ScreenLockPort {
  final List<bool> calls = [];

  bool? get immersive => calls.isEmpty ? null : calls.last;

  @override
  void setImmersive(bool on) => calls.add(on);
}

class InMemoryLedgerStore implements LedgerStore {
  final List<LedgerEntry> entries = [];
  int writes = 0;

  @override
  Future<List<LedgerEntry>> load() async => List.of(entries);

  @override
  Future<void> add(LedgerEntry entry) async {
    writes++;
    entries.add(entry);
  }

  @override
  Future<void> update(LedgerEntry entry) async {
    final i = entries.indexWhere((e) => e.id == entry.id);
    if (i < 0) return;
    writes++;
    entries[i] = entry;
  }

  @override
  Future<void> delete(String id) async {
    final before = entries.length;
    entries.removeWhere((e) => e.id == id);
    if (entries.length != before) writes++;
  }
}

/// Records that "delete all data" was asked for; clears the fakes it is given.
class InMemoryDataEraser implements DataEraser {
  InMemoryDataEraser({this.plans, this.ledger, this.blocks});

  final InMemoryPlanStore? plans;
  final InMemoryLedgerStore? ledger;
  final InMemoryBlockStore? blocks;
  int calls = 0;

  @override
  Future<void> eraseAll() async {
    calls++;
    plans?.current = null;
    ledger?.entries.clear();
    blocks?.current = null;
  }
}
