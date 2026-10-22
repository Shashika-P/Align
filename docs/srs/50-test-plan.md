# 50 - Test plan

Status: proposed, 2026-10-22. Covers moderated rounds, the N-series recording template, SUS, the "would change our mind" tests, the 13-18 diary study (OQ-002), the owner's two-week self-use protocol and the baseline rules for new metrics. Requirements: `12-nonfunctional.md` (N-series, REL-01), `11-functional.md`. Work packages: `40-build-plan.md`.

## A. Ground rules

1. **No analytics, ever (CON-01).** Every measurement here is taken by a person with a stopwatch and a form. Nothing is logged by the app.
2. **Facilitator, not helper.** The facilitator reads the script, does not explain the screen, and writes down every question the tester asks (a question is data).
3. **Think-aloud is optional.** Time metrics (N01, N06, N08, N13) are taken in a run without think-aloud; a separate run may use it.
4. **Bands matter only if the picker flag is on.** Then each band is compared only with its own earlier round (UX-013) and SUS and time figures are never pooled across bands. With the flag off, figures are for the round as a whole, with individual values shown.
5. **No number here is evidence-based.** Sample sizes and provisional targets are conventions set by the owner (OD-06). They are labelled that way in every report.
6. **Report, do not grade the tester.** Reports say what the app did; they never say a tester failed.
7. **A problem list beats a score.** For every round the main product is the ranked list of observed problems (N09), each with the screen, the quote or action, and the count of testers.

## B. Rounds

| Round | When | Build | Covers | Gate use |
|---|---|---|---|---|
| R0 | during WP0 | v7 as committed | Baseline for N01-N10, N13 (typing part) on the current app, if the owner supplies testers; otherwise only the scripted lower bounds | Sets the WP0 baseline (`docs/UX_BASELINE.md`) |
| R1 | after WP2 | tagged `srs-wp2` | First-session and repeat-session flows (SC-01, SC-02): N01, N02, N03, N07, N08, plus the re-entry card question (OQ-019) | First comparison with the WP0 baseline |
| R2 | after WP4 and WP5 | tagged `srs-wp5` | Re-asks and the Ledger screen (SC-03): N13 re-ask part, OQ-014, OQ-023, task 4 reachability | First measurement of new metrics (part J) |
| R3 | at WP10 | release candidate | Full script, all Class B metrics | Release gate (NFR-REL-01) |
| R4+ | each later release | candidate | Same script; changed areas in full | Class B for changed areas; waiver in CHANGELOG if skipped |

Class A metrics (N02, N11, automated parts of N12, target-size check, screen count, string count) run automatically every release and need no round.

**Participants per round (convention, not evidence):** about 5 overall, mixed ages 13-25, with at least 2 under 18 (guardian consent) and at least 1 who uses TalkBack or the largest system font scale. Figures are reported for the round as a whole, with the individual values shown. **Per-band comparisons are made only if the age-picker flag is on** (then each band is compared only with its own earlier round, UX-013); with the flag off there are no bands in the product and none in the analysis. With about 5 testers the intervals are wide; reports say so.

**Recruiting and consent.** Under-18s need written guardian consent and the tester's own assent; the guardian may sit in but does not help. Testers are told that the app collects nothing, that notes are kept without names (tester IDs only), that they can stop at any time, and that stopping is not a result. Consent forms are kept apart from notes. No screen recording unless consented separately; default is none. Tasks 3 and 4 need a prior session: R1 uses a second visit or a prepared device state; R2 uses a prepared device state with due re-asks. Testers use a provided phone or their own with the build installed fresh.

## C. Session script (about 40 minutes)

