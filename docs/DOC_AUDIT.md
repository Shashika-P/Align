# Document audit and cleanup record (WP9)

Date: 2026-10-25. Scope: CL-04..CL-08, NFR-MNT-01..03. Written by the WP9
session; the SRS files in `docs/srs/` were not edited (proposals are at the end).

## Recovery

Removed code stays recoverable from git:

- tag `sport-track-v7` (commit 448dba5): the full v7 tree, including the sport
  track, drills, Mood, the home shortcut and widget.
- tag `srs-wp7`: the tree just before WP9, including `home_shortcut.dart`,
  `AlignWidgetProvider.kt`, `align_widget.xml`, `align_widget_info.xml`, the
  manifest receiver and the `alignwidget://quick` filter, and the `home_widget`,
  `sensors_plus`, `share_plus` and `path_provider` dependencies.
- The three retired v6 views in `_to_delete/v6_retired` were not in git. They
  were deleted with the owner's permission after a copy was made outside the
  repo (the session scratchpad, which is temporary).

## Documents

| Document | Outcome | Note |
|---|---|---|
| `README.md` | updated | Rewritten for the shipped app: layout, checks, rules, Gradle wrapper note. The v7 content (two tracks, protocols, ladder simulation, "streak mechanic pointed elsewhere") is gone. |
| `DESIGN_DOC.md` | updated | Rewritten to the shipped flow and layers; no research claim; the v6 warm-up design is in git history. |
| `STORE_LISTING.md` | updated | Rewritten; each line tagged, linted, and mapped in `docs/STORE_CLAIMS.md`. Category, graphic and policy items are open (see questions). |
| `HANDOFF.md` | updated | Rewritten for v4; points at `docs/srs`. The v7 research base it carried (figures the BCs correct) is removed from it; see `docs/EVIDENCE_REVIEW.md`. |
| `PROJECT_INSTRUCTIONS.md` | updated | Edited in the documents commit: BC corrections applied and a status header added. Other v7 content (INV-2/INV-3 wording, sport track, protocols, physiology framing) is still there and flagged for the owner; `CLAUDE.md` wins. |
| `CHANGELOG.md` | kept | WP9 entry added with a Removed line. Older entries describe removed features as history and are not edited. |
| `docs/EVIDENCE_REVIEW.md` | updated | BC-04, 05, 06, 08, 10, 13 applied. The five-item roadmap in it pre-dates the SRS. |
| `docs/GAME_LAYER.md` | superseded in part | **Defect recorded (OQ-022), see below.** |
| `docs/LEARNING_LAYER.md` | superseded in part | Banner added. |
| `docs/RELEARNING.md` | superseded | Banner added; replaced by OD-12. |
| `docs/SESSION_SHAPE.md` | superseded in part | Banner added; breaks removed (RMV-15). |
| `docs/FLOW_V6.md` | superseded | Banner added. |
| `docs/ROADMAP_V1_1.md` | superseded | Banner added. |
| `docs/INTENT_ROUTER.md` | superseded | Banner added (RMV-18). |
| `docs/PRE_MORTEM.md` | kept as history | Banner added; not re-audited line by line. |
| `docs/FIRST_BUILD.md` | superseded | Banner added. |
| `docs/UNTIL_ITS_DONE.md` | superseded | Banner added. |
| `docs/TRACKS_DESIGN.md` | archive | Banner added (CL-01); tag `sport-track-v7`. |
| `docs/AGE_PICKER.md` | updated | Path to the flag list corrected. |
| `docs/COPY_STATEMENTS.md` | updated | Paths corrected; legacy section closed; the lint now covers the listing. |
| `docs/WHY_AUDIT.md` | updated | Registry path corrected. |
| `docs/UX_BASELINE.md` | kept | The WP0 baseline the release gate compares against. Its file paths are v7 paths, by design. |
| `docs/FLAGS.md` | new | Matches `lib/domain/flags.dart`; tested. |
| `docs/STORE_CLAIMS.md` | new | Claim to behaviour table for the listing; tested. |
| `docs/RELEASE_CHECKLIST.md` | new (WP10) | Release items, compliance records and owner actions; form tested by `test/release_checklist_test.dart`. |
| `docs/DOC_AUDIT.md` | new | This file. |
| `docs/visual/contrast.md` | updated (WP9b) | WP7 record. The harness it names was deleted after the OD-13 decision; the file now says so. |
| `platform/README.md` | removed (WP9b) | Obsolete: the Android project exists. Removed with `tool/bootstrap.dart`; remaining references are in historical documents (`docs/FIRST_BUILD.md`, `docs/UX_BASELINE.md`, older `CHANGELOG.md` entries). |

