# 40 - Build plan (work packages)

Status: proposed, 2026-10-22. For Claude Code in the desktop app, working in this repo. Work packages are **vertical slices**: each ends with something that runs. SC-01 (first session) and SC-02 (repeat session) come first so a usable app exists early. Requirement text is in `10`-`16`; scenarios in `15-scenarios.md`; verdicts per module in `30-gap-analysis.md` (provisional until WP0 confirms them).

## Rules for every session

- **One work package per session.** Start a new session for the next one.
- **Plan mode first.** Show the plan before editing. Ask before any token-heavy or long-running step (reading many files, bulk deletions, large refactors, device builds). Running `flutter analyze`, `flutter test` and `python tool/check_dart.py` is part of the definition of done and does not need asking.
- **Tests first.** Write the listed tests, watch them fail for the right reason, then implement.
- **Definition of done (every WP):** `flutter analyze` clean, `flutter test` clean, `python tool/check_dart.py` clean; the top `CHANGELOG.md` entry has a "Removed" line (ARC-05); docs touched are updated; one commit; tag `srs-wpN`.
- **Subtraction.** Each WP names what it removes; the report at the end lists it.
- **Scope.** Do only the listed requirements. Anything else found goes into the report as a question, not into the code.
- **Report at the end** (short): requirement IDs done, what was removed, anything not verified, questions for the owner.
- **Legacy code stays compiled but unreachable** until the WP that removes it, so every WP leaves the app building.
- **v3 data is never overwritten** before WP5 (ARC-09).

## Cross-cutting constraints (CON-01 to CON-20)

Constraints are not delivered by one WP; they are held by tests that exist from the WP shown and stay on for every later WP. Every WP's definition of done includes these tests passing.

| Constraint | Enforced from | By |
|---|---|---|
| CON-01 offline, no accounts, no analytics | WP1a | manifest allowlist test; no network package in pubspec |
| CON-02 locks only itself | WP1a | manifest allowlist (no accessibility or usage-stats permission) |
| CON-06 no judging copy; CON-09 no performance claim; CON-14 no research statement | WP1a (infrastructure), WP6 (transitional list empty) | copy-lint over the tagged registry |
| CON-08 no comparison; CON-10 no streaks; CON-12 record, not claim | WP1a | no-streak scan, copy-lint, flow-walk |
| CON-11 at most two required interactions | WP1a | flow-walk ceiling test |
| CON-13 never aggregate | WP1b (v4), WP5 (v3 removed) | aggregate denylist test |
| CON-15 13 and over; CON-17 audio and cues; CON-20 Android and Play only | WP1a, WP6, WP10 | AgeProfile test, cue-parity test, platform note and release checklist |
| CON-18 evidence rule; CON-19 placeholder term | WP1a onward | review of requirement text; every use tagged [OD-01] |

## Order and dependencies

| WP | Slice | Depends on |
|---|---|---|
| Step 0 | Owner copies `docs/srs/CLAUDE.md.draft` to the repo root as `CLAUDE.md` | none |
| WP0 | Ground truth and baseline (no feature code) | Step 0 |
| WP1a | Skeleton: ports, composition root, state machine, AgeProfile, tagged registry, enforcing tests, Start and Plan | WP0 |
| WP1b | SC-01 completed: block, closing, v4 save, removals | WP1a |
| WP2 | SC-02 repeat session, re-entry card, removals | WP1b, owner approval of the WP0 report (OD-16) |
| WP3 | Block robustness: pause, interruption (SC-04, SC-05) | WP1b |
| WP4 | SC-03 re-asks | WP1b, WP2 |
| WP5 | Data: v3 to v4 migration, deletion, Ledger screen | WP1b, WP4 |
| WP6 | Reminders, Settings, Why screen, copy completion | WP1b |
| WP7 | Visual craft and accessibility | WP2 |
| WP8 | Could items: shortcut, export, segment marks (SKIPPED for v1, OD-07) | WP2 |
| WP9 | Cleanup and documents | WP2-WP8 |
| WP10 | Release candidate and first moderated round | WP9 |

