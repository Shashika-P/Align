# 14 - Removed, out of scope, and cleanup (RMV-, OOS-, CL-)

Format and legend: see `00-index.md`. RMV-01..RMV-14 map one-to-one to RM-01..RM-14. RMV-15..RMV-18 come from owner decisions. Each release names what it removed (NFR-MNT-02). Verdicts per module are in `30-gap-analysis.md`.

## Removed (RMV-)

### RMV-01 [M] Remove physiology claims and copy
- **Shall:** The app shall contain no statement about HRV, vagal tone, the nervous system, or "6 breaths per minute is optimal".
- **Rationale:** HRV cannot be measured without a sensor and its transfer to cognition is unestablished; the optimal-rate claim is unverified.
- **Source:** RM-01, EV-058, EV-059, ES-12, RJC-03.
- **Acceptance:** NFR-CPY-02 passes; a search of `strings.dart` and `protocols.json` finds none.
- **Verification:** copy-lint test.
- **INV check:** INV-7.

### RMV-02 [M] Remove chemistry copy
- **Shall:** The app shall contain no statement about dopamine, BDNF, cortisol or acetylcholine.
- **Rationale:** No app lever exists for these.
- **Source:** RM-02, RJC-02.
- **Acceptance:** NFR-CPY-02 passes.
- **Verification:** copy-lint test.
- **INV check:** INV-7.

### RMV-03 [M] Shrink breathing from a default phase to an optional offer
- **Shall:** Breathing shall not be a default or required phase; it shall be the optional offer in FR-OPN-05.
- **Rationale:** The adolescent app trial was null (ES-12).
- **Source:** RM-03, ES-12, ES-25, CR-005.
- **Acceptance:** The default phase list contains no breathing step; the flow-walk reaches breathing only through the optional link.
- **Verification:** widget test; inspection.
- **INV check:** INV-1.

### RMV-04 [M] Remove generic drills and puzzles from the study path
- **Shall:** The Corsi task (`lib/activation/`, `activation_view.dart`, `grid_painter.dart`), the drills (`aim_hold`, `go_no_go`, `lights_out`, `multi_object`, `occlusion`, `pursuit_head`, `tempo_sync` and their views), `tap_scorer.dart`, `staircase.dart`, `library_screen.dart`, and any "quick reaction trial" shall be removed from the v1 build.
- **Rationale:** The first user: "like a puzzle, no user guidance, takes way too much time". Warm-up in the domain of the work, not generic tasks. The reaction-trial idea was not researched and has no support.
- **Source:** RM-04, RJ-002, CL-01, CL-02, CL-03.
- **Acceptance:** None of the listed files or their tests remain in the v1 tree; `protocols.json` references none of the removed mechanics; analyze and test are clean.
- **Verification:** inspection; unit test.
- **INV check:** INV-7.

### RMV-05 [M] Remove the phone-presence line
- **Shall:** The app shall contain no phone-presence or "brain drain" statement.
- **Rationale:** Failed replications and a null meta-analysis (pooled d = -0.02).
- **Source:** RM-05, ES-13, RJC-01.
- **Acceptance:** NFR-CPY-02 passes.
- **Verification:** copy-lint test.
- **INV check:** INV-7.

### RMV-06 [M] Remove exercise, sleep and caffeine prescriptions
- **Shall:** The app shall contain no exercise, sleep or caffeine prescription or cut-off hour.
- **Rationale:** No evidence of an effect on a study session at these timescales; adolescent applicability unknown.
- **Source:** RM-06, ES-14, EV-056, EV-062, EV-063, RJC-02, RJC-04.
- **Acceptance:** NFR-CPY-02 passes.
- **Verification:** copy-lint test.
- **INV check:** INV-7.

### RMV-07 [M] No morning/evening self-report in v1
- **Shall:** v1 shall have no morning/evening self-report; the reminder time setting suffices.
- **Rationale:** An extra decision for a weak gain.
- **Source:** RM-07, AD-05, UX-001.
- **Acceptance:** No such control exists on Start, Plan or Settings.
- **Verification:** widget test; inspection.
- **INV check:** CON-11.