How the other documents were read: group A (README, DESIGN_DOC, STORE_LISTING,
HANDOFF, PROJECT_INSTRUCTIONS) in full; `EVIDENCE_REVIEW.md` in full. Groups B, C
and D: the first lines of each and a search for streak, points, XP, leaderboard,
league, train, improve your, sharper, boost, brain-chemistry terms and effect-size
patterns. `GAME_LAYER.md` was read further (sections 3 and 4 and its "built" list)
because the search found streak mentions. The other documents were not read
beyond that; their banners say what they were checked for.

## Findings

- **OQ-022 / defect in `docs/GAME_LAYER.md`.** No streak, points, XP, league or
  leaderboard mechanic is built or proposed there; section 3 refuses them. Two
  defects: section 4 is titled "the streak mechanic, pointed somewhere else" and
  presents the Ledger as an investment engine ("same engine, different fuel"),
  and its sample screen shows "12 blocks · 9 hours", a count and a sum that the
  never-aggregate rule forbids (CON-13, DR-08; removed in WP5). Recorded, banner
  added, text not rewritten.
- The old README line "The streak mechanic, pointed elsewhere" for the Ledger had
  the same framing; the README was rewritten without it.
- `STORE_LISTING.md` (v7) claimed a Games category, an ad and a purchase, a grid
  task, Mood, "under 12 MB" and a rewarded ad. None ship. Replaced.

## Evidence corrections (CL-05)

Applied exactly the list the owner gave; no others.

| BC | Outcome | Where |
|---|---|---|
| BC-01, BC-02 | applied: "no evidence of benefit (d = -0.09, CI -0.39 to 0.30)"; "breaks only above fifty minutes" dropped | `PROJECT_INSTRUCTIONS.md` |
| BC-04 | applied: one non-randomized cohort comparison, bottom 25 students, with remediation | `PROJECT_INSTRUCTIONS.md`, `docs/EVIDENCE_REVIEW.md` |
| BC-05, BC-13 | applied: Theobald g = 0.38 marked unverified; Carpenter (2023) marked could not be located | `docs/EVIDENCE_REVIEW.md` (HANDOFF no longer carries them) |
| BC-06 | applied as "unverified". **The TeaP abstract wording was not available to the session and is not quoted**; owner to supply it | `PROJECT_INSTRUCTIONS.md`, `docs/EVIDENCE_REVIEW.md` |
| BC-07 | applied: one adult RCT, n = 108, small positive-affect difference, no printed effect size; "fastest" dropped (and the vagal sentence and reaction-trial sentence, which RMV-01 and CL-03 remove anyway) | `PROJECT_INSTRUCTIONS.md` |
| BC-08, BC-09 | applied: d = 0.03 and d = 0.04 marked partly unverified | `PROJECT_INSTRUCTIONS.md`, `docs/EVIDENCE_REVIEW.md` (d = 0.03) |
| BC-10 | applied: I-squared 89%, both places | `docs/EVIDENCE_REVIEW.md` |
| BC-11 | applied: Maister as hypotheses, a design principle | `PROJECT_INSTRUCTIONS.md` |
| BC-14 | applied: Rogers and Monsell, and Leroy, kept as the stated rationale, marked unconfirmed here | `PROJECT_INSTRUCTIONS.md` |
| BC-03 | not found in repo, not applied, owner to confirm | |
| BC-12 | not found in repo, not applied, owner to confirm | |
| BC-15 | not found in repo, not applied, owner to confirm | |
| BC-16 | not found in repo, not applied, owner to confirm | |
| BC-17 | not found in repo, not applied, owner to confirm | |
| BC-18 | not found in repo, not applied, owner to confirm | |

## Removed (RMV), out of scope (OOS) and cleanup (CL)

