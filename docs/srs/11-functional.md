# 11 - Functional requirements (FR-)

Format and legend: see `00-index.md`. Required interactions are marked **R1** (before the work) and **R2** (after). "Opening phase [OD-01]" is the step between plan and block. Scenario flows are in `15-scenarios.md`; removals in `14-removed-cleanup.md`.

## Entry and plan

### FR-ENT-01 [M] One primary path into a session
- **Shall:** The Start screen shall offer one primary action that leads to the plan step, with no menu or choice before it. It shall not ask for a subject (FR-ENT-02). The required taps and decisions from app launch to the start of the locked block shall be no worse than the WP0 baseline, and this requirement shall add none.
- **Rationale:** Setup friction and overwhelm drive abandonment; the first user's complaint was time and lack of guidance.
- **Source:** MG-005, MG-006, UX-001 (no evidence for a number), ES-19; DP.
- **Acceptance:** The flow-walk count of taps and decisions from launch to block start is at most the figure in `docs/UX_BASELINE.md`. The Start screen has exactly one primary control, no subject control, and one entry to Settings.
- **Verification:** flow-walk test; moderated user test for time (NFR-N01).
- **INV check:** INV-5 (exit present).
- **Would change our mind:** If testers who see no plan screen begin studying just as quickly (CR-001).

### FR-ENT-02 [M] No subject is captured, derived or stored
- **Shall:** The app shall not ask for, derive or store a subject label, and no screen shall show one. There shall be no intent router, taxonomy or first-move suggestion list. The most recent plan shall be kept as one record of text and date (DR-09), and no use counts (FR-LED-09). Re-ask prompts shall use the date and the plan text saved with the entry instead (FR-CLS-05).
- **Rationale:** The router, `taxonomy.json` (419 keywords) and the first-move suggestions were built to pick a warm-up protocol from text typed on Start. Start now has no field and protocols collapse to the study path, so they have no job. Removing them also removes a derivation step and a source of wrong labels. This is OD-16; the default is removal.
- **Source:** OD-16, MG-005, UX-001, RM-04; DP.
- **Acceptance:** A search of `lib/` and `assets/` finds no router, taxonomy or first-move suggestion code or data, and no storage key for a subject label. No screen has a subject control. The first-session and repeat-session flow-walks find no subject input. WP0 has verified the deletion preconditions listed in `30-gap-analysis.md` section 8 before deletion.
- **Verification:** inspection; flow-walk test; unit test (schema).
- **INV check:** INV-6 (no counts); CON-11.
- **Would change our mind:** If testers miss a subject in re-ask prompts or cannot recognise their own entries from the date and plan text alone, add an optional label on the Ledger screen, never on the path (OQ-023).

### FR-ENT-03 [M] No library on the path
- **Shall:** Starting a session shall never require browsing a library or list of protocols, and no route from Start shall lead to one.
- **Rationale:** The sport track is out of v1 (OD-03) and a browse screen is a decision with no evidence of benefit.
- **Source:** RM-04, OD-03; DP.
- **Acceptance:** `library_screen.dart` is removed (CL-02); the flow-walk finds no route to a protocol list.
- **Verification:** flow-walk test; inspection.
- **INV check:** INV-5.

### FR-PLN-01 [M] Required interaction 1: confirm or edit one first move
- **Shall:** The plan step shall show one first move in a single editable field. The person confirms it with one control, edits it then confirms, or skips to the neutral default. The step shall be skippable and pre-filled whenever a previous plan exists.
- **Rationale:** An if-then style plan is the best-supported pre-work mechanism, but the evidence is experimenter-guided child data; a pre-filled first move is untested as a self-directed phone feature. Kept as the one pre-work interaction by the product loop.
- **Source:** CR-001, ES-04 and ES-05 (relayed, abstract level), MG-005. ES-28 (Zeigarnik, unverified) is not relied on.
- **Acceptance:** With a pre-fill, a person reaches the block with one tap. With an edit, one text entry plus one confirm. A skip control exists. The step contains no other input.
- **Verification:** widget test; flow-walk test; moderated user test (OQ-001).
- **INV check:** INV-5; counts as R1 under CON-11.
- **Would change our mind:** If most testers overwrite it or ignore it entirely, or if testers who see no plan screen begin studying just as quickly (CR-001).

### FR-PLN-02 [M] The first move is pre-filled from the person's last plan
- **Shall:** The plan field shall be pre-filled with the person's last plan (the first move they confirmed) when one exists, and otherwise with a neutral default string from `strings`. The pre-fill shall not use a closing sentence. The re-entry card, not the plan field, shows the last closing sentence (FR-OPN-01).
- **Rationale:** Reduces effort and keeps the pre-fill the person's own record. A plan and a closing sentence are different records; using the closing sentence as a plan would put a past answer in the plan field and make the card repeat it. This changes the dossier text of CR-002, which named the closing sentence.
- **Source:** CR-002 (changed), ES-04 and ES-05 (indirect), DP.
- **Acceptance:** With a stored last plan, the field holds that text; with none it holds the neutral default. A test with a Ledger entry and no stored plan finds the neutral default, not the sentence.
- **Verification:** unit test; widget test.
- **INV check:** CON-12 (a record, not a claim).
- **Would change our mind:** If testers find the pre-fill wrong, intrusive or confusing more often than helpful (CR-002).

