# 30 - Gap analysis (VERIFIED IN WP0, 2026-10-22)

Status: verified in WP0 by reading the source (not executed on a device). Prepared 2026-10-22 from the file listing and line counts of the repo only; WP0 then opened the files below and confirmed or changed each verdict. Rows touched by WP0 carry a `[WP0: ...]` note. Rows not touched by WP0 were not opened (WP0 read about 35 of 62 `lib/` files) and keep their provisional verdict. Evidence and figures: `docs/UX_BASELINE.md`.

Verdicts: KEEP (leave as is), CHANGE (edit to meet the listed requirements), REMOVE (delete from the v1 build; code preserved in a git tag where OD-03 says so), NEW (does not exist yet), DECIDE (depends on a dependency check in WP0).

Repo snapshot: `lib/` 62 files, 12,598 lines; `test/` 17 files, 3,432 lines; v7.0.0+14.

## 0. Facts established by the owner (2026-10-22)

These came from lookups in the repo and are applied below. They override any provisional verdict they contradict.

- v6.0 to v7.0 are committed (448dba5). WP0 no longer includes a commit step. The `flutter analyze` and `flutter test` status is unknown and is still measured in WP0.
- Layering: only `cue.dart` (flutter_local_notifications), `haptics.dart`, `motion.dart`, `settings.dart` and `theme.dart` import Flutter-side code. CL-09 is small; `cue.dart` needs a notifications port.
- Mood (buzzing / foggy) lives in `core/session.dart` and keys four palettes (buzzing, foggy, neutral, sport). Decision: keep neutral only; remove Mood and the sport palette. The palette part of OD-13 is closed.
- `grid_painter.dart` is used only by `activation_view.dart`. `breath_pacer.dart` is also used by `lockout_screen.dart`. `staircase.dart` is used by drills, drill views, `protocol_runner.dart` and `recents.dart`.
- Aggregates exist: `recents.dart` stores `session_count` and per-protocol use counts; `ledger.dart` has a "Total minutes committed" field (to be confirmed in WP0).
- `cue.dart` sends the person's last plan as the notification body (see FR-CUE-02, OD-14).
- OD-16 (default REMOVE): the intent router, `taxonomy.json` (419 keywords), `first_moves.dart` suggestions and the derived subject label were built to pick a warm-up protocol from text typed on Start. Start has no field now and protocols collapse to the study path. Re-ask prompts use the date and the plan text saved with the entry.
- Platform folders (ios, macos, linux, windows, web): marked unsupported in README now; deletion deferred (CL-11).

## 1. Differences between the brief's module list and the repo

The brief's module list omits these files, which exist and need a verdict. All are covered below.

- `lib/activation/corsi_engine.dart`, `lib/ui/activation_view.dart`, `lib/ui/grid_painter.dart`: a spatial-memory task (likely the puzzle the first user complained about).
- `lib/drills/` (8 files) and `lib/ui/drills/` (8 views): the drill mechanics.
- `lib/grounding/` (2 files) and `lib/ui/grounding_view.dart`.
- `lib/handoff/intention.dart`, `lib/core/first_moves.dart`, `lib/core/session.dart`, `lib/core/store.dart`, `lib/core/clock.dart`.
- `lib/ui/onboarding_screen.dart`.
- `lib/app.dart` and `lib/main.dart`.
- `lib/ui/fx/atmosphere.dart` and `effects.dart` (probably the aurora, grain and vignette).
- `platform/android/` holds a native widget provider (`AlignWidgetProvider.kt`) outside `android/`. The brief calls this the "home widget"; `lib/core/home_shortcut.dart` is the launch path. Confirm in WP0 how the two connect.
- `ios/`, `macos/`, `linux/`, `windows/`, `web/` Flutter scaffolds exist. CON-20 makes v1 Android and Play only.
- `_to_delete/v6_retired/` is left over from an earlier clean-up.

## 2. Application code (`lib/`)

### Root

| Module | Lines | Verdict | Reason | Requirements |
|---|---|---|---|---|
| main.dart | 66 | KEEP | Entry point. Verify it only composes. | ARC-01 |
| app.dart | 411 | CHANGE | Probably the composition root and routing. Must inject ports (storage, clock, audio, haptics, notifications), AgeProfile and the flag set, and enforce the two-interaction flow. | ARC-01, ARC-02, FR-AGE-03 |

