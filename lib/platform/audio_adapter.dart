import '../core/audio.dart';
import '../domain/cue_ports.dart';

/// Plays the cue sounds through the existing [AudioService], which mixes with
/// other audio and never takes audio focus (EI-04). Sound is off by default and
/// follows the person's setting.
class AudioAdapter implements AudioPort {
  AudioAdapter(this._audio);

  final AudioService _audio;

  @override
  void play(CueSound sound) {
    switch (sound) {
      case CueSound.enter:
        _audio.enter();
      case CueSound.commit:
        _audio.commit();
      case CueSound.close:
        _audio.close();
      case CueSound.settle:
        _audio.settle();
      case CueSound.tick:
        _audio.tick();
      case CueSound.breathIn:
        _audio.breathIn();
      case CueSound.breathOut:
        _audio.breathOut();
    }
  }
}