### FR-PLN-03 [M] The plan step is one field, one confirm
- **Shall:** The plan step shall contain at most one text field, one confirm control, one skip control and one exit. It shall contain no picker, toggle, subject control or second decision.
- **Rationale:** Count before redesigning: every extra decision counts toward N-02.
- **Source:** MG-005, UX-001; DP.
- **Acceptance:** The widget tree of the plan step contains the listed controls only.
- **Verification:** widget test.
- **INV check:** INV-5.

### FR-PLN-04 [S] Session length and wording come from AgeProfile
- **Shall:** Session length, wording set and closing-question format shall come from the shipped AgeProfile and shall not be asked on the plan step. If the v7 build asks for a session length, WP0 records it as a decision in the baseline.
- **Rationale:** Avoid a second pre-work decision.
- **Source:** RUL-3, CR-013; DP.
- **Acceptance:** The plan step has no length control; length is read from AgeProfile.
- **Verification:** widget test; unit test.
- **INV check:** none.

## Opening phase [OD-01]

### FR-OPN-01 [M] The opening phase [OD-01] is a re-entry card
- **Shall:** When at least one closing sentence exists, the opening phase [OD-01] shall be a single card showing the last closing sentence (with its date) and the plan just confirmed. It shall show for at most 10 seconds and then proceed to the block automatically. It shall require no input, shall not ask for or invite recall, and shall make no claim. When no closing sentence exists, the card shall not appear. The card's sentence is the latest Ledger sentence; it is independent of the plan pre-fill, which comes from the last plan (FR-PLN-02).
- **Rationale:** Real retrieval lives only in the closing re-asks. Covert (think-only) recall was no better than restudy in the one adolescent sample (ES-02), and no study tests a mobile pre-session warm-up at any age. The card is a re-orientation aid with no evidence behind it as a learning mechanism; it is kept because it is short, skippable and costs no interaction. The 10 seconds is owner-set and not evidence-based.
- **Source:** DP; RUL (re-entry card); CR-003 (superseded); RM-13; BC-14 (task-switch and attention-residue rationale not re-verified).
- **Acceptance:** With a `FakeClock`, the card advances at or before 10 s without input. The card contains no text field and no required control. No card appears in a first session. All strings pass copy-lint.
- **Verification:** unit test; widget test; copy-lint test; moderated user test (OQ-019).
- **INV check:** INV-1 (not pausable, skippable), INV-5, INV-7 (no claim). Counts zero required interactions.
- **Would change our mind:** If the card is experienced as delay (time to first study) or does not change how testers describe starting, remove it (CR-003, OQ-019).

### FR-OPN-02 [M] Name, time left, position and a skip control
- **Shall:** Every opening-phase [OD-01] step shall show its name, the time left, its position when there is more than one step, and a skip control.
- **Rationale:** Uncertain and unexplained waits feel longer. Design principle, not evidence.
- **Source:** CR-004, PS-02, ES-16 (one study), UX-006 (Maister is hypotheses); DP.
- **Acceptance:** The card shows a visible progress indicator and a skip control. Text such as "About 10 seconds. You can skip this." appears (PS-02).
- **Verification:** widget test; copy-lint test.
- **INV check:** INV-1, INV-5.
- **Would change our mind:** If testers cannot say what a step is or how long remains, or the extra text raises abandonment (CR-004).

### FR-OPN-03 [M] Interruption ends the opening phase [OD-01]
- **Shall:** Backgrounding or any interruption during the opening phase [OD-01] shall end it and return the person to the plan step, with no resume, no penalty and no record.
- **Rationale:** Steps are seconds long; resuming adds complexity with no benefit.
- **Source:** RUL-1; owner answer (Checkpoint 2).
- **Acceptance:** A lifecycle test moves the app to the background during the card and finds the state at the plan step on return, no Ledger write, and no persisted "interrupted" flag.
- **Verification:** unit test; widget test (NFR-TST-01).
- **INV check:** INV-1.

### FR-OPN-04 [M] Each step is skippable and skipping leaves nothing
- **Shall:** Each opening-phase [OD-01] step shall be skippable with one tap. Skipping shall write no record and have no consequence.
- **Rationale:** The person decides; no coercion.
- **Source:** RUL-1, CR-004, ES-15.
- **Acceptance:** Tapping skip on the card or the breathing offer proceeds to the next step with no store write.
- **Verification:** widget test (NFR-TST-01).
- **INV check:** INV-1, INV-5.

### FR-OPN-05 [S] Breathing is an optional, instruction-only offer
- **Shall:** The re-entry card shall carry a secondary, ignorable link offering slow breathing. The offer shall be always available and shall not be selected by any inferred state. It shall use instruction-only wording (PS-07) and shall run the breath pacer, with an exit at any time. It shall never be a required step or a default phase and shall claim no benefit.
- **Rationale:** The only adolescent app trial of slow breathing was null (ES-12, ages 16-19). A conference abstract reports more relaxation on above-average-worry days in grades 5-6 (ES-25, no effect sizes). With Mood removed (RMV-16), the offer is no longer situational.
- **Source:** CR-005, RM-03, PS-07, ES-12 (verified), ES-25 (relayed), ES-11 (adults).
- **Acceptance:** The offer is visible on the card and ignorable. Running it shows the pacer with an exit. Copy contains none of: calms, relaxes, focus, nervous system, HRV.
- **Verification:** widget test; copy-lint test; moderated user test (OQ-013).
- **INV check:** INV-1, INV-5, INV-7.
- **Would change our mind:** Remove if testers who use it call it delay or patronising, or if agitated testers do not use it; keep only if they choose it (CR-005).