"Test" names the test that holds the outcome. "Read" means the session looked
and no test asserts it.

| ID | Outcome |
|---|---|
| RMV-01 | Done. No physiology copy in `lib/` or `assets/` (searched for HRV, vagal, nervous system); prohibited-topic lint (`test/copy_lint_test.dart`). |
| RMV-02 | Done. No chemistry copy (searched); same lint. |
| RMV-03 | Done in WP2. Breathing is only the optional offer from the re-entry card (`test/ui/session_screens_test.dart`). |
| RMV-04 | Done. Corsi, drills, tap scorer, staircase and library are absent (`test/removed_files_test.dart`). |
| RMV-05 | Done. Phone-presence lint topic; none found. |
| RMV-06 | Done. Caffeine, sleep and exercise lint topic; none found. |
| RMV-07 | Done (read). No morning or evening control in `lib/` (searched); no test asserts it. |
| RMV-08 | Done. No staircase, fitted-parameter, interleaving or dashboard module (`test/removed_files_test.dart`, aggregate denylist). |
| RMV-09 | Done in the app (task-switching lint topic names Maister, Rogers, Monsell, Leroy). Docs: BC-11 and BC-14 applied; `PROJECT_INSTRUCTIONS.md` still presents Rogers and Monsell as rationale, marked unconfirmed, as the owner ruled. |
| RMV-10 | Done (read). No under-13 path; the listing makes no statement about children. Declaration is WP10 (RC-02). |
| RMV-11 | Done. Picker behind a flag, off (`test/ui/age_picker_test.dart`, both states). |
| RMV-12 | Done. Worry and anxiety lint topic; none found. |
| RMV-13 | Done in WP2. No card in a first session (`test/ui/session_screens_test.dart`). |
| RMV-14 | Done. Attention-span lint topic; none found. |
| RMV-15 | Done. No break card or timed break (`test/ui/session_screens_test.dart`, controller test). |
| RMV-16 | Done. No `Mood` type or sport palette in `lib/` (`test/removed_symbols_test.dart`); mentions remain only in the v3 key list used by the migration. |
| RMV-17 | Done. No onboarding file (`test/layer_map_test.dart`); flag dropped in migration (WP5). |
| RMV-18 | Done in WP2. Router, taxonomy, first moves and recents absent (`test/removed_files_test.dart`); `INTENT_ROUTER.md` bannered. |
| OOS-01 | Held. No strategic-resource reflection, willpower mechanic, app blocking, streak, points or network feature; no-streak and manifest tests. |
| OOS-02 | Held. README marks `ios/`, `macos/`, `linux/`, `windows/`, `web/` unsupported. |
| CL-01 | Done. Tag `sport-track-v7` exists on 448dba5 (`git tag`); `protocols.json` and sport UI absent; `TRACKS_DESIGN.md` is an archive with a status header. |
| CL-02 | Done in WP2. `protocols.json` removed; 22 protocols and 11 mechanics before, none after (the study path is the state machine). |
| CL-03 | Done. No reaction-trial code, strings or tests; the only `rt_history` mention is the v3 key list that the migration deletes. |
| CL-04 | Done. `DESIGN_DOC.md` and `STORE_LISTING.md` rewritten; claim table in `docs/STORE_CLAIMS.md`; listing lines linted (`test/docs_test.dart`). |
| CL-05 | Done as ruled: 12 of the 18 BCs applied exactly as listed, 6 recorded as not found in repo (above). BC-06 lacks the abstract wording. |
| CL-06 | Done. Status headers on the ten design documents, `README.md` rewritten, `CHANGELOG.md` kept. The audit dates in headers are 2026-10-25. Group B to D documents were searched, not read in full. |
| CL-07 | Done. Dead code, the widget, four packages and `_to_delete/v6_retired` removed. Strings: every registry entry is referenced outside `copy.dart` (searched). Audio: the seven wavs are all played through `AudioAdapter`; `cell.wav` and `lights_out.wav` do not exist and `make_audio.py` generates only the seven. `tick.wav` is kept: `CueSound` uses it. No skipped test (`test/skipped_tests_test.dart`). |
| CL-08 | Done. `flutter analyze` reports no issue; every `ignore` has a written reason (five test report lines got one in WP9). |
| CL-09 | Done. `lib/core`, `lib/lockout`, `lib/handoff` no longer exist; domain imports no other layer; the notifications port exists (`lib/domain/cue_ports.dart`); `protocol_runner.dart` and `lockout_screen.dart` were deleted in WP2 (`test/layer_map_test.dart`, `test/import_lint_test.dart`). |
| CL-10 | Done. `docs/FLAGS.md` matches `lib/domain/flags.dart` (`test/docs_test.dart`). |
| CL-11 | Done in WP0 and kept in the rewritten README; deletion of the scaffolds stays deferred. |