### RMV-08 [M] Remove learned difficulty, fitted spacing and similar
- **Shall:** The app shall contain no learned difficulty target (85% rule), per-user fitted spacing, personalised notification timing, cross-subject interleaving, or usage dashboard.
- **Rationale:** The 85% figure is a theorem with no human data; fitted spacing needs far more data than one student gives; interleaving of sentences across subjects could hurt (words d = -0.39); dashboards add optimisation pressure.
- **Source:** RM-08, EV-071, EV-074, EV-076, ES-08, RJC-05..RJC-08.
- **Acceptance:** A code search finds no fitted-parameter, interleaving or dashboard module; the aggregate test passes (NFR-TST-06).
- **Verification:** unit test; inspection.
- **INV check:** INV-6.

### RMV-09 [M] Remove evidential claims from Maister-derived statements
- **Shall:** No statement shall present Maister's waiting propositions as evidence. The behaviours (explain, show time left, offer a way past) remain as design principle.
- **Rationale:** Maister states hypotheses; one recent n = 410 study exists.
- **Source:** RM-09, UX-006, BC-11.
- **Acceptance:** No such claim in the app or docs after CL-05; NFR-CPY-02 passes.
- **Verification:** copy-lint test; inspection.
- **INV check:** INV-7.

### RMV-10 [M] Under-13 support is not in v1
- **Shall:** The app shall have no under-13 path (CON-15).
- **Rationale:** No evidence for self-directed retrieval, typing or reading level below 13; the legal reading is open.
- **Source:** RM-10, RUL-4, dossier section 5.
- **Acceptance:** RC-02 declaration and copy are consistent with 13+.
- **Verification:** inspection.
- **INV check:** none.

### RMV-11 [M] Shrink the age picker to flag-off
- **Shall:** The age picker shall be disabled by default behind a flag (FR-AGE-03).
- **Rationale:** An extra decision and a Play declaration cost.
- **Source:** RM-11, CR-013.
- **Acceptance:** FR-AGE-03 acceptance.
- **Verification:** widget test.
- **INV check:** CON-11.

### RMV-12 [M] Remove worry-writing and exam-anxiety features
- **Shall:** The app shall contain no worry-writing or exam-anxiety prompt or feature.
- **Rationale:** The replication status of the underlying study is unverified and harm risks are unstudied.
- **Source:** RM-12, RJC-09.
- **Acceptance:** No such screen or string exists.
- **Verification:** copy-lint test; inspection.
- **INV check:** INV-7.

### RMV-13 [M] The generic warm-up when no Ledger sentence exists is replaced by skipping the phase
- **Shall:** When no closing sentence exists, the opening phase [OD-01] shall be skipped entirely (FR-OPN-01).
- **Rationale:** A generic warm-up has no support and was the first user's complaint.
- **Source:** RM-13, CR-003.
- **Acceptance:** SC-01 shows no card in a first session.
- **Verification:** widget test.
- **INV check:** INV-1.

### RMV-14 [M] Remove "attention span = age in minutes"
- **Shall:** No copy or default shall use an age-in-minutes attention rule.
- **Rationale:** No empirical basis found.
- **Source:** RM-14, Phase 2 attention-span verdict.
- **Acceptance:** NFR-CPY-02 passes; no session-length default is derived from age.
- **Verification:** copy-lint test; inspection.
- **INV check:** INV-7.

### RMV-15 [M] Remove the break card for blocks of 50 minutes or more
- **Shall:** The app shall contain no break card, break prompt or timed break at any block length (FR-BLK-06). Pause covers rest.
- **Rationale:** Micro-breaks showed no evidence of benefit for cognitive tasks; the 50-minute threshold is unsourced.
- **Source:** RJ-003, ES-09 (verified), BC-01, BC-02, OD-11.
- **Acceptance:** FR-BLK-06 acceptance.
- **Verification:** unit test; inspection.
- **INV check:** INV-4.

### RMV-16 [M] Remove Mood and the sport palette
- **Shall:** The Mood selection (buzzing / foggy), the buzzing, foggy and sport palettes, and the Mood keying in `session.dart` and `theme.dart` shall be removed. The neutral palette remains (FR-VIS-01).
- **Rationale:** Mood adds a decision before study; the sport track is out of v1 (OD-03); four palettes multiply contrast checks.
- **Source:** owner decision 2026-10-22; OD-03, OD-13 (palette part closed), RM-07.
- **Acceptance:** No `Mood` type or sport palette in `lib/`; DR-08 holds.
- **Verification:** inspection; unit test.
- **INV check:** CON-11.

