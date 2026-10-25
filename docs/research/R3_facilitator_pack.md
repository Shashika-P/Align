# Round R3: facilitator pack

Print this file. One copy of sections 1 to 3 for the facilitator; one copy of section 4 per tester per task; section 5 once per tester; section 6 and 7 once per tester (and once more for a guardian where needed); section 8 once per round.

Build under test: the release candidate. Tag: ________  Date: ________  Facilitator: ________

This pack records what the app did and what the tester said. It makes no statement about what the app does for anyone. Reports say what happened; they never grade the tester. Numbers here are conventions set by the owner (OD-06), not findings. Tester names are never written down: tester IDs only.

## 1. Ground rules

1. The app records nothing about this session. Every measurement is taken by a person with a stopwatch and a form.
2. The facilitator reads the script and does not explain a screen. Every question the tester asks is written down word for word, because a question is data.
3. Thinking aloud is optional. Times for N01, N06, N08 and N13 are taken in a run without thinking aloud.
4. About 5 testers, ages 13 to 25, at least 2 under 18 (with guardian consent) and at least 1 who uses TalkBack or the largest system font size. With about 5 testers the ranges are wide; the report says so and shows each tester's own values.
5. If the age picker flag is off, there are no age bands in the product and none in the report. If it is on, each band is set against its own earlier round only.
6. TalkBack and large-font times are listed apart and flagged. They are not mixed into medians.
7. The main product of the round is the ordered list of observed problems: for each, the screen, the quote or action, and how many testers.

## 2. Before the session

