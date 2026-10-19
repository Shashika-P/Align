import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/effects.dart';

/// One sentence you wrote on an earlier day, asked inside the warm-up.
///
/// ## Why it lives here now
///
/// In v5.3 this was a card in the hand-off, stacked between the goal field and
/// the first move — one of ten elements on the screen where somebody is closest
/// to actually starting and least patient with a form.
///
/// It belongs in the warm-up instead, and not merely to unclutter the plan.
/// The warm-up's job is task-set reconfiguration: putting the mind into the
/// shape the next hour needs. **Retrieving your own material is a better
/// activation for studying than a spatial puzzle is** — same purpose, same
/// thirty seconds, and this one is in the domain you are about to work in.
///
/// So on the study track, when an item is due, this *is* the activation phase.
/// The Corsi grid is a general-purpose stand-in for exactly this and it steps
/// aside whenever the real thing is available.
///
/// ## The rules it keeps from v5.3
///
/// Both answers are the same size, weight and colour. The app wants whichever
/// one is true, and *not any more* is the more useful of the two — it produces
/// the best first move there is, which the plan screen then arrives pre-filled
/// with. Nothing is scored, nothing is counted, and no screen anywhere says how
/// many are waiting.
class ReviewView extends StatelessWidget {
  const ReviewView({
    super.key,
    required this.palette,
    required this.text,
    required this.when,
    required this.answered,
    required this.onAnswer,
    this.spanDays,
  });

  final Palette palette;
  final String text;

  /// "3 days ago", already worded.
  final String when;

  /// Null until they answer; then it stays, because asking twice about the same
  /// sentence inside one warm-up would be a quiz.
  final bool? answered;

  final void Function(bool remembered) onAnswer;

  /// Days between writing this sentence and today. Shown only on a *held*
  /// answer, and it is the whole feature: the concrete learning benefit,
  /// stated as a fact about the person rather than a claim about the app.
  final int? spanDays;

  /// One sentence. No count, no total, no comparison — the span and nothing
  /// else, and only when there is a real span to state.
  String _held() {
    final days = spanDays ?? 0;
    return days < 1
        ? S.reviewSpanFirst
        : S.fill(S.reviewSpan, {'days': '$days'});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final done = answered;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.reviewTitle, style: t.displaySmall),
          const SizedBox(height: 6),
          Text(
            S.fill(S.reviewWhy, {'when': when}),
            style: t.bodyMedium?.copyWith(color: palette.textDim),
          ),
          const SizedBox(height: 28),
          Text('“$text”', style: t.titleLarge),
          const SizedBox(height: 32),
          if (done == null)
            Row(
              children: [
                Expanded(
                  child: _Answer(
                    label: S.reviewYes,
                    palette: palette,
                    onTap: () => onAnswer(true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Answer(
                    label: S.reviewNo,
                    palette: palette,
                    onTap: () => onAnswer(false),
                  ),
                ),
              ],
            )
          else
            Text(
              done ? _held() : S.reviewGoneWhy,
              style: t.bodyLarge?.copyWith(color: palette.accent),
            ),
        ],
      ),
    );
  }
}

/// Both answers are the same weight. A styled primary and a quiet secondary
/// would be the app telling somebody which answer it wants.
class _Answer extends StatelessWidget {
  const _Answer({
    required this.label,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final Palette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
    scale: 0.03,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.chip),
        border: Border.all(color: palette.stroke),
      ),
      child: Center(
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