### RMV-17 [M] Remove the onboarding screen
- **Shall:** `onboarding_screen.dart` and any first-run flow shall be removed. Anything worth keeping moves to the Why screen, which is never forced (FR-WHY-02).
- **Rationale:** SC-01 has no onboarding; setup friction is a top abandonment cause.
- **Source:** owner decision 2026-10-22; MG-005, CON-11.
- **Acceptance:** The first-session flow-walk (SC-01) visits no onboarding route; the onboarding-seen flag is dropped in migration (DR-02).
- **Verification:** flow-walk test; inspection.
- **INV check:** CON-11.

### RMV-18 [M] Remove the intent router, taxonomy, first-move suggestions and subject label (OD-16)
- **Shall:** `intent_router.dart`, `assets/data/taxonomy.json` (419 keywords), `first_moves.dart` suggestions, the recents store (`recents.dart`, unless reduced to the one-record last-plan store) and the derived subject label shall be removed, with their tests (`intent_router_test.dart`, `first_moves_test.dart`) and `docs/INTENT_ROUTER.md` marked superseded. The neutral default first move shall be one string in `strings`.
- **Rationale:** They were built to pick a warm-up protocol from text typed on Start. Start has no field and protocols collapse to the study path.
- **Source:** OD-16, RM-04, FR-ENT-02.
- **Acceptance:** FR-ENT-02 acceptance holds. WP0 reported the deletion preconditions (`30-gap-analysis.md` section 8) and the owner approved before deletion.
- **Verification:** inspection; unit test.
- **INV check:** none.

## Out of scope (OOS-)

### OOS-01 [W] Rejected features are not built
- **Shall:** v1 shall not build the strategic-resource-use reflection, anything resting on willpower as a depleting resource, app blocking, streaks or points, or network features. The remaining rejected candidates (RJC-01..RJC-09) are covered by RMV-01, 02, 05, 06, 08 and 12.
- **Rationale:** Each was rejected on evidence or on project rule.
- **Source:** RJ-001, RJ-004, RJ-005, RJ-006, RJ-007, ES-10, ES-27 (number unverified).
- **Acceptance:** No requirement or code adds them.
- **Verification:** inspection.
- **INV check:** INV-4, INV-6, INV-7.

### OOS-02 [W] iOS and other platforms
- **Shall:** v1 shall not support iOS, macOS, Linux, Windows or web. Apple Kids Category and the Declared Age Range API are deferred with iOS.
- **Rationale:** Scope control (CON-20).
- **Source:** CON-20, LG-007.
- **Acceptance:** README marks these unsupported (CL-11).
- **Verification:** inspection.
- **INV check:** none.

## Cleanup (CL-)

### CL-01 [M] The sport track leaves the v1 build and is preserved in a git tag
- **Shall:** Non-study protocols and sport-only drills shall be removed from the build and preserved in a git tag; `docs/TRACKS_DESIGN.md` shall be kept as an archive with a status header.
- **Rationale:** Out of v1 (OD-03); the code is recoverable.
- **Source:** OD-03, RM-04.
- **Acceptance:** The tag exists (name recorded in `docs/`); `protocols.json` and the UI contain no sport protocol.
- **Verification:** inspection.
- **INV check:** none.

### CL-02 [M] Trim the protocols and drills to the study path
- **Shall:** `assets/data/protocols.json` shall be trimmed from 22 protocols and 11 mechanics to those the study path uses; each unreferenced drill mechanic shall be deleted.
- **Rationale:** Subtraction rule; validation at load must still pass.
- **Source:** RM-04, RJ-002, ARC-03.
- **Acceptance:** `protocols.json` validates at load; no unreferenced mechanic; the release notes state protocol and drill counts before and after.
- **Verification:** unit test; inspection.
- **INV check:** none.

### CL-03 [M] Delete the reaction-trial feature
- **Shall:** The reaction-trial arousal feature shall be deleted.
- **Rationale:** RM-04; not researched.
- **Source:** RM-04.
- **Acceptance:** No reference remains in code, strings or tests.
- **Verification:** inspection.
- **INV check:** INV-7.

### CL-04 [M] `DESIGN_DOC.md` and `STORE_LISTING.md` match the app
- **Shall:** `DESIGN_DOC.md` and `STORE_LISTING.md` shall be rewritten to match the shipped app or deleted. Each claim shall map to a shipped behaviour. `STORE_LISTING.md` shall pass copy-lint.
- **Rationale:** Documents that no longer match the app mislead; the listing is a public claim.
- **Source:** CR-015, CR-023, RC-01.
- **Acceptance:** A claim-to-behaviour table is in `docs/`; copy-lint passes on `STORE_LISTING.md`.
- **Verification:** inspection; copy-lint test.
- **INV check:** INV-7.

