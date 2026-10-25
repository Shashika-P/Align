# Changelog

## Unreleased - SRS WP10: release checklist, compliance records and round R3 pack

No feature code. Version stays 7.0.0+14. The release candidate is not signed or
published; those steps are the owner's (`docs/RELEASE_CHECKLIST.md`, section 4).

**Owner decisions applied (2026-10-25).** Boot receiver, option A: the manifest
keeps `RECEIVE_BOOT_COMPLETED` and now declares the plugin's
`ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`, both
`exported="false"`. Before this the permission was requested but neither receiver
was declared, so a scheduled reminder had no receiver to deliver it. Backup:
`android:allowBackup="false"` for v1 (OD-08, NFR-PRV-03). Trade-off: sentences
are not restored on a new phone, and a person who wants a copy has no way to make
one in v1. The owner may reverse this. No `dataExtractionRules` or
`fullBackupContent` were added; whether Android 12 and later also blocks
device-to-device transfer is not verified. The permission list is unchanged.

**Added.** `docs/RELEASE_CHECKLIST.md` (one row per RC-01..RC-08, NFR-REL-01 and
the privacy, legal, device and WP9 items, with owner action, evidence and status),
`docs/research/R3_facilitator_pack.md` (script, recording sheet, SUS sheet,
consent, assent and guardian consent texts, the "would change our mind" table
with tick boxes). Tests: `test/release_checklist_test.dart`,
`test/r3_pack_test.dart` (the pack passes the app copy-lint), receiver and
backup checks in `test/manifest_test.dart`, and `test_release/release_gate_test.dart`,
run apart with `flutter test test_release` after `flutter build apk --release`.
There a missing release manifest fails instead of printing a note, and an open
mandatory checklist item fails the run; it fails today because the owner items
are open.

**Removed.** Nothing from the app. WP10 adds no feature, and what round R3 shows
is not needed will be recorded after the round, not assumed.

## Unreleased - SRS WP9b: release manifest check and last cleanup

Follow-up to WP9. Version stays 7.0.0+14.

**Verified.** `flutter build apk --release` (1063 s cold, 371 s after the manifest
edit), then `test/manifest_test.dart` against the release merged manifest, with
and without the three `tools:node="remove"` lines. Both passed. Merged
permissions: POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, VIBRATE and
`com.align.align.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. No INTERNET. The
allowlist did not change. Not tested on a device.

**Changed.** `docs/visual/contrast.md` says its harness was deleted after the
OD-13 decision and was never committed. `docs/DOC_AUDIT.md` records the open items
the owner accepted (`PROJECT_INSTRUCTIONS.md`, the layer of `settings.dart`, BC-06).

**Removed.** The three `tools:node="remove"` permission lines and the `tools`
namespace in the source manifest, `removedPermissions`, `FakeClock`
(`test/support/fake_clock.dart`), `platform/README.md` and `tool/bootstrap.dart`
(the Android project exists).

## Unreleased - SRS WP9: cleanup and documents

The repo and its documents now match the app and the SRS. No behaviour change in
the app; WP8 (Could items) was skipped for v1. Version stays 7.0.0+14.

**Owner decisions applied (2026-10-25).** The home shortcut and widget are out of
v1: the Dart bridge, the Kotlin provider, its layout, drawable, info file and
strings, the manifest receiver and the `alignwidget://quick` filter. The code is
recoverable from the tags `sport-track-v7` and `srs-wp7`. Existing installs: a
widget already on the home screen disappears after the update; nothing else
changes.

**Added.** `test/layer_map_test.dart` (lib holds only domain, data, platform, ui
and the root; no `lib/core`, `lib/lockout`, `lib/handoff`; domain imports no other
layer; fakes stay out of lib; the top CHANGELOG entry has a Removed line),
`test/docs_test.dart` (listing lines pass the copy-lint and have a claim row; the
flag list matches the code; the document audit covers every RMV, OOS and CL ID).
New documents: `docs/DOC_AUDIT.md`, `docs/FLAGS.md`, `docs/STORE_CLAIMS.md`.

**Changed.** The legacy core files moved into their layers by script (no logic
changes): theme, motion, settings and copy to `lib/ui/`; audio, haptics, the
reminder adapter and its zone resolver to `lib/platform/`; `SystemClock` and
`PrefsStore` to `lib/platform/`; the flag list to `lib/domain/`; `FakeClock` and
`MemoryStore` to `test/support/`. `Haptics` is now only the static tap feedback.
`README.md`, `DESIGN_DOC.md`, `STORE_LISTING.md` and `HANDOFF.md` rewritten for
the shipped app; the evidence corrections BC-01, 02, 04, 05, 06, 07, 08, 09, 10,
11, 13 and 14 applied to `PROJECT_INSTRUCTIONS.md` and `docs/EVIDENCE_REVIEW.md`;
superseded design documents carry a status header.

**Removed.** 19 tracked files (git counts `clock.dart`, `store.dart` and the old `haptics.dart` as deleted because they were split or rewritten), 4 packages and 3 folders, in two commits. Files: `lib/lockout/
lockout_service.dart` and its test, `lib/handoff/intention.dart`,
`lib/ui/ledger_export.dart` (with its aurora, vignette and grain), `lib/core/
home_shortcut.dart`, the Kotlin widget provider, `align_widget.xml`,
`align_widget_info.xml`, `widget_background.xml`, the widget strings and the copy
under `platform/android/`, the unused `Haptics` instance members, the legacy
exclusion lists and the reachability test, and the lines about
`tool/simulate_ladder.py` in the README and DESIGN_DOC. Packages: `sensors_plus`,
`share_plus`, `path_provider`, `home_widget`. Folders: `lib/core`, `lib/lockout`,
`lib/handoff`. The retired v6 views in `_to_delete/v6_retired` (untracked) were
deleted with the owner's permission.

## Unreleased - SRS WP7: visual craft and accessibility

One neutral palette, one background effect, and the Class A accessibility
checks automated. Version stays 7.0.0+14.

**OD-13 decision (owner, 2026-10-25).** Grain removed (FR-VIS-03). Vignette
removed: no measurable benefit (FR-VIS-04). Aurora kept (FR-VIS-02) on the
condition that every label passes 4.5:1 (3:1 large) over all sampled drift
frames. Lowest text contrast per screen with the aurora on, after the fix:
Start 5.50, Plan 5.15, Re-entry 5.14, Breathing 5.14, Block 5.14, Paused 5.15,
Re-ask 5.15, Reveal 5.10, Closing 5.15, Ledger 5.15 (5.08 with delete asked),
Settings 5.09 (5.06), About 5.20, Age picker 5.60. Before the fix, button
labels sat at 4.12 to 4.30 on six screens; the aurora lifted the background
under them (the same labels were 4.95 to 5.12 without it). The side-by-side
images and the per-state figures are kept in `docs/visual/`.