WP3 and WP6 can run in either order after WP1b. WP8 stays optional; the owner decides after WP7 whether to run it.

**Step 0 (owner action, before any session):** copy `docs/srs/CLAUDE.md.draft` to the repo root as `CLAUDE.md`, review it, then **commit `docs/srs/` and `CLAUDE.md` as a separate docs-only commit** before WP0 starts, so the SRS and the first code change never share a commit. Every kickoff prompt below starts by reading `CLAUDE.md`.

**Dogfooding from WP2.** After WP2 the app runs SC-01 and SC-02 end to end. The owner can install it fresh and use it for real study while the v3 data stays untouched in its own namespace until WP5 (ARC-09; do not run any migration before WP5, and keep a copy of the v3 store). Use is for the diary (see `50-test-plan.md`, part G), not analytics. For the first two weeks of real use, write down by hand, per session, in a notes file outside the app: date; time from tapping the icon to the start of the block (stopwatch if possible); whether you confirmed, edited or replaced the pre-filled plan; whether the re-entry card helped, was ignored or got in the way; whether you used the breathing offer; what the closing sentence was like to write (easy, effortful, skipped, "nothing comes to mind"); any moment you were unsure what the app wanted; any time you wanted to quit and what you did instead. Record problems and wishes as they happen, without fixing them in the same session.

---

## WP0 - Ground truth and baseline (no feature code)

- **Goal:** Replace the provisional parts of the SRS with facts, measure the baseline the release gate compares against, and give the owner the OD-16 deletion report.
- **Implements:** CL-11 (README), CL-08 (status only), EI-06 (record the permission allowlist), baselines for NFR-N01, NFR-N02, NFR-N05, NFR-N11, NFR-PRF-01, CL-01 (tag only).
- **Does:**
  1. Run `flutter analyze`, `flutter test` and `python tool/check_dart.py` on the committed v7 (448dba5) and record the results. Do not fix failures in this WP; report them.
  2. Write `docs/UX_BASELINE.md`: screens and routes; required taps and decisions on the first-session and repeat paths; seconds to the locked block (scripted lower bound, plus a stopwatch figure if the owner supplies one); string count; cold-start and transition times; the merged manifest permissions (the EI-06 allowlist); protocol, drill and mechanic counts; existing re-ask ladder intervals and any per-session cap; aggregate fields found in storage; contrast ratios and smallest touch targets found; the existing test count.
  3. Answer the questions in `30-gap-analysis.md` section 7 and the OD-16 checks in section 8; update the gap analysis verdicts in place.
  4. Apply CL-11: the README states that `ios/`, `macos/`, `linux/`, `windows/` and `web/` are unsupported scaffolds for v1.
  5. Create the tag `sport-track-v7` on commit 448dba5 (CL-01) so the removed code stays recoverable.
- **Files likely touched:** `docs/UX_BASELINE.md` (new), `README.md`, `docs/srs/30-gap-analysis.md`. No change to `lib/`, `test/` or `assets/`. Throwaway measurement scripts go in a scratch folder and are not committed.
- **Tests first:** none (no feature code).
- **Removes:** nothing.
- **Risk:** Three releases (v6.0 to v7.0) were written without a recorded analyze/test pass; the results may be red. Counting taps by reading code can miss runtime branches, so mark each figure "read" or "measured".
- **Done:** `docs/UX_BASELINE.md` complete; section 7 and 8 answered; analyze/test/check_dart results recorded; owner has the OD-16 report; commit; tags `srs-wp0` and `sport-track-v7`.
- **Kickoff prompt:**
  > Read `CLAUDE.md` and `docs/srs/00-index.md`, then the WP0 section of `docs/srs/40-build-plan.md`. Enter plan mode and show me the plan first. Ask before any token-heavy or long-running step. Do WP0 only: run analyze, test and check_dart on the committed v7 and record the results without fixing them; write `docs/UX_BASELINE.md`; answer sections 7 and 8 of `docs/srs/30-gap-analysis.md` and update its verdicts; apply CL-11 in the README; tag 448dba5 as `sport-track-v7`. Change nothing in `lib/`, `test/` or `assets/`. Commit and tag `srs-wp0`, then report the OD-16 deletion preconditions for my approval.