### FR-OPN-06 [M] Waits show progress and every state change is cued
- **Shall:** Every wait in the opening phase [OD-01] and at block start shall show progress or activity (none blank or text-only). Every state change shall be announced by sound, haptic and visual cue (CON-17).
- **Rationale:** Text-only waits were estimated longer than a progress bar (one study); with nothing asked of the person, silence plus stillness reads as a frozen app.
- **Source:** CR-017, CR-020, ES-16 (one study, adults presumed).
- **Acceptance:** Each timed step has a visible indicator that changes over time; the fake audio and haptic ports record a cue per state change.
- **Verification:** widget test; unit test; moderated user test (NFR-N06).
- **INV check:** INV-5.
- **Would change our mind:** If perceived minus actual duration does not differ with and without progress (CR-017).

## Locked block

### FR-BLK-01 [M] The block starts when the plan is confirmed
- **Shall:** The locked block shall start after the plan is confirmed (and after the re-entry card, if shown), at the length given by AgeProfile or the plan.
- **Rationale:** Defines the core loop.
- **Source:** DP.
- **Acceptance:** In the flow-walk, a confirmed plan leads to the block in at most one further step.
- **Verification:** flow-walk test.
- **INV check:** INV-5.

### FR-BLK-02 [M] The lock covers only this app and always shows an exit
- **Shall:** The lock shall cover only this app. The lock screen shall show a working exit and the plain statement "This app locks only itself. It does not block other apps."
- **Rationale:** The tool's limits are stated plainly; blockers are circumvented by users (MG-007), and the app does not claim otherwise.
- **Source:** CR-018, CR-024, PS-04, MG-007, EV-089.
- **Acceptance:** The exit is reachable in one tap from every state of the block. The statement appears verbatim (PS-04). The manifest requests no permission used to block other apps.
- **Verification:** widget test; unit test (NFR-TST-05, NFR-TST-09); copy-lint test.
- **INV check:** INV-5, INV-7.
- **Would change our mind:** If testers cannot find the exit within a few seconds (CR-018).

### FR-BLK-03 [M] The block can be paused with no loss of progress
- **Shall:** The block shall have a visible pause control. While paused, the lock shall be released and paused time shall not count. Resume shall restore the exact position. Pausing shall not expire or extend the block automatically.
- **Rationale:** ICO Standard 5 recommends pause options with no loss of progress and no automatic extension of use. Owner ruling 1. Flagged OD-02 until user-tested.
- **Source:** RUL-1, EV-089, CR-018, OD-02.
- **Acceptance:** With a `FakeClock`: run 10 minutes, pause 30 minutes, resume; counted time is 10 minutes and the position equals the position at pause. The same holds after the process is killed during a pause (state persisted).
- **Verification:** unit test; widget test (NFR-TST-01).
- **INV check:** INV-1, INV-5.
- **Would change our mind:** If user tests show pausing is used to avoid the block or confuses testers (OD-02).

### FR-BLK-04 [M] An interruption of the block is handled without penalty
- **Shall:** When the OS or the person interrupts the block unplanned, the counted time shall freeze, and on return the person shall see a neutral screen offering to resume or end. There shall be no penalty and no judging copy. The plan shall be retained.
- **Rationale:** Interruptions are normal; the app must not punish them.
- **Source:** EV-089, CR-018; DP.
- **Acceptance:** Killing the process mid-block and relaunching shows the return screen with resume and end controls; resume continues from the last persisted position. WP0 records the persistence interval and the maximum time that can be lost, labelled "not evidence-based".
- **Verification:** unit test; widget test.
- **INV check:** INV-4, INV-5.

### FR-BLK-05 [M] Block end is announced and leads to the closing step
- **Shall:** At block end, the app shall announce it by sound, haptic and visual cue and then show the closing step.
- **Rationale:** Every state change is cued (CON-17).
- **Source:** CR-020.
- **Acceptance:** A `FakeClock` run to block end shows one cue of each kind and the closing step.
- **Verification:** unit test; widget test.
- **INV check:** INV-5.

### FR-BLK-06 [M] No timed breaks and no break card
- **Shall:** The block shall contain no timed break, break prompt or break card at any length, including blocks of 50 minutes or more. The pause control is the only rest affordance.
- **Rationale:** Micro-breaks showed no evidence of benefit for cognitive tasks (d = -0.09, 95% CI [-0.39, 0.30], verified; not evidence of harm). The 50-minute threshold has no source.
- **Source:** RJ-003, RMV-15, ES-09 (verified), BC-01, BC-02, OD-11.
- **Acceptance:** With a `FakeClock` run to 60 minutes, no break prompt or card is shown and no break is scheduled.
- **Verification:** unit test; inspection.
- **INV check:** INV-4.

