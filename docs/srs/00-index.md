# Align SRS - index

Software requirements specification for Align v1 (Android and Google Play only). Trimmed IEEE 29148 structure. Written 2026-10-22 from the Phase 1-4 research dossier and the owner's rulings. Research is finished; this document set contains no new research.

## 1. Reading order and status

| File | Contents | Status |
|---|---|---|
| 00-index.md | This file: reading order, glossary, legend, owner decisions | written |
| 10-constraints.md | CON- | written |
| 11-functional.md | FR- (full text) | written |
| 12-nonfunctional.md | NFR- | written |
| 13-data-interfaces.md | DR-, EI- | written |
| 14-removed-cleanup.md | RMV-, OOS-, CL- | written |
| 15-scenarios.md | SC- | written |
| 16-release-arch.md | RC-, ARC- | written |
| 20-traceability.md | CR / RM / RJ / INV / PS / N to requirement IDs | approved |
| 30-gap-analysis.md | Per-module KEEP / CHANGE / REMOVE / NEW | accepted, provisional until WP0 |
| 40-build-plan.md | Vertical-slice work packages | written (WP1 split, step 0) |
| 50-test-plan.md | Moderated rounds, OQ mapping | written |
| CLAUDE.md.draft | Proposed repo CLAUDE.md | written |

Section 1-3 of the IEEE structure (purpose, scope, users, product perspective) is covered here and in `10-constraints.md`: Align is an offline Android study-session app. The person plans one first move, studies in a locked block, and closes by writing one sentence of their own. Earlier sentences are re-asked later. Users are people aged 13 and over studying on their own. Stakeholders: the owner (product decisions), student testers, and Google Play (policy).

## 2. Requirement format

Every requirement has: ID and priority in the heading, then **Shall** (the statement), **Rationale**, **Source** (register IDs, `DP` for design principle, `RUL-n` for an owner ruling), **Acceptance** (decidable by a test or a tester), **Verification** (method), **INV check**, and **Would change our mind** where the dossier gives one.

Priority (MoSCoW): [M] Must, [S] Should, [C] Could, [W] Won't in v1.

Verification methods: *unit test*, *widget test*, *flow-walk test* (a widget test that walks the real navigation graph), *copy-lint test*, *inspection* (a person reads code, manifest or document), *moderated user test*.

Evidence tags in the dossier: *verified from primary*, *relayed*, *unverified*. No requirement rests on ES-26..ES-30 alone. No effect size appears in app copy. A requirement with no evidence basis says `DP`.

## 3. Glossary

- **Aggregate**: any figure that combines values across more than one entry or session (sum, count, average, minimum, maximum, rate, streak length, rank, percentile). A per-entry date, or the number of days since one entry's date, is not an aggregate. A transient in-memory counter used only to enforce a per-session limit is allowed if it is never stored or shown.
- **AgeProfile**: a data-driven policy object holding session lengths, wording set and closing-question format. One profile ships in v1.
- **Closing question**: the step after the block asking the person to write one sentence of their own.
- **Held item**: a re-ask item that was skipped or answered without marking. Its ladder rung does not change.
- **Ledger**: the person's own sentences with dates, stored on the device. Never summed or counted.
- **Locked block**: the timed study period during which this app (only) is locked.
- **Plan snapshot**: the plan text in force when a Ledger sentence was written, stored with that entry and shown in re-ask prompts (OD-16).
- **Opening phase [OD-01]**: the step between plan and block. In v1 it is a re-entry card. Placeholder term; see OD-01.
- **Re-ask**: in the closing step, an earlier Ledger sentence asked again after its interval.
- **Re-entry card**: a card showing the last closing sentence and the plan for 10 seconds or less. No retrieval, no claim.
- **Required interaction**: an input the person cannot leave alone or skip, and that is not pre-filled. At most two (one before the work, one after).
- **Rung**: a step on the fixed expanding re-ask ladder. Rung 0 is a sentence just written.
- **Segment mark**: a silent visual division of the block (Could).
- **Skip** leaves a step without recording anything. **Exit** leaves the app flow.

## 4. Invariants (as re-scoped)

INV-1 (amended): opening-phase [OD-01] steps cannot be paused and are individually skippable; the locked block can be paused with no loss of progress. INV-2 (re-scoped): a re-ask ladder rung rises only after "I remembered it". INV-3 (re-scoped): a session ends on its easiest item. INV-4: no judging copy, nothing red, no exclamation marks, no banned words. INV-5: a working exit on every screen. INV-6: no comparison. INV-7: no performance claim. Full text in `10-constraints.md`.

## 5. Owner decisions (OD)