1. **Welcome (3 min).** Read: "This is a study helper. I am testing the app, not you. I will not explain screens; if you are unsure, say what you expected. You can stop any time." Collect tester ID, band, TalkBack or font-scale use, how they usually start studying (one question, not scored).
2. **Task 1 - first session (about 15 min incl. a short real block).** Prompt: "You are about to study for something you have on this week. Open the app and get started." Facilitator starts the stopwatch when the tester touches the icon. Block length: the shortest the app allows, set on a prepared device; the tester is told it is a trial. Records N01, N02 (counted by observer; compared with the automated count), N03, N05, N06, N07, N08, N09.
3. **Task 2 - interrupt and return (3 min).** At a set moment, the facilitator sends a notification or call. Observe the return path (N09).
4. **Task 3 - second session (about 8 min), run on the next day or after a gap when possible.** Observe the pre-filled plan and the re-entry card (OQ-019), then the closing with at least one due re-ask prepared on the device (N13, OQ-014). Offer nothing; observe use of "skip these".
5. **Task 4 - find your sentences (2 min).** "Show me the sentences you wrote." (reachability, NFR-TST-11; N09.)
6. **Paraphrase probes (3 min).** After task 1, ask without looking: "What did that first screen want from you?", "What was the app doing while you waited?", "What does the app do to other apps?" Record the words used (N07, FR-BLK-02 statement).
7. **SUS (3 min).** Part E.
8. **Interview (5 min).** Open questions per part F; always include: "Was there anything you wanted to leave out?" and "Was there a moment you did not know what was happening?"
9. **Close.** Thank, explain nothing was recorded by the app, answer questions.

Variants: the TalkBack script reads the same tasks aloud; time figures for TalkBack and large-font testers are listed separately and flagged, not mixed into medians.

## D. N-series recording template (hand-logged)

One sheet per tester per task, filled by the facilitator. Times in seconds, taken by stopwatch; counts by tally.

| Field | Meaning |
|---|---|
| Round, build tag, date | e.g. R1, srs-wp4 |
| Tester ID, age (under 18 or not), band (only if picker on), accessibility mode | T (TalkBack), L (large font) |
| N01 | seconds from icon touch to the first moment the block timer runs |
| N02 | required taps and decisions observed (compare with the flow-walk figure) |
| N03 | abandoned (A) or asked the facilitator for help (H) before the block: count and the screen |
| N04 | if picker on: completed (Y/N); did the tester notice band differences when asked (Y/N/unsure) |
| N05 | miss-taps and re-taps by target (name the target) |
| N06 | for each wait: tester's guess of duration vs actual; one line each |
| N07 | tester's own words for what the screen asked, written verbatim |
| N08 | seconds to enter one sentence; errors and corrections |
| N09 | task completion (Y/N/with help), time on task, errors, abandons, exits used, problem list entries |
| N10 | SUS raw answers (part E) |
| N13 | closing sentence: seconds, completed / skipped / "nothing comes to mind"; each re-ask: seconds, typed / skipped, marked / unmarked; taps from first re-ask prompt to new-sentence step, with and without "skip these" |
| Questions asked | every question the tester asked, verbatim |
| Observer notes | what was said or done that the fields do not capture |

**Aggregation per round (for the gate):** medians and ranges (individual values shown) for times, counts with the denominator for rates (for example 2 of 5 skipped), never percentages alone. N11 and N12 come from automated checks plus, for TalkBack and large-font testers, the observed result of task 1.

