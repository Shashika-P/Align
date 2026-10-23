/// The re-entry card (FR-OPN-01): the last closing sentence and its date, shown
/// once between the plan and the block. It asks for nothing and claims nothing.
library;

class ReentryCard {
  const ReentryCard({required this.sentence, required this.writtenAtMs});

  /// The longest the card stays. Owner-set, not evidence-based (FR-OPN-01);
  /// the copy that names it ("About 10 seconds") says the same number.
  static const int maxSeconds = 10;

  final String sentence;
  final int writtenAtMs;

  /// Whole days since the sentence was written: one entry's own date, never a
  /// figure across entries (CON-13). A clock set back reads as today.
  int daysSince(int nowMs) {
    final ms = nowMs - writtenAtMs;
    return ms <= 0 ? 0 : ms ~/ Duration.millisecondsPerDay;
  }
}

/// The card's clock arithmetic: two timestamps, like the block's, so a late
/// refresh changes only how soon the end is noticed.
class CardTimer {
  const CardTimer._(this.startMs, this.endMs);

  factory CardTimer.start({required int startMs}) => CardTimer._(
        startMs,
        startMs + ReentryCard.maxSeconds * 1000,
      );

  final int startMs;
  final int endMs;

  bool isOver(int nowMs) => nowMs >= endMs;

  /// How much of the card has elapsed, from 0 to 1.
  double fraction(int nowMs) =>
      ((nowMs - startMs) / (endMs - startMs)).clamp(0.0, 1.0);
}
