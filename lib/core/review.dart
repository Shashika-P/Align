/// The legacy review-pace setting, kept only so `settings.dart` and the
/// settings screen still compile until WP6 replaces them.
///
/// The ladder, its intervals and the per-session cap are not here any more:
/// they are `lib/domain/ladder.dart` and the AgeProfile's `reAskCap` (WP4).
/// Nothing reads this enum to decide what is asked.
library;

enum ReviewPace {
  off,
  light,
  steady,
  thorough;

  static ReviewPace fromName(String? name) => ReviewPace.values.firstWhere(
        (p) => p.name == name,
        orElse: () => ReviewPace.steady,
      );
}