### FR-BLK-07 [C] Silent segment marks (proximal goals)
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** If implemented, the block shall show silent segment marks: visual divisions of the block into equal segments, with no sound, no haptic, no input and no count outside the block. The marks shall not be treated as state changes under CON-17.
- **Rationale:** Proximal goals are a design idea only; Bandura & Schunk is not re-verified (BC-14). Priority Could; design principle.
- **Source:** DP, BC-14, OD-11.
- **Acceptance:** With the feature on, the fake audio and haptic ports record no call at a segment boundary, and the flow-walk finds no added input.
- **Verification:** unit test; flow-walk test.
- **INV check:** INV-5, CON-11 (no interaction).

## Closing and re-asks

### FR-CLS-01 [M] Required interaction 2: the closing question
- **Shall:** At block end the app shall offer a closing question asking the person to write one sentence of their own about what they worked on. The step shall show one text field, one save control, one skip control and one exit.
- **Rationale:** Written (overt) recall beats restudy; the closing sentence is the Ledger's unit and feeds the next session's pre-fill and re-asks.
- **Source:** CR-006, ES-02 (relayed), ES-01 (relayed), PS-03.
- **Acceptance:** The step contains the listed controls only; the text passes copy-lint.
- **Verification:** widget test; copy-lint test; moderated user test (NFR-N13).
- **INV check:** INV-4, INV-5; counts as R2 under CON-11.
- **Would change our mind:** If typing blocks completion, or testers answer well in thought and later recall equally well (CR-006, OQ-011, OQ-012).

### FR-CLS-02 [M] An answer is typed or written
- **Shall:** When the person answers the closing question, the answer shall be typed or written text. There shall be no think-only option that records an answer.
- **Rationale:** Covert recall did not differ from restudy at about age 14 (p = .43, n = 65); overt recall did (d = 0.50, relayed).
- **Source:** CR-006, RUL-5, ES-02.
- **Acceptance:** No control records an answer without text; saving empty text is not possible (the person uses skip or FR-CLS-03 instead).
- **Verification:** widget test.
- **INV check:** INV-5.

### FR-CLS-03 [M] "Nothing comes to mind" is a first-class answer
- **Shall:** The closing step shall offer "nothing comes to mind" as an equally prominent control. Choosing it shall create no Ledger record, no ladder reset and no penalty, and shall end the closing question.
- **Rationale:** Forcing an answer produces filler or abandonment; honest absence is information the app must not punish.
- **Source:** RUL-5; owner answer (Checkpoint 1); DP.
- **Acceptance:** After choosing it, the Ledger and all ladder state are unchanged and no "skipped" counter exists.
- **Verification:** unit test; widget test.
- **INV check:** INV-4, INV-6.

### FR-CLS-04 [M] A few words is a valid answer
- **Shall:** The closing question and re-ask attempts shall accept any non-empty text. The app shall set no minimum length, show no character counter and give no length nudge.
- **Rationale:** Burden on a typing task is unstudied; the app must not make effort feel judged.
- **Source:** CR-006, UX-015 (adult typing only), OQ-011; DP.
- **Acceptance:** A one-word answer is saved; no counter is rendered.
- **Verification:** widget test; moderated user test (NFR-N13).
- **INV check:** INV-4.

### FR-CLS-05 [M] Re-asks need a typed attempt before the original is shown
- **Shall:** For each due item the closing step shall show a neutral prompt naming the date the sentence was written and the plan text saved with it, for example "On 3 Oct you planned: ..." (PS-01; OD-16). When the saved plan is the neutral default string, or no plan was saved (entries migrated from v3), the prompt shall name the date only, then take a typed attempt (a few words is valid) with a per-item skip control. After an attempt, the app shall show the original sentence (PS-08) and offer optional marking: "I remembered it" or "I did not remember it". Marking shall be optional. The app shall never compare the attempt with the original and shall never score. If the person skips an item, nothing is revealed in this flow and the item is held (FR-LED-03; OD-15). Every re-ask prompt shall also carry one "skip these" control that skips all remaining due re-asks at once and goes directly to the new-sentence step. "Skip these" holds every skipped item, reveals nothing, writes nothing else, and adds no required interaction. No screen before the first re-ask shall announce how many items are due (FR-LED-06).
- **Rationale:** The typed attempt makes the re-ask overt retrieval; feedback is a moderator of the testing effect. Self-marking is unreliable in the child studies on record (overconfidence, ages 6-12), so the app does not depend on it beyond moving the ladder; extrapolation to 13+ is unverified. Self-generated questions gave no benefit over restudy in one dissertation, so the app asks the person's own earlier sentence, which is untested. The plan text in the prompt may cue the sentence; that is accepted, and it is the person's own record.
- **Source:** CR-007, PS-08, ES-02 (relayed), ES-01 (relayed), EV-005, EV-006 (ages 7-12), EV-032, BC-16, OD-12, OD-15.
- **Acceptance:** In the widget test, the original sentence is not rendered before an attempt is submitted; skipping reveals nothing; marking controls are optional; no string comparison between attempt and original exists in code. From the first re-ask prompt, one tap on "skip these" reaches the new-sentence step with every remaining item held and unchanged.
- **Verification:** widget test; unit test; moderated user test (OQ-011, OQ-012, OQ-014).
- **INV check:** INV-4 (wording), INV-6; adds no required interaction (every control is skippable).
- **Would change our mind:** If marking feels like judging, or testers skip it consistently (CR-007).

