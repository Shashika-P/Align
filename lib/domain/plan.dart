/// The plan: one first move, pre-filled, confirmed once.
library;

/// The most recent confirmed plan, as one record of text and date (DR-09).
/// Replaced on every confirmation; there is no list and no count.
class LastPlan {
  const LastPlan(this.text, this.atMs);

  final String text;
  final int atMs;
}

/// Where the last plan is kept. Implemented in `lib/data/`.
abstract class PlanStore {
  Future<LastPlan?> load();
  Future<void> save(LastPlan plan);
}

class PlanRules {
  const PlanRules._();

  /// The same ceiling the closing sentence uses.
  static const int maxLength = 160;

  /// FR-PLN-02: the person's last plan, else the one neutral default. Never a
  /// closing sentence: a plan and a closing sentence are different records.
  static String prefill({
    required LastPlan? lastPlan,
    required String neutralDefault,
  }) {
    final text = lastPlan == null ? '' : sanitize(lastPlan.text);
    return text.isEmpty ? neutralDefault : text;
  }

  /// Trim, fold every run of whitespace (including newlines) to one space and
  /// cut at [maxLength].
  static String sanitize(String raw) {
    final folded = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    return folded.length <= maxLength
        ? folded
        : folded.substring(0, maxLength).trimRight();
  }
}