## WP9b follow-up (2026-10-25)

Done at the owner's request: `FakeClock` deleted (tests use `StepClock`);
`platform/README.md` and `tool/bootstrap.dart` retired (references: the README
line, `docs/FIRST_BUILD.md`, `docs/UX_BASELINE.md`, `CHANGELOG.md` history, and
`PROJECT_INSTRUCTIONS.md` for `FakeClock`; the live ones were fixed, the
historical ones left); `docs/visual/contrast.md` corrected; the release merged
release merged manifest checked with and without the three `tools:node="remove"` lines, which were then removed (see the CHANGELOG entry). `CLAUDE.md` still names `FakeClock`
and was not edited: it should read `StepClock` or "a fake clock".

Accepted open items (owner decision, no action in WP9b):

- `PROJECT_INSTRUCTIONS.md` keeps its v7 text, flagged by its status header.
- `lib/ui/settings.dart` stays in `ui/`, so platform adapters import it; a
  settings port in `domain/` is a later logic change.
- BC-06: the TeaP abstract wording is still to be supplied.

## Questions for the owner (as of WP9; the WP9b follow-up above resolves some)

1. BC-06: supply the TeaP abstract wording, and confirm BC-03, BC-12 and
   BC-15..18 (not in the repo).
2. `STORE_LISTING.md`: the category, keywords and feature graphic are open. Do you
   want the Play listing line "45 minutes" kept? It is the shipped default, not a
   fixed length (FR-AGE-01).
3. `PROJECT_INSTRUCTIONS.md` still carries v7 text (see the table). Do you want a
   full rewrite against `CLAUDE.md`, or should it be retired?
4. `docs/visual/contrast.md` refers to `tool/visual/effects_sidebyside_test.dart`,
   which is not in the tree. Was it never committed? The renders are in
   `docs/visual/`.
5. `platform/README.md` still says the native pieces are copied in once and
   describes `tool/bootstrap.dart`, which is now a partial script (permission,
   desugaring, portrait, the Do Not Disturb channel that the app does not use).
   Retire both?
6. Proposed SRS edits (for you or the requirements session, not made here):
   FR-HSC-01/02, FR-EXP-01..03, EI-02, EI-03, SC-07 and OD-07 describe the removed
   shortcut and export; ARC-01 lists "shortcut and widget" among the platform
   adapters; `30-gap-analysis.md` rows for the removed files; `40-build-plan.md`
   WP8 status (skipped); RC and CL text that names `core/` paths; ARC-01's list of
   files that import Flutter is out of date.
7. The three `tools:node="remove"` permission lines in the source manifest
   (WAKE_LOCK, ACCESS_NETWORK_STATE, FOREGROUND_SERVICE) were kept. Their cause
   (`home_widget` through `androidx.work`) is gone, but only a release build can
   show the merged manifest is clean without them. Run `flutter build apk --release`
   and `test/manifest_test.dart`; then they and `removedPermissions` can go.
8. `FakeClock` is now in `test/support/fake_clock.dart` and no test uses it
   (tests use `StepClock`). Delete it, or keep it because `CLAUDE.md` names it?
9. Layer note: `lib/platform/audio_service.dart` and `haptics_adapter.dart` import
   `lib/ui/settings.dart` (the settings reader uses `ChangeNotifier`, so it sits in
   `ui/`, as ruled). That points platform at ui. A settings port in `domain/`
   would fix it; it is a logic change, so it was not done in a mechanical commit.
10. `_to_delete/` is now empty and still excluded in `analysis_options.yaml` and
    `.gitignore`. Remove the folder and those two lines?