### core/

| Module | Lines | Verdict | Reason | Requirements |
|---|---|---|---|---|
| audio.dart | 134 | CHANGE | Make it a port. Keep mix-never-take-focus. Drop cues of removed features. | EI-04, CON-17, CL-07 |
| clock.dart | 50 | KEEP | Injectable Clock (SystemClock / FakeClock). | CON-16, NFR-PRF-02 |
| cue.dart | 187 | CHANGE | Notification scheduling (imports flutter_local_notifications). Needs a notifications port. Notification body must follow FR-CUE-02: the person's own last plan text only, private lock-screen visibility. [WP0: CHANGE confirmed. Today the body is the closing sentence (`app.dart` `_recorded` calls `cue.reschedule(plan: recall)`), no private visibility is set, and `cue.dart:134` reads the raw `last_plan` key owned by `recents.dart`.] | ARC-02, FR-CUE-01, FR-CUE-02 |
| first_moves.dart | 188 | REMOVE | First-move suggestions go (OD-16, default). The plan pre-fill comes from the last-plan record; the neutral default is one string in `strings`. WP0 verifies before deletion (section 8). [WP0: REMOVE the suggestions, with a caveat: the file also defines `MoveSets`, which `protocol.dart` (validation), `session_plan.dart`, `plan_screen.dart` and `lockout_screen.dart` use. Relocate or collapse `MoveSets` in the same WP. There is no single neutral default string today (two parallel sources: `SessionPlan` step 1 and `FirstMoves._recall`).] | FR-PLN-02, RMV-18 |
| haptics.dart | 129 | CHANGE | Make it a port. Every haptic cue needs a visual counterpart. | EI-05, NFR-ACC-04 |
| home_shortcut.dart | 75 | KEEP | Priority Could. Verify cold and warm paths and that it uses the pre-filled first move. | FR-HSC-01, FR-HSC-02 |
| intent_router.dart | 225 | REMOVE | Built to pick a warm-up protocol from text typed on Start. Start has no field and protocols collapse to the study path (OD-16, default). WP0 verifies before deletion (section 8). [WP0: REMOVE confirmed pending owner approval. It picks the protocol that runs today; an empty field falls back to `quick_ready`, which has closing kind `none` (see OD-16 report).] | FR-ENT-02, RMV-18 |
| ledger.dart | 292 | REMOVE (WP5) | Record v3 to v4 migration; remove the "Total minutes committed" field (WP0 confirms) and any other aggregate; hold-position semantics; delete one or all; "nothing comes to mind" writes nothing. [WP0: CHANGE confirmed. `ledger_minutes` ("Total minutes committed") and `ledger_blocks` exist; `ledger_blocks` also drives the Why screen and the cue question. v3 records (`v3|atMs|minutes|successes|dueMs|heldMs|text`) hold no plan text, so migrated entries show the date only. Today a miss drops one rung (OD-12 says reset), an unanswered item stays due, and `AlignRoot._begin` takes only `ready.first` (one item per session at every pace).] | DR-01..DR-06, FR-LED-01, FR-LED-02, FR-LED-09, FR-CLS-03 | <!-- WP1b: WP1b: replaced by domain/ledger_entry.dart and data/v4_ledger_store.dart (namespace align4.ledger). The legacy file is read only for the v3 to v4 migration, then removed. -->
| motion.dart | 100 | CHANGE | Honour reduced motion everywhere it is used. | NFR-ACC-03 |
| phase_guide.dart | 68 | CHANGE | Phase name, time left, position and skip for the re-entry card (the only phase on the default path) and the optional breathing offer. | FR-OPN-01, FR-OPN-02 |
| protocol.dart | 269 | CHANGE | Protocols collapse to the study path (plus the optional breathing offer); no router chooses one. Keep validation at load. | CL-02, ARC-03 |
| recents.dart | 189 | REMOVE (or reduce) | Stores `session_count` and per-protocol use counts, which are aggregates, and depends on staircase.dart (removed). With no subject, it is replaced by the one-record last-plan store (DR-09); WP2 may reduce this file to that store instead of deleting it. [WP0: REDUCE confirmed. `session_count` drives the obstacle field; `protocol_use_count`, `protocol_used_at`, `last_protocol_id`, `last_target`, `sc_*` and `rt_history` also live here. No caller of `lastProtocolId` or `mostUsed` outside the file.] | RMV-18, FR-LED-09, DR-09, CON-13 |
| review.dart | 157 | CHANGE | The re-ask engine: typed attempt before reveal, optional marking, ladder per OD-12, no sooner than current interval, small cap, exclusion of the card's sentence, ends on the easiest item. | FR-CLS-05, FR-LED-03..FR-LED-08 |
| session.dart | 71 | CHANGE or REMOVE | Holds Mood (buzzing / foggy), which keys the four palettes (buzzing, foggy, neutral, sport). Remove Mood and the sport palette (RMV-16). Keep whatever session state remains; if nothing remains, remove the file. WP0 decides. [WP0: REMOVE after Mood goes. `app.dart` hard-codes `Mood.buzzing`; Mood is used by `theme.dart`, `breath_pacer`, `lockout_screen` and the Corsi code. The `Phase`, `ProtocolTiming` and `SessionResult` types in the file are legacy v1 phases. WP1b removes them with Mood.] | RMV-16, FR-VIS-01, FR-BLK-01 |
| session_plan.dart | 159 | CHANGE | Single-field plan; inject AgeProfile. | FR-PLN-01, FR-PLN-03, FR-AGE-01 |
| session_shape.dart | 153 | CHANGE | Fold into AgeProfile (session lengths, wording set, closing format); one shipped profile. | FR-AGE-01, FR-AGE-02, FR-AGE-06 |
| settings.dart | 109 | CHANGE | Remove the palette key; keep cue time; hold the picker flag. | FR-SET-01, FR-VIS-01, DR-08 |
| staircase.dart | 206 | REMOVE | Used by drills, drill views, protocol_runner and recents, all of which are removed or changed. INV-2 is re-scoped to the re-ask ladder (CON-04, NFR-TST-02) and INV-3 to the session end (CON-05, NFR-TST-03). | CON-04, CON-05, RMV-04 |
| store.dart | 58 | KEEP | KeyValueStore port. | ARC-02 |
| strings.dart | 434 | CHANGE | Prune strings of removed features; audit against PS kinds and prohibited topics. | NFR-CPY-01, NFR-CPY-02, NFR-I18N-01 |
| theme.dart | 222 | CHANGE | One palette (neutral only). Remove the buzzing, foggy and sport palettes and the Mood keying. No red anywhere. | FR-VIS-01, RMV-16, CON-06 |