### FR-CLS-06 [M] The closing step ends on its easiest item
- **Shall:** Due re-asks shall be asked in descending order of rung (hardest first). The new-sentence step (rung 0) shall follow them, so the closing step ends on its easiest item.
- **Rationale:** Peak-end.
- **Source:** CON-05; project rule INV-3 (re-scoped).
- **Acceptance:** A property test over random due sets finds the rung sequence non-increasing, ending at the new-sentence step.
- **Verification:** unit test (NFR-TST-03).
- **INV check:** INV-3.

## Ledger and re-asking

### FR-LED-01 [M] The Ledger stores the person's own sentences locally
- **Shall:** The Ledger shall store each closing sentence on the device with its date, the plan snapshot (the text of the plan in force when it was written, OD-16) and ladder state (rung, last-asked date, next-eligible date), in record format v4. All per-entry.
- **Rationale:** The Ledger accumulates output, not attendance.
- **Source:** CR-008; project rule.
- **Acceptance:** A saved sentence round-trips through `KeyValueStore` with those fields and no others on the aggregate denylist.
- **Verification:** unit test.
- **INV check:** INV-6.

### FR-LED-02 [M] The Ledger shows dates and the person's own words only
- **Shall:** Every Ledger surface shall show only the person's own sentences, per-entry dates, and per-entry day counts ("19 days ago"). It shall never show a total, average, longest or count.
- **Rationale:** Record, not claim; never aggregate.
- **Source:** CR-008, PS-01, CON-13.
- **Acceptance:** A string and screen scan finds no number derived across entries.
- **Verification:** copy-lint test; unit test (NFR-TST-06).
- **INV check:** INV-6.
- **Would change our mind:** If testers ask for a count to feel progress, log it and its effect; do not build (CR-008).

### FR-LED-03 [M] Re-asks follow a fixed expanding ladder (OD-12)
- **Shall:** Re-asks shall follow a fixed expanding ladder of rungs with fixed intervals. A rung shall rise only after "I remembered it". It shall reset to rung 1 only after "I did not remember it". An unmarked or skipped item shall hold its rung and return no sooner than its current interval, measured from the day it was last asked. The intervals shall be those of the current build, recorded in WP0, labelled "not evidence-based". There shall be no per-user fitted parameters.
- **Rationale:** Spacing gains are small and heterogeneous in adults (2.06 points [0.16, 3.97], I2 = 89%); a fixed ladder is as defensible as a fitted one for one student's sparse data.
- **Source:** CR-009, AD-02, ES-03 (relayed), ES-18 (verified; prediction, not learning), OD-12.
- **Acceptance:** Unit tests with a `FakeClock` cover remembered, not remembered, unmarked and skipped outcomes; for held items the next-eligible date is at least last-asked date plus the interval of the unchanged rung.
- **Verification:** unit test (NFR-TST-02).
- **INV check:** INV-2.
- **Would change our mind:** If testers do not return for re-asks, or re-asks feel like a backlog (CR-009, OQ-014).

### FR-LED-04 [S] After a reset the next ask is easier
- **Shall:** After an item is reset, its next ask shall be easier: a cue drawn from the person's own sentence (for example its first words) or a shorter question. The wording shall not use "miss".
- **Rationale:** Transfer from retrieval depends on initial accuracy; peak-end logic.
- **Source:** CR-011, AD-03, ES-23 (relayed, secondary).
- **Acceptance:** The ask after a reset carries a cue that reveals less than the full sentence; the ask after "remembered" does not.
- **Verification:** unit test; copy-lint test.
- **INV check:** INV-2, INV-3, INV-4.
- **Would change our mind:** If testers who get easier questions learn nothing from them or feel patronised (CR-011).

### FR-LED-05 [M] A small per-session cap on re-asks (OD-05)
- **Shall:** The number of re-asks per session shall not exceed a cap held in AgeProfile. When more items are due than the cap, the app shall choose the earliest-due items. The cap shall be small. Its provisional value shall be the current build's, recorded in WP0 and labelled "not evidence-based". The counter that enforces it shall not be persisted or shown.
- **Rationale:** No evidence for a number; backlog guilt appears in thin complaint data (MG-008).
- **Source:** CR-010, MG-008 (thin), OD-05.
- **Acceptance:** With 50 due items, only the cap is asked; a state dump contains no cap counter.
- **Verification:** unit test.
- **INV check:** INV-6.
- **Would change our mind:** If testers feel surprised or neglected without a count (CR-010).

### FR-LED-06 [M] No backlog count or overdue list
- **Shall:** No screen, notification, widget or export shall show a count or list of due or overdue items.
- **Rationale:** An aggregate is a number to fall behind on.
- **Source:** CR-010, MG-008, CON-13.
- **Acceptance:** With 50 due items, no UI string or notification contains a number derived from the due set.
- **Verification:** unit test; widget test; copy-lint test.
- **INV check:** INV-6.