**N-series comparison rule (NFR-REL-01):** each metric is compared with the WP0 baseline (within band only if the picker is on). **A time regression (a median above the baseline median plus the baseline's own repeat range) is flagged for the owner's judgement; it is not an automatic fail.** The owner records the ruling (accept, fix, or re-measure) in CHANGELOG. Count and Class A regressions (N02, N11, target size, screen and string counts) are automatic fails, because they are deterministic. If the baseline has fewer than 3 observations the comparison is reported as inconclusive. This is a convention, not a statistical test.

## E. SUS with confidence interval (NFR-N10)

- Use the standard 10 items unchanged, 5-point scale, administered right after task 4. Scoring: odd items (response - 1), even items (5 - response), sum x 2.5, giving 0 to 100 per tester.
- Report for the round (per band only if the picker is on): n, mean, standard deviation, and a 95% confidence interval from the t distribution (mean +/- t(0.975, n-1) x SD / sqrt(n)). With n about 5 the interval is wide; the report says so and shows the individual scores.
- Report no benchmark label such as "good" or "above average": INV-6 and the dossier's UX-013 forbid cross-population comparison in the product, and a published norm for adults does not transfer to 13-15 year olds. Compare only with Align's own earlier round (same band if the picker is on).
- SUS is a secondary measure. A rise or fall in SUS without a change in the problem list is not acted on.

## F. "What would change our mind" tests

Each row is taken from the requirement text (so the two cannot drift). The round script must contain an observation or interview probe that can settle each one. Before each round the facilitator ticks each row as "observable this round" or "not covered", and unticked rows are carried to the next round.

| Requirement | What would change our mind |
|---|---|
| FR-ENT-01 | If testers who see no plan screen begin studying just as quickly (CR-001). |
| FR-ENT-02 | If testers miss a subject in re-ask prompts or cannot recognise their own entries from the date and plan text alone, add an optional label on the Ledger screen, never on the path (OQ-023). |
| FR-PLN-01 | If most testers overwrite it or ignore it entirely, or if testers who see no plan screen begin studying just as quickly (CR-001). |
| FR-PLN-02 | If testers find the pre-fill wrong, intrusive or confusing more often than helpful (CR-002). |
| FR-OPN-01 | If the card is experienced as delay (time to first study) or does not change how testers describe starting, remove it (CR-003, OQ-019). |
| FR-OPN-02 | If testers cannot say what a step is or how long remains, or the extra text raises abandonment (CR-004). |
| FR-OPN-05 | Remove if testers who use it call it delay or patronising, or if agitated testers do not use it; keep only if they choose it (CR-005). |
| FR-OPN-06 | If perceived minus actual duration does not differ with and without progress (CR-017). |
| FR-BLK-02 | If testers cannot find the exit within a few seconds (CR-018). |
| FR-BLK-03 | If user tests show pausing is used to avoid the block or confuses testers (OD-02). |
| FR-CLS-01 | If typing blocks completion, or testers answer well in thought and later recall equally well (CR-006, OQ-011, OQ-012). |
| FR-CLS-05 | If marking feels like judging, or testers skip it consistently (CR-007). |
| FR-LED-02 | If testers ask for a count to feel progress, log it and its effect; do not build (CR-008). |
| FR-LED-03 | If testers do not return for re-asks, or re-asks feel like a backlog (CR-009, OQ-014). |
| FR-LED-04 | If testers who get easier questions learn nothing from them or feel patronised (CR-011). |
| FR-LED-05 | If testers feel surprised or neglected without a count (CR-010). |
| FR-AGE-03 | If testers cannot tell any difference between bands, or picker use causes abandonment: remove it (CR-013). |
| FR-CPY-01 | If testers cannot paraphrase instructions after one reading (CR-016). |
| FR-CUE-01 | If testers want different times on different days (CR-012). |
| NFR-N12 | If a TalkBack or large-font tester cannot finish a session unaided (CR-021). |
| NFR-N13 | If typing blocks completion, or testers answer well in thought and later recall equally well (CR-006). |

Dossier items with no requirement carrying a line (for example CR-013, the picker) are tested through OQ-015 in part H.

**Decision rule for the owner.** A single round never removes a feature by itself. A change of mind needs the stated observation in at least two testers of the same band, or in one round plus the diary or self-use record. The owner records the ruling in `00-index.md` (OD list) with the evidence.

## G. 13-18 diary study (OQ-002)

- **Purpose:** learn when students start studying, what delays them, what they do in the first minute, whether a pre-session screen reads as help or delay. It informs CR-003 and CR-013 and the wording of Start. It does not test the app.
- **Who and consent:** 13-18 year olds; written guardian consent plus the young person's assent; participation is voluntary and can end any day without reason. No names in notes. Entries are kept off the app and off any shared drive that is not the owner's.
- **Length and shape:** 10 days of one short entry per day on a day they study, on paper or a notes app: (1) time they meant to start and time they actually started; (2) what happened in between, in their words; (3) the first thing they did when they began; (4) one thing that nearly made them stop; (5) optional free line. Entries that are skipped are skipped; no reminders that guilt (INV-4 applies to the study as well).
- **Before and after:** a 15-minute interview before (how they study now, what apps they use, what they dislike about study apps) and one after (read back their own entries; show the existing Start and Plan screens and ask what they would expect them to do; the question "would you leave anything out?").
- **Optional part B (needs a build from WP2):** the participant uses the app for the same days, with the diary kept the same way. Only then are entries compared. Participation in part B is a separate consent.
- **Analysis:** themes counted by participant, not by mention; quotes kept verbatim; no scoring of the participants; reported by band; limitations stated (small, self-selected, self-reported).
- **Output:** `docs/research/diary_study_1.md` (to be created by the owner; not part of the app).

## H. Open questions mapped to rounds

| OQ | Where tested |
|---|---|
| OQ-001 wanting a warm-up, plan and closing at all | R1 interview; self-use and diary |
| OQ-002 13-18 diary | part G |
| OQ-003 sustainability | outside testing (owner) |
| OQ-004 to OQ-009 legal | counsel, before any under-13 decision and before release (RC items) |
| OQ-010 spot-check of relayed figures | owner, manual, before external use (RC-06) |
| OQ-011 typing short answers | N08 in R1; N13 in R2 and R3 |
| OQ-012 covert vs written recall | small within-person comparison, optional, R2 (two sentences recalled covertly then written; compare self-report only; do not score accuracy against the original in the app) |
| OQ-013 breathing offer use | observation in task 1 and 3 (used, skipped, ignored; who) |
| OQ-014 re-asking feels like a backlog | interviews after 1-2 weeks of use by returning testers (R2 follow-up); self-use |
| OQ-015 picker band differences | N04, only if the picker flag is on |
| OQ-016 cues with sound and haptics off | a task with both off; N06 and N09 |
| OQ-017 9-12 closing form | deferred with under-13 |
| OQ-018 Sinhala and Tamil | not tested in v1; recorded in the release checklist |
| OQ-019 re-entry card and time-to-start | N01 and the paraphrase probe in task 3, with and without the card in a within-tester comparison where possible |
| OQ-021 shortcut skips the plan step | only if WP8 is built |
| OQ-022 GAME_LAYER streak-like mechanics | document audit (WP9), not a user test |
| OQ-023 missing subject label in re-ask prompts | task 3: can the tester recognise their own entry from date and plan text; interview probe |

## I. Owner's two-week self-use protocol

Starts when WP2 is installed fresh (the v3 data stays untouched until WP5; keep a copy of the v3 store). Purpose: find friction a moderated session cannot, over days. It is a diary, not analytics.

1. **Use it for real study** on at least the days you study; do not run extra sessions for the sake of the test.
2. **After each session, write one entry** in a notes file outside the app: date; stopwatch from icon to block start (when practical); plan pre-filled and confirmed, edited or replaced; the re-entry card (helped, ignored, in the way); breathing offer (used or not); what writing the closing sentence was like (easy, effortful, skipped, "nothing comes to mind"); any moment you did not know what the app wanted; any moment you wanted to quit and what you did instead.
3. **Do not fix in the session.** Note and move on. Wishes go in a separate list.
4. **Day 7 and day 14 review (15 minutes each):** read the entries back; list repeated friction (three or more mentions); list what you never used; list anything you would remove. Decide nothing the same day.
5. **Output:** `docs/research/self_use_1.md`, owned by the owner. Treat it as one tester's evidence, not a population: it carries weight for friction and none for effect.
6. The owner knows the intent of every screen, so time-to-start and paraphrase figures from self-use are not used for the gate.

## J. Baseline rules for new metrics

1. A metric with a WP0 baseline is compared with it from R1.
2. A metric with no v7 baseline (the re-ask part of N13, N04, any metric for a feature that did not exist) takes its **first moderated measurement as the baseline**. The release that ships the feature is not gated on it; the next release is.
3. A baseline needs at least 3 observations (in the band, if the picker is on); with fewer it is recorded as provisional and the owner's judgement is recorded in CHANGELOG.
4. A baseline may be replaced only upward in quality (the metric improved) or by an owner decision recorded with the reason, for example a changed task script; changing the script requires re-measuring the old build on the new script.
5. If the script, device or build setup changes between rounds, say so in the report; do not compare across it silently.
6. Provisional internal targets (OD-06) are written after R2, labelled "not evidence-based, set by the owner".
7. Waivers: the owner may waive a Class B metric for a release; the waiver names the metric, the reason and the next round, and is recorded in CHANGELOG.

## K. Reports

- Each round produces `docs/research/round_<n>.md`: build tag, dates, tester table (ID, band, mode), N-series figures with denominators, SUS per band with CI, ranked problem list, answers to the part F rows, the answered OQs, and what the owner decided. No names; no recordings stored without consent.
- Findings that change the SRS are entered in the `00-index.md` change log and the traceability matrix; findings that contradict an invariant stop the release until the owner rules.
