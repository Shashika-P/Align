/// Spaced retrieval over the person's own sentences.
///
/// ## The thing the app was throwing away
///
/// Since v3.0 Align has ended every block by asking for one thing the person
/// can say now that they could not an hour ago. That sentence goes to the
/// Ledger, the widget and the cue — and is then never asked about again.
///
/// It is the most valuable object in the product. It is in their words, about
/// their material, and it is already known to have been retrievable once. What
/// the literature says to do with such a thing is unambiguous:
///
/// * **Karpicke & Roediger (2008).** Retrieval is what produces retention;
///   restudy of the same material is close to inert by comparison. Dropping an
///   item from further *retrieval* after one success is the specific mistake
///   their conditions were built to expose.
/// * **Cepeda et al. (2006).** 254 studies, 317 experiments, roughly 14,000
///   participants: spacing beats massing, and the benefit grows with the gap up
///   to an optimum. Their 2008 follow-up put that optimum at roughly 10–20% of
///   the interval you want to still remember it over — which is why the gaps
///   here expand rather than repeat.
/// * **Rawson & Dunlosky — successive relearning.** Retrieval to criterion,
///   repeated across sessions rather than within one. It is the largest applied
///   effect in this literature: real courses, real exams, durable gains. It is
///   also, structurally, exactly what a study app that sees somebody three
///   times a week is positioned to do and nothing else is.
///
/// ## What this deliberately is not
///
/// **There is no debt.** Nothing accumulates, nothing is ever "overdue", and
/// no screen anywhere says how many items are waiting. This is the single most
/// important rule in the file and it is not a performance concern — it is the
/// documented failure mode of every spaced-repetition product ever shipped. A
/// backlog of four hundred cards is a monument to having stopped, and the
/// audience in `docs/PRE_MORTEM.md` is precisely the audience that quits on
/// seeing one.
///
/// So [ReviewSchedule.due] returns **at most a handful, most-overdue first**,
/// and everything else silently waits. An item nobody sees this week is not a
/// failure; it is an item with a longer gap than we planned, which is the
/// direction the evidence says errs safely anyway.
///
/// **There is no grade.** One tap, two answers, and neither is scored. "Gone"
/// is the more useful of the two, because it produces the best first move
/// there is.
enum ReviewPace {
  /// Nothing is ever asked. INV-5 applied to a feature rather than a screen.
  off,

  /// Long gaps, one item at a time. For somebody who wants the door and not
  /// much else.
  light,

  /// The default.
  steady,

  /// Short gaps, up to three. For a taught course with an exam at the end of
  /// it, which is when successive relearning earns the most.
  thorough;

  /// First gap after an item is retrieved for the first time, in days.
  double get baseDays => switch (this) {
        ReviewPace.off => 0,
        ReviewPace.light => 4,
        ReviewPace.steady => 2,
        ReviewPace.thorough => 1,
      };

  /// How much each successful retrieval multiplies the gap.
  ///
  /// Expanding rather than equal, but held modest on purpose. Karpicke &
  /// Roediger (2007) found equal intervals matching or beating expanding ones
  /// in several conditions, so the honest position is that *whether* it is
  /// spaced matters far more than the shape of the expansion. These ratios are
  /// chosen to reach a sensible ceiling in a handful of retrievals, not because
  /// a curve was fitted to anything.
  double get ratio => switch (this) {
        ReviewPace.off => 1,
        ReviewPace.light => 2.4,
        ReviewPace.steady => 2.0,
        ReviewPace.thorough => 1.7,
      };

  /// The longest gap. Past this the item is left alone for good.
  int get capDays => switch (this) {
        ReviewPace.off => 0,
        ReviewPace.light => 90,
        ReviewPace.steady => 60,
        ReviewPace.thorough => 45,
      };

  /// How many can surface in one session. This is the anti-debt valve.
  int get maxPerSession => switch (this) {
        ReviewPace.off => 0,
        ReviewPace.light => 1,
        ReviewPace.steady => 2,
        ReviewPace.thorough => 3,
      };

  bool get isOn => this != ReviewPace.off;

  static ReviewPace fromName(String? name) => ReviewPace.values.firstWhere(
        (p) => p.name == name,
        orElse: () => ReviewPace.steady,
      );
}

/// The arithmetic, with no storage and no clock of its own, so every rule below
/// is testable without a device.
class ReviewSchedule {
  const ReviewSchedule(this.pace);

  final ReviewPace pace;

  static const int _dayMs = 86400000;

  /// The gap after [successes] consecutive retrievals, in milliseconds.
  ///
  /// `successes` is 1 immediately after the sentence was first written down —
  /// writing it *was* a retrieval, and a successful one, which is why nothing
  /// here starts at zero.
  int gapMsAfter(int successes) {
    if (!pace.isOn) return 0;
    final n = successes < 1 ? 1 : successes;
    var days = pace.baseDays;
    for (var i = 1; i < n; i++) {
      days *= pace.ratio;
      if (days >= pace.capDays) return pace.capDays * _dayMs;
    }
    return (days * _dayMs).round();
  }

  /// When an item should next be asked about, given how it went.
  ///
  /// A miss does not reset to zero and it does not punish. It drops back one
  /// step, which is the relearning half of successive relearning: the item
  /// returns soon, is retrieved again, and climbs from there.
  int nextDueMs({
    required int nowMs,
    required int successes,
    required bool remembered,
  }) {
    final next = remembered ? successes + 1 : (successes > 1 ? successes - 1 : 1);
    return nowMs + gapMsAfter(next);
  }

  /// The successes count after an answer, clamped so it cannot run away.
  int nextSuccesses({required int successes, required bool remembered}) {
    if (remembered) return (successes + 1).clamp(1, 12);
    return (successes - 1).clamp(1, 12);
  }

  /// Past the cap, an item has been retrieved often enough and over long enough
  /// that continuing to ask is the app serving itself.
  bool isRetired(int successes) =>
      !pace.isOn || gapMsAfter(successes) >= pace.capDays * _dayMs;
}
