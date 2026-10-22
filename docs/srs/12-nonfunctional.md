# 12 - Non-functional requirements (NFR-)

Format and legend: see `00-index.md`.

## Usability proxies (N-series) and the release gate

**Common acceptance for NFR-N01..N13.** The metric shall be no worse than the WP0 baseline (`docs/UX_BASELINE.md`). Where v7 has no baseline for a metric (the re-ask part of N-13, N-04), the baseline is the first moderated measurement after the feature ships, and the gate applies from the next release. Each metric also has a provisional internal target, labelled "not evidence-based, set by the owner after the first moderated round" (OD-06). No number in this section is evidence-based. Metrics are measured in moderated sessions with a facilitator, not by analytics (CON-01). Each age band is compared only with its own earlier round (UX-013).

### NFR-N01 [M] Time from app open to the start of the locked block
- **Shall:** The time from app open to the start of the locked block shall be measured and shall be no worse than baseline.
- **Rationale:** The first user's complaint was time.
- **Source:** N-01, CR-022, UX-001 (no evidence for a number).
- **Acceptance:** Common acceptance. WP0 records a scripted lower bound (flow-walk with a `FakeClock`); the moderated stopwatch figure is the gate.
- **Verification:** moderated user test; flow-walk test (lower bound).
- **INV check:** none.

### NFR-N02 [M] Required taps and decisions before study
- **Shall:** The count of required taps and decisions before the locked block shall be no worse than baseline.
- **Rationale:** Count before redesigning; setup friction drives abandonment.
- **Source:** N-02, MG-005, UX-001.
- **Acceptance:** Common acceptance; counted by the flow-walk on the first-session and repeat-session paths.
- **Verification:** flow-walk test (automated, every release).
- **INV check:** CON-11.

### NFR-N03 [M] Abandon or ask for help before the block
- **Shall:** The share of testers who abandon or ask for help before the block starts shall be no worse than baseline.
- **Rationale:** Direct measure of setup friction.
- **Source:** N-03, CR-001, CR-004.
- **Acceptance:** Common acceptance.
- **Verification:** moderated user test.
- **INV check:** none.

### NFR-N04 [S] Picker completion and noticed band differences
- **Shall:** If the picker is enabled (OD-04), picker completion and whether testers notice any difference between bands shall be measured.
- **Rationale:** Decides the picker's removal (FR-AGE-05).
- **Source:** N-04, CR-013, OQ-015.
- **Acceptance:** Common acceptance, with the first measurement as baseline.
- **Verification:** moderated user test.
- **INV check:** CON-11.

### NFR-N05 [M] Miss-tap and re-tap counts per target
- **Shall:** Miss-tap and re-tap counts per target shall be no worse than baseline, per band.
- **Rationale:** Children missed 46% of touches vs 32% for adults on small phones (n = 8 and 6, ages 7-11); no age-banded size exists.
- **Source:** N-05, CR-019, UX-009 (grade C).
- **Acceptance:** Common acceptance; the automated proxy is the target-size check in NFR-ACC-01 and NFR-ACC-05.
- **Verification:** moderated user test; widget test (target size).
- **INV check:** none.

### NFR-N06 [S] Perceived vs actual duration of each wait
- **Shall:** The gap between perceived and actual duration of each wait shall be no worse than baseline.
- **Rationale:** Waits with progress or activity were estimated shorter than text-only waits in one study.
- **Source:** N-06, CR-017, ES-16 (one study).
- **Acceptance:** Common acceptance.
- **Verification:** moderated user test.
- **INV check:** none.

### NFR-N07 [M] Paraphrase of instructions after one reading
- **Shall:** The share of testers who can paraphrase each instruction after one reading shall be no worse than baseline.
- **Rationale:** No evidence for a reading-level number, so understanding is tested directly.
- **Source:** N-07, CR-016.
- **Acceptance:** Common acceptance.
- **Verification:** moderated user test.
- **INV check:** INV-4.

### NFR-N08 [M] Completion time and errors for a one-sentence entry
- **Shall:** Completion time and errors for entering one sentence (plan edit, closing sentence) shall be no worse than baseline.
- **Rationale:** Typed answers are the core interaction; adult mobile typing is 36.2 wpm with 2.3% uncorrected errors (no child data).
- **Source:** N-08, UX-015 (adult), OQ-011.
- **Acceptance:** Common acceptance.
- **Verification:** moderated user test.
- **INV check:** none.

