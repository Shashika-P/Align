# 20 - Traceability matrix

Status: APPROVED by the owner on 2026-10-22 (section A of Checkpoint 3). Requirement text lives in the files listed in `00-index.md`. This file maps register IDs to requirement IDs. OD-12 was accepted with one addition, recorded under A0 and A1.

Legend: [M] Must, [S] Should, [C] Could, [W] Won't in v1. DP = design principle (no evidence basis). RUL-n = owner ruling n. OD = owner decision.

## A0. Changes applied since Checkpoint 2

| Change | IDs |
|---|---|
| Re-asks need a typed attempt first (a few words is valid, skippable per item). The original is revealed after the attempt; marking is optional. Cites ES-02 and EV-005/006 (self-marking unreliable). | FR-CLS-05, SC-03, NFR-N13 (also covers re-ask time) |
| Small re-ask cap; value is an owner decision. | FR-LED-05, OD-05 |
| New: the sentence shown on the re-entry card is excluded from that session's re-asks. | FR-LED-08 |
| Opening phase is a re-entry card: last closing sentence plus the plan, 10 seconds or less, no retrieval, no claim. The 10 s is owner-set and labelled "not evidence-based". Real retrieval lives only in the closing re-asks. | FR-OPN-01, FR-OPN-06, SC-02, OQ-019 |
| Silent segment marks (proximal goals): Could, DP, no interaction. Bandura & Schunk is "not re-verified" (BC-14). | FR-BLK-07 [C], OD-11 |
| Break card for blocks of 50+ minutes is removed. Pause covers rest; the threshold is unsourced (BC-02, ES-09). | RMV-15, FR-BLK-06, OD-11 |
| Touch targets: 24 logical px is the Must floor; 48 dp is the Should default, labelled convention, not evidence. | NFR-ACC-01 [M], NFR-ACC-05 [S] |
| One palette ships, no palette setting. Aurora, grain, vignette have explicit KEEP/REMOVE defaults. | FR-VIS-01..04, DR-08, OD-13 |
| Android and Google Play only for v1; iOS and Apple Kids Category deferred. | CON-20, OOS-02 |
| Needed to enforce the new rules: prohibited-topic copy lint, no-streak construct test. | NFR-CPY-02, NFR-TST-10 |
| OD-12 accepted: ladder advances only on "I remembered it", resets only on "did not remember"; an unmarked or skipped item holds its position. Addition: a held item returns no sooner than its current interval. | FR-LED-03 |
| New owner decisions. | OD-11, OD-12, OD-13 |

## A1. Candidate requirements (CR) to requirements

| CR | Implemented by | Note |
|---|---|---|
| CR-001 | FR-PLN-01, FR-PLN-03, NFR-TST-08 | |
| CR-002 | FR-PLN-02 | |
| CR-003 | FR-OPN-01, FR-OPN-06, RMV-13 | Changed by owner ruling: re-entry card, no retrieval. The dossier text is superseded. |
| CR-004 | FR-OPN-02 | |
| CR-005 | FR-OPN-05, RMV-03 | |
| CR-006 | FR-CLS-01, FR-CLS-02, NFR-N13 | |
| CR-007 | FR-CLS-05 | Changed: typed attempt before reveal; marking optional. |
| CR-008 | FR-LED-01, FR-LED-02, FR-LED-07, NFR-TST-06 | |
| CR-009 | FR-LED-03 | Extended: unmarked or skipped items hold position and return no sooner than the current interval (OD-12, accepted). |
| CR-010 | FR-LED-05, FR-LED-06 | Cap value is OD-05. |
| CR-011 | FR-LED-04 | |
| CR-012 | FR-CUE-01..03, EI-01 | |
| CR-013 | FR-AGE-03, FR-AGE-04, FR-AGE-05, NFR-N04 | Flag-off; the dossier's "ships only if" is the enabling condition. |
| CR-014 | FR-AGE-04, NFR-PRV-02 | |
| CR-015 | RC-01..05, NFR-TST-09 | Android and Play only (CON-20). |
| CR-016 | FR-CPY-01, NFR-N07 | |
| CR-017 | FR-OPN-06, NFR-N06 | |
| CR-018 | CON-03, CON-07, FR-BLK-02, FR-BLK-03, NFR-TST-05 | Tension with ICO Standard 5 resolved by RUL-1. |
| CR-019 | NFR-ACC-01, NFR-ACC-05, NFR-N05, NFR-N11 | |
| CR-020 | CON-17, NFR-ACC-04, EI-05 | |
| CR-021 | NFR-N12, NFR-ACC-02, NFR-ACC-03 | |
| CR-022 | NFR-N01..N13, NFR-REL-01, CON-01 | Moderated rounds are specified in `50-test-plan.md`. |
| CR-023 | NFR-CPY-01, NFR-CPY-02, ARC-04, RC-01, NFR-TST-04, NFR-TST-07 | |
| CR-024 | CON-02, FR-BLK-02 | |
| CR-025 | CON-01, NFR-TST-09 | |