**Added.** Tests `a11y_contrast` (rendered pixels, 12 drift frames, every
screen), `a11y_targets`, `a11y_scale` (text scale 2.0; strings 2x at scale 1.0
and 1.4x at 2.0 fail the build; 2x at 2.0 is report-only), `a11y_semantics`
(labels, reading order, Tab order, focus indicators, cues come with a screen
change) and `a11y_motion`, with `test/support/screen_tour.dart` and
`pixels.dart`. A test seam `Copy.debugTransform` for the long pseudo-locale.

**Changed.** Text scale is honoured up to 2.0 (was clamped at 1.3). Primary
button labels use the palette text colour instead of the accent. `Press` takes
keyboard and switch focus (Enter or Space activates) and draws a neutral accent
ring. Text fields sit in a `FieldFrame` whose border turns to the accent on
focus, and have screen-reader labels from existing strings. Rows of two links
wrap instead of overflowing. The theme's primary and selection colours are the
neutral accent (they were a leftover teal).

**Removed.** Grain (`_GrainTexture`, the per-frame `saveLayer`) and the
vignette layer from `Atmosphere`; the teal `primary` and selection colours in
`buildTheme()`. Not removed: the grain in `lib/ui/ledger_export.dart`, which
nothing imports (left for WP9).

## Unreleased - SRS WP6: reminders, Settings, the About screen and copy

The reminder, Settings and the Why screen meet the requirements, and every string
is in the tagged registry with no legacy exceptions. Version stays 7.0.0+14.

**Added.** A notifications port in `domain/cue_ports.dart` with a fake, and
`domain/cue_service.dart`: the reminder is opt-in, chosen once, and the OS
permission is requested only when the person picks a time in Settings. The
body is the person's last plan and nothing else (the service cannot read the
Ledger), on one silent low-importance channel with private lock-screen
visibility requested and inexact scheduling. Declining leaves it off and nothing
asks again. `domain/cue_schedule.dart` works out the next fire at the local
wall-clock time from a Clock instant and the device's UTC offset. `core/cue.dart`
is now only the Android adapter and sets the local time zone (`core/local_zone.dart`):
the old code initialised the time-zone database and never set the local
location, so `tz.local` was UTC. Settings (`ui/session/settings_screen.dart`):
Ledger link, reminder time, sound, vibration, reduce motion, About link, delete
all data, and a neutral line when the v3 to v4 migration has not completed
(also on the Ledger screen). Preferences are stored in the v4 namespace
(`data/layered_settings_store.dart`), with a v3 value read, never written, as
the starting value. The About screen (`ui/session/why_screen.dart`) rewritten to
five audited sentences, with the table in `docs/WHY_AUDIT.md`. The first-run age
picker (`ui/session/age_picker_screen.dart`, bands 13-15, 16-18, 19 and over)
behind `core/flags.dart`, off, with its removal criterion in `docs/AGE_PICKER.md`.
Prohibited-topic rules in the copy-lint (whole-word patterns). New machine
screens `why` and `agePicker` and events `OpenWhy` and `AgeBandChosen`.

**Changed.** The Settings link to the Why screen reads "About this app" instead
of "Read why this works"; the screen is titled the same. Sound, vibration and
reduce motion changes take effect straight away.

**Removed.** The untagged string table `lib/core/strings.dart`: 48 legacy keys,
36 deleted (`pickerBack`; `cueTitle`, `cueBody`, `cueNotNow`, `cueAnother`;
`settingsTitle`, `settingsBlock`, `settingsBlockWhy`, `settingsUntilDone`;
`paceOff`, `paceLight`, `paceSteady`, `paceThorough` and their four `...Why`
lines; `reviewTitle`, `reviewWhy`, `reviewYes`, `reviewNo`, `reviewSpan`,
`reviewSpanFirst`, `reviewGoneWhy`, `reviewSettingWhy`, `settingsReview`;
`settingsAbout`, `aboutBody`; `whyKicker`, `whyOne`, `whyOneLabel`, `whyTwo`,
`whyTwoLabel`, `whyThree`, `whyThreeLabel`, `whyFooter`) and 12 re-registered
with a tag. The transitional list is empty and its ceiling is 0. The Why
sentences with no permitted kind (Rogers and Monsell, Leroy, "the warm-up moved
that reconfiguration", "Nothing about you changed", and the rest: 13 rows in
`docs/WHY_AUDIT.md`). No physiology, chemistry, phone-presence, caffeine,
sleep, exercise or attention-span copy was left in the registry or in `lib/`
(WP2 removed it with the protocol data), so nothing was deleted for those
items; the lint now rejects them. The Settings block-length and
"until it is done" choices, the review-pace picker and the About text; `ReviewPace`
(`core/review.dart`) and `Settings.reviewPace`, `blockMinutes`, `openBlocks`,
`seenWhy`. The legacy `ui/settings_screen.dart`, `ui/why_screen.dart`,
`ui/cue_ask.dart` (the post-block reminder question) and
`ui/session/settings_placeholder.dart`. The six unused instance methods in
`core/haptics.dart` (`tick`, `settle`, `enter`, `latch`, `close`, `commit`; no
caller outside the file) and the `Timer` they used. The iOS notification options
in `core/cue.dart`. The one skipped test (`widget_test.dart`), replaced by real
tests; the skipped-test list is empty. Legacy exclusion lists: time violators
2 to 0, identifier violators 1 to 0, reachable legacy files 8 to 7.

## Unreleased - SRS WP5: v3 to v4 migration, deletion and the Ledger screen

The first launch of this build moves v3 data to v4, the person can read and
delete their own sentences, and the aggregates are gone. Version stays
7.0.0+14.

**Added.** `data/migration_v3_to_v4.dart`: copies every v3 sentence and its
date into the v4 Ledger (rung 1, next eligible two days after the migration
date, no plan snapshot, so prompts show the date), merges with sentences a v4
build already saved, carries the v3 last plan over unless v4 has one, reads the
copy back and compares it, writes a marker, then removes the old keys. v3 is
untouched until the check passes; a failed or interrupted run leaves it
readable and the next launch retries; a run that finds nothing writes nothing.
`data/v3_keys.dart` (the only place the v3 key names live), `data/v3_records.dart`
(the v1 to v3 record decoder, moved from `core/ledger.dart`),
`KeyValueStore.keys`, `LedgerStore.delete`, and a `DataEraser` port with
`AppDataEraser`. The Ledger screen (`ui/session/ledger_screen.dart`, reached
from Settings): each sentence with its date and the plan saved with it, newest
first, with a two-step delete on the row. Settings gains "Your sentences" and
"Delete all data" (two steps, no dialog); delete all data removes every
`align4.` name and every v3 key and returns to a fresh Start. New machine
screen `ledger` and events `OpenLedger` and `DeleteAll`.

**Changed.** Leaving a re-ask screen with the exit control now holds every
remaining due item exactly as "skip these" does (rung unchanged, asked today,
next ask one current interval away) and reveals nothing; before, it wrote
nothing. Migrated entries all fall due on the same day; the selection's
tie-break (oldest first, then id) decides which are asked first, and there is no
spreading rule.

