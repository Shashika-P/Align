import 'package:align/platform/audio_service.dart';
import 'package:align/ui/settings.dart';
import '../support/memory_store.dart';
import 'package:align/domain/cue_ports.dart';
import 'package:align/platform/audio_adapter.dart';
import 'package:align/platform/haptics_adapter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what would reach a player, after the sound setting has been applied.
class _RecordingAudio extends AudioService {
  _RecordingAudio(super.settings);

  final List<String> started = [];

  @override
  Future<void> startPlayback(String asset, double volume) async =>
      started.add(asset);
}

/// FR-OPN-05, EI-04, EI-05: the breath cues go through the same adapters as
/// every other cue, so they obey the sound and haptics settings.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Settings> settings({required bool sound, required bool haptics}) async {
    final store = MemoryStore();
    await store.setBool('sound_on', sound);
    await store.setBool('haptics_on', haptics);
    return Settings(store);
  }

  final platformCalls = <String>[];
  setUp(() {
    platformCalls.clear();
    TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        platformCalls.add('${call.arguments}');
      }
      return null;
    });
  });

  test('sound off: the breath cues start nothing', () async {
    final audio = _RecordingAudio(await settings(sound: false, haptics: true));
    final adapter = AudioAdapter(audio);
    adapter.play(CueSound.breathIn);
    adapter.play(CueSound.breathOut);
    await Future<void>.delayed(Duration.zero);
    expect(audio.started, isEmpty);
  });

  test('sound on: in plays breath_in, out plays breath_out', () async {
    final audio = _RecordingAudio(await settings(sound: true, haptics: true));
    final adapter = AudioAdapter(audio);
    adapter.play(CueSound.breathIn);
    adapter.play(CueSound.breathOut);
    await Future<void>.delayed(Duration.zero);
    expect(audio.started, [Sfx.breathIn, Sfx.breathOut]);
  });

  test('haptics off: the breath pulses do nothing', () async {
    final adapter =
        HapticsAdapter(await settings(sound: true, haptics: false));
    adapter.pulse(CueHaptic.light);
    adapter.pulse(CueHaptic.medium);
    expect(platformCalls, isEmpty);
  });

  test('haptics on: light and medium reach the platform', () async {
    final adapter =
        HapticsAdapter(await settings(sound: false, haptics: true));
    adapter.pulse(CueHaptic.light);
    adapter.pulse(CueHaptic.medium);
    expect(platformCalls, hasLength(2));
  });
}
