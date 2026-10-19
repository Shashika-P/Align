import 'protocol.dart';
import 'strings.dart';

/// What each phase is called, and why it is happening — in one line each.
///
/// ## The complaint this answers
///
/// > *"Current one is like a puzzle, no user guidance, takes way too much time,
/// > and I am dumb founded waiting there."*
///
/// Four separate failures, and three of them are the same failure. Maister's
/// *Psychology of Waiting Lines* has been the standard account since 1985 and
/// names them exactly:
///
/// * **Uncertain waits feel longer than known, finite waits.** The protocol
///   showed no duration and no progress. Somebody tracing a grid had no idea
///   whether they were ten seconds or ninety from the end.
/// * **Unexplained waits feel longer than explained waits.** Nothing anywhere
///   said why a spatial puzzle was standing between them and their calculus.
///   That is the whole of "like a puzzle" — it *was* a puzzle, and the app
///   never claimed otherwise.
/// * **Anxious waits feel longer.** Somebody who sat down to study and is being
///   made to play a game is watching the clock, which makes it worse again.
///
/// Nielsen's response-time thresholds put the fix beyond argument: past ten
/// seconds, attention is lost without a percent-done indicator and a time
/// estimate. Align's phases run twenty to forty seconds with neither.
///
/// So every phase now states its name, its remaining seconds, its progress, and
/// one line of why — and offers a way past it. None of that is decoration; it
/// is the difference between a wait and a queue you can see the front of.
class PhaseGuide {
  const PhaseGuide({required this.label, required this.why});

  final String label;

  /// One sentence, plain, answering "why am I doing this?" before somebody has
  /// to ask. Said once per phase and never repeated.
  final String why;

  static PhaseGuide? forDrill(String drillId) => _byDrill[drillId];

  static const Map<String, PhaseGuide> _byDrill = {
    DrillIds.breathPacer: PhaseGuide(
      label: S.phaseSettle,
      why: S.phaseSettleWhy,
    ),
    DrillIds.cyclicSigh: PhaseGuide(
      label: S.phaseSettle,
      why: S.phaseSighWhy,
    ),
    DrillIds.lightsOut: PhaseGuide(
      label: S.phaseWake,
      why: S.phaseWakeWhy,
    ),
    DrillIds.spanPath: PhaseGuide(
      label: S.phaseHold,
      why: S.phaseHoldWhy,
    ),
    DrillIds.goNoGo: PhaseGuide(label: S.phaseWake, why: S.phaseGoNoGoWhy),
    DrillIds.multiObject: PhaseGuide(label: S.phaseTrack, why: S.phaseTrackWhy),
    DrillIds.occlusion: PhaseGuide(label: S.phaseTrack, why: S.phaseReadWhy),
    DrillIds.pursuitHead: PhaseGuide(label: S.phaseTrack, why: S.phaseTrackWhy),
    DrillIds.tempoSync: PhaseGuide(label: S.phaseTempo, why: S.phaseTempoWhy),
    DrillIds.aimHold: PhaseGuide(label: S.phaseAim, why: S.phaseAimWhy),
    DrillIds.intention: PhaseGuide(label: S.phasePlan, why: S.phasePlanWhy),
  };
}