**Not carried over.** v3 per-entry `successes`, due and held dates, and the
sentences' minutes. They are not mapped to a rung (owner ruling), and the held
span is not shown.

**Removed.** The aggregates and the state of removed features, deleted from
storage by the migration once the v4 copy is verified: `ledger_blocks`,
`ledger_minutes` ("Total minutes committed"), `session_count`,
`protocol_use_count`, `protocol_used_at`, `last_protocol_id`, `sc_*` (staircase),
`rt_history`, `seen_first_run` (onboarding), any palette or Mood key,
`last_target` and `last_recall` (subject-label state), the v3 `last_plan` pair
(after it is carried over), and finally `ledger_entries` (the sentences in v3
form). In code: the `Ledger` class and `lib/core/ledger.dart` (block and minute
totals, `record`, `capacity`, `clear`), the legacy `lib/ui/ledger_screen.dart`
and its `ledgerTally` ("{blocks} blocks · {time}"), the block and minute
totals on the export card (`ledger_export.dart`), the clear-the-ledger row in
the legacy settings screen, 11 legacy strings (`ledgerTitle`, `ledgerOpen`,
`ledgerEmpty`, `ledgerTally`, `ledgerHeld`, `ledgerClear`, `settingsClearSure`,
`ledgerToday`, `ledgerYesterday`, `ledgerDaysAgo`, `ledgerWeeksAgo`; the legacy
string ceiling goes from 59 to 48), and the `Ledger` test group in
`test/craft_test.dart`.

## Unreleased - SRS WP4: the re-asks (SC-03)

Due sentences are asked again in the closing step, before the new sentence, with
a typed attempt first, a fixed ladder, a small cap and a "skip these" control.
Version stays 7.0.0+14.

**Added.** `domain/ladder.dart`: the ladder (rises only on "I remembered it",
resets only on "I did not remember it", an unmarked or skipped item holds its
rung and returns no sooner than its current interval from the day it was last
asked), selection (earliest-due first, up to the cap, minus the sentence the
re-entry card showed), and display order (hardest rung first, then the new
sentence). Two screens, `ReaskScreen` (date and saved plan, a field, Skip, Skip
these) and `RevealScreen` (the original, optional marks). The queue arrives with
the event that ends the block, so the state machine stays pure. One boolean per
v4 entry, `easierNext` (set only by a reset, cleared by any later ask), drives
the cue after a reset: half the words rounded down, or the shorter question for
a one-word sentence. `LedgerStore.update`. DR-01 already lists the field.

**Numbers, not evidence-based.** The intervals are the v7 build's declared
"steady" pace from `docs/UX_BASELINE.md` section 8: 2 days doubling per rung,
held at 60 days from rung 6. A fresh rung-1 entry with empty dates is due 2 days
after it was written. The cap is the AgeProfile's `reAskCap` (2). The v7 build
actually asked one item per session whatever the pace said; WP4 uses the
declared 2 (owner ruling). Nothing is retired at the top rung (owner ruling).

**Changed.** The closing step can be preceded by the re-ask screens; they add no
required input (the flow-walk ceiling is still two). `core/review.dart` is now
only the legacy `ReviewPace` name list that the settings code still reads.

**Removed.** The v7 review logic: `ReviewSchedule` and the per-pace gaps, ratios,
caps and per-session maxima (`core/review.dart`), `Ledger.due` and
`Ledger.grade` (`core/ledger.dart`), `ui/review_view.dart` (the show-first card),
`test/review_test.dart` (433 lines, replaced by `test/domain/ladder_test.dart`,
`test/domain/reask_flow_test.dart` and `test/ui/reask_screen_test.dart`; its v1
to v3 record tests moved to `test/ledger_v3_records_test.dart` for WP5), and
`tool/simulate_ladder.py` (it simulated the removed Corsi staircase, not the
re-ask ladder).

**Not done here.** The settings pace picker (`ReviewPace`) and `ledgerTally` are
legacy and are WP5/WP6's. Nothing was run on a device.

## Unreleased - SRS WP3: block robustness (pause, interruption, kill-restore)

The locked block can be paused and resumed with no loss of position, survives an
interruption, and comes back after the app is killed. Version stays 7.0.0+14.

**Added.** The block counts running time only (`BlockTimer`: counted time, not a
deadline), so paused time never counts and nothing extends or expires the block
(FR-BLK-03). A pause control beside Exit on the block; one neutral paused screen
(`ScreenId.paused`) serves a pause, an interruption and a restore, with resume,
end and exit and no time number. End goes to the closing step, which does not
depend on the block's length. The v4 block record (`domain/block_state.dart`,
`data/v4_block_store.dart`: state, counted time, length, plan; `align4.` only,
atomic) is written at block start, on pause, on interruption and as a
checkpoint, and cleared when the block ends, is left or is exited. A killed
process restores onto the paused screen at the last written position; the dead
time is not counted and nothing is recorded until the closing step is saved.

