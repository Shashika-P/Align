import 'package:audioplayers/audioplayers.dart';

import 'settings.dart';

/// Every sound the app can make. Synthesised by `tool/make_audio.py`, all
/// drawn from one pentatonic scale so nothing can clash with anything else.
class Sfx {
  static const breathIn = 'audio/breath_in.wav';
  static const breathOut = 'audio/breath_out.wav';
  static const sighTop = 'audio/sigh_top.wav';
  static const tick = 'audio/tick.wav';
  static const cell = 'audio/cell.wav';
  static const settle = 'audio/settle.wav';
  static const lightsOut = 'audio/lights_out.wav';
  static const commit = 'audio/commit.wav';
  static const enter = 'audio/enter.wav';
  static const close = 'audio/close.wav';

  static const all = [
    breathIn, breathOut, sighTop, tick, cell,
    settle, lightsOut, commit, enter, close,
  ];

  /// Sounds that can legitimately overlap themselves and so need more than one
  /// player behind them.
  static const rapid = {tick, cell};
}

/// Sound, off by default and mixed rather than exclusive.
///
/// The single most important line in this file is the audio context: Align
/// **must not** take audio focus. Half the people who open a study app are
/// already playing something, and an app that silences their music to play a
/// 200 ms chime is an app they will uninstall by Thursday. `duckAudio: false`,
/// `mixWithOthers`, and a transient-may-duck usage type mean Align's tones sit
/// on top of whatever is already playing and nothing else is interrupted.
///
/// Everything degrades silently. A device that cannot play a sound is a device
/// that runs the whole protocol perfectly well without one, and no failure
/// here is ever surfaced to the person.
class AudioService {
  AudioService(this._settings);

  final Settings _settings;
  final Map<String, List<AudioPlayer>> _pool = {};
  final Map<String, int> _next = {};
  bool _ready = false;

  static final AudioContext _context = AudioContext(
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  /// Warm every player so the first tone of a session is not the one that
  /// stutters. Safe to call more than once.
  Future<void> warmUp() async {
    if (_ready) return;
    _ready = true;
    try {
      await AudioPlayer.global.setAudioContext(_context);
      for (final asset in Sfx.all) {
        final count = Sfx.rapid.contains(asset) ? 3 : 1;
        final players = <AudioPlayer>[];
        for (var i = 0; i < count; i++) {
          final p = AudioPlayer()
            ..setReleaseMode(ReleaseMode.stop)
            ..setPlayerMode(PlayerMode.lowLatency);
          await p.setSourceAsset(asset);
          players.add(p);
        }
        _pool[asset] = players;
        _next[asset] = 0;
      }
    } catch (_) {
      // No audio on this device, or the plugin is not wired up. The app is
      // complete in silence by design, so there is nothing to report.
      _pool.clear();
    }
  }

  /// Play [asset] at [volume], if sound is on and the pack loaded.
  Future<void> play(String asset, {double volume = 1.0}) async {
    if (!_settings.soundOn) return;
    final players = _pool[asset];
    if (players == null || players.isEmpty) return;
    final i = (_next[asset] ?? 0) % players.length;
    _next[asset] = i + 1;
    try {
      final p = players[i];
      await p.setVolume(volume.clamp(0.0, 1.0));
      await p.seek(Duration.zero);
      await p.resume();
    } catch (_) {
      // A single sound failing is never worth interrupting a warm-up for.
    }
  }

  // Named cues, so callers never hold a filename and volumes stay in one place.
  // The mix is deliberately uneven: the breath is a bed and everything else
  // sits above it.
  void breathIn() => play(Sfx.breathIn, volume: 0.34);
  void breathOut() => play(Sfx.breathOut, volume: 0.30);
  void sighTop() => play(Sfx.sighTop, volume: 0.42);
  void tick() => play(Sfx.tick, volume: 0.30);
  void cell() => play(Sfx.cell, volume: 0.46);
  void settle() => play(Sfx.settle, volume: 0.50);
  void lightsOut() => play(Sfx.lightsOut, volume: 0.62);
  void commit() => play(Sfx.commit, volume: 0.55);
  void enter() => play(Sfx.enter, volume: 0.40);
  void close() => play(Sfx.close, volume: 0.45);

  Future<void> dispose() async {
    for (final players in _pool.values) {
      for (final p in players) {
        try {
          await p.dispose();
        } catch (_) {
          // Disposing a player that never opened is not an event.
        }
      }
    }
    _pool.clear();
    _ready = false;
  }
}