### NFR-N09 [M] Task completion, time on task, errors, abandons, exits, problem list
- **Shall:** Per round the facilitator shall record task completion, time on task, errors, abandons, exits, and a problem list with how many testers hit each problem. Rounds shall be iterative, not a single fixed round of five.
- **Rationale:** A single five-user round can miss almost half of the problems (mean 85%, minimum about 55%).
- **Source:** N-09, ES-20 (relayed, secondary), UX-014.
- **Acceptance:** Common acceptance; the problem list is stored in `docs/`.
- **Verification:** moderated user test.
- **INV check:** none.

### NFR-N10 [S] SUS with 95% confidence interval
- **Shall:** Each round shall report SUS with its 95% confidence interval, with the adult reference of at least 68 shown as a reference and not a child threshold. Each band shall be compared only with its own earlier round.
- **Rationale:** The 68 figure is an adult industry mean; a child usability scale failed scalar invariance across ages, so cross-age mean comparison is unsafe.
- **Source:** N-10, ES-17 (verified), UX-012, UX-013.
- **Acceptance:** Common acceptance (the interval, not only the mean, is compared).
- **Verification:** moderated user test.
- **INV check:** none.

### NFR-N11 [M] Contrast
- **Shall:** Text contrast shall be at least 4.5:1 for normal text and 3:1 for large text (18 pt, or 14 pt bold), on every screen and on every sampled frame of any animated background.
- **Rationale:** WCAG-derived margin; the ratio has a stated basis in contrast sensitivity.
- **Source:** N-11, CR-019, UX-011 (grade D with stated basis), FR-VIS-02, FR-VIS-04.
- **Acceptance:** The contrast test passes over the theme tokens and rendered screens (including the vignette and aurora if kept).
- **Verification:** widget test (automated, every release).
- **INV check:** INV-4.

### NFR-N12 [M] Largest font scale, screen reader, reduced motion
- **Shall:** A session shall be completable at the largest OS font scale and with a screen reader, with reduced motion respected.
- **Rationale:** No evidence for a number; qualitative accessibility.
- **Source:** N-12, CR-021, EV-091.
- **Acceptance:** The widget tests run the core flow at the largest text scale with no overflow, and with semantics enabled; a TalkBack tester completes a session unaided.
- **Verification:** widget test (automated parts, every release); moderated user test (TalkBack).
- **INV check:** INV-5.
- **Would change our mind:** If a TalkBack or large-font tester cannot finish a session unaided (CR-021).

### NFR-N13 [M] Typed closing answers and re-ask time
- **Shall:** For the closing sentence and each re-ask attempt, the facilitator shall record completion time, abandon rate, and the share of testers who skip or choose "nothing comes to mind". They shall also record the number of taps from the first re-ask prompt to the new-sentence step, with and without "skip these". A few words shall count as a complete answer. Short answers shall never be counted as incomplete, and the metric shall not rank answers by length or quality.
- **Rationale:** Written recall is the one required effort after the work; the burden of typing is unstudied below adulthood. This metric is new (it is not in the dossier N-series).
- **Source:** CR-006, CR-007, OQ-011, OQ-012, OQ-014; DP.
- **Acceptance:** Common acceptance, with the first measurement as baseline.
- **Verification:** moderated user test.
- **INV check:** INV-4.
- **Would change our mind:** If typing blocks completion, or testers answer well in thought and later recall equally well (CR-006).

### NFR-REL-01 [M] Release gate
- **Shall:** No release shall ship if any N-series metric is worse than the WP0 baseline. Class A metrics (NFR-N02, NFR-N11, the automated parts of NFR-N12, the target-size check, the screen count and the string count) shall be checked by tests on every release. Class B metrics (NFR-N01, N03, N04, N05, N06, N07, N08, N09, N10, N13) shall be checked in each moderated round. A release that changes a flow affected by a Class B metric shall be preceded by a round, or by a written owner waiver recorded in `CHANGELOG.md` naming the metric, the reason and the date.
- **Rationale:** The gate must be decidable without invented numbers. Not every metric can be tested automatically: time, abandonment, SUS and paraphrase need people. This corrects the Checkpoint 2 note that listed N-05 as automated; its automated proxy is the target-size check.
- **Source:** CR-022, UX-001, UX-014, ES-20; owner ruling (Checkpoint 2 accepted split gate).
- **Acceptance:** The release checklist (RC-07) lists Class A results and either the Class B round or the waiver. A release with a worse metric and no waiver is blocked.
- **Verification:** inspection (release checklist); unit test (Class A).
- **INV check:** none.

## Accessibility