**The lock.** The only lock the block has is the immersive screen (system bars
hidden, black frame, the statement "This app locks only itself. It does not block
other apps."); back is the exit event on every screen but Start and is not
trapped. The paused screen releases the immersive lock through a new
`ScreenLockPort` (`platform/screen_lock_adapter.dart`) and resume holds it again.
No permission was added.

**Interruption.** Backgrounding during the block freezes the count and persists
at once (nothing lost). It is silent while the app is away; when the person is
back (or after a restore) the paused screen is announced once with a settle
sound and a light pulse through the usual ports, so the sound and haptics
settings apply (CON-17).

**Persistence interval (not evidence-based).** A running block is checkpointed
every 15 s of counted running time, driven by the existing once-a-second check.
A killed process loses at most 15 s plus that check, about 16 s. Pause and
interruption write immediately and lose nothing. No break exists at any length:
no screen, event, stored field or timer (FR-BLK-06, RMV-15).

**Removed.** `ui/return_view.dart` (the v3 closing screen, which needed
`LockoutService`; the paused screen and `ClosingScreen` replace it); the `S`
keys only it used (`closingRecall*`, `closingStuck*`, `closingDone`,
`closingSkip`, `handoffConfirm`) and their `copy_test` cases, including the last
skipped copy test; `BlockTimer.startMs` and `endMs` and the "in memory only"
block. `lockout_service.dart`, `lockout_test.dart` and `handoff/intention.dart`
stay for WP9. Legacy lists shrank: time violators 3 to 2, string keys 68 to 59,
skipped tests 2 to 1.

## Unreleased - SRS WP2: the repeat session, and the removals

A returning person confirms a pre-filled plan, sees the re-entry card for up to
ten seconds, studies and closes. The v3 protocol machinery is gone. Version
stays 7.0.0+14.

**Added.** The re-entry card (`ScreenId.reentry`, FR-OPN-01..04, FR-OPN-06): the
latest closing sentence with its age, the plan just confirmed, a progress line
and a skip. It shows only when a saved last plan and a Ledger entry both exist;
it ends by itself at ten seconds (`domain/reentry.dart`, clock arithmetic);
backgrounding ends it and returns to the plan step with no write. The optional
breathing offer (`ScreenId.breathing`, FR-OPN-05, `domain/breath_pacer.dart`):
instruction-only copy, one way back, and the in-breath and out-breath cued once
each through the existing audio and haptics ports (`breath_in`/`breath_out` with
a light/medium pulse), so the sound and haptics settings apply. `removed_files_test`
keeps removed files and names from coming back.

**Removed.**
- The Corsi task: `activation/corsi_engine.dart`, `ui/activation_view.dart`,
  `ui/grid_painter.dart`.
- All 8 drills and their 8 views (`drills/*`, `ui/drills/*`), `grounding/*`
  (tap scorer and the old pacer), `ui/grounding_view.dart`, `core/staircase.dart`.
- The router set: `core/intent_router.dart`, `assets/data/taxonomy.json`,
  `core/first_moves.dart`, `core/recents.dart` (v3 keys are left in the store,
  untouched, until WP5).
- The protocol library: 22 protocols and 11 mechanics down to none. The study
  path is the state machine and the breathing offer is code, so `core/protocol.dart`,
  `core/phase_guide.dart`, `core/session_plan.dart`, `core/session_shape.dart`
  and `assets/data/protocols.json` are gone. "protocols.json validates at load"
  is moot.
- The v3 root and screens that only served those: `legacy/app_v3.dart`,
  `ui/protocol_runner.dart`, `ui/start_screen.dart`, `ui/plan_screen.dart`,
  `ui/library_screen.dart`, `ui/lockout_screen.dart` (replaced by
  `ui/session/block_screen.dart`; WP9 no longer removes it), `core/session.dart`.
  `lockout_service.dart` and `lockout_test.dart` stay until WP9.
- Three audio cues: `sigh_top.wav`, `cell.wav`, `lights_out.wav`, with their
  `Sfx`, `AudioService` and `Haptics` entries and `tool/make_audio.py` code.
- 123 unused keys of the legacy string table `S` (68 remain, all used by screens
  that later packages rewrite).
- 53 files in all: 37 in `lib/`, 5 in `assets/`, 11 in `test/`.

**Tests.** 467 passed (4 skipped) before WP2; 341 passed (2 skipped) after. The
drop comes only from deleted tests, whose subjects are gone: `corsi_engine_test`,
`drills_test`, `drills2_test`, `staircase_test`, `breath_pacer_test` (replaced by
`test/domain/breath_pacer_test.dart`), `flow_test`, `protocol_test`,
`intent_router_test`, `first_moves_test`, `session_plan_test`,
`session_shape_test`; plus the cases in `copy_test` and `review_test` that
covered removed features. New tests cover the card, the interruption, the
breathing cues, the cue gates and the removals.

## Unreleased - SRS WP1b: the first session, start to finish

A person can now confirm a first move, study in a locked block, write one
sentence (or choose "nothing comes to mind", or skip) and see it saved. Version
stays 7.0.0+14.

**Added.** The block as timestamp arithmetic (`domain/block_timer.dart`: end =
start + the profile's block length, refreshed by a `Ticker`, no tick counting);
the closing step with one field, save, "nothing comes to mind", skip and an exit;
the v4 Ledger entry (`domain/ledger_entry.dart`, DR-01 field for field, rung 1 as
data only) and its store on `V4Store`; a one-time "Saved on this device" note on
Start. A killed app loses the block and opens on Start with no record. Skip and
"nothing comes to mind" write nothing.

**Owner rulings (after WP1a).**
- Manifest: `WAKE_LOCK`, `ACCESS_NETWORK_STATE` and `FOREGROUND_SERVICE` (added
  by `androidx.work`, which arrives through `home_widget` -> `glance-appwidget`)
  are removed with `tools:node="remove"`. `RECEIVE_BOOT_COMPLETED` is declared
  and allowlisted because the WP6 reminder must survive a reboot.
- **Waiver, `http` (via `audioplayers`):** waived for v1. The guarantee is no
  `INTERNET` in the release manifest, which `manifest_test.dart` now checks on the
  release merged manifest (and always on the source manifest). Revisit only if
  Play review or trust demands it.
- Build: `kotlin.incremental=false` in `android/gradle.properties` fixes the
  cross-drive Kotlin failure.

**Removed.** The `Mood` type (buzzing, foggy) and its keying, replaced by one
fixed `Pacing` set; the buzzing, foggy and sport palettes and `Palette.of`
(RMV-16); the block and closing placeholder screens and `ClosingDone`;
`session.dart` from the reachable-legacy list. Legacy screens are untouched
(aurora, grain and vignette stay: OD-13 is open).

## Unreleased - SRS WP1a: skeleton and enforcement

The v4 architecture is built next to the legacy code, and the rules that were
written down are now tests. Legacy code stays compiled but unreachable.

**Added.** Layers (`domain`, `data`, `platform`, presentation) with ports and
fakes; an explicit session state machine; declared screen specs and a flow-walk
that fails above two required interactions; a tagged strings registry with a
copy-lint; import-lint, permission-allowlist and no-streak tests; a separate
`align4.` storage namespace that never writes v3 keys; Start and Plan, with
placeholder block and closing.

**Owner rulings.**
- Copy tags: PS-01..PS-09 are defined in `docs/COPY_STATEMENTS.md`; PS-10
  (research statements) is prohibited unless the owner rules otherwise.
- Tag `label` is allowed for plain control labels: at most three words, no
  sentence, still subject to the banned-word and exclamation-mark checks.
- Tests that belong to a later work package are skipped with a reason that
  names it; the list may not grow.

**Fixed.** `tool/check_dart.py` reads files as UTF-8, so it runs on Windows
without `PYTHONUTF8`. `analysis_options.yaml` excludes `_to_delete/**` and the
platform folders. The "slot arithmetic" test no longer depends on shipped
protocol timings.

**Removed.** The onboarding screen (`ui/onboarding_screen.dart`), its stage in
the legacy root, the `seenFirstRun`/`markFirstRunSeen` flag code in `Settings`
(the stored `seen_first_run` key stays until the WP5 migration), the
`S.onboard*` strings, and the onboarding assertions in `copy_test.dart`. Nothing
else: `library_screen.dart` stays because the legacy Start screen still imports
it, and the legacy root moved to `lib/legacy/app_v3.dart`, unreachable.

## 7.0.0 — 2026-09-13

Guidance. Written after somebody actually used it and said:

> *"Like a puzzle, no user guidance, takes way too much time, and I am dumb
> founded waiting there."*

Four complaints, and three of them are one failure with a name. Maister's
*Psychology of Waiting Lines* (1985): **uncertain waits feel longer than known
finite ones**, and **unexplained waits feel longer than explained ones**.
Nielsen's threshold puts it beyond argument — past ten seconds attention is lost
without a percent-done indicator and a time estimate. Align's phases ran twenty
to a hundred seconds with **neither, and no stated reason**.

**The spatial grid is off the study track.** It was 40–100 seconds of every
180-second study warm-up, it was the "puzzle", and the evidence for it was
always the weakest thing in the app — `docs/EVIDENCE_REVIEW.md` had already
concluded the warm-up was its least-supported part. **The study warm-up is now
45–85 seconds instead of 180.** The grid stays for sport, where tracking a ball
before batting explains itself.

**Every phase now says what it is, how long is left, how far through, and why.**
A label, a countdown, a determinate bar, one sentence of reason, and a Skip at
the same size as everything else. Myers (1985) found 86% of people preferred a
percent-done bar even when it shortened nothing; they were not asking for speed,
they were asking to know.

**The plan screen shows a method for the hour.** Not one sentence — three steps
with minutes on each, matched to what you typed at the start:

```
5 min    Without looking, write the method for the first kind of problem.
         Retrieving before you look is the step people skip.
30 min   Work problems, mixing the types rather than doing all of one.
10 min   Redo the one that came apart, from a blank page.
```

This is the recommendation `docs/EVIDENCE_REVIEW.md` ranked third and the reason
it mattered: Biwer's Study Smart taught students *which* strategies to use, the
belief change held at twelve weeks, and the bottom quartile moved 60% → 80%.
Align influenced the first ten seconds of the hour and then locked itself.

Zero typing is required — step one is the first move and it is already written.
Still one button. The v6 rule holds.

**The block screen shows the current step.** A glance mid-session now says
*Step 2 of 3 — work problems, mixing the types* rather than only how long is
left. A timer tells somebody the hour is passing, which they can feel; an
instruction tells them what to do with it, which is what they came for.

**The founding constraint is retired, deliberately.** *"Align is a door to the
room, not the room itself"* was the right rule while the app was a warm-up. The
evidence review found the warm-up is the weakest part and the hour is where the
gains are; the person using it independently found the same thing. Align is now
a study-session companion: it starts you fast, tells you what to do, and keeps
what you learned.

## 6.1.0 — 2026-09-06

The personal record. Evidence in `docs/EVIDENCE_REVIEW.md`.

**Carpenter (2023) reviewed five ways to make students actually use retrieval
practice.** Telling them it works does not change what they do. Letting them
directly experience it working does not either. One of the three things that
does is **individualised feedback showing concrete learning benefit** — and
Theobald's meta-analysis of 49 SRL studies (5,786 students) independently found
feedback to be the moderator predicting larger effects.

**Align had banned exactly this since v2.0.** INV-7 forbids performance claims,
for good reason: Lumosity paid $2M for making them. But it was being read as
*never show the person anything about how they are doing*, which threw out the
one mechanism the evidence says converts knowing into doing.

**The distinction the invariants never drew:** a claim about the app is a claim;
a record of what the person did is not. "Align makes you sharper" stays banned.
*"You wrote that 19 days ago, and it is still there"* is their own record, in
their own words, about their own material, compared to nobody.

So the Ledger now stores **when** a sentence was last retrieved, not just how
many times. On a held answer the warm-up states the span. On the Ledger each
entry carries *still there 19 days later*. That is the whole feature.

**It is a record and it must never become a score.** The span is written-to-held,
never written-to-today — counting to today would let the number grow while
somebody does nothing, which is attendance wearing the costume of learning. It
is per entry and **never aggregated**: no total, no average, no longest. A test
asserts those names do not exist, because an aggregate is a number to optimise
and a number to optimise is a number to fall behind on.

**Record format v3** — `v3|atMs|minutes|successes|dueMs|heldMs|text`. v2 entries
(5.3 through 6.0) read back with no span rather than a wrong one: the app does
not know when they were last held, and inventing a date would be inventing the
evidence. v1 entries still survive two format changes.


## 6.0.0 — 2026-08-29

The subtraction release. Reasoning in `docs/FLOW_V6.md`.

**Align asked for thirty-four elements before one minute of study.** Onboarding
3, resume card 1, picker 6 + 11, mood question 3, hand-off 10. Every one of them
defensible on its own; every one added by a release that never removed anything.
The founding rule — *a menu is a decision, and decisions are the thing being
removed* — had been quietly inverted. This is not a psychology problem, it is an
arithmetic one.

**The new rule: two required interactions. One before the work, one after.**
`test/flow_test.dart` enforces it, and any release that adds a third fails the
build.

**Start.** One field, one button. The field is pre-filled with last time's
answer, so the common case is pressing Begin and nothing else; an empty field
still starts Quick Ready, because nobody is ever stalled at the door. The router
picks the warm-up silently and states it as a confirmation, not a choice. The
library — all twenty-two, now flat rather than nested — is one line underneath.

**The resume card is gone.** It started a protocol on its own after 1.5 seconds.
The app taking an action nobody asked for was the single most confusing thing it
did, and "tap Change within a second and a half or something begins" is a trap
dressed as a convenience. The start field remembers instead: same continuity, no
ambush.

**The mood question is gone.** Three options put to somebody before they had
done anything, asking them to introspect at the exact moment introspection is
what they are trying to escape — and asking for information the app already
measures. `ResetSignal` infers "wound up" from breath jitter and reaction
variability *during* the protocol, and the breath pacer converges on somebody's
own rhythm in two cycles. Watching the thumb beats asking the question.

**The hand-off is one line.** The goal field went (what you typed at Start *is*
the goal — asking twice was duplication introduced in v5.2 and never noticed),
the four chips became one suggestion with *Another*, and the obstacle field sits
behind one word. The remaining field **arrives pre-filled** with a real move
matched to what you typed: a self-written plan beats a given one, but a given
plan beats no plan by far more, and nobody writes into an empty box at eleven at
night. One keystroke replaces it.

**The review moved into the warm-up.** Retrieving your own sentence from an
earlier day is a better activation for studying than a spatial puzzle is — same
purpose, same thirty seconds, in the domain the next hour is actually in. And
when the answer is *not any more*, that sentence becomes the pre-filled first
move on the next screen.

**Sound and haptics are now paired everywhere.** `enter` and `close` were audio
only, which meant the two moments bracketing the whole session were the only
ones the hand could not feel. The warm-up requires no taps end to end, and with
nothing asked of the person, silence and stillness together read as a frozen
app. Full map in `docs/FLOW_V6.md`. The door closing gets **the latch** — two
medium pulses ninety milliseconds apart, once per session, the only flourish in
the app.

**Not a rewrite.** The engines are untouched: 4,400 lines of drills, staircase,
protocol repository, ledger, review schedule, intent router and session shape,
all tested, all of which compiled clean on the first attempt. v6 replaces the
2,200 lines of flow sitting on top of them, which is where all thirty-four
decisions lived. The psychology did not change either — it was never the
problem. It was buried under an interface that asked thirty-four questions
before it let anybody reach it.

**Removed:** `picker_screen.dart`, `mood_view.dart`, `handoff_view.dart`, and 22
orphaned strings.

## 5.4.1 — 2026-08-29

Tooling for the first compile. No behaviour change.

**`tool/bootstrap.dart`** does everything in `platform/README.md` in one
command: copies the widget's Kotlin and layouts, merges the strings, inserts the
`<receiver>`, the `alignwidget://quick` deep link, `POST_NOTIFICATIONS` and the
portrait lock into the manifest, writes the Do Not Disturb channel into
`MainActivity.kt`, and turns on core-library desugaring in whichever of
`build.gradle` / `build.gradle.kts` Flutter generated.

Written in Dart because anybody who can build this app already has the Dart SDK,
so there is nothing to install and it behaves the same on every platform. It is
idempotent and takes `--dry-run`.

The reason it exists: doing it by hand is eight file operations and four XML
insertions, and **the failures are silent**. A missing `<receiver>` does not
error — the widget simply never appears in the picker, and you lose an evening.

Both the manifest and Gradle transforms were verified against real
`flutter create` output before shipping: the patched manifest parses as XML,
carries `POST_NOTIFICATIONS` and neither `SCHEDULE_EXACT_ALARM` nor `INTERNET`,
puts the receiver inside `<application>`, and leaves the activity with exactly
two intent-filters. Both Gradle flavours end with balanced braces, one
`compileOptions` block and no stale Java 11.

**`docs/FIRST_BUILD.md`** is the walkthrough: install, generate, bootstrap,
`dart fix --apply`, analyze, test, run — plus the five places most likely to
break and why.

## 5.4.0 — 2026-08-29

The last item on the not-built list. Reasoning in `docs/UNTIL_ITS_DONE.md`.

**A fifth block choice, with no length on it.** *Until it is done* has been the
top request from neurodivergent users since `docs/PRE_MORTEM.md` was written and
the app had no answer for it through five releases.

**It is not the timer removed.** Three things change together. The hand-off asks
a different question — **"What does done look like?"** — because "until it's
done" is a vague goal and vague goals lose to specific ones; naming the finish
line is what makes this a bounded session without a clock on it. The number on
the block screen **counts up rather than down**, which is the same information
and not the same message: a number going down is a deadline, a number going up
is a record of what you have already done. And the silent haptic keeps arriving
every sixteen minutes, indefinitely — an external clock for somebody whose
internal one is not tracking, saying *time is passing* without saying *time is
running out*.

**It is still bounded.** Four hours, never shown as a target, because an
unbounded lock is a trap and INV-5 has forbidden traps since v1. Past two hours
the screen says one thing, once: *there is no prize for longer.* It does not
repeat.

**Done is not abandoned, and that distinction is the bug that was waiting to
happen.** *"It is done — close it out"* ends the block properly: the closing
question fires and the block is recorded at what it actually took. *"Something
came up"* still skips it, as it always has. Collapsing the two would have meant
every finished open block silently skipped the retrieval — and since v5.3 the
Ledger is what the spaced-review schedule runs on, so it would have quietly
stopped filling for anybody using this mode.

**Also:** the block row is now a `Wrap` rather than a `Row`. Five choices where
one is words overflows a fixed row at 1.3× text scale, which is the scale the
app already promises to honour.

## 5.3.0 — 2026-08-27

The app has been collecting the most valuable thing it could and then throwing
it away. Full reasoning in `docs/RELEARNING.md`.

**Every block since v3.0 ends with one sentence — and nothing ever asked about
it again.** It is in the person's own words, about their own material, and it is
already known to have been retrievable once. Karpicke & Roediger: dropping an
item from further *retrieval* after one success is exactly the condition that
falls apart a week later. Cepeda et al., 254 studies and ~14,000 participants:
spacing beats massing and the benefit grows with the gap. Rawson & Dunlosky's
successive relearning is the largest applied effect in the literature, and it is
structurally the one thing an app that sees somebody three times a week can do
and almost nothing else can.

**So one card now sits in the hand-off**, between the goal field and the first
move. *Still there?* — a line from an earlier day, and two answers. The
placement is the design: by that point the target is named, so the question
lands in the right domain, and if the answer is *not any more* then **that is
the first move** — the field below fills with "Say back: …". Nothing else in the
app knows what you have actually lost. Both answers are the same size, weight
and colour; the app wants whichever one is true.

**Four levels, and the choice is the point twice over.** *Never / Now and then /
Steady / Often* — first gaps of 4, 2 and 1 days, growing ×2.4, ×2.0 and ×1.7 to
caps of 90, 60 and 45 days, offering at most 1, 2 or 3 per session. It sets a
real schedule, and offering the choice at all is autonomy support, which Wulf &
Lewthwaite's OPTIMAL framework finds moves performance on its own. On expanding
versus equal intervals the file is honest: Karpicke & Roediger (2007) found
equal matching or beating expanding, so *whether* it is spaced matters far more
than the shape, and no curve was fitted to anything.

**There is no debt, and that is the load-bearing rule.** Nothing accumulates,
nothing is ever overdue, and no screen anywhere counts what is waiting. At most
one item per session surfaces; everything else silently waits. A backlog of four
hundred cards is a monument to having stopped, and this is precisely the
audience that quits on seeing one. A miss steps back one level rather than
resetting, and no entry is ever scored, deleted or renamed — the Ledger keeps
its original text and date through every grading, because it is a schedule and
not a report card.

**Never on the sport track.** Asking a cricketer about the Krebs cycle four
minutes before they walk out to bat is not spaced retrieval.

**The record format is versioned.** `v2|atMs|minutes|successes|dueMs|text`, with
the tag leading, because the v1 format joined surplus fields back into the text
and any other placement would silently misread a sentence starting with digits
and a pipe. v1 records decode with one success and no schedule, so they are
spaced from the day they were written rather than all landing at once on the
first launch of the new build.

**Fixed: clearing the Ledger and switching off the daily cue were unreachable.**
`SettingsScreen` took `ledger` and `cue` as optional parameters documented as
"present when opened from the picker", and the picker did not pass them — for
three releases. Nothing broke and no test went red. "A private record nobody can
delete is not private" has been in the source since v4.0 and was not true. Now
passed, and guarded by a source-level test, because an optional parameter that
exactly one call site is supposed to supply is a parameter that will one day not
be supplied.

## 5.2.0 — 2026-08-27

Say it instead of finding it. Full reasoning in `docs/INTENT_ROUTER.md`.

**One field at the top of the picker: "What are you about to work on?"** Type
"operational research" and the problem-sets protocol is set up before you
finish the word; type "indoor cricket" and it is the batting drill. 419
keywords across 20 routes in `assets/data/taxonomy.json`, 11 KB, matched
on-device in a few hundred string comparisons. No network, no model, no
latency, and nothing typed leaves the phone.

This **replaces** the choosing rather than sitting in front of it. Twenty-two
protocols is a good library and a bad menu, and a person who already knows what
they are about to do should not have to work out which of our names describes
it. Type nothing and the screen is exactly what it was.

**What the field is for, and what it is not.** The tempting claim is affect
labelling. It is the wrong citation: that literature is about naming *emotions*
and "Excel Solver optimisation" contains none. What does apply is Masicampo &
Baumeister — an unfinished goal keeps intruding until a **plan** is made, and
their participants stopped being distracted the moment they wrote down how they
would meet it, task still unfinished. So the text is carried through the warm-up
and pre-filled into the hand-off rather than being asked for again three minutes
later, which would undo the thing that just worked.

**The router is built to decline.** No match returns nothing and the list is
shown. A menu cannot be wrong; a confident mis-route can, and it spends trust at
the exact moment the app is being relied on. Word boundaries throughout, so
"start studying" cannot reach the racing grid — seven such traps are in the
tests. Longest match wins, so "read the problem set" goes to maths. State
outranks subject: "overwhelmed" gets the Reset whatever else is in the sentence.
And whatever it picks is stated on screen with the words that caused it quoted
underneath, one tap from being overruled.

**The keywords turned out to be copy.** The screen quotes the matched words
back, so every keyword is a string the app can be caught displaying beside a
protocol name. The INV-7 ban list found three on its first pass — `aim
training`, `ranked`, `training session` — all reading as Align endorsing a
training claim rather than repeating a word somebody typed. Reworded, and
`copy_test` now scans the taxonomy. That is the third surface the tone rules
have had to grow into this week.

## 5.1.0 — 2026-08-27

The last big item on the not-built list, and the sequencing rule it forced.

**"The switch you did not make."** Offered once, unprompted, after the first
block anybody finishes: three short passages on task-set reconfiguration
(Rogers & Monsell) and attention residue (Leroy), and what the three minutes
actually did about them. 161 words. Both mechanisms are attributed, because an
explanation that names its sources is the thing people pass on and an
unattributed one is a wellness slogan.

The order is the whole design. Every app in this category opens with its
explanation — a neuroscience carousel in front of somebody who has felt nothing
yet and is looking for the skip button. Told there it is a claim to be taken on
trust; told after an hour that already happened it is an account of something
the person recognises. It is also the app's most plausible organic-growth
surface, for a reason unrelated to growth: insight gets screenshotted,
instruction gets skipped.

It ends on *"Nothing about you changed. The switch happened somewhere it cost
less."* That is the honest account of what Align does, it is sufficient, and a
test now asserts the sentence is still there — this is the one screen in the
app where every persuasive thing that could be said is a sentence INV-7
forbids.

**The cue now waits for the second block.** Both post-block screens were
landing on the same person on the same evening, which turns the reward for
finishing an hour into a queue of two things the app wants. The first block
earns the explanation; the cue question waits. That also puts the question to
somebody who has already come back once without being asked — the only person
whose yes is worth having, since a cue accepted by someone who never returns is
just a notification nobody wanted.

**Also:** the explanation lives permanently in settings afterwards. Something
the app says once and can never be asked to repeat is a thing people write
reviews about. It is deliberately *not* offered on a cold open, even when still
owed: someone opening Align is opening it to start.

## 5.0.0 — 2026-08-27

The three levers that were named as missing, plus a correction to how a block
is shaped. Reasoning in `docs/SESSION_SHAPE.md`.

**The block is no longer one goal.** Bandura & Schunk: proximal sub-goals took
children from 5% to 75% on the same material a distal goal took to 45%, with
self-efficacy and voluntary interest splitting the same way. Align was shipping
the losing arm. The hand-off now asks for **the first segment** — *"For the next
15 minutes"*, with *"45 minutes in all, in 3 parts"* under it — and each
boundary during the block produces one **silent haptic pulse**. No sound, no
screen, nothing to read.

**Breaks are earned, not assumed.** The micro-break meta-analysis (22 samples,
2,335 people) found vigor d = .36 and fatigue d = .35, both real — and
performance on **cognitive** tasks at **d = −0.09**. So nothing under fifty
minutes gets a break at all; above that it gets a real one, six to twelve
minutes, offered with an equal-weight *Keep going instead*.

**Willpower is not a battery.** Ego depletion failed two pre-registered
multi-lab replications (23 labs/2,141 people at d = 0.04; 36 labs/3,531 at
d = 0.06) and the glucose account was rejected. Nothing in Align claims a
resource is being restored, and nothing ever will.

**The home-screen widget.** One line — the last thing you wrote — and a tap that
opens Quick Ready. No timer, no count, no streak: a widget with a number on it
can make someone feel behind while they are looking at their photos. Kotlin and
manifest entries in `platform/`.

The tap is handled on **both** launch paths — cold start and, via
`HomeWidget.widgetClicked`, taps that arrive while Align is still resident,
which on Android is the more common of the two. It outranks the resume card,
and it is refused during a block and in front of the closing question: a
shortcut that discards a running lockout is not a shortcut. A one-tap entry
point that works one time in three is worse than none, because it teaches
people it does not work.

**The daily cue.** One silent notification a day, at a time the person picked,
carrying their own last plan and nothing else. Asked once, after the first
finished block — never before. Scheduled *inexactly* on purpose, so Align never
requests the exact-alarm permission. Switchable off in settings.

**The shareable Ledger.** A film-strip export — sprocket holes, six frames,
grain, the app's own backdrop — previewed at full size before it goes anywhere.
No hashtags, no link, and the word Align appears once, small, at the bottom.

**Also:** every control now answers the finger with a haptic on the way *down*,
weighted by what was touched — selection click for chips and rows, light impact
for primary buttons. A medium impact on everything would be exhausting inside a
minute.

**The tone rules now cover the protocol library.** `copy_test` only ever
scanned Dart, but the architecture means most new user-visible text arrives as
**content** — 88 names, blurbs, prompts and hints in `protocols.json` that no
rule had ever read. It found one on the first run: *"the exam hall, the final,
the penalty"*, now *"the spot kick"*. INV-7 is the one rule with a $2M
precedent behind it, and it was covering less of the app with every release.

**`tool/check_dart.py` learned a new class of compile error** — a `dart:`
symbol used without its import, which balances brackets, passes every other
check, and does not build. Proven against a deliberately removed import.

## 4.0.0 — 2026-08-27

Craft. The app worked and looked like a wireframe; this is the release where it
stops. Full reasoning, and the argument about what "addictive" is allowed to
mean here, in `docs/GAME_LAYER.md`.

**Sound.** Ten synthesised tones, 761 KB, all drawn from one pentatonic scale so
nothing can be sour against anything else. Generated by `tool/make_audio.py` —
there are no recorded assets. Align **mixes and never takes audio focus**: an
app that silences your music for a 200 ms chime is uninstalled by Thursday.

**Depth.** Three drifting aurora washes, a vertical lift, a vignette, and a
96×96 grain tile at 3% over an overlay blend. The grain is the single
highest-value-per-byte thing in the release: flat dark gradients band badly on
OLED, and banding is what "unfinished" looks like. The background changes
temperature per drill rather than switching theme.

**Motion.** New rule, replacing "never overshoot": nothing crosses its target
and comes back, but plenty of things now arrive fast and decelerate hard. That
is what reads as weight. `Motion.settle` covers 95% of its distance in the first
half; a test asserts no curve in the app exceeds 1.0.

**Press.** Everything tappable scales 3% under the finger, on a sharp curve.
Games use 15%. Three is the version that reads as responsive rather than cute.

**The Ledger.** Duolingo's investment mechanic, pointed at output instead of
attendance: the sentences you were able to write at the end of a block, newest
first. No streak, no chart, no goal, nothing removed for inactivity, wipeable.
The only genuinely shareable artefact the app produces.

**First run.** One screen, two switches, one button. Sound is off by default and
is now most of the app's character; vibration fires twelve times in the first
minute, which in a lecture theatre is a one-star review. Both asked once, ever.

**Also:** a `Palette` with ten colours instead of six and a dedicated sport
palette; a type scale with real tracking and leading; keyboard insets on the
hand-off; text scaling clamped to 1.3 so the timed drills still fit; `Press`
feedback on every control; motes on the two moments that deserve them.

**Fixed:** a `Paint` colour set after a shader (grain was drawing at full
strength); sound cues fired from `build()` rather than the ticker; a duplicate
named argument in the hand-off field; the foggy aurora sat at 15° of hue, which
is rust, which breaks the app's oldest rule.

**New tooling:** `tool/check_dart.py` — bracket balance, duplicate named
arguments, and two Flutter-specific smells, standing in for the half of
`flutter analyze` that a session with no Dart toolchain can still do.

## 3.0.0 — 2026-08-22

The learning layer. Align was a good answer to *starting* and did nothing about
the forty-five minutes after the hand-off — which is where the study evidence
actually lives. Full reasoning in `docs/LEARNING_LAYER.md`.

- **One-tap first moves.** Four suggestions above the first-move field,
  matched to the protocol. Telling students what works is documented as *not
  sufficient*; reducing the effort of doing it is one of only two things that
  moved behaviour, so the good move is now already written.
- **The default placeholder changed.** It was "Open the book to page 82" — a
  cue for rereading, rated low utility, sitting in the one field that decides
  what the next hour looks like.
- **The fluency guard.** One dim line under the field when what has been typed
  looks like rereading. Never blocks, never red, and it distinguishes
  rereading from a first reading, which an earlier draft did not.
- **The closing retrieval replaces "Did it land?"** entirely. Post-testing beat
  pre-testing in a head-to-head (d = 0.74 against 0.35, with transfer 0.32
  against −0.01), so the retrieval goes at the end of the block, not the start.
  The question is now about the material rather than the person.
- **The feedback loop.** What you retrieved comes back once at the top of the
  next session. Personalised feedback is the other of the two interventions
  that worked.
- **Domain-specific sets.** Maths gets no retrieval suggestion at all —
  retrieval for mathematics came out at g = 0.18 with a CI crossing zero — and
  ends with "which step did you get stuck on?" instead. Enforced by a test.
- **Spacing.** A two-day gap since the last run of a protocol promotes a
  spacing move to the front of the suggestions.
- **The picker is two levels.** v2 shipped twenty-two protocols in one scroll,
  which is exactly the menu UX rule 1 exists to prevent.
- **A running protocol has an exit.** INV-5 promised one; only the lockout
  screen had it. Three minutes with no way out is still a trap.

## 2.1.0 — 2026-08-22

The drill library is complete: eleven engines, twenty-two protocols, eleven
sports.

- **Go / no-go**, with feints for the sports where a feint means something.
  Not "lights out but harder" — a different system, and the one that matters
  when the wrong move costs more than a slow one.
- **Multiple object tracking** — divided attention for invasion sports.
  Deliberately untimed; hurrying is not the skill.
- **Tempo sync** — cadence entrainment for run-ups, stroke rates and pacing.
  Nothing here is scored and nothing gets harder; the parameter is the sport.
- **Aim and hold** — the quiet-eye drill. Drift restarts the hold silently;
  the only outcome that exists is a completed one.
- **The re-entry.** Tapping the lockout screen offers twenty seconds: two
  breaths, then your own sentence read back, then straight to black. Twice per
  block at most. The moment someone picks up the phone and opens Align rather
  than a feed was previously spent on a countdown.
- **The obstacle line.** A third hand-off field from the fourth session
  onward, composing a second if–then: *If I reach for my phone, I will come
  back to opening the book to page 82.* Closes the Wish+Plan → WOOP gap.
- Corsi's closing window now follows its slot length instead of a fixed 90
  seconds — without it, any span slot shorter than the original Phase 2 would
  quietly have stopped honouring INV-3.
- Protocols: eight study, eleven sport, three quick (including a Pressure
  protocol carrying the left-hand-squeeze instruction).

## 2.0.0 — 2026-08-22

Two tracks: Study and Sport. **Protocols are now data, not code** — adding a
sport is a JSON edit; adding a mechanic is the only thing that needs Dart.

- `ProtocolRepository` loads and validates `assets/data/protocols.json`. The
  invariants that used to live in Dart constants now live in the loader:
  slots must sum exactly to `totalMs`, every protocol ends with exactly one
  hand-off, and a scored drill needs room to close on an easier trial.
- **Lights Out** — the F1 start. Five lights, then a gap of a random
  0.2–3.0 s that cannot be timed. Under 100 ms is named as a guess, not a
  false start, because the nervous system cannot go faster.
- **Cyclic Sigh** and the **Reset** branch. Two agreeing signals offer a door;
  the app never tells anyone how they are feeling.
- **Occlusion** — the cricket drill, in its correct predictive form. The ball
  vanishes mid-flight, and at higher levels goes dark *before it pitches*.
- **Pursuit + head coupling** — gyroscope, with a thumb fallback.
- `Staircase`: 1-up/2-down, converging on ~70.7% correct, persisted per drill.
  Five manual tiers behind it, because choice is an active ingredient.
- A picker that is not a menu: a cold open resumes the last protocol behind a
  1.5 s card. Quick Ready first, then what you use, then the two tracks.
- v1.1 quick wins folded in: the continuity line, and the return question
  reworded to ask about the block rather than the person, with a
  valence-free third answer.
- New invariants: **INV-6** no global comparison, **INV-7** no performance
  claim. Both enforced in `copy_test.dart`, which now also scans
  double-quoted strings.
- Removed `ProtocolEngine` and the fixed three-phase screen — `ProtocolRunner`
  supersedes both.

## 1.0.0 — 2026-08-16

First complete build. Design doc, protocol engine, all four screens, five test
suites, ladder simulator.

- Two moods (buzzing / foggy) drive breath tempo, palette, haptics and grid speed
- Phase 1: raised-cosine breath pacer, 6 breaths/min when buzzing, 12 tap targets
- Phase 2: Corsi span ladder with a latched ceiling and a deliberately easy
  closing trial (peak-end)
- Phase 3: two-field implementation intention, held for four seconds as one
  if-then sentence
- Self-lockout with an always-available exit; optional OS Do Not Disturb handoff
- Copy test bans judging language and health claims across every source string
- 32,000 simulated Phase 2 runs: zero INV-3 violations

Not yet compile-verified — no Dart toolchain in the authoring session.