---

## WP1a - Slice A1: the skeleton, Start and Plan

- **Goal:** The new architecture exists and its enforcement is switched on before features pile up: a person can open the app, see Start, and confirm a first move on Plan. The block and closing are placeholders.
- **Implements:** ARC-01, ARC-02, ARC-03, ARC-04 (infrastructure and transitional list), ARC-06, ARC-07, ARC-08, ARC-09 (namespace and store skeleton), CON-16; FR-ENT-01, FR-ENT-03, FR-PLN-01, FR-PLN-03, FR-PLN-04, FR-AGE-01, FR-AGE-02, FR-CPY-02 (new and kept strings); DR-06, DR-07; EI-04, EI-05, NFR-PRF-02; RMV-17; enforcing tests NFR-TST-04, NFR-TST-05, NFR-TST-08, NFR-TST-09, NFR-TST-10, NFR-CPY-01 (infrastructure), NFR-TST-06 (denylist infrastructure).
- **Files likely touched:** `lib/main.dart`, `lib/app.dart` (composition root); new `lib/domain/` (session flow state machine, plan, AgeProfile), `lib/data/` (v4 store skeleton), ports and fakes; `lib/ui/start_screen.dart`, `plan_screen.dart`; `lib/core/strings.dart` (tagged registry), `settings.dart`; new `assets/data/age_profile.json`; new tests.
- **Tests first:** flow state-machine tests for the Start and Plan transitions; flow-walk with declared screen specs and the ceiling (NFR-TST-08), including a seeded third required input that must fail; exit on every route (NFR-TST-05); manifest allowlist (NFR-TST-09); no-streak scan (NFR-TST-10); copy-lint over the tagged registry with a legacy list that may not grow; import-lint with an exclusion list for legacy files; a test that a v4 build leaves v3 keys unchanged.
- **Removes:** `onboarding_screen.dart` and its route and flag (RMV-17), `library_screen.dart` if WP0 confirms it is unused.
- **Risk:** Touches the composition root. Legacy screens stay compiled but unreachable, so the import-lint exclusion list is long at first; it must shrink in later WPs. The ceiling test is only as good as the screen specs, so declare every reachable screen.
- **Done:** the app opens on the new Start, Plan confirms and hands off to a placeholder block; every test above passes, including the failing-on-seed ceiling test; tag `srs-wp1a`.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/UX_BASELINE.md` and the WP1a section of `docs/srs/40-build-plan.md`, then the requirement files for the IDs it lists. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. Write the listed tests first. Do WP1a only; leave legacy code compiled but unreachable, with a shrinking exclusion list. Use a separate storage namespace so v3 data is never touched. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp1a`, and report what was removed.

---

## WP1b - Slice A2: SC-01 completed (block, closing, v4 save)

