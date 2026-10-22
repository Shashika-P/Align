# 15 - Scenarios (SC-)

Format and legend: see `00-index.md`. Screen-by-screen flows. **R1** and **R2** mark the two required interactions (CON-11). Every other control is skippable, ignorable or pre-filled. Each scenario is checked by the flow-walk test (NFR-TST-08); the reachability of secondary screens by NFR-TST-11.

### SC-01 [M] First-ever session
- **Source:** FR-ENT-01, FR-ENT-02, FR-PLN-01..03, FR-BLK-*, FR-CLS-01..04, FR-CUE-01; CR-001, MG-005.

| # | Screen | What the person does | Required? | Notes |
|---|---|---|---|---|
| 1 | Start | Taps the one primary action | none | No subject control, no picker (flag off), no onboarding (RMV-17). Entry to Settings is secondary. |
| 2 | Plan | Confirms, edits or skips the neutral default first move | **R1** | No last plan exists, so the field holds the neutral default. The confirmed plan becomes the last plan. |
| 3 | Re-entry card | Does not appear | none | No closing sentence exists yet (FR-OPN-01). |
| 4 | Locked block | Studies; may pause (OD-02) or exit | none | The lock covers only this app and says so (FR-BLK-02). |
| 5 | Closing | Writes one sentence, chooses "nothing comes to mind", or skips | **R2** | A few words is valid. "Nothing comes to mind" and skip write no record. |
| 6 | Re-asks | Not shown | none | No earlier sentences exist. |
| 7 | Cue offer | Ignores it, or opts in and chooses a time once | none | Opt-in, ignorable; declining leaves no repeat prompt (FR-CUE-03). |

Required interactions on this path: 2 at most.

### SC-02 [M] Normal repeat session
- **Source:** FR-ENT-02, FR-PLN-02, FR-OPN-01..06, FR-BLK-*, FR-CLS-*; CR-002, CR-003.

| # | Screen | What the person does | Required? | Notes |
|---|---|---|---|---|
| 1 | Start | Taps the one primary action | none | |
| 2 | Plan | Confirms the pre-filled first move with one tap, or edits it | **R1** | Pre-filled from the last plan, not from a closing sentence (FR-PLN-02). |
| 3 | Re-entry card | Reads, or skips, or takes the optional breathing link | none | Shows the last closing sentence with its date and the plan just confirmed. 10 seconds at most, no input, no recall, no claim. Not pausable; backgrounding returns to step 2 (FR-OPN-03). |
| 4 | Locked block | As SC-01 | none | |
| 5 | Closing | Writes one sentence, or "nothing comes to mind", or skips | **R2** | No re-asks are due in this scenario. |
| 6 | Cue | Not offered again | none | |

Required interactions on this path: 2 at most.

### SC-03 [M] Session with due re-asks
- **Source:** FR-CLS-05, FR-CLS-06, FR-LED-03..FR-LED-08, OD-12, OD-15, OD-16; CR-007, CR-009, CR-010.

| # | Screen | What the person does | Required? | Notes |
|---|---|---|---|---|
| 1-4 | Start, Plan, Re-entry card, Locked block | As SC-02 | **R1** at the plan | The card's sentence is excluded from today's re-asks (FR-LED-08). |
| 5 | Closing: re-ask item | Reads a prompt naming the date and the plan saved with the entry ("On 3 Oct you planned: ..."); types an attempt, skips this item, or taps "skip these" | none | "Skip these" skips all remaining due re-asks at once and goes straight to step 7, with every skipped item held. Items run hardest rung first, up to the small cap, earliest-due first when more are due (FR-LED-05). No count of due items is shown, before or during the re-asks (FR-LED-06). |
| 6 | Closing: reveal | Sees the original sentence after an attempt; may mark "I remembered it" or "I did not remember it", or neither | none | The app never compares or scores. Remembered: rung rises. Not remembered: reset, with an easier next ask. Unmarked or skipped: held, back no sooner than its current interval. A skipped item reveals nothing (OD-15). |
| 7 | Closing: new sentence | Writes one sentence, or "nothing comes to mind", or skips | **R2** | Last step, rung 0, so the session ends on its easiest item (FR-CLS-06). |

Required interactions on this path: 2 at most. Re-ask items are all skippable, and one tap on "skip these" reaches the new-sentence step.

### SC-04 [M] Interrupted opening phase
- **Source:** FR-OPN-03, CON-03.
- Start, then Plan (R1), then the re-entry card. The app is backgrounded or interrupted during the card. On return the person is at the plan step. There is no resume, no penalty, no record, no persisted "interrupted" flag.

### SC-05 [M] Paused block (OD-02)
- **Source:** FR-BLK-03, FR-BLK-04.
- During the locked block the person taps pause. The lock is released, paused time does not count, and nothing extends the block. Resume restores the exact position. If the process is killed while paused or running, the person returns to a neutral screen offering resume or end, with no penalty.

### SC-06 [M] "Nothing comes to mind"
- **Source:** FR-CLS-03.
- At the closing step the person chooses "nothing comes to mind". The Ledger, the ladder and the last plan are unchanged, no "skipped" counter exists, and the session ends with neutral copy.

### SC-07 [C] Launch from the home shortcut
- **Source:** FR-HSC-01, FR-HSC-02; OQ-021.
- Cold or warm launch from the shortcut or widget. The path uses the last plan as the pre-filled first move. If it skips the plan screen, the ceiling of two required interactions still holds. WP0 confirms what the shortcut does today.