### NFR-ACC-01 [M] Touch-target floor of 24 logical px
- **Shall:** Every interactive control shall have a touch target of at least 24 logical px (WCAG 2.5.8 minimum, with its spacing exception).
- **Rationale:** The floor is a standard, not research; no child-specific number exists.
- **Source:** CR-019, UX-010 (grade D).
- **Acceptance:** A widget test measures every control on every screen and finds none below 24 logical px (or none that fails the spacing exception).
- **Verification:** widget test.
- **INV check:** none.

### NFR-ACC-02 [M] Screen-reader labels and focus order
- **Shall:** Every control shall have a screen-reader label, a logical focus order and a visible focus indicator. App-authored labels shall pass copy-lint.
- **Rationale:** Accessibility; labels are strings and can carry banned words.
- **Source:** CR-021, N-12.
- **Acceptance:** The semantics test finds a label on every control and a focus order matching reading order.
- **Verification:** widget test; moderated user test (TalkBack).
- **INV check:** INV-4.

### NFR-ACC-03 [M] Reduced motion
- **Shall:** When the OS requests reduced motion, the app shall show no non-essential motion, including the aurora and any breathing animation beyond what the breathing offer needs (which shall use a static or text alternative).
- **Rationale:** Non-essential motion can trigger vestibular reactions; no prevalence figure.
- **Source:** CR-021, EV-091.
- **Acceptance:** With reduced motion on, widget tests find no running animation controller outside the listed exceptions.
- **Verification:** widget test.
- **INV check:** none.

### NFR-ACC-04 [M] Nothing relies on sound or haptics alone
- **Shall:** Every cue given by sound or haptics shall also be visible.
- **Rationale:** With both off, silence plus stillness reads as a frozen app; the fallback is an inference (no evidence on haptic-off users).
- **Source:** CR-020, CON-17, OQ-016.
- **Acceptance:** For each cue event the fake ports and the widget tree show a visual change.
- **Verification:** unit test; widget test; moderated user test (OQ-016).
- **INV check:** INV-5.

### NFR-ACC-05 [S] 48 dp is the default target size
- **Shall:** Interactive controls on the main path should default to at least 48 dp.
- **Rationale:** 48 dp is a platform convention (Google), not evidence; it is the Should default above the 24 px Must floor.
- **Source:** CR-019, UX-010 (convention, not verified).
- **Acceptance:** The widget test reports controls below 48 dp on the main path; each exception is listed with a reason.
- **Verification:** widget test; inspection.
- **INV check:** none.

## Performance

### NFR-PRF-01 [M] Cold start and transitions no worse than baseline
- **Shall:** Cold start time and screen transition time shall be no worse than the WP0 baseline.
- **Rationale:** No evidence for a number; waits matter (ES-16).
- **Source:** CR-017; DP.
- **Acceptance:** WP0 records the figures in `docs/UX_BASELINE.md`; later builds are compared on the same device class.
- **Verification:** inspection (measured); unit test where scriptable.
- **INV check:** none.

### NFR-PRF-02 [M] Timing is deterministic under test
- **Shall:** All timing shall go through the injectable `Clock`, so every timed behaviour is testable with `FakeClock`.
- **Rationale:** Deterministic tests for the card, block, pause and ladder.
- **Source:** CON-16.
- **Acceptance:** No `DateTime.now()` or `Timer` outside the clock port and its fake.
- **Verification:** inspection; unit test.
- **INV check:** none.

## Privacy

### NFR-PRV-01 [M] Nothing leaves the device except by the person's own share action
- **Shall:** No data shall leave the device except through the share sheet started by the person (FR-EXP-01).
- **Rationale:** Project rule; the Play Data safety form answers "none".
- **Source:** CON-01, LG-003.
- **Acceptance:** CON-01 acceptance holds; the only outbound path is the OS share intent.
- **Verification:** unit test (NFR-TST-09); inspection.
- **INV check:** none.

### NFR-PRV-02 [M] Age band only
- **Shall:** The app shall store an age band only, never a birthdate, and only when the picker is enabled.
- **Rationale:** Data minimisation.
- **Source:** CR-014, LG-003.
- **Acceptance:** No storage key holds a date of birth or an age in years.
- **Verification:** unit test.
- **INV check:** none.

### NFR-PRV-03 [S] Android backup setting is decided and documented
- **Shall:** The Android backup setting (`allowBackup`) shall be decided by the owner and documented, with the Play Data safety answer consistent with it.
- **Rationale:** Cloud backup would copy the Ledger off the device to the person's Google account; this is an owner decision (OD-08).
- **Source:** OD-08, CR-015.
- **Acceptance:** The manifest value matches the documented decision and the Data safety answers.
- **Verification:** inspection.
- **INV check:** none.

## Maintainability