No CR is deferred. Under-13 is deferred through RM-10, not through a CR.

## A2. Removals (RM) to removal requirements

| RM | Removal requirement | Verified by |
|---|---|---|
| RM-01 | RMV-01 | NFR-CPY-02 |
| RM-02 | RMV-02 | NFR-CPY-02 |
| RM-03 | RMV-03 (see FR-OPN-05) | Inspection of the default phase list |
| RM-04 | RMV-04 | CL-01, CL-02, CL-03 |
| RM-05 | RMV-05 | NFR-CPY-02 |
| RM-06 | RMV-06 | NFR-CPY-02 |
| RM-07 | RMV-07 | Inspection of Settings and Start (FR-SET-01) |
| RM-08 | RMV-08 | NFR-TST-06; code-search check for fitted-parameter and dashboard modules |
| RM-09 | RMV-09 | CL-05, NFR-CPY-02 |
| RM-10 | RMV-10 | CON-15, RC-02 |
| RM-11 | RMV-11 | FR-AGE-03, tested both ways |
| RM-12 | RMV-12 | NFR-CPY-02 and inspection |
| RM-13 | RMV-13 | FR-OPN-01 widget test (no sentence means no card) |
| RM-14 | RMV-14 | NFR-CPY-02, FR-AGE-06 |

Removals that did not come from the RM register:
- RMV-15: the 50+ minute break card (RJ-003, BC-02).
- FR-VIS-01: three palettes and the palette setting. FR-VIS-03: grain.
- CL-01..CL-10 (and any added in `14-removed-cleanup.md`): cleanup.

## A3. Rejected list (RJ) to requirements

| RJ | Maps to |
|---|---|
| RJ-001 strategic-resource reflection | OOS-01 |
| RJ-002 generic drills on the study path | RMV-04, CL-02 |
| RJ-003 Pomodoro-style breaks | RMV-15, FR-BLK-06 |
| RJ-004 willpower as a depleting resource | OOS-01 |
| RJ-005 streaks, XP, leagues | CON-10, NFR-TST-10 |
| RJ-006 app blocking | CON-02, NFR-TST-09 |
| RJ-007 network, accounts, analytics | CON-01, NFR-TST-09 |
| RJ-008..016 (RJC-01..09) | RMV-05 (RJC-01); RMV-02, RMV-06 (RJC-02); RMV-01 (RJC-03); RMV-06 (RJC-04); RMV-08 (RJC-05..08); RMV-12 (RJC-09) |

## A4. Invariants and product rules to enforcing tests

| Rule | Enforcing test | Supporting requirements |
|---|---|---|
| INV-1 (amended) | NFR-TST-01 | CON-03, FR-OPN-03, FR-OPN-04, FR-BLK-03 |
| INV-2 | NFR-TST-02 | FR-LED-03, FR-LED-04 |
| INV-3 | NFR-TST-03 | FR-CLS-06 |
| INV-4 | NFR-TST-04, NFR-CPY-01 | CON-06 |
| INV-5 | NFR-TST-05 | CON-07 |
| INV-6 | NFR-TST-06 | CON-08, CON-13 |
| INV-7 | NFR-TST-07, NFR-CPY-01 | CON-09, RC-01 |
| No streaks | NFR-TST-10 | CON-10 |
| Two required interactions (ceiling) | NFR-TST-08 | CON-11, ARC-06 |
| Record-not-claim | NFR-CPY-01 (Permitted-kind check) | CON-12 |
| Never aggregate | NFR-TST-06, DR-01 schema test | CON-13 |
| No network, accounts or analytics | NFR-TST-09 | CON-01 |
| Locks only itself | NFR-TST-09, inspection | CON-02 |
| No effect size or research statement (PS-10) | NFR-CPY-01 (pattern check) | CON-14 |

## A5. Permitted statements (PS) to requirements

| PS | Used by |
|---|---|
| PS-01 | FR-OPN-01, FR-LED-07, FR-EXP-03 |
| PS-02 | FR-OPN-02 |
| PS-03 | FR-CLS-01, FR-CLS-05, FR-CPY-01 |
| PS-04 | CON-02, FR-BLK-02 |
| PS-05 | FR-SET-01 |
| PS-06 | FR-AGE-04 |
| PS-07 | FR-OPN-05 |
| PS-08 | FR-CLS-05 |
| PS-09 | FR-CUE-01 |
| PS-10 | CON-14 (prohibited) |

## A6. Usability proxies and open questions