1. Install the release candidate fresh on a provided phone (or the tester's own). Note the build tag above.
2. Set the block length to the shortest the app allows, on a prepared device. Tell the tester it is a trial.
3. For Task 3: prepare a device state with a saved plan, an earlier sentence, and at least one re-ask that is due.
4. For Task 2: decide the moment to send a notification or call, and have it ready.
5. Have ready: stopwatch, tally sheet (section 4), the SUS sheet (section 5), the consent texts (section 6), this script.
6. Confirm a signed consent (and assent, and guardian consent for under 18s) is on paper before anything starts. Keep consent forms apart from notes.

## 3. Session script (about 40 minutes)

1. **Welcome (3 min).** Read aloud: "This is a helper for working sessions. I am testing the app, not you. I will not explain screens; if you are unsure, say what you expected. You can stop any time." Collect: tester ID, age band (under 18 or not), TalkBack or font size use, and one open question that has no right answer: "How do you usually start studying?"
2. **Task 1: first session (about 15 min, including a short real block).** Say: "You are about to sit down to work on something you have on this week. Open the app and get started." Start the stopwatch when the tester touches the icon. Record N01, N02 (tallied by the observer), N03, N05, N06, N07, N08, N09. Note whether the breathing offer was used, skipped or ignored.
3. **Task 2: interrupt and return (3 min).** At the set moment, send the notification or call. Watch the way back into the app. Record under N09.
4. **Task 3: second session (about 8 min), on the next day or after a gap when possible.** Watch the pre-filled plan and the re-entry card. Then the closing step, with at least one due re-ask on the device. Offer nothing. Watch whether the tester uses "skip these". Record N13. Ask: "Can you tell which entry is yours?" for each re-ask prompt.
5. **Task 4: find your sentences (2 min).** Say: "Show me the sentences you wrote." Record whether the tester got there, how long it took, and every detour as an observation.
6. **Paraphrase probes (3 min).** After Task 1, without the tester looking at the phone, ask: "What did that first screen want from you?" Then: "What was the app doing while you waited?" Then: "What does the app do to other apps?" Write the words used word for word (N07).
7. **SUS (3 min).** Hand over section 5, straight after Task 4.
8. **Interview (5 min).** Ask the questions in section 4b. Always ask: "Was there anything you wanted to leave out?" and "Was there a moment you did not know what was happening?"
9. **Close.** Thank the tester. Say that nothing was recorded by the app. Answer any questions.

Variant for TalkBack: read the same tasks aloud and write the times down apart.

## 4. N-series recording sheet (one per tester per task)

Times in seconds by stopwatch; counts by tally.

| Field | Meaning | Record here |
|---|---|---|
| Round, build tag, date | For example R3, the tag, the date | |
| Tester ID, age (under 18 or not), band (only if the picker is on), mode | Mode: T for TalkBack, L for large font | |
| N01 | Seconds from icon touch to the first moment the block timer runs | |
| N02 | Required taps and decisions observed (set against the flow-walk count) | |
| N03 | Left the task (A) or asked the facilitator for help (H) before the block: count and the screen | |
| N04 | Only if the picker is on: completed (Y/N); did the tester notice differences between bands when asked (Y/N/unsure) | |
| N05 | Off-target taps and re-taps, by target (name the target) | |
| N06 | For each wait: the tester's guess of how long, against the actual time. One line each | |
| N07 | The tester's own words for what the screen asked, word for word | |
| N08 | Seconds to enter one sentence; errors and corrections | |
| N09 | Task done (Y/N/with help), time on task, errors, times left, exits used, problem list entries | |
| N10 | SUS answers (section 5) | |
| N13 | Closing sentence: seconds, completed, skipped or "nothing comes to mind". Each re-ask: seconds, typed or skipped, marked or unmarked. Taps from the first re-ask prompt to the new-sentence step, with and without "skip these" | |
| Questions asked | Every question the tester asked, word for word | |
| Observer notes | What was said or done that the fields do not capture | |

Added by the facilitator, not part of the recording template: for the breathing offer, write used, skipped or ignored (OQ-013). For a run with sound and haptics both off, write what the tester noticed (OQ-016).

### 4b. Interview questions

1. How did starting feel? What did you expect the first screen to do?
2. Was there anything you wanted to leave out?
3. Was there a moment you did not know what was happening?
4. When the earlier sentence came back, how did it feel to write what you remembered first?
5. Could you tell which entry was yours from the date and the plan text alone?
6. Would you want the reminder at different times on different days?
7. For anyone who has used the app for a week or more: did the earlier sentences coming back feel like a pile waiting for you? (OQ-014)

### Per-round tally

Medians and ranges, with each tester's own values shown, for times. Counts with the denominator for rates (for example 2 of 5 skipped), never a percentage alone. A time above the earlier baseline median plus the baseline's own repeat range is flagged for the owner's judgement, not an automatic result. Counts and automated checks (N02, N11, target size, screen and string counts) are decided by their tests. With fewer than 3 baseline observations, write "inconclusive".

## 5. SUS sheet (one per tester)

Tester ID: ________  Date: ________

Hand over after Task 4. Tick one box per line: 1 is strongly disagree, 5 is strongly agree.

| Item | Statement | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| SUS-1 | I think that I would like to use this system frequently. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-2 | I found the system unnecessarily complex. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-3 | I thought the system was easy to use. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-4 | I think that I would need the support of a technical person to be able to use this system. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-5 | I found the various functions in this system were well integrated. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-6 | I thought there was too much inconsistency in this system. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-7 | I would imagine that most people would learn to use this system very quickly. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-8 | I found the system very cumbersome to use. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-9 | I felt very confident using the system. | [ ] | [ ] | [ ] | [ ] | [ ] |
| SUS-10 | I needed to learn a lot of things before I could get going with this system. | [ ] | [ ] | [ ] | [ ] | [ ] |

Working out the result, done by the facilitator afterwards: for odd items take the answer minus 1; for even items take 5 minus the answer; add the ten numbers and multiply the sum x 2.5. This gives 0 to 100 for one tester.

For the round: write n, the mean, the standard deviation, and a 95% confidence interval from the t distribution (the mean plus or minus t for n minus 1, times the standard deviation, divided by the square root of n). Show every tester's own value. Give no label such as "good" or "above average": a published norm does not carry over to 13 to 15 year olds. Set the result against Align's own earlier round only (same band if the picker is on). SUS is a secondary measure: a rise or fall in SUS with no change in the problem list is not acted on.

## 6. Consent, assent and guardian consent

Read these aloud as well as handing them over. Keep signed forms apart from the notes.

### Consent (testers aged 18 and over)

You are being asked to try an app called Align and to talk about it. We are testing the app, not you.

- The app collects nothing. It has no account and no internet access.
- We write notes with a tester ID. We do not write your name in the notes.
- You can stop at any time, without giving a reason. Stopping is not a result and is not written down as one.
- We do not record screen, sound or video unless you agree to that separately below.
- The notes are kept by the owner of the app. Consent forms are kept apart from the notes.

I agree to take part.  Name: ________________  Signature: ________________  Date: ________

Separate agreement to a screen recording (optional; the default is none).  Yes [ ]   No [ ]   Initials: ______

### Assent (testers under 18)

You are being asked to try an app called Align and to talk about it. We are testing the app, not you.

- You do not have to do this. Saying no is fine and nobody will mind.
- The app collects nothing. It has no account and no internet access.
- We write notes with a number, not your name.
- You can stop at any time, without giving a reason. Stopping is not a result.
- Your guardian may sit in. They will not help with the tasks.
- We do not record screen, sound or video unless you and your guardian agree to that separately.

I am happy to take part.  Signature or first name: ________________  Date: ________

### Guardian consent (testers under 18)

Your child is being asked to try an app called Align and to talk about it, for about 40 minutes. We are testing the app, not your child.

- Written consent from you is needed, and so is your child's own assent.
- The app collects nothing. It has no account and no internet access.
- Notes carry a tester ID. Names are not written in the notes. Consent forms are kept apart from the notes.
- Your child can stop at any time, without giving a reason. Stopping is not a result.
- You may sit in. We ask that you do not help with the tasks.
- No screen, sound or video recording is made unless you and your child agree to it separately below.

I am the parent or guardian of the tester and I agree to their taking part.
Guardian name: ________________  Signature: ________________  Date: ________  Contact for questions: ________________

Separate agreement to a screen recording (optional; the default is none).  Yes [ ]   No [ ]   Initials: ______

## 7. "What would change our mind" table

Before the round, tick one box in each row: observable this round, or not covered. Rows not covered carry to the next round. The probe column says where in the script the row can be settled.

A single round never removes a feature by itself. A change of mind needs the stated observation in at least two testers of the same band, or in one round plus the diary or self-use record. The owner records the ruling in the owner decision list with what was observed.

| Requirement | What would change our mind | Probe in this script | Observable this round | Not covered |
|---|---|---|---|---|
| FR-ENT-01 | Testers who see no plan screen begin working just as quickly (CR-001). | Task 1: N01 and interview question 1 | [ ] | [ ] |
| FR-ENT-02 | Testers do not see a subject in re-ask prompts, or cannot recognise their own entries from the date and plan text alone; then add an optional label on the Ledger screen, never on the path (OQ-023). | Task 3 and interview question 5 | [ ] | [ ] |
| FR-PLN-01 | Most testers overwrite the plan or ignore it entirely, or testers who see no plan screen begin working just as quickly (CR-001). | Task 1: what the tester does on the plan screen | [ ] | [ ] |
| FR-PLN-02 | Testers find the pre-fill not what they meant, intrusive or confusing more often than helpful (CR-002). | Task 3: the pre-filled plan | [ ] | [ ] |
| FR-OPN-01 | The card is felt as a delay, or does not change how testers describe starting; then remove it (CR-003, OQ-019). | Task 3: N01 and the paraphrase probe | [ ] | [ ] |
| FR-OPN-02 | Testers cannot say what a step is or how long remains, or the extra text raises abandonment (CR-004). | Task 1: N03, N06, N07 | [ ] | [ ] |
| FR-OPN-05 | Testers who use the breathing offer call it a delay or patronising, or agitated testers do not use it; keep it only if they choose it (CR-005). | Tasks 1 and 3: used, skipped or ignored; interview | [ ] | [ ] |
| FR-OPN-06 | Guessed minus actual duration does not differ with and without progress shown (CR-017). | Task 1: N06 | [ ] | [ ] |
| FR-BLK-02 | Testers cannot find the exit within a few seconds (CR-018). | Task 2 and the block: N09 exits used | [ ] | [ ] |
| FR-BLK-03 | Pausing is used to avoid the block, or confuses testers (OD-02). | Task 1 and Task 2: use of Pause; interview | [ ] | [ ] |
| FR-CLS-01 | Typing blocks completion, or testers answer well in thought and later recall equally well (CR-006, OQ-011, OQ-012). | Tasks 1 and 3: N08 and N13 | [ ] | [ ] |
| FR-CLS-05 | Marking feels like judging, or testers skip it consistently (CR-007). | Task 3: marked or unmarked; interview question 4 | [ ] | [ ] |
| FR-LED-02 | Testers ask for a count to feel progress; log it and its effect, do not build (CR-008). | Interview: any request heard, word for word | [ ] | [ ] |
| FR-LED-03 | Testers do not return for re-asks, or re-asks feel like a pile waiting (CR-009, OQ-014). | Interview question 7, for returning testers | [ ] | [ ] |
| FR-LED-04 | Testers who get easier questions learn nothing from them or feel patronised (CR-011). | Task 3 and interview | [ ] | [ ] |
| FR-LED-05 | Testers feel surprised or neglected without a count (CR-010). | Task 3 and interview | [ ] | [ ] |
| FR-AGE-03 | Testers cannot tell any difference between bands, or picker use causes abandonment; then remove it (CR-013). | N04, only if the picker flag is on | [ ] | [ ] |
| FR-CPY-01 | Testers cannot paraphrase the instructions after one reading (CR-016). | Paraphrase probes (N07) | [ ] | [ ] |
| FR-CUE-01 | Testers want different times on different days (CR-012). | Interview question 6 | [ ] | [ ] |
| NFR-N12 | A TalkBack or large-font tester cannot finish a session without help (CR-021). | Task 1 for T and L testers: N09 | [ ] | [ ] |
| NFR-N13 | Typing blocks completion, or testers answer well in thought and later recall equally well (CR-006). | Task 3: N13 | [ ] | [ ] |

## 8. Round sheet (once per round)

| Tester ID | Age band | Mode (none, T, L) | Task 1 done | Task 2 done | Task 3 done | Task 4 done | SUS result |
|---|---|---|---|---|---|---|---|
| | | | | | | | |
| | | | | | | | |
| | | | | | | | |
| | | | | | | | |
| | | | | | | | |
| | | | | | | | |

Ordered problem list: for each entry write the screen, the quote or action, and how many testers.

| Order | Screen | Quote or action | Testers (of n) |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |
| 4 | | | |
| 5 | | | |

The report goes in the round record for R3, with the tag, dates, the tester table, the N-series values with denominators, SUS with its interval, the ordered problem list, the answers to the table in section 7, the open questions answered, and what the owner decided. Findings that contradict an invariant stop the release until the owner rules.
