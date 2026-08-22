import 'clock.dart';
import 'session.dart';

/// The spine of the app: a 180-second state machine.
///
/// INV-1: the protocol is exactly 180 000 ms. It cannot be paused, skipped or
/// extended. The fixed length is the feature — an activity that could run
/// longer is a decision the user has to keep making, and decisions are the
/// thing we are removing.
class ProtocolEngine {
  ProtocolEngine({required Clock clock}) : _clock = clock;

  final Clock _clock;

  Mood? _mood;
  Duration? _startedAt;
  bool _abandoned = false;

  Mood get mood => _mood ?? Mood.buzzing;
  bool get started => _startedAt != null;
  bool get abandoned => _abandoned;

  /// Begin the protocol. Called by the single mood tap.
  void start(Mood mood) {
    _mood = mood;
    _startedAt = _clock.elapsed();
  }

  /// The user backed out before the hand-off. No penalty, no record.
  void abandon() => _abandoned = true;

  /// Milliseconds since the protocol began, clamped to the total.
  int get elapsedMs {
    final s = _startedAt;
    if (s == null) return 0;
    final ms = (_clock.elapsed() - s).inMilliseconds;
    if (ms < 0) return 0;
    return ms > ProtocolTiming.totalMs ? ProtocolTiming.totalMs : ms;
  }

  int get remainingMs => ProtocolTiming.totalMs - elapsedMs;

  Phase get phase {
    if (_startedAt == null) return Phase.mood;
    final ms = elapsedMs;
    if (ms < ProtocolTiming.groundingEndMs) return Phase.grounding;
    if (ms < ProtocolTiming.activationEndMs) return Phase.activation;
    if (ms < ProtocolTiming.handoffEndMs) return Phase.handoff;
    return Phase.done;
  }

  /// Elapsed milliseconds *within* the current phase.
  int get phaseElapsedMs {
    final ms = elapsedMs;
    switch (phase) {
      case Phase.mood:
        return 0;
      case Phase.grounding:
        return ms;
      case Phase.activation:
        return ms - ProtocolTiming.groundingEndMs;
      case Phase.handoff:
      case Phase.done:
        return ms - ProtocolTiming.activationEndMs;
    }
  }

  /// 0.0 → 1.0 progress through the current phase. Never displayed as a bar —
  /// used only to drive fades between phases.
  double get phaseProgress {
    switch (phase) {
      case Phase.mood:
        return 0;
      case Phase.grounding:
        return phaseElapsedMs / ProtocolTiming.groundingMs;
      case Phase.activation:
        return phaseElapsedMs / ProtocolTiming.activationMs;
      case Phase.handoff:
        return phaseElapsedMs / ProtocolTiming.handoffMs;
      case Phase.done:
        return 1;
    }
  }

  /// Cross-fade weight for the 800 ms seam between phases, so nothing ever
  /// cuts. UX rule 5.
  double get seamOpacity {
    const seam = 800;
    final into = phaseElapsedMs;
    if (into < seam) return into / seam;
    final left = switch (phase) {
      Phase.grounding => ProtocolTiming.groundingMs - into,
      Phase.activation => ProtocolTiming.activationMs - into,
      Phase.handoff => ProtocolTiming.handoffMs - into,
      _ => seam,
    };
    if (left < seam) return left / seam;
    return 1;
  }
}