- **Goal:** A person can complete the first session: confirm a first move, study in a locked block, write one sentence (or "nothing comes to mind"), and see it saved.
- **Implements:** FR-BLK-01, FR-BLK-02, FR-BLK-05, FR-CLS-01, FR-CLS-02, FR-CLS-03, FR-CLS-04, FR-LED-01 (without ladder rules), FR-VIS-01; DR-01 (v4 schema, own namespace); SC-01, SC-06; RMV-07, RMV-16; NFR-TST-06 (on the v4 schema).
- **Files likely touched:** `lib/ui/lockout_screen.dart` (reduced to lock plus statement plus exit; reuse `lockout_service.dart`), `lib/ui/review_view.dart` (closing step only), `lib/core/ledger.dart` (v4 record), the domain flow machine, `lib/core/session.dart` and `theme.dart` (Mood and extra palettes out), new tests.
- **Tests first:** flow state-machine tests for SC-01 and SC-06 end to end under `FakeClock`; "nothing comes to mind" creates no Ledger record; typed sentence saved with the plan snapshot; skip leaves no record; flow-walk SC-01 within the ceiling; the aggregate denylist on the saved record; palette and Mood symbols absent.
- **Removes:** Mood (buzzing, foggy), the sport palette and the other palettes (RMV-16), the dead parts of the old block and closing screens (RMV-07).
- **Risk:** `lockout_screen.dart` (602 lines) may drag legacy dependencies in when cut down; reuse `lockout_service.dart` rather than rewrite it. If the plan is still too large, ask before proposing another split.
- **Done:** SC-01 runs on a device or emulator (owner check); all tests pass; v3 keys unchanged; tag `srs-wp1b`.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/UX_BASELINE.md` and the WP1b section of `docs/srs/40-build-plan.md`, then the requirement files for the IDs it lists. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. Write the listed tests first. Do WP1b only; build on the WP1a skeleton. Use the separate v4 namespace and never touch v3 data. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp1b`, and report what was removed.

---

## WP2 - Slice B: SC-02, the repeat session, and the removals

- **Goal:** A returning person confirms a pre-filled plan, sees the re-entry card for up to 10 seconds, studies, and closes. The old protocol machinery is gone.
- **Implements:** FR-PLN-02, FR-ENT-02, FR-OPN-01, FR-OPN-02, FR-OPN-03, FR-OPN-04, FR-OPN-05, FR-OPN-06, FR-LED-08, DR-09; RMV-03, RMV-04, RMV-08 (staircase), RMV-13, RMV-18 (only after the owner approved the WP0 report); CL-02, CL-03, CL-07 (audio cues and tests of removed features); NFR-TST-01 (opening-phase half); SC-02, SC-04; CON-03.
- **Files likely touched:** new last-plan store (replacing `lib/core/recents.dart`); `lib/domain/` flow machine; new re-entry card widget; breathing offer (merge `lib/drills/cyclic_sigh.dart` and `lib/grounding/breath_pacer.dart`; `lib/ui/drills/cyclic_sigh_view.dart` becomes the offer view); `lib/core/protocol.dart`, `assets/data/protocols.json`, `lib/ui/protocol_runner.dart` (reduce or replace); `tool/make_audio.py` and the removed `.wav` cues. Deletes: `lib/activation/`, `lib/ui/activation_view.dart`, `lib/ui/grid_painter.dart`, `lib/drills/*` except the breathing pieces, `lib/ui/drills/*`, `lib/grounding/tap_scorer.dart`, `lib/core/staircase.dart`, `lib/core/intent_router.dart`, `lib/core/first_moves.dart`, `lib/core/recents.dart`, `assets/data/taxonomy.json`, and their tests.
- **Tests first:** last-plan store (one record, no counts); pre-fill from the last plan and the neutral default; card absent in a first session; card advances at or before 10 s under `FakeClock` with no input; interruption during the card returns to the plan step with no write; the breathing offer is ignorable and its copy passes the banned-word list; flow-walk SC-02 within the ceiling; schema test (no counts); a test that fails if any removed file or asset is referenced.
- **Removes:** the Corsi task, all drills except the breathing offer, the staircase, the router, the taxonomy (419 keywords), first-move suggestions, the recents store, the protocol library, audio cues of removed features. Protocols collapse to the study path.
- **Risk:** Hidden importers (tests, the widget provider, the shortcut, `cue.dart`) can break the build on deletion; the router output may be what picks the running protocol today. WP0's importer list is the guard. Delete in small commits-in-session, running the tests between, and ask before the bulk deletions.
- **Moderated round R1** (owner, after the WP2 tag, see `50-test-plan.md`): first-session and repeat flows; N01, N02, N03, N07, N08; compared with the WP0 baseline. A time regression is flagged for the owner, not an automatic fail.
- **Done:** SC-02 runs end to end; deleted files are gone from `lib/`, `assets/` and `test/`; `protocols.json` validates at load.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/UX_BASELINE.md`, the WP0 report, and the WP2 section of `docs/srs/40-build-plan.md`, then the requirement files for the IDs it lists. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step, and before each bulk deletion. Write the listed tests first. Do WP2 only. Before deleting the router, taxonomy, first moves and recents, re-check their importers against the WP0 list. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp2`, and report what was removed.

