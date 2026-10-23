import '../../core/copy.dart';
import '../../domain/ladder.dart';
import '../../domain/ledger_entry.dart';

/// The wording of one re-ask (FR-CLS-05, FR-LED-04). Pure functions of one
/// entry, so the cases can be tested without a widget tree.
class ReAskPrompt {
  const ReAskPrompt._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// The day the sentence was written, like "3 Oct". The entry's own date.
  static String date(int createdAtMs) {
    final d = DateTime.fromMillisecondsSinceEpoch(createdAtMs);
    return '${d.day} ${_months[d.month - 1]}';
  }

  /// "On 3 Oct you planned: ..." when a plan of the person's own was saved with
  /// the entry; the date alone when the saved plan is the neutral default or
  /// there is none (entries migrated from v3).
  static String prompt(LedgerEntry e) {
    final plan = e.planSnapshot.trim();
    final own = plan.isNotEmpty && plan != Copy.planNeutralDefault.text;
    final template =
        own ? Copy.reaskPromptPlan.text : Copy.reaskPromptDate.text;
    return template
        .replaceFirst('{date}', date(e.createdAtMs))
        .replaceFirst('{plan}', plan);
  }

  /// The question: the shorter form straight after a reset, the usual one
  /// otherwise.
  static String ask(LedgerEntry e) =>
      e.easierNext ? Copy.reaskAskShort.text : Copy.reaskAsk.text;

  /// A cue from the person's own words, only straight after a reset and only
  /// when it reveals less than the whole sentence (one word has no such cue).
  static String? cue(LedgerEntry e) {
    if (!e.easierNext) return null;
    final words = Ladder.wordCue(e.text);
    return words == null
        ? null
        : Copy.reaskCue.text.replaceFirst('{cue}', words);
  }
}