### NFR-MNT-01 [M] Definition of done
- **Shall:** Each work package shall finish with `flutter analyze`, `flutter test` and `tool/check_dart.py` clean.
- **Rationale:** Finish what you ship; compile and test.
- **Source:** project instructions; CL-08.
- **Acceptance:** All three commands exit clean at each work package.
- **Verification:** inspection (command output).
- **INV check:** none.

### NFR-MNT-02 [M] Subtraction rule
- **Shall:** Each release shall name what it removed in `CHANGELOG.md`.
- **Rationale:** Ten versions of pure addition is how the app became a corridor.
- **Source:** project instructions; ARC-05.
- **Acceptance:** The release checklist (RC-07) has a "removed in this release" entry, which may say "nothing" only with a reason.
- **Verification:** inspection.
- **INV check:** none.

### NFR-MNT-03 [S] Reasoning is written down
- **Shall:** Decisions shall be recorded in `docs/` and comments shall explain why, not what.
- **Rationale:** A decision should outlast the memory of making it.
- **Source:** project instructions.
- **Acceptance:** Each OD and each flagged requirement has a matching note in `docs/` or a code comment.
- **Verification:** inspection.
- **INV check:** none.

## Internationalisation readiness

### NFR-I18N-01 [M] Strings are externalised
- **Shall:** No user-visible string shall be hard-coded or concatenated in a widget (FR-CPY-02).
- **Rationale:** Copy-lint and future translation.
- **Source:** CR-023.
- **Acceptance:** The string scan finds none outside `strings` and `protocols.json`.
- **Verification:** unit test; inspection.
- **INV check:** INV-4.

### NFR-I18N-02 [S] Layouts tolerate longer strings and other scripts
- **Shall:** Layouts shall tolerate strings up to roughly twice the English length and scripts with taller line height, at the largest font scale.
- **Rationale:** Design principle; no research on Sinhala or Tamil.
- **Source:** DP; NFR-N12.
- **Acceptance:** Widget tests with a long pseudo-locale show no overflow on the core flow.
- **Verification:** widget test.
- **INV check:** none.

### NFR-I18N-03 [W] Sinhala and Tamil
- **Shall:** Sinhala and Tamil support shall be an open question, not a v1 requirement.
- **Rationale:** Not researched.
- **Source:** OQ-018.
- **Acceptance:** Listed in `00-index.md` as an open question.
- **Verification:** inspection.
- **INV check:** none.

## Copy and invariant enforcement

### NFR-CPY-01 [M] Copy-lint over every user-facing text
- **Shall:** A copy-lint test shall check every app string, notification text, accessibility label, export text, `protocols.json` text, `STORE_LISTING.md` and `README.md` against the Permitted statements list (PS-01..PS-09) and the banned-word list, and shall fail on any exclamation mark, effect-size pattern, citation pattern or PS-10-style statement.
- **Rationale:** Enforces INV-4, INV-7, CON-12 and CON-14 by test. `copy_test.dart` is the base.
- **Source:** CR-023, PS list, CON-06, CON-09, CON-12, CON-14.
- **Acceptance:** The test passes on the repo and fails on a seeded banned string in each file class.
- **Verification:** copy-lint test.
- **INV check:** INV-4, INV-7.

### NFR-CPY-02 [M] Prohibited-topic lint
- **Shall:** The copy-lint shall also reject statements on prohibited topics: physiology (HRV, vagal tone, nervous system, "breaths per minute optimal"), chemistry (dopamine, BDNF, cortisol, acetylcholine), phone-presence or "brain drain", exercise, sleep or caffeine prescriptions, "attention span" tied to age, "scientifically proven", memory consolidation, focus or calm for exams, and comparison with other students.
- **Rationale:** Enforces RMV-01, 02, 05, 06 and 14.
- **Source:** RM-01, RM-02, RM-05, RM-06, RM-14, RJC-01..RJC-04.
- **Acceptance:** The test fails on each seeded prohibited phrase and passes on the repo.
- **Verification:** copy-lint test.
- **INV check:** INV-7.

## Enforcing tests

### NFR-TST-01 [M] INV-1 test
- **Shall:** A test shall show opening-phase [OD-01] steps have no pause control and each has a skip, interruption returns to the plan step (FR-OPN-03), and the block can be paused and resumed with no loss.
- **Rationale:** Enforces CON-03.
- **Source:** CON-03, FR-OPN-03, FR-OPN-04, FR-BLK-03.
- **Acceptance:** The tests exist and pass.
- **Verification:** widget test; unit test.
- **INV check:** INV-1.