---

## WP3 - Slice C: block robustness (pause, interruption)

- **Goal:** The study block can be paused and resumed with no loss of progress, and unplanned interruptions are handled without penalty.
- **Implements:** FR-BLK-03, FR-BLK-04, FR-BLK-06, RMV-15; CON-07 (the lock exit in every state); SC-05; NFR-TST-01 (block half); FR-BLK-02 (verify the statement and exit); DR-01 (block-state record); ARC-07 (pause and interruption events).
- **Files likely touched:** `lib/lockout/lockout_service.dart`, `lib/ui/lockout_screen.dart` (split by responsibility), `lib/ui/return_view.dart`, the domain flow machine, a block-state store, `lib/core/clock.dart`.
- **Tests first:** `FakeClock`: run 10 minutes, pause 30, resume gives 10 minutes counted and the same position; process-kill restore from the persisted state; interruption leads to the return screen with resume and end; no break prompt at 60 minutes; an exit control reachable in every block state; the lock screen shows the PS-04 statement.
- **Removes:** any break prompt or timed-break code.
- **Starting point (from WP1b):** the block is in memory only and a killed app loses it and opens on Start with no record; this WP replaces that with persisted, restorable state. The block screen is `ui/session/block_screen.dart`; the legacy `lockout_screen.dart` and `lockout_service.dart` are not reused (they write v3 keys). Read the files named in this WP as "the new block code".
- **Risk:** Android lifecycle and process death are hard to test off-device; the persistence interval (and the time that can be lost) must be recorded; OS back gestures and the lock. The owner checks pause and kill behaviour on the device.
- **Done:** pause, resume and kill-restore behave as the tests say, and the owner confirms on a device.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, and the WP3 section of `docs/srs/40-build-plan.md`, then FR-BLK-02..06, CON-03, CON-07 and SC-04/05. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. Write the `FakeClock` pause and kill-restore tests first. Do WP3 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp3`, and report what was removed and the persistence interval you chose.

---

## WP4 - Slice D: SC-03, the re-asks

- **Goal:** Due sentences are asked again in the closing step with a typed attempt before the original is shown, with the ladder, the cap and "skip these".
- **Implements:** FR-CLS-05, FR-CLS-06, FR-LED-02, FR-LED-03, FR-LED-04, FR-LED-05, FR-LED-06, FR-LED-08 (full); CON-04, CON-05; NFR-TST-02, NFR-TST-03; FR-AGE-01 (cap parameter); SC-03; DR-01 (ladder fields).
- **Files likely touched:** `lib/core/review.dart` (rewritten as a domain re-ask engine), `lib/core/ledger.dart`, `lib/ui/review_view.dart`, the domain flow machine, `assets/data/age_profile.json`, `tool/simulate_ladder.py` (update or remove), `test/review_test.dart` (rewrite).
- **Tests first:** ladder unit tests for remembered, not remembered, unmarked and skipped (rises only on remembered; held items return no sooner than the current interval); property test that the rung sequence is non-increasing and ends at the new-sentence step; cap with 50 due items (earliest-due first, counter not persisted); the original is not rendered before an attempt; skipping reveals nothing; one tap on "skip these" reaches the new-sentence step with every item held; no count of due items anywhere; prompt text ("On 3 Oct you planned: ...", date only for the neutral default or a migrated entry); the sentence on the card is excluded; copy-lint on the re-ask strings.
- **Removes:** the old review logic (`review_test.dart`, 433 lines, is replaced rather than patched).
- **Risk:** The ladder intervals and any cap come from WP0, not from the dossier (no evidence for numbers). The old review tests encode behaviour that no longer applies. The burden of typing a re-ask attempt is unmeasured (N-13).
- **Moderated round R2** happens after WP4 and WP5 (re-asks and Ledger screen; N13 re-ask part; see `50-test-plan.md`).
- **Done:** SC-03 runs end to end; the ladder and ordering tests pass.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/UX_BASELINE.md` and the WP4 section of `docs/srs/40-build-plan.md`, then FR-CLS-05, FR-CLS-06, FR-LED-02..08, CON-04, CON-05 and SC-03. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. Write the ladder, ordering, cap and "skip these" tests first. Use the ladder intervals and cap recorded in `docs/UX_BASELINE.md`. Do WP4 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp4`, and report what was removed.

---

## WP5 - Slice E: data, migration and the Ledger screen

- **Goal:** Existing v3 data moves to v4 without loss, aggregates disappear, and the person can read and delete their record.
- **Implements:** DR-02, DR-03, DR-04, DR-05, DR-08; FR-LED-07, FR-LED-09; FR-SET-01 (Ledger link and data deletion; completed in WP6); NFR-TST-06 (final), NFR-TST-11 (partial); ARC-09 (migration).
- **Files likely touched:** a migration module in `lib/data/`, `lib/core/ledger.dart`, `lib/core/settings.dart`, `lib/ui/ledger_screen.dart`, `lib/ui/settings_screen.dart` (partial), test fixtures of real-shaped v3 data.
- **Tests first:** every v3 sentence and date survives; every listed aggregate, palette, Mood, staircase, router and onboarding key is absent after migration; idempotence; an interrupted migration leaves v3 readable (each write step); delete one sentence; delete all data; the flow-walk reaches the Ledger screen within two taps and a delete control within three.
- **Removes:** the `ledgerTally` string ("{blocks} blocks · {time}") and its use on the Ledger screen (an aggregate; remove both together), `session_count`, per-protocol counts, "Total minutes committed", palette and Mood keys, the onboarding flag.
- **Risk:** The v3 format is only read in WP0 and WP1a/WP1b; the owner's own data is real. The owner copies the v3 store before running the migration on a device, and the session asks before running it on real data.
- **Done:** the migration passes on fixtures; the owner runs it on a copy of their data.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/srs/13-data-interfaces.md` and the WP5 section of `docs/srs/40-build-plan.md`. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step, and before running the migration against any real data. Write the v3 fixtures and migration tests first. Do WP5 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp5`, and report what was removed.

---

## WP6 - Slice F: reminders, settings, Why screen and copy

- **Goal:** The cue notification, Settings and the Why screen meet the requirements, and the copy-lint covers every string with no legacy exceptions.
- **Implements:** FR-CUE-01, FR-CUE-02, FR-CUE-03, EI-01, ARC-02 (notifications port); FR-SET-01 (final), FR-WHY-01, FR-WHY-02, FR-CPY-01, FR-CPY-02 (final), FR-AGE-03, FR-AGE-04, FR-AGE-05, FR-AGE-06; RMV-01, RMV-02, RMV-05, RMV-06, RMV-09, RMV-11, RMV-12, RMV-14; NFR-CPY-01 (transitional list empty), NFR-CPY-02, NFR-TST-07, NFR-I18N-01.
- **Files likely touched:** `lib/core/cue.dart`, `lib/ui/cue_ask.dart`, `lib/ui/settings_screen.dart`, `lib/ui/why_screen.dart`, `lib/core/strings.dart`, `protocols.json` text, the picker screen behind its flag, `test/copy_test.dart`, `test/why_test.dart`.
- **Tests first:** notification payload (no Ledger content, private visibility request, neutral public text, no exact-alarm permission); the permission is requested only after opt-in; decline leaves no repeat prompt; the Why audit table; prohibited-topic seeds; every string tagged and the transitional list empty; picker tests in both flag states (no preselected option, ignorable, band only).
- **Removes:** unused instance methods in `core/haptics.dart` left from the drills (`tick`, `settle`, `enter`, `latch`, `close`, `commit`; confirm no caller first), the remaining legacy string keys (68 after WP2), untagged legacy strings; physiology, chemistry, phone-presence, caffeine and attention-span copy; Why sentences with no Permitted kind.
- **Risk:** `strings.dart` is 434 lines to tag; rewriting the Why screen changes the app's voice; notification behaviour differs between devices and Android versions.
- **Done:** the transitional list is empty; the Why audit table is in `docs/`.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/srs/16-release-arch.md` (ARC-04) and the WP6 section of `docs/srs/40-build-plan.md`, then the requirement files for the IDs it lists. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. Write the notification, Why-audit and copy-lint tests first. Do WP6 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp6`, and report what was removed.

---

## WP7 - Slice G: visual craft and accessibility

- **Goal:** One neutral palette; aurora, grain and vignette resolved by the defaults; accessibility checks automated.
- **Implements:** FR-VIS-02, FR-VIS-03, FR-VIS-04; NFR-ACC-01, NFR-ACC-02, NFR-ACC-03, NFR-ACC-04, NFR-ACC-05; NFR-N11, NFR-N12 (automated parts); NFR-I18N-02; NFR-PRF-01 (comparison); OD-13.
- **Files likely touched:** `lib/ui/fx/atmosphere.dart`, `lib/ui/fx/effects.dart`, `lib/core/theme.dart`, `lib/core/motion.dart`, widgets across `lib/ui/`, `test/craft_test.dart`.
- **Tests first:** contrast over sampled frames and every screen; a target-size scan (24 logical px floor, 48 dp report); largest text scale with no overflow on the core flow; semantics labels and focus order; reduced motion gives a static frame; a long pseudo-locale with no overflow.
- **Removes:** grain (default); aurora and vignette if they fail their checks.
- **Risk:** The aurora/grain/vignette defaults are proposals (OD-13); the owner decides from a WP0 or WP7 side-by-side. A TalkBack check needs a device.
- **Done:** the checks pass, and the owner has seen the side-by-side and confirmed or changed the defaults.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/UX_BASELINE.md` and the WP7 section of `docs/srs/40-build-plan.md`, then FR-VIS-02..04 and NFR-ACC-01..05. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. Produce a side-by-side of the aurora, grain and vignette on and off for my decision before you remove or keep any. Write the contrast, target-size, text-scale and reduced-motion tests first. Do WP7 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp7`, and report what was removed.

---

## WP8 - Slice H: Could items (optional for v1)

- **Goal:** Shortcut and export meet their requirements; segment marks are built only if the owner wants them.
- **Implements:** FR-HSC-01, FR-HSC-02, FR-EXP-01, FR-EXP-02, FR-EXP-03, EI-02, EI-03, FR-BLK-07 (optional), SC-07; OQ-021.
- **Files likely touched:** `lib/core/home_shortcut.dart`, `platform/android/` (widget provider, resources), `lib/ui/ledger_export.dart`, the lock screen (marks).
- **Tests first:** shortcut cold and warm paths inside the flow-walk (ceiling holds); export starts only from a tap and shows a preview of the same content; export text passes copy-lint and contains no aggregate; segment marks make no audio or haptic call.
- **Removes:** nothing, unless the owner decides to drop the shortcut or the export (OD-07).
- **Risk:** The Android widget provider lives outside `android/` and its wiring is unverified; widget behaviour needs a device.
- **Done:** the tests pass and the owner confirms the shortcut and export on a device.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md` and the WP8 section of `docs/srs/40-build-plan.md`, then FR-HSC-01/02, FR-EXP-01..03, EI-02, EI-03 and SC-07. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. Write the tests first. Do WP8 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp8`, and report what was removed.

---

## WP9 - Cleanup and documents

- **Goal:** The repo and its documents match the app and the SRS.
- **Implements:** CL-01 (verify the tag), CL-04, CL-05, CL-06, CL-07 (final, including `_to_delete/v6_retired`), CL-08, CL-09, CL-10; NFR-MNT-01, NFR-MNT-02, NFR-MNT-03; ARC-05, ARC-10; verification of RMV-01..RMV-18, OOS-01, OOS-02 and the traceability matrix.
- **Files likely touched:** `DESIGN_DOC.md`, `STORE_LISTING.md`, `HANDOFF.md`, `PROJECT_INSTRUCTIONS.md`, `README.md`, `CHANGELOG.md`, `docs/*`, file moves for the layering, the flag list.
- **Tests first:** import-lint with an empty exclusion list; the CHANGELOG "Removed" line test; a claim-to-behaviour table check for the listing; the flag list matches the code.
- **Removes:** `_to_delete/v6_retired` (needs the owner's deletion permission), unreferenced assets, superseded documents or their sections.
- **Risk:** File moves make large diffs, so do this after features settle; auditing about a dozen documents is token-heavy, so ask first.
- **Done:** every CL item has a recorded outcome; the traceability matrix has no gap.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/srs/14-removed-cleanup.md`, `docs/srs/20-traceability.md` and the WP9 section of `docs/srs/40-build-plan.md`. Enter plan mode and show the plan first. The document audit is token-heavy, so ask before you read each group of documents. Write the import-lint, CHANGELOG and claim-table tests first. Do WP9 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp9`, and report what was removed.

---

## WP10 - Release candidate and moderated round R3

- **Goal:** A tagged release candidate with the compliance records and the first measured usability round.
- **Implements:** RC-01, RC-02, RC-03, RC-04, RC-05, RC-06, RC-07, RC-08; NFR-REL-01 (first run, round R3); NFR-PRV-01, NFR-PRV-02, NFR-PRV-03; the moderated measurements (round R3) of NFR-N01, NFR-N03, NFR-N04, NFR-N05, NFR-N06, NFR-N07, NFR-N08, NFR-N09, NFR-N10, NFR-N13 (new metrics take their first measurement in R1/R2, per `50-test-plan.md` part J); NFR-I18N-03 (open question recorded); OD-06, OD-08.
- **Files likely touched:** `docs/RELEASE_CHECKLIST.md` (new), `STORE_LISTING.md`, the Android manifest (backup setting) and build configuration, the R3 round record in `docs/research/`.
- **Tests first:** the manifest allowlist test (final), copy-lint on the listing, the checklist completeness test.
- **Gate note (WP1b ruling, NFR-REL-01):** run `flutter build apk --release` immediately before the gate and re-run `test/manifest_test.dart`. It checks the release merged manifest for INTERNET and any unrecorded permission, and prints "release manifest not checked" when no release build exists; that message fails the gate.
- **Removes:** whatever the first round shows is not needed (recorded, not assumed).
- **Risk:** The legal questions (OQ-004..OQ-009) are open; the round needs testers and the owner; no code is written beyond configuration.
- **Done:** the checklist is complete or has recorded waivers; round R3 results are in `docs/`; the release is tagged.
- **Kickoff prompt:**
  > Read `CLAUDE.md`, `docs/srs/00-index.md`, `docs/srs/16-release-arch.md`, `docs/srs/50-test-plan.md` and the WP10 section of `docs/srs/40-build-plan.md`. Enter plan mode and show the plan first. Ask before any token-heavy or long-running step. This session writes the release checklist and compliance records and prepares the round; I run the round with testers. Do WP10 only. Finish with analyze, test and check_dart clean, then commit, tag `srs-wp10`, and report what was removed.
