/// How a block is shaped, and why it is not a Pomodoro.
///
/// Two findings decided this file, and the second one is a correction to the
/// obvious design.
///
/// **1. Proximal sub-goals beat distal goals, by a lot.** Bandura & Schunk gave
/// children with arithmetic deficits seven sessions of self-directed work. The
/// group told to complete about six pages *per session* went from 5% to 75%
/// correct. The group given the same total work as one goal for the end went to
/// 45%. A no-goal group went to 42%. Self-efficacy and voluntary interest split
/// the same way — 90% of the proximal group chose to keep doing arithmetic
/// afterwards, against about 40% of the others.
///
/// A 45-minute block with one goal at the end of it is a distal goal. That is
/// the weaker arm of that experiment, and it is what Align shipped for four
/// versions.
///
/// **2. Short breaks help how you feel, not how you perform — and on cognitive
/// work they may not help performance at all.** The micro-break meta-analysis
/// (22 samples, 2,335 people) found vigor d = .36 and fatigue d = .35, both
/// real, but performance d = .16 and not significant. Split by task type,
/// *cognitive* tasks came out at **d = −0.09**. Break length predicted the
/// performance effect (b = .07): the longer the break, the better it did.
///
/// So chopping a study block into five-minute Pomodoro breaks is not supported
/// for the thing Align's users are actually doing. What this file does instead:
///
///   * **Segments, not breaks.** A block is divided into proximal chunks with a
///     silent mark at each boundary. No screen, no sound, one haptic pulse. It
///     costs nothing and it converts one distal goal into three proximal ones.
///   * **Breaks only when they are long enough to earn their place.** Nothing
///     under fifty minutes gets one. Above that, a real break of six minutes or
///     more, offered rather than imposed.
///
/// And one thing this file deliberately does **not** model: willpower as a
/// depleting resource. Ego depletion failed two large pre-registered
/// multi-lab replications — 23 labs and 2,141 people at d = 0.04, then 36 labs
/// and 3,531 people at d = 0.06 — and the glucose account was rejected outright.
/// Align does not work by rationing a battery. It works by cutting switch cost
/// and setting a plan.
library;

class Segment {
  const Segment({
    required this.index,
    required this.startMs,
    required this.endMs,
    required this.isBreak,
  });

  /// Position among the work segments. Breaks carry the index of the segment
  /// they follow.
  final int index;
  final int startMs;
  final int endMs;
  final bool isBreak;

  int get durationMs => endMs - startMs;
  int get minutes => (durationMs / 60000).round();

  bool contains(int ms) => ms >= startMs && ms < endMs;
}

class SessionShape {
  const SessionShape._(this.blockMinutes, this.segments);

  final int blockMinutes;
  final List<Segment> segments;

  /// Work segments run this long at most. Three chunks in a 45-minute block is
  /// the shape the proximal-goal work implies: few enough to remember, many
  /// enough that the first one arrives before attention has gone anywhere.
  static const int targetWorkMinutes = 16;

  /// Below this, a block is a single stretch with marks in it and no break at
  /// all. The micro-break evidence does not support interrupting cognitive work
  /// for a few minutes, and a break nobody needed is a doorway back to a phone.
  static const int breakThresholdMinutes = 50;

  /// Long work chunks, once breaks are in play.
  static const int longWorkMinutes = 25;

  factory SessionShape.forMinutes(int blockMinutes) {
    final m = blockMinutes.clamp(5, 240);
    final out = <Segment>[];
    var cursor = 0;

    int mins(int n) => n * 60000;

    if (m < breakThresholdMinutes) {
      // One stretch, divided into proximal marks.
      final count = (m / targetWorkMinutes).ceil().clamp(1, 4);
      final each = m / count;
      for (var i = 0; i < count; i++) {
        final end = i == count - 1 ? mins(m) : cursor + (each * 60000).round();
        out.add(Segment(index: i, startMs: cursor, endMs: end, isBreak: false));
        cursor = end;
      }
      return SessionShape._(m, out);
    }

    // Long block: real work chunks with real breaks between them.
    final breakMinutes = (m * 0.09).round().clamp(6, 12);
    final chunks = ((m + breakMinutes) / (longWorkMinutes + breakMinutes))
        .round()
        .clamp(2, 4);
    final breaks = chunks - 1;
    final workTotal = m - breaks * breakMinutes;
    final each = workTotal / chunks;

    for (var i = 0; i < chunks; i++) {
      final isLast = i == chunks - 1;
      final end = isLast ? mins(m) : cursor + (each * 60000).round();
      out.add(Segment(index: i, startMs: cursor, endMs: end, isBreak: false));
      cursor = end;
      if (!isLast) {
        final bEnd = cursor + mins(breakMinutes);
        out.add(Segment(index: i, startMs: cursor, endMs: bEnd, isBreak: true));
        cursor = bEnd;
      }
    }
    return SessionShape._(m, out);
  }

  int get workSegmentCount => segments.where((s) => !s.isBreak).length;
  bool get hasBreaks => segments.any((s) => s.isBreak);
  int get totalMs => segments.isEmpty ? 0 : segments.last.endMs;

  /// Which segment is running at [elapsedMs], or null once the block is over.
  Segment? segmentAt(int elapsedMs) {
    for (final s in segments) {
      if (s.contains(elapsedMs)) return s;
    }
    return null;
  }

  /// Every moment a mark is due, measured from the start of the block. The
  /// final boundary is not included — the block ending is its own event.
  List<int> boundaries() => [
    for (final s in segments)
      if (s.endMs < totalMs) s.endMs,
  ];

  /// Human position, one-based, for the one line the block screen shows.
  int workIndexOf(Segment s) {
    var n = 0;
    for (final seg in segments) {
      if (!seg.isBreak) n++;
      if (identical(seg, s)) break;
    }
    return n == 0 ? 1 : n;
  }
}