### NFR-TST-02 [M] INV-2 test (re-ask ladder)
- **Shall:** A test shall show a rung rises only after "I remembered it" for every outcome sequence, and unmarked or skipped items hold their rung.
- **Rationale:** Enforces CON-04 and FR-LED-03; `staircase_test.dart` is removed.
- **Source:** CON-04, FR-LED-03, OD-12.
- **Acceptance:** The test exists and passes.
- **Verification:** unit test.
- **INV check:** INV-2.

### NFR-TST-03 [M] INV-3 test (session ends easiest)
- **Shall:** A property test shall show the rung sequence of the closing step is non-increasing and ends at the new-sentence step.
- **Rationale:** Enforces CON-05 and FR-CLS-06.
- **Source:** CON-05, FR-CLS-06.
- **Acceptance:** The test exists and passes.
- **Verification:** unit test.
- **INV check:** INV-3.

### NFR-TST-04 [M] INV-4 test
- **Shall:** The copy-lint and a theme test shall show no banned word, no exclamation mark and no red token.
- **Rationale:** Enforces CON-06.
- **Source:** CON-06, NFR-CPY-01.
- **Acceptance:** The tests exist and pass.
- **Verification:** copy-lint test; unit test.
- **INV check:** INV-4.

### NFR-TST-05 [M] INV-5 test
- **Shall:** The flow-walk shall find a working exit control on every route and every state of the block.
- **Rationale:** Enforces CON-07.
- **Source:** CON-07, ARC-06.
- **Acceptance:** The test exists and passes.
- **Verification:** flow-walk test.
- **INV check:** INV-5.

### NFR-TST-06 [M] INV-6 and never-aggregate test
- **Shall:** A schema test and a string scan shall show no persisted or displayed aggregate (CON-13) and no comparison.
- **Rationale:** Enforces CON-08 and CON-13.
- **Source:** CON-08, CON-13, FR-LED-09.
- **Acceptance:** The aggregate denylist test passes over all persisted JSON; the string scan passes.
- **Verification:** unit test; copy-lint test.
- **INV check:** INV-6.

### NFR-TST-07 [M] INV-7 test
- **Shall:** The copy-lint shall find no performance-claim word in any user-facing text.
- **Rationale:** Enforces CON-09.
- **Source:** CON-09, NFR-CPY-01.
- **Acceptance:** The test exists and passes.
- **Verification:** copy-lint test.
- **INV check:** INV-7.

### NFR-TST-08 [M] Interaction-ceiling test
- **Shall:** A flow-walk test shall count required interactions (non-skippable, non-prefilled inputs) on every path (first session, repeat, due re-asks, interrupted, paused, shortcut) and fail if any path has more than two. The walk shall include the re-ask path and the "skip these" path, and shall check that one tap on "skip these" reaches the new-sentence step.
- **Rationale:** Enforces CON-11 ("a third fails the build").
- **Source:** CON-11, ARC-06.
- **Acceptance:** The test passes on the repo and fails when a third required input is seeded.
- **Verification:** flow-walk test.
- **INV check:** CON-11.

### NFR-TST-09 [M] Permission-allowlist test
- **Shall:** A test shall compare the merged manifest permissions with the allowlist (EI-06) and fail on any addition, including INTERNET and any permission used to block other apps.
- **Rationale:** Enforces CON-01 and CON-02.
- **Source:** CON-01, CON-02, EI-06.
- **Acceptance:** The test passes on the repo and fails when INTERNET is seeded.
- **Verification:** unit test.
- **INV check:** none.

### NFR-TST-10 [M] No-streak construct test
- **Shall:** A static test shall find no denylisted identifier (`streak`, `xp`, `coin`, `league`, `badge`, `leaderboard`) in `lib/` and no such string in copy.
- **Rationale:** Enforces CON-10.
- **Source:** CON-10, RJ-005.
- **Acceptance:** The test passes on the repo and fails on a seeded identifier.
- **Verification:** unit test; copy-lint test.
- **INV check:** INV-4, INV-6.

### NFR-TST-11 [M] Reachability test
- **Shall:** The flow-walk shall reach every shipped screen from Start: the reminder setting, `ledger_screen`, a delete control, data deletion, the Why screen, the export preview and the cue offer, within a number of taps listed in the test.
- **Rationale:** A screen that cannot be reached does not exist for the person. FR-LED-07 depends on the Settings link (FR-SET-01).
- **Source:** FR-SET-01, FR-LED-07, FR-EXP-02, FR-CUE-01.
- **Acceptance:** The test passes with these reached within two taps of Start (a delete control within three); it fails when the Ledger link is removed.
- **Verification:** flow-walk test.
- **INV check:** INV-5.