- N-01..N-12 map one-to-one to NFR-N01..NFR-N12. N-13 is new (NFR-N13: closing sentence plus re-ask time).
- OQ mapping:
  - OQ-001 -> FR-PLN-01, FR-OPN-01
  - OQ-002 -> `50-test-plan.md`
  - OQ-003 -> OD-09
  - OQ-004..009 -> RC-02
  - OQ-010 -> RC-06
  - OQ-011, OQ-012 -> FR-CLS-02, FR-CLS-05, NFR-N13
  - OQ-013 -> FR-OPN-05
  - OQ-014 -> FR-LED-03, FR-LED-05, FR-LED-06
  - OQ-015 -> FR-AGE-03, FR-AGE-05
  - OQ-016 -> CON-17, NFR-ACC-04
  - OQ-017 -> deferred (RMV-10)
  - OQ-019 -> FR-OPN-01 (now: does the re-entry card change time-to-start or how testers describe starting)
  - OQ-020 -> closed: re-asks are in the closing step

## A7. Evidence basis of the requirements that carry weight

| Requirement | Basis | Reliability |
|---|---|---|
| FR-PLN-01 | ES-04, ES-05 | Relayed; child evidence is experimenter-guided. ES-28 is unverified and not relied on. |
| FR-CLS-02, FR-CLS-05 | ES-02, ES-01, EV-005, EV-006 | Relayed; one small adolescent sample; a teacher-led effect applied to self-directed use (untested). |
| FR-LED-03 | ES-03, ES-18 | Relayed and verified; effect small and heterogeneous, adults only. |
| FR-OPN-01 | Design principle | No evidence claimed. |
| FR-OPN-05 | ES-12 (verified null), ES-25 (relayed) | Offered only; no benefit claimed. |
| FR-CUE-01 | EV-076 | Adult data, grade B. |
| FR-CPY-01 | ES-15 | Verified, ages 14-17. |
| FR-BLK-06, RMV-15 | ES-09 | Verified; "no evidence of benefit", not "harm". |
| NFR-ACC-01 | UX-010 | Standard (grade D). |
| NFR-ACC-05 | Convention | Labelled as such. |

Design-principle or owner-ruling only: FR-ENT-*, FR-BLK-01/04/05/07, FR-SET-01, FR-WHY-*, FR-HSC-*, FR-EXP-*, FR-VIS-*, CL-*, ARC-*, NFR-MNT-*, CON-15, CON-20. No requirement depends on ES-26..ES-30.

## A8. Changes after the gap analysis (2026-10-22)

| Change | IDs |
|---|---|
| INV-2 re-scoped to the re-ask ladder (a rung rises only after "I remembered it"); INV-3 re-scoped to the session end (FR-CLS-06). `staircase.dart` is removed, so NFR-TST-02 and NFR-TST-03 test the ladder and the closing order. | CON-04, CON-05, NFR-TST-02, NFR-TST-03 |
| "Aggregate" defined precisely. Existing aggregates removed: `session_count`, per-protocol use counts, "Total minutes committed" (to confirm). | CON-13, FR-LED-09, DR-02, NFR-TST-06 |
| Mood (buzzing / foggy) and the sport palette removed; neutral palette only. | RMV-16, FR-VIS-01, DR-08 |
| `onboarding_screen.dart` removed. | RMV-17, FR-WHY-02, SC-01 |
| Cue notification body is the person's own last plan only, with private lock-screen visibility. | FR-CUE-02, OD-14 |
| A skipped re-ask item reveals nothing in the closing flow. | FR-CLS-05, OD-15 |
| Platform folders (ios, macos, linux, windows, web) are unsupported; deletion deferred. | CON-20, CL-11, OOS-02 |
| Notifications port for `cue.dart`. | ARC-02 |
| WP0 no longer includes a commit step (v6.0-v7.0 are committed, 448dba5). | 40-build-plan.md |
| Plan pre-fill comes from the last plan, not the last closing sentence. CR-002 changed. | FR-PLN-02, DR-09, FR-LED-08, FR-OPN-01, FR-CUE-02 |
| Superseded by OD-16 below: no subject label is derived or stored. | FR-ENT-02 |
| Settings carries the "Your sentences" link so the Ledger screen is reachable; reachability tested. | FR-SET-01, FR-LED-07, NFR-TST-11 |
| Mood and sport palette (RMV-16), onboarding (RMV-17) added to the removal list. | RMV-16, RMV-17 |
| OD-16: router, taxonomy, first-move suggestions and subject label removed by default. Ledger entries carry a plan snapshot; re-ask prompts show the date and the plan text. | FR-ENT-02 (rewritten), RMV-18, FR-LED-01, FR-CLS-05, DR-01, DR-02, DR-09, SC-01, SC-03, OQ-023 |
| "Skip these" control skips all due re-asks at once, with no required interaction. | FR-CLS-05, SC-03, NFR-TST-08, NFR-N13 |