### activation/, drills/, grounding/, handoff/, lockout/

| Module | Lines | Verdict | Reason | Requirements |
|---|---|---|---|---|
| activation/corsi_engine.dart | 234 | REMOVE | Spatial-memory task on the study path. This is RM-04 and the first user's complaint. [WP0: REMOVE confirmed. Already unreachable in v7: no protocol uses `span_path`; the `protocol_test` "every engine is used" case fails for exactly this reason.] | RMV-04, CL-02 |
| drills/aim_hold, go_no_go, lights_out, multi_object, occlusion, pursuit_head, tempo_sync (7 files, 65-180 lines) | ~900 | REMOVE | Sport-track and generic drills. Preserved in a git tag (OD-03). | RMV-04, CL-01, CL-02 |
| drills/cyclic_sigh.dart | 118 | CHANGE | Becomes the optional breathing offer, instruction-only wording, ignorable. Merge with breath_pacer so only one breathing implementation remains. | FR-OPN-05, RMV-03 |
| grounding/breath_pacer.dart | 65 | KEEP | Breathing visual pace. Also used by lockout_screen.dart: WP0 verifies that use is optional and not a required step in the block. Merge decision with cyclic_sigh as above. [WP0: KEEP confirmed. In `lockout_screen.dart` the pacer is used only for the optional in-block re-entry breath (a tap offers it, at most 2 per block); it is not a required step.] | FR-OPN-05 |
| grounding/tap_scorer.dart | 49 | REMOVE | Scores taps; the default path needs no taps and "score" is a banned word in copy. Confirm it is not shared. [WP0: REMOVE confirmed. Used only by `protocol_runner.dart` and `grounding_view.dart` (the breath-tap scoring and the reset signal). `grounding_view.dart`'s breathing visual must drop the scorer when it is reduced to the breathing offer.] | RMV-04, CON-06 |
| handoff/intention.dart | 94 | CHANGE | Plan intention; must match the single-field plan and the pre-fill. | FR-PLN-01, FR-PLN-02 |
| lockout/lockout_service.dart | 165 | REMOVE (WP9) | Pause releases the lock, paused time excluded, exact position restored; lock covers only this app; OS interruption handled without penalty. | FR-BLK-02..FR-BLK-04, CON-02 | <!-- WP1b: WP1b: not reused (it writes v3 keys); the new block is ui/session/block_screen.dart. Pause and kill-restore move to the new block in WP3. -->

### ui/

| Module | Lines | Verdict | Reason | Requirements |
|---|---|---|---|---|
| start_screen.dart | 328 | CHANGE | One primary path; measure taps and decisions in WP0. | FR-ENT-01, NFR-N02 |
| plan_screen.dart | 404 | CHANGE | Required interaction 1: one field, one confirm, skippable or pre-filled. | FR-PLN-01, FR-PLN-03 |
| protocol_runner.dart | 616 | CHANGE | Generic runner for protocol phases. Reduce to the re-entry card and the breathing offer; split by responsibility. | FR-OPN-01..FR-OPN-06, CL-09 |
| activation_view.dart | 226 | REMOVE | View for the Corsi task. | RMV-04 |
| grid_painter.dart | 95 | REMOVE | Used only by activation_view.dart; goes with the Corsi task. | RMV-04 |
| grounding_view.dart | 182 | CHANGE | Keep only the breathing offer view; drop tap-based parts. | FR-OPN-05 |
| ui/drills/*_view.dart (8 files, 156-288 lines) | ~1,810 | REMOVE (cyclic_sigh_view: CHANGE) | Views of removed drills. cyclic_sigh_view becomes the breathing offer. | RMV-04, CL-01, FR-OPN-05 |
| lockout_screen.dart | 602 | REMOVE (WP9) | Add pause per FR-BLK-03, visible exit, plain statement of limits; silent segment marks if kept (Could). Split; the largest UI file after protocol_runner. | FR-BLK-02, FR-BLK-03, FR-BLK-07, CL-09 | <!-- WP1b: WP1b: replaced by ui/session/block_screen.dart, not cut down. Legacy file stays compiled until WP9. FR-BLK-03/07 are built on the new screen. -->
| return_view.dart | 236 | CHANGE | Neutral return screen after interruption, no penalty. | FR-BLK-04, FR-OPN-03 |
| review_view.dart | 152 | CHANGE | Closing flow: typed attempt, then reveal, optional marking, per-item skip. | FR-CLS-05 |
| ledger_screen.dart | 292 | CHANGE | Dates and own words only; delete one sentence; no totals or counts. | FR-LED-07, DR-04, CON-13 |
| ledger_export.dart | 355 | KEEP | Priority Could. Add the preview step; verify content has no totals. | FR-EXP-01..FR-EXP-03 |
| cue_ask.dart | 158 | KEEP | One silent inexact notification, opt-in. Verify text lint. | FR-CUE-01..FR-CUE-03 |
| library_screen.dart | 138 | REMOVE | A browse-all-protocols screen conflicts with FR-ENT-03, and the sport track is out of v1. [WP0: REMOVE confirmed, but it is NOT unused: Start links to it ("Pick a warm-up instead", `start_screen.dart:213`). The WP1a condition "if WP0 confirms it is unused" is therefore not met: it can go only in the WP that replaces Start's link to it (WP1a replaces Start, so removal there is consistent, but the owner should confirm).] | FR-ENT-03, CL-01 |
| onboarding_screen.dart | 221 | REMOVE | SC-01 has no onboarding. Anything worth keeping moves to the Why screen, which is reachable but never forced. [WP0: REMOVE confirmed. One screen: title, body, sound switch (default off), vibration switch (default on), Begin. Adds 3 controls and 1 required tap before study; gated by `Settings.seenFirstRun`. The sound and vibration switches also exist in Settings.] | RMV-17, SC-01, FR-WHY-02 |
| settings_screen.dart | 421 | CHANGE | Reduce to reminder time, data deletion, privacy facts, Why link; remove palette choice. | FR-SET-01, FR-VIS-01 |
| why_screen.dart | 196 | CHANGE | Audit every sentence against PS-01..PS-09; delete the rest. No research statements. | FR-WHY-01, CON-14 |
| fx/atmosphere.dart | 263 | CHANGE | Aurora/vignette per FR-VIS defaults; reduced motion; contrast check on every frame. | FR-VIS-02, FR-VIS-04 |
| fx/effects.dart | 327 | CHANGE | Grain is REMOVE by default; keep only what FR-VIS keeps. | FR-VIS-03 |

## 3. Tests (`test/`)

| File | Lines | Verdict | Reason | Requirements |
|---|---|---|---|---|
| copy_test.dart | 374 | CHANGE | Existing copy test is the base for copy-lint: add the Permitted-kind check, prohibited topics, effect-size pattern, notification, store listing, export and accessibility labels. | NFR-CPY-01, NFR-CPY-02 |
| craft_test.dart | 221 | CHANGE | Visual-craft checks; align with FR-VIS. | FR-VIS-01..FR-VIS-04 |
| flow_test.dart | 197 | CHANGE | Becomes the flow-walk for the two-interaction ceiling. | NFR-TST-08, ARC-06 |
| lockout_test.dart | 233 | CHANGE | Add pause, resume position and interruption cases. | FR-BLK-03, FR-BLK-04 |
| review_test.dart | 433 | CHANGE | Largest test file; rewrite for typed attempt, OD-12 ladder, cap, exclusion, easiest-last. | FR-CLS-05, FR-LED-03..FR-LED-08, NFR-TST-02, NFR-TST-03 |
| session_plan_test.dart, session_shape_test.dart | 125, 120 | CHANGE | AgeProfile and single-field plan. | FR-AGE-01, FR-PLN-03 |
| first_moves_test.dart | 127 | REMOVE | Follows first_moves.dart. A last-plan store test replaces the pre-fill coverage. | RMV-18, FR-PLN-02 |
| protocol_test.dart | 202 | CHANGE | Validate the trimmed protocols. | CL-02 |
| intent_router_test.dart | 196 | REMOVE | Follows intent_router.dart. | RMV-18 |
| why_test.dart | 104 | KEEP | Extend to the PS audit. | FR-WHY-01 |
| widget_test.dart | 71 | KEEP | Smoke test. | NFR-MNT-01 |
| staircase_test.dart | 171 | REMOVE | Follows staircase.dart. NFR-TST-02 is re-pointed at the re-ask ladder. | NFR-TST-02 |
| corsi_engine_test.dart, drills_test.dart, drills2_test.dart | 212, 262, 285 | REMOVE | Follow the removed code. No skipped tests may remain. | CL-07 |
| breath_pacer_test.dart | 99 | KEEP | Follows breath_pacer.dart. | FR-OPN-05 |

## 4. Assets, tools, platform

| Item | Verdict | Reason | Requirements |
|---|---|---|---|
| assets/data/protocols.json | CHANGE | Trim from 22 protocols and 11 mechanics to the study path; validate at load. | CL-02, ARC-03 |
| assets/data/taxonomy.json | REMOVE | 419 keywords built to pick a warm-up protocol from typed text. Goes with the router. WP0 verifies nothing else reads it. | RMV-18 |
| assets/audio (10 wav) | CHANGE | Remove cues of removed features (likely cell.wav, lights_out.wav; confirm tick.wav). `tool/make_audio.py` follows. | CL-07 |
| tool/check_dart.py | KEEP | Part of the definition of done. [WP0: crashes on Windows with the default encoding (`path.read_text()` with cp1252 at line 51); passes with `PYTHONUTF8=1` (62 files, 0 problems). Fix (read with `encoding="utf-8"`) is a one-line change for the owner or WP1a to approve.] | NFR-MNT-01 |
| tool/make_audio.py | CHANGE | Drop removed cues. | CL-07 |
| tool/simulate_ladder.py | CHANGE | Update to the OD-12 ladder, or remove if unused. | FR-LED-03 |
| tool/bootstrap.dart | KEEP (dev tooling) | [WP0: answered. Wires the native Android pieces from `platform/` into a freshly generated `android/`; idempotent; not used at runtime. It and `platform/README.md` assume package `com.align.app`, while the checked-in `android/` uses `com.align.align`: reconcile in WP9/WP8.] | none |
| platform/android (widget provider, resources) | KEEP | Priority Could. Verify wiring and that the widget needs no extra permission. | FR-HSC-01, NFR-TST-09 |
| android/ manifest | CHANGE | Add the permission-allowlist test; confirm no INTERNET; confirm backup setting (OD-08). [WP0: source manifest declares `POST_NOTIFICATIONS` only, no INTERNET, no `allowBackup` attribute (platform default). Merged-manifest permissions are not measured (no build was run); the allowlist test must be written against a real merged manifest.] | NFR-TST-09, NFR-PRV-03 |
| ios/, macos/, linux/, windows/, web/ | CHANGE | Out of v1 (CON-20). Mark unsupported in README now; deletion deferred (CL-11). | CON-20, OOS-02, CL-11 |
| _to_delete/v6_retired | REMOVE | Leftover; deleting needs the owner's deletion permission in the connected folder. | CL-07 |

## 5. Documents

| File | Verdict | Reason | Requirements |
|---|---|---|---|
| DESIGN_DOC.md | CHANGE or REMOVE | Must match the app. | CL-04 |
| STORE_LISTING.md | CHANGE | Must pass copy-lint; no performance claim; no effect size. | CL-04, RC-01 |
| HANDOFF.md, PROJECT_INSTRUCTIONS.md, docs/EVIDENCE_REVIEW.md | CHANGE | Apply BC-01..BC-18 wording corrections. | CL-05 |
| docs/GAME_LAYER.md | CHANGE or REMOVE | Audit against RJ-005 (no XP, streaks, coins). [WP0: no streak/XP/coin mechanic exists in `lib/`. The document refuses them (section 3) but section 4 frames the Ledger as "the streak mechanic, pointed somewhere else", accumulating investment: reword or mark superseded (OQ-022).] | CL-06 |
| docs/LEARNING_LAYER.md, RELEARNING.md, SESSION_SHAPE.md, FLOW_V6.md, ROADMAP_V1_1.md | CHANGE | Audit against RM-08, OD-12 and the re-entry card; mark superseded or update. | CL-06 |
| docs/TRACKS_DESIGN.md | KEEP (archive) | Sport track is out of v1 (OD-03); keep with a status header. | CL-01 |
| docs/INTENT_ROUTER.md | CHANGE | Mark superseded (RMV-18). | CL-06, RMV-18 |
| docs/PRE_MORTEM.md, FIRST_BUILD.md, UNTIL_ITS_DONE.md | DECIDE | Not audited; check for claims that conflict with the SRS. | CL-06 |
| README.md, CHANGELOG.md | CHANGE | README claims checked by copy-lint (INV-7). CHANGELOG gets the subtraction note per release. | RC-01, NFR-MNT-02 |

## 6. New components (NEW)

| Component | Reason | Requirements |
|---|---|---|
| AgeProfile (policy object, one shipped profile, JSON-backed) | Data-driven defaults; replaces session_shape's role. | FR-AGE-01, FR-AGE-02, ARC-03 |
| Re-entry card (widget + logic) | Replaces the opening-phase drills. | FR-OPN-01, FR-OPN-06 |
| Ports layer (storage, clock, audio, haptics, notifications) with fakes | Layering and deterministic tests. | ARC-01, ARC-02 |
| Record v4 and v3-to-v4 migration (settings too) | Data requirements. | DR-01..DR-03, DR-07, DR-08 |
| Copy-lint extensions (prohibited topics, effect-size pattern, Permitted kinds, store listing) | Enforcement of CON-06, CON-09, CON-14. | NFR-CPY-01, NFR-CPY-02 |
| Permission-allowlist test | Enforces no INTERNET, no usage-stats. | NFR-TST-09 |
| No-streak construct test | Enforces CON-10. | NFR-TST-10 |
| Import-lint (domain does not import Flutter or stores) | Layering. Only cue.dart, haptics.dart, motion.dart, settings.dart and theme.dart import Flutter-side code, so the clean-up is small. | CL-09 |
| Notifications port (wraps flutter_local_notifications) | cue.dart is the only user; needed for layering and for testing the notification body. | ARC-02, FR-CUE-02 |
| Last-plan store (one record: text, date) | Replaces the recents store; backs the plan pre-fill and the notification body. | DR-09, FR-PLN-02, FR-CUE-02 |
| Aggregate denylist and schema test | Enforces the CON-13 definition over record, settings and recents JSON. | FR-LED-09, NFR-TST-06 |
| UX baseline harness (WP0): screen count, taps, decisions, seconds to locked block, string count | Release gate baseline. | NFR-REL-01, `docs/UX_BASELINE.md` |
| N-series instrumentation for automated metrics | Release gate. | NFR-N02, NFR-N05, NFR-N11, NFR-N12 |

## 7. Questions WP0 must answer

Answered by the owner's lookups (see section 0): staircase, grid_painter, breath_pacer dependencies; the four palettes and Mood; layering scope; aggregate fields in recents and ledger; what `cue.dart` does.

**All eight questions below were answered in WP0: see `docs/UX_BASELINE.md` section 12.** Section 8 is answered in the "OD-16 precondition report" at the end of the same file; nothing in it has been deleted.

The questions, as asked:

1. What does `tool/bootstrap.dart` do, and does `core/cue.dart` also hold the audio cue map (assumed to live in `audio.dart`)?
2. What do `atmosphere.dart` and `effects.dart` draw (aurora, grain, vignette), and what do they cost per frame?
3. How does the Android widget connect to `home_shortcut.dart`, and does the home-screen shortcut skip the plan step?
4. Does any document or string contain a streak, XP, coin or score mechanic (`GAME_LAYER.md` in particular)?
5. What did `onboarding_screen.dart` ask, and how many taps did it add before study (a baseline figure for the UX baseline)?
6. What are the current re-ask ladder intervals and any existing per-session cap in `review.dart` (needed for FR-LED-03 and FR-LED-05)?
7. Does the build ask for a session length, and if so where (a decision to count in N-02)?
8. What is the current `flutter analyze` / `flutter test` result at 448dba5?

## 8. WP0 verification before deleting the router, taxonomy, first moves and recents (OD-16)

WP0 reports each item to the owner. Nothing in this list is deleted until the owner approves the report.

1. Importers: list every importer of `intent_router.dart`, `first_moves.dart`, `recents.dart` and `taxonomy.json` (including `app.dart`, `start_screen.dart`, `plan_screen.dart`, `session_plan.dart`, `protocol_runner.dart`, `lockout_screen.dart`, `home_shortcut.dart`, `cue.dart`, the Android widget provider and `tool/`).
2. Protocol selection: confirm what picks the protocol that runs today (the router output?) and name the fixed study protocol that replaces it, so `protocols.json` can collapse to the study path without a missing selection.
3. Subject and protocol keys: find every place a subject label or protocol id is stored or read (Ledger entries, review state, lockout state, cue text, export), and what the v3 to v4 migration does with them (DR-02).
4. Plan snapshot: check whether v3 Ledger entries already store the plan text; if not, v3 entries show the date only in re-ask prompts.
5. Neutral default: find where the neutral default first move text lives today and what it says (FR-PLN-02 needs one string).
6. Shortcut and widget: check whether `home_shortcut.dart` or `AlignWidgetProvider.kt` passes an intent or subject into the app.
7. First-session detection: check whether `session_count` or a recents list decides "first session" or the card; replace with a boolean or entry presence (FR-LED-09).
8. Taxonomy use: confirm nothing else (copy, tests, tools) reads `taxonomy.json`, and count the tests that fail when the four files are removed.
9. Lines of copy in `strings.dart` that mention the router, subject or suggestions, so they are deleted with the code.