### FR-LED-07 [M] The person can read and delete their own record
- **Shall:** `ledger_screen` shall list the person's sentences in date order only (never by performance) and allow the person to delete any single sentence (DR-04). It shall be reachable from Settings through a "Your sentences" link (FR-SET-01).
- **Rationale:** The record is the person's; deletion is a privacy right. A screen that cannot be reached does not exist for the person.
- **Source:** CR-008; DR-04.
- **Acceptance:** Entries are ordered by date. Deleting one removes it and its ladder state. The flow-walk reaches `ledger_screen` from Start within two taps and a delete control within three.
- **Verification:** widget test; flow-walk test; unit test (NFR-TST-11).
- **INV check:** INV-5, INV-6.

### FR-LED-08 [M] The sentence on the re-entry card is not re-asked in the same session
- **Shall:** A sentence shown on the re-entry card shall be excluded from that session's re-asks.
- **Rationale:** Otherwise the card would reveal the answer and defeat the retrieval. The plan pre-fill is not a Ledger sentence (FR-PLN-02), so it needs no exclusion.
- **Source:** DP; RUL (re-entry card).
- **Acceptance:** A test with a due item that is also the latest sentence finds it excluded from the re-ask set when the card was shown, and still eligible in a later session.
- **Verification:** unit test.
- **INV check:** none.

### FR-LED-09 [M] Remove existing aggregates
- **Shall:** The app shall not store or show `session_count`, per-protocol use counts, "Total minutes committed", or any other aggregate (CON-13). Whether a first-ever session has occurred shall be decided by the presence of any entry or a boolean flag, not a count.
- **Rationale:** v7 stores aggregates in `recents.dart` and `ledger.dart`.
- **Source:** CON-13, INV-6, CR-008; owner lookup 2026-10-22 (ledger field to be confirmed in WP0).
- **Acceptance:** The aggregate denylist schema test passes over all persisted JSON; the v3 to v4 migration deletes the fields (DR-02).
- **Verification:** unit test (NFR-TST-06); inspection.
- **INV check:** INV-6.

## AgeProfile and picker

### FR-AGE-01 [M] AgeProfile is a data-driven policy object
- **Shall:** An AgeProfile object shall hold session lengths, the wording set, the closing-question format and the re-ask cap, loaded from data and injected into the existing engines.
- **Rationale:** Bands are statistical, not individual; age sets defaults only. Replaces the role of `session_shape.dart`.
- **Source:** RUL-3, CR-013, AG notes (Phase 2).
- **Acceptance:** No engine reads age or band directly; each reads AgeProfile fields.
- **Verification:** unit test; inspection.
- **INV check:** none.

### FR-AGE-02 [M] One profile ships in v1
- **Shall:** Exactly one AgeProfile shall ship, suitable for ages 13 and over.
- **Rationale:** Most band-level evidence cells are weak or absent; no evidence supports different defaults per band.
- **Source:** RUL-3, AG matrix, dossier section 5.
- **Acceptance:** The data file contains one profile.
- **Verification:** unit test.
- **INV check:** none.

### FR-AGE-03 [M] The first-run picker is off by default behind a flag
- **Shall:** The first-run age picker shall be disabled by default behind a flag. Both flag states shall be tested. It shall be enabled only if user testing (OQ-015) shows bands need different defaults.
- **Rationale:** The picker adds a decision, could count as a third required interaction, and carries a Play declaration. OD-04.
- **Source:** RUL-3, CR-013, RM-11, LG-001, UX-001, OD-04.
- **Acceptance:** With the flag off, no picker is reachable; with it on, FR-AGE-04 holds.
- **Verification:** widget test (both states); inspection.
- **INV check:** INV-5; CON-11.
- **Would change our mind:** If testers cannot tell any difference between bands, or picker use causes abandonment: remove it (CR-013).

### FR-AGE-04 [S] If enabled, the picker is ignorable and stores a band only
- **Shall:** When enabled, the picker shall have no preselected option, shall be ignorable, shall store an age band only (never a birthdate), on the device only, and shall explain itself: "This sets wording and length. It is saved only on this device." It shall not be a required interaction.
- **Rationale:** Play requires no preselected value in a neutral age screen (Play context is ad/mixed audience; its application here is an inference). Data minimisation.
- **Source:** CR-013, CR-014, PS-06, LG-001, LG-003.
- **Acceptance:** No option is selected on first show; leaving it alone proceeds with the shipped profile; the stored value is a band label only.
- **Verification:** widget test; unit test; copy-lint test.
- **INV check:** INV-5; CON-11.

### FR-AGE-05 [M] The picker has a removal criterion
- **Shall:** The picker flag shall have a documented removal criterion: remove the picker if OQ-015 shows testers notice no difference between bands.
- **Rationale:** Subtraction rule; a flag with no exit becomes permanent.
- **Source:** CR-013, owner answer (Checkpoint 1), CL-10.
- **Acceptance:** The criterion is written in `docs/` and in the flag's code comment, with an owner and a review point.
- **Verification:** inspection.
- **INV check:** none.

### FR-AGE-06 [M] Age never infers ability or gates access
- **Shall:** Age or band shall not be used to infer ability, restrict access or set a difficulty. "Attention span = age in minutes" shall appear nowhere in copy or defaults.
- **Rationale:** No empirical basis for the age-in-minutes rule (Phase 2 verdict).
- **Source:** RM-14, Phase 2 attention-span verdict.
- **Acceptance:** Copy-lint finds no such statement; no code branches on band for ability or access.
- **Verification:** copy-lint test; inspection.
- **INV check:** INV-6, INV-7.