### CL-05 [M] Apply the baseline corrections to project documents
- **Shall:** `HANDOFF.md`, `PROJECT_INSTRUCTIONS.md` and `docs/EVIDENCE_REVIEW.md` shall be corrected per BC-01..BC-18, or each rejected correction recorded.
- **Rationale:** The project documents contain claims the dossier could not verify (for example "fifty minutes", UPWIND "no main effect", Carpenter 2023, "fastest").
- **Source:** BC-01..BC-18, dossier section 6.
- **Acceptance:** Each BC has a recorded outcome (applied or rejected, with reason).
- **Verification:** inspection.
- **INV check:** INV-7.

### CL-06 [S] Audit the other design documents
- **Shall:** `docs/GAME_LAYER.md`, `LEARNING_LAYER.md`, `RELEARNING.md`, `SESSION_SHAPE.md`, `FLOW_V6.md`, `ROADMAP_V1_1.md`, `INTENT_ROUTER.md`, `PRE_MORTEM.md`, `FIRST_BUILD.md`, `UNTIL_ITS_DONE.md`, and the root `README.md` and `CHANGELOG.md` shall each be audited against RJ-005, RM-08, OD-12 and the re-entry card, and marked superseded, updated or kept in a status header. Any streak, points or similar mechanic found shall be recorded as a defect.
- **Rationale:** `GAME_LAYER.md` is unaudited; documents drift from the app.
- **Source:** RJ-005, RM-08, OQ-022.
- **Acceptance:** Each file has a status header with the audit date and result.
- **Verification:** inspection.
- **INV check:** INV-6.

### CL-07 [M] Delete assets, strings and tests of removed features
- **Shall:** Strings, audio cues (for example `cell.wav`, `lights_out.wav`; `tick.wav` to be confirmed), tests and the leftover folder `_to_delete/v6_retired` that belong to removed features shall be deleted; `tool/make_audio.py` shall stop generating removed cues.
- **Rationale:** Dead assets cost size and confuse audits. Deleting in the connected folder needs the owner's deletion permission.
- **Source:** RMV-04, NFR-MNT-02.
- **Acceptance:** No unreferenced string key, audio asset or skipped test remains.
- **Verification:** unit test; inspection.
- **INV check:** none.

### CL-08 [M] `flutter analyze` is clean
- **Shall:** `flutter analyze` shall report no issue, and no lint suppression shall exist without a written reason.
- **Rationale:** Finish what you ship; the analyze status at 448dba5 is unknown.
- **Source:** NFR-MNT-01.
- **Acceptance:** Zero issues; every `ignore` has a comment.
- **Verification:** inspection (command output).
- **INV check:** none.

### CL-09 [S] Layering clean-up
- **Shall:** Domain and engine code shall not import Flutter or a storage implementation. Only `cue.dart` (flutter_local_notifications), `haptics.dart`, `motion.dart`, `settings.dart` and `theme.dart` import Flutter-side code today; `cue.dart` shall get a notifications port and the others shall move behind their ports or into the presentation layer. The largest UI files (`protocol_runner.dart`, `lockout_screen.dart`) shall be split by responsibility.
- **Rationale:** Deterministic tests and clear module boundaries; the scope is small.
- **Source:** ARC-01, ARC-02.
- **Acceptance:** An import-lint test passes.
- **Verification:** unit test.
- **INV check:** none.

### CL-10 [M] Every feature flag has a removal criterion
- **Shall:** Each feature flag (the picker flag at least) shall have an owner, a purpose and a removal criterion written beside it.
- **Rationale:** A flag with no exit becomes permanent.
- **Source:** FR-AGE-05, NFR-MNT-02.
- **Acceptance:** A list of flags in `docs/` matches the code.
- **Verification:** inspection.
- **INV check:** none.

### CL-11 [S] Platform scaffolds are marked unsupported (README now; deletion deferred)
- **Shall:** The README shall state that `ios/`, `macos/`, `linux/`, `windows/` and `web/` are unsupported scaffolds for v1. Deleting them is deferred. Claude Code applies the README change in WP0.
- **Rationale:** CON-20; keeps the option without implying support.
- **Source:** CON-20, OOS-02; owner ruling 2026-10-22.
- **Acceptance:** The README says so; the deletion is tracked as a later item.
- **Verification:** inspection.
- **INV check:** none.