| OD | Decision | Status and default |
|---|---|---|
| OD-01 | Positioning and terminology: "opening phase [OD-01]" is a placeholder; the evidence supports plan, lock and own-sentence recall more than a "warm-up". | Open. Every use is tagged `[OD-01]` for one find-and-replace. Terminology depends on: tagline and store listing, Why-screen text, phase labels in `phase_guide`, protocol names, the shortcut label, the cue notification text, export title, docs and `CLAUDE.md`, and this glossary. |
| OD-02 | Study-block pause: lock released while paused, paused time does not count, resume restores the exact position. | Default approved; stays flagged until user-tested. |
| OD-03 | The sport track (non-study protocols, `TRACKS_DESIGN.md`) is out of the v1 build and preserved in a git tag. | Default. |
| OD-04 | Enable the first-run age picker. | Open; decided after OQ-015. Off by default. |
| OD-05 | Re-ask cap per session ("small"). | Open. Provisional value is the current build's, recorded in WP0, labelled not evidence-based. |
| OD-06 | Provisional N-series targets. | Open until after the first moderated round. Acceptance until then: no worse than the WP0 baseline. |
| OD-07 | Keep the home shortcut and film-strip export (Could). | Resolved 2026-10-25: NOT in v1. WP8 skipped; code removed in WP9, recoverable from tags `sport-track-v7` and `srs-wp7`. FR-HSC-01/02, FR-EXP-01..03, EI-02, EI-03 and FR-BLK-07 are marked not built. |
| OD-08 | Android backup setting; privacy-policy URL hosting. | Open. |
| OD-09 | Revenue or sustainability model (OQ-003). | Outside the SRS. |
| OD-10 | Under-13 re-entry (dossier section 5 criteria). | Deferred. |
| OD-11 | Silent segment marks (Could, DP, no interaction) are allowed; the break card for blocks of 50+ minutes is removed (pause covers rest; the 50-minute threshold is unsourced). | Default. |
| OD-12 | Re-ask ladder: rises only on "I remembered it"; resets only on "did not remember"; an unmarked or skipped item holds its rung and returns no sooner than its current interval. | Accepted. |
| OD-13 | Visual craft. Palette part closed: neutral only; Mood and the sport palette removed. | Aurora (conditional), grain (removed), vignette (conditional) stand as proposals; the WP0 side-by-side decides. |
| OD-14 | Notification body is the person's own last plan text only (never a closing or Ledger sentence), requested with private lock-screen visibility. Android users can override lock-screen privacy, so "private" is the default, not a guarantee. | Confirmed 2026-10-22. |
| OD-15 | A re-ask item the person skips reveals nothing in the closing flow (the Ledger screen still shows their own sentences). | Accepted 2026-10-22. |
| OD-16 | Subject label and intent router: the router, `taxonomy.json` (419 keywords), `first_moves.dart` suggestions and the derived subject label were built to pick a warm-up protocol from text typed on Start. Start now has no field and protocols collapse to the study path. Re-ask prompts use the date and the plan text saved with the entry ("On 3 Oct you planned: ..."). | Default: REMOVE all four. WP0 verifies the preconditions in `30-gap-analysis.md` section 8 before anything is deleted; the owner approves after the WP0 report. |

## 6. Open questions

OQ-001..OQ-017 are as in the dossier (section 10). Added during the SRS: OQ-018 Sinhala and Tamil are not researched; OQ-019 does the re-entry card change time-to-start or how testers describe starting; OQ-020 closed (re-asks are in the closing step); OQ-021 whether the home shortcut skips the plan step; OQ-022 whether `GAME_LAYER.md` contains streak-like mechanics; OQ-023 whether testers miss a subject label in re-ask prompts. Open questions are kept separate from requirements.

## 7. Change log

- 2026-10-22: Checkpoint 2 and 3A approved. Gap-analysis facts applied: Mood and the sport palette removed; staircase removed and INV-2/INV-3 re-scoped; aggregates identified and CON-13 defined precisely; onboarding removed; cue notification body redefined (FR-CUE-02, OD-14); platform folders marked unsupported (CL-11).
- 2026-10-22 (later): OD-14 confirmed, OD-15 accepted, INV-2 latch clause retired. Plan pre-fill now comes from the last plan, not the last closing sentence (FR-PLN-02, CR-002 changed). Subject capture defined (FR-ENT-02): the label was to be derived from the plan text, never asked (superseded the same evening by OD-16: no label at all). Settings gained the Ledger link (FR-SET-01). `15-scenarios.md` was written (it did not exist yet). README stays untouched; Claude Code applies CL-11 in WP0.
- 2026-10-22 (evening): 12-15 accepted. "Skip these" control added to re-asks (FR-CLS-05, SC-03, NFR-TST-08, NFR-N13). OD-16 added: router, taxonomy, first-move suggestions and subject label removed by default; re-ask prompts use the date and the plan snapshot (FR-ENT-02, FR-LED-01, DR-01, RMV-18).
- 2026-10-25: WP0 to WP7 and WP9 built (tags `srs-wp0` to `srs-wp7`, `srs-wp9`). WP8 skipped (OD-07). In code, `FakeClock` in this SRS means `StepClock`. Widget, export and shortcut requirements marked not built in v1.