## Why screen and copy

### FR-WHY-01 [M] The Why screen is audited against the Permitted statements
- **Shall:** Every sentence on the Why screen shall map to a Permitted statement kind (PS-01..PS-09). Sentences that do not shall be deleted.
- **Rationale:** PS-10 (research statements) is prohibited in v1 (CON-14).
- **Source:** RUL-2, CR-023, PS-01..PS-10.
- **Acceptance:** Each sentence in `why_screen.dart` and its strings is listed against a PS kind in the audit table in `docs/`; the copy-lint test passes.
- **Verification:** inspection; copy-lint test (extends `why_test.dart`).
- **INV check:** INV-4, INV-7.

### FR-WHY-02 [M] The Why screen is reachable but never forced
- **Shall:** The Why screen shall be reachable from Settings and shall never be a required step.
- **Rationale:** Adds no required interaction; replaces onboarding (RMV-17).
- **Source:** CON-11; DP.
- **Acceptance:** The flow-walk finds no path that requires the Why screen.
- **Verification:** flow-walk test.
- **INV check:** INV-5.

### FR-CPY-01 [M] Copy is autonomy-supportive and understood after one reading
- **Shall:** Copy shall avoid controlling imperatives and shall be understandable after one reading. There shall be no reading-level number; understanding is tested by paraphrase.
- **Rationale:** Autonomy-supportive requests beat controlling ones at 14-17 (beta = .67 vs -.60, verified). No evidence supports a reading-level number.
- **Source:** CR-016, ES-15 (verified), UX-008, NFR-N07.
- **Acceptance:** Copy-lint finds no banned imperative; in a moderated round testers paraphrase each instruction after one reading.
- **Verification:** copy-lint test; moderated user test.
- **INV check:** INV-4.
- **Would change our mind:** If testers cannot paraphrase instructions after one reading (CR-016).

### FR-CPY-02 [M] All strings are externalised
- **Shall:** Every user-visible string shall live in `strings` (or `protocols.json`), with no string built by concatenation in widgets.
- **Rationale:** Copy-lint and i18n readiness; Sinhala and Tamil are an open question (OQ-018).
- **Source:** CR-023; NFR-I18N-01.
- **Acceptance:** A code scan finds no string literal rendered by a widget outside `strings`.
- **Verification:** unit test; inspection.
- **INV check:** INV-4.

## Reminders

### FR-CUE-01 [S] The daily cue is opt-in and chosen once
- **Shall:** The daily cue shall be opt-in. The person shall choose one time once. The app shall send one silent, inexact notification per day at that time, with no inferred timing and no exact-alarm permission.
- **Rationale:** Notification timing had no clear effect in adults (7 am vs 7 pm); the person's choice respects autonomy.
- **Source:** CR-012, PS-09, EV-076 (adults, grade B), EV-089, EV-090.
- **Acceptance:** The notification channel is low importance (silent); the manifest does not request `SCHEDULE_EXACT_ALARM`; no scheduling uses behaviour data.
- **Verification:** unit test; inspection.
- **INV check:** INV-4.
- **Would change our mind:** If testers want different times on different days (CR-012).

### FR-CUE-02 [M] The notification body is the person's own last plan only (OD-14)
- **Shall:** The notification body shall be the person's own last plan text, the same record that pre-fills the plan field (FR-PLN-02), and nothing else. It shall never contain a closing sentence or any Ledger content. It shall request private lock-screen visibility, with an app-authored neutral public version shown on the lock screen. It shall use no streak or loss framing. The app-authored parts shall pass copy-lint (person-authored text cannot be linted). No app text shall claim that the lock screen hides the plan.
- **Rationale:** v7 sends the last plan as the body. A plan is the person's own, short and pre-work; closing sentences are the Ledger's content and may be more personal. Android users can override lock-screen privacy in system settings, so "private" is the default, not a guarantee.
- **Source:** CR-012, PS-09, EV-090, DP, OD-14.
- **Acceptance:** A payload test with Ledger entries present finds no Ledger string in the notification. The channel requests private lock-screen visibility. The public text passes copy-lint. With no plan, only the generic text is sent. No string claims the plan is hidden.
- **Verification:** unit test; copy-lint test; inspection.
- **INV check:** INV-4, INV-6, INV-7.

### FR-CUE-03 [M] Declining leaves no repeat prompt
- **Shall:** If the person declines the cue or the notification permission, the app shall not ask again unprompted.
- **Rationale:** Nudges are persuasive design; respect the choice.
- **Source:** CR-012, EV-089, EV-090.
- **Acceptance:** After a decline, no further prompt appears across restarts unless the person opens the cue setting.
- **Verification:** unit test; widget test.
- **INV check:** INV-5.

## Home shortcut and export

### FR-HSC-01 [C] Home shortcut with cold and warm launch paths
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** The home shortcut (and Android widget) shall keep its cold-launch and warm-launch paths, and shall be verified in WP0.
- **Rationale:** It lowers taps to the locked block. Default keep (OD-07).
- **Source:** owner pre-answer 2, OD-07.
- **Acceptance:** Both launch paths reach the plan step (FR-HSC-02) in the flow-walk.
- **Verification:** widget test; inspection (WP0).
- **INV check:** INV-5.

### FR-HSC-02 [C] The shortcut path keeps the interaction ceiling
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** If the shortcut skips the plan step, the pre-filled first move shall apply. The ceiling of two required interactions shall hold on this path.
- **Rationale:** Open question OQ-021: does the shortcut skip the plan?
- **Source:** CON-11, OQ-021.
- **Acceptance:** The flow-walk includes shortcut launches and finds at most two required interactions.
- **Verification:** flow-walk test (NFR-TST-08).
- **INV check:** CON-11.

### FR-EXP-01 [C] Film-strip export is user-initiated only
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** The film-strip export (360x640, OS share sheet) shall start only from a deliberate action by the person.
- **Rationale:** The person sends their own record by their own act; no INTERNET permission is involved.
- **Source:** owner pre-answer 2, OD-07, CON-01.
- **Acceptance:** No code path starts the export without a person's tap.
- **Verification:** unit test; inspection.
- **INV check:** INV-7.

### FR-EXP-02 [C] The export shows what will be shared first
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** Before the OS share sheet opens, the app shall show exactly what will be shared.
- **Rationale:** Informed, deliberate sharing.
- **Source:** owner pre-answer 2.
- **Acceptance:** A preview screen renders the same content as the exported image.
- **Verification:** widget test.
- **INV check:** INV-5.

### FR-EXP-03 [C] The export contains only the person's own record
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** The export shall contain only the person's own sentences and per-entry dates: no total, no count, no claim about the app. All app-authored text shall pass copy-lint.
- **Rationale:** Record, not claim; never aggregate.
- **Source:** PS-01, CON-12, CON-13.
- **Acceptance:** Copy-lint passes on export strings; a content scan finds no aggregate.
- **Verification:** copy-lint test; unit test.
- **INV check:** INV-6, INV-7.

## Settings and visuals

### FR-SET-01 [M] Settings are minimal and reach every secondary screen
- **Shall:** Settings shall contain only: the reminder time (the daily cue setting), a "Your sentences" link to `ledger_screen` (FR-LED-07), data deletion, the privacy facts (PS-05) and a link to the Why screen. It shall contain no palette choice, no mood or self-report, and no performance setting. The privacy facts shall not claim the notification is hidden on the lock screen.
- **Rationale:** Every setting is a decision; morning/evening self-report is not in v1 (RM-07). Start offers one entry to Settings, so the Ledger link lives here and keeps Start to one primary action.
- **Source:** RM-07, PS-05, UX-001, FR-LED-07; DP.
- **Acceptance:** The settings widget tree contains the listed controls only. The flow-walk reaches the reminder setting, `ledger_screen`, data deletion and the Why screen from Start within two taps.
- **Verification:** widget test; flow-walk test (NFR-TST-11).
- **INV check:** INV-5.

### FR-VIS-01 [M] One palette, neutral only
- **Shall:** The app shall ship one palette (the neutral palette). The Mood selection (buzzing / foggy), the buzzing, foggy and sport palettes, and any palette setting shall be removed. The stored palette or Mood keys shall be dropped in migration (DR-08).
- **Rationale:** Mood adds a decision (N-02) with no evidence for its benefit; four palettes are four times the contrast checks.
- **Source:** RMV-16, RM-07, CR-019; owner decision 2026-10-22 (OD-13 palette part closed).
- **Acceptance:** `theme.dart` exposes one color scheme; no `Mood` type exists in `lib/`; settings has no palette key; contrast checks (NFR-N11) pass on every screen.
- **Verification:** unit test; widget test; inspection.
- **INV check:** INV-4 (no red).

### FR-VIS-02 [S] Aurora is kept only if it passes defined checks
- **Shall:** The aurora background shall be kept only if it renders as a static frame under reduced motion, keeps text contrast at or above the NFR-N11 level on every sampled frame, and has frame time no worse than the WP0 baseline. Otherwise it shall be removed.
- **Rationale:** Non-essential motion can trigger vestibular reactions (WCAG 2.3.3); decorative cost with no function. Default is a proposal (OD-13).
- **Source:** EV-091, CR-019, CR-021, OD-13.
- **Acceptance:** A frame-sampling test of contrast passes; the reduced-motion test finds a static frame; the WP0 baseline comparison is recorded.
- **Verification:** widget test; inspection (WP0 side-by-side).
- **INV check:** INV-4.

### FR-VIS-03 [C] Grain is removed
- **Shall:** The grain overlay shall be removed from the v1 build, and restored only by an owner decision after a side-by-side in WP0.
- **Rationale:** Decorative, with paint cost and no function. Default is a proposal (OD-13); author has not seen it.
- **Source:** DP, OD-13.
- **Acceptance:** No grain code path is reachable; the subtraction note lists it.
- **Verification:** inspection.
- **INV check:** none.

### FR-VIS-04 [C] Vignette is kept if static and contrast holds
- **Shall:** The vignette shall be kept only if it is static and keeps text contrast at or above the NFR-N11 level on every screen; otherwise it shall be removed.
- **Rationale:** Zero motion cost if static. Default is a proposal (OD-13).
- **Source:** CR-019, OD-13.
- **Acceptance:** The contrast test passes with the vignette on.
- **Verification:** widget test; inspection.
- **INV check:** INV-4.
