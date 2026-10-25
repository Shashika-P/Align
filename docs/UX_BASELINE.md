# UX baseline - Align v7.0.0+14 (commit 448dba5)

Produced in WP0 (2026-10-22). Read-only on `lib/`, `test/`, `assets/`. This is the baseline the release gate (NFR-REL-01) compares against.

Every figure is marked **read** (taken from source by reading or grep, not executed), **measured** (a tool was run) or **not measured**. Nothing here was run on a device or emulator. Cold-start time, transition times and the stopwatch figure are **not measured**; the owner will add the stopwatch figure (section 4).

The code is unchanged between 448dba5 and the working tree (the only commits since are docs: f04aae6).

---

## 1. Checks on the committed v7 (definition-of-done commands)

| Command | Result | Marked |
|---|---|---|
| `flutter analyze` (clean checkout of 448dba5) | **FAIL, exit 1.** 27 issues: 0 errors, 1 warning, 26 infos. | measured |
| `flutter test` | **FAIL, exit 1.** 271 passed, 6 failed (277 run). | measured |
| `python tool/check_dart.py` | **Crashes** on Windows default encoding (`UnicodeDecodeError`, cp1252, `check_dart.py:51` `path.read_text()`). With `PYTHONUTF8=1`: **passes**, "62 files checked, 0 problems". | measured |

Nothing was fixed. These are findings for the owner.

### 1a. flutter analyze (clean checkout of 448dba5)

- First **warning**: `unused_import` - `lib/app.dart:15:8`, `core/review.dart` imported and unused.
- First **info**: `require_trailing_commas` - `lib/app.dart:172:7`.
- By rule: 15 `require_trailing_commas`, 7 `prefer_const_constructors`, 3 `prefer_const_declarations`, 1 `unnecessary_import`, 1 `unused_import`. Files: `lib/app.dart`, `lib/core/intent_router.dart`, `lib/ui/fx/atmosphere.dart`, `lib/ui/ledger_screen.dart`, `lib/ui/return_view.dart`, and tests (`copy_test`, `intent_router_test`, `protocol_test`, `review_test`, `session_shape_test`).
- Why exit 1: the analyzer reports infos and warnings as a non-zero exit by default. There are no errors.
- **Working-tree run differs (184 more errors).** Run in the owner's working directory, analyze reports 211 issues (184 errors, 27 infos). All 184 errors are in `_to_delete/v6_retired/` (`handoff_view.dart`, `mood_view.dart`, `picker_screen.dart`), which is gitignored (`.gitignore:42`) and so is not part of the commit. They are broken imports of files that no longer exist (`undefined_identifier` 97, `undefined_class` 31, `uri_does_not_exist` 27, `undefined_method` 27, others 2). They matter for WP9 (CL-07, `_to_delete/v6_retired`): until it is removed or excluded, `flutter analyze` is never clean in this working directory.
- **Side effect to know about:** `flutter analyze` rewrote `analysis_options.yaml` (adds an `analyzer: exclude:` list for `build/`, `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/`; the tool prints "Upgrading analysis_options.yaml to exclude build and platform directories"). That is a tool edit, not part of this baseline; it was not committed and was reverted in the working tree.

### 1b. flutter test - the 6 failures (first error of each)

| # | Test | First error |
|---|---|---|
| 1 | `copy_test.dart` "nothing in the app shouts" | Expected false, actual true: `lib\ui\lockout_screen.dart: "${_plan.indexOf(_step!)}"` flagged as raising its voice (`!` inside the interpolation trips the no-exclamation-mark check; false positive on a null-assertion). |
| 2 | `copy_test.dart` "the closing question is about the material, not the person" | `"Which step did you get stuck on?" contains "did you"` (the closing-question wording fails the test's own ban list). |
| 3 | `protocol_test.dart` "the shipped catalogue every engine in the library is used by something" | Expected empty, actual `{'span_path'}` - "an engine no protocol uses is code nobody asked for". (The Corsi engine is in no shipped protocol: it is already unreachable in v7.) |
| 4 | `protocol_test.dart` "slot arithmetic finds the right slot at every boundary" | `protocol_test.dart:178` expected `0`, actual `1`. |
| 5 | `staircase_test.dart` "1-up / 2-down converges... settles near a level where most trials succeed" | Expected 3.0-5.0, actual 2.8667 (statistical test at its boundary). |
| 6 | `widget_test.dart` "the explanation renders the sentence INV-7 depends on" | `Found 0 widgets with text containing "Nothing about you changed"`. The Why screen no longer renders the sentence the test requires. |

Test count (read): 17 files, 3,432 lines, 263 `test(`/`testWidgets(` declarations by grep; 277 cases executed (loops generate extra). Failing cases are all in tests that follow code scheduled for removal or rewrite (staircase, protocol library, Why, copy lint) - flagged for WP planning, not fixed here.

---

## 2. Screens and routes (read)

There are **no named routes**. Flow is a state switch in `AlignRoot` (`lib/app.dart`) plus a few `Navigator.push` calls.

`AlignRoot` stages: `firstRun, start, running, why, cueAsk`. Lock state overrides the stage: `LockoutService.isLocked` shows the lock screen; `hasClosingQuestion` shows the return view.

Top-level screens: **10** - Onboarding, Start, Library (push), Settings (push), Protocol runner, Lockout, Return (closing question), Why (also pushed from Settings), Cue ask, Ledger preview (inside Settings, pushed).

Sub-views inside the Protocol runner: **12** - breath/grounding, cyclic sigh, lights out, occlusion, go/no-go, multi-object, tempo, aim hold, pursuit, activation (Corsi), review (re-ask card), plan.

Not wired into any protocol: `span_path` (Corsi/`activation_view`) - code compiled, never reached.

---

## 3. First-session and repeat paths

Interactive elements counted as controls visible at once (text field, buttons, links, switches, full-screen tap targets), excluding system back and keyboard. "Required" = cannot be left alone or skipped.

### 3a. First-session path (read)

Assumes: default settings, empty Start field, no due re-ask.

Empty field -> `quick_ready` (cyclic sigh 27 s -> lights out 26 s -> plan 22 s slot), whose closing kind is `none`.

| # | Screen | Interactive elements | Required | Notes |
|---|---|---:|---:|---|
| 1 | Onboarding | 3 (sound switch, vibration switch, Begin) | 1 (Begin) | Shown once, ever (`seenFirstRun`). |
| 2 | Start | 4 (text field, Begin, "Pick a warm-up instead", settings icon) | 1 (Begin) | Field empty on first session; empty is allowed. |
| 3 | Runner: cyclic sigh (27 s) | 2 (Skip, Leave) | 0 | Timed; Skip passes the phase. |
| 4 | Runner: lights out (26 s) | 3 (Skip, Leave, full-screen reaction tap) | 0 | Timed. |
| 5 | Runner: plan | 3 (text field pre-filled, "Another", "I am ready") + Leave link | 1 ("I am ready") | 1.6 s hold after confirm. Obstacle field appears from session 4. |
| 6 | Lock screen (45 min default) | 3 visible (Focus mode link, Exit link, screen tap) + hidden re-entry offer (appears on tap, max 2 per block) | 0 | Open mode instead shows Done + Exit (2). |
| 7 | Return (closing question) | 3 (text field, confirm, Skip) | 0 | **Skipped silently for `quick_ready`** (closing kind `none`): no sentence is asked. |
| 8 | Why (first finished block, once) | 2 (Close, button, both `onDone`) | 0 | |
| 9 | Cue ask (after 2nd finished block) | 6 (4 time presets, "Another" picker, "Not now") | 0 | |

**Path total, screens 1-7:** 3+4+2+3+4+3+3 = **22** interactive controls across 7 screens (the plan row counts its Leave link; the lock screen counts its three visible controls). **3 are required taps** before the lock (Onboarding Begin, Start Begin, Plan "I am ready") and **0 required** after it. Screens 8-9 add 2 + 6 = 8 optional controls on later sessions, for a total of **30**, none required.

A typed Start field routes through the router to a `study_*` protocol (e.g. `study_standard`: breath pacer 30 s -> plan 30 s) and adds one required decision-free action (typing, optional). `study_*` protocols with closing `recall`/`stuck` DO ask the closing question; `quick_ready`, `reset`, `pressure`, `study_back_from_break` and every sport protocol have closing `none`.

### 3b. Repeat path (read)

Assumes: not first run; field pre-filled from `last_target` if under 7 days old; one due re-ask (default pace `steady`).

| # | Screen | Elements | Required |
|---|---|---:|---:|
| 1 | Start (continuity line "Last time you finished with: ...", pre-filled field) | 4 | 1 (Begin) |
| 2 | Runner: warm-up phases | 2-3 each | 0 |
| 3 | Re-ask card in the warm-up (only if one is due) | 2 ("Remembered", "Not any more") + Leave | 1 (the two answers; no skip control) |
| 4 | Plan | 3 + Leave | 1 |
| 5 | Lock | 3 | 0 |
| 6 | Return | 3 | 0 |

Required taps before the lock: **3** (Begin, a re-ask answer if one is due, "I am ready"); **2** if none is due. The re-ask card holds its answer for 1.4 s.

---

## 4. Time to the locked block

| Figure | Value | Marked |
|---|---|---|
| Scripted lower bound, first session, empty field, taps only | 5 taps (Onboarding Begin, Start Begin, Skip phase 1, Skip phase 2, "I am ready") + 1.6 s plan hold + screen transitions (480 ms each) | read |
| Scripted lower bound, repeat session | 4 taps (Begin, Skip, Skip, "I am ready") + 1.6 s hold + transitions; +1 tap and 1.4 s if a re-ask is due | read |
| Without skipping, `quick_ready` | 53 s of timed phases (27 + 26) + plan time (untimed) + 1.6 s hold | read |
| Without skipping, `study_standard` | 30 s breath + plan time + 1.6 s hold | read |
| Stopwatch figure (icon tap to block start) | **owner to add:** ________ | not measured |
| Cold-start time | - | not measured |
| Transition times (runtime) | Declared durations only: tap 90 ms, control 180 ms, element 320 ms, screen 480 ms, seam 800 ms, held 1400 ms (`lib/core/motion.dart`) | read (declared); runtime not measured |

---

## 5. Strings

- `lib/core/strings.dart`: **196** `static const` declarations (grep), 434 lines (read). No tag registry; no `[OD-01]` tags yet.
- Other copy not in `strings.dart`: `protocols.json` (22 names, blurbs, prompts, hints), `phase_guide.dart`, notification title/channel text in `cue.dart`, widget default strings in Kotlin/XML resources.

---

## 6. Android permissions - the EI-06 allowlist baseline

- Source manifest (`android/app/src/main/AndroidManifest.xml`, read): `POST_NOTIFICATIONS` only. **No `INTERNET`**, no accessibility, no usage-stats.
- **Merged manifest: not measured.** No merged manifest exists in `build/` (only `intermediates`/`generated` stubs), and building was not run. Plugins may add permissions in the merged manifest (`flutter_local_notifications` commonly adds `RECEIVE_BOOT_COMPLETED`, `VIBRATE`; `home_widget`, `sensors_plus`, `audioplayers`, `share_plus`, `path_provider` should be checked). WP1a's allowlist test must be written against a real merged manifest; this baseline is the source manifest only.
- Network packages in `pubspec.yaml`: none declared (dependencies: `shared_preferences`, `sensors_plus`, `audioplayers`, `flutter_local_notifications`, `timezone`, `share_plus`, `path_provider`, `home_widget`). `share_plus` is a share-sheet bridge (no network by itself).
- `allowBackup` is **not set** in the manifest (platform default is on) -> OD-08.
- `<queries>` for `PROCESS_TEXT` is the Flutter template default.

---

## 7. Protocol, drill and mechanic counts (read)

- Protocols in `protocols.json`: **22** (11 sport, 8 study, 3 quick).
- Mechanics declared (`DrillIds.all`): **11** (breath_pacer, cyclic_sigh, span_path, lights_out, occlusion, pursuit_head, go_no_go, multi_object, tempo_sync, aim_hold, intention). Used by at least one protocol: **10** (`span_path` is unused).
- Drill code: `lib/drills/` 8 files, `lib/ui/drills/` 8 views, `lib/activation/corsi_engine.dart` + `activation_view.dart` + `grid_painter.dart`, `lib/grounding/` 2 files.
- Audio: 10 `.wav` cues (`breath_in`, `breath_out`, `cell`, `close`, `commit`, `enter`, `lights_out`, `settle`, `sigh_top`, `tick`).
- Code size: `lib/` 62 files, 12,598 lines; `test/` 17 files, 3,432 lines.
- Taxonomy: 20 routes, 419 keywords (read from the JSON).
- Block lengths offered (Settings): 25, 45, 50, 90 minutes + "until it is done" (open mode, ceiling 240 min). Default 45.

---

## 8. Re-ask ladder (read, `lib/core/review.dart`, `lib/core/ledger.dart`, `lib/app.dart`)

Per pace: first gap after first retrieval (`baseDays`), ratio per success, cap, items per session.

| Pace | First gap | Ratio | Cap (retired at) | Max per session |
|---|---:|---:|---:|---:|
| off | - | - | - | 0 |
| light | 4 d | 2.4 | 90 d | 1 |
| **steady (default)** | 2 d | 2.0 | 60 d | 2 |
| thorough | 1 d | 1.7 | 45 d | 3 |

- Gap after n successes = baseDays x ratio^(n-1), capped; the entry is **retired** (never asked again) once its gap reaches the cap. `successes` starts at 1 (writing the sentence counts) and is clamped to 1-12.
- "Remembered": successes + 1, `heldMs` = now, next due = now + gap(n+1). "Not any more": successes - 1 (minimum 1) - **a one-rung drop, not a reset** (OD-12 says reset). Wrong answers delete nothing.
- **Per-session cap actually in force:** `Ledger.due()` returns up to `maxPerSession` items, but `AlignRoot._begin` takes only `ready.first` - **one item per session at every pace**.
- **No typed attempt before reveal:** the sentence is shown first (`ReviewView`), then two buttons. There is no skip on the card; an unanswered item is never graded and stays due, so it returns at the next session (no "no sooner than its current interval").
- Where it sits: in the warm-up, immediately before the plan (not in the closing step).
- Ledger capacity: 60 entries (oldest fall off).
- `tool/simulate_ladder.py` exists (not run).

---

## 9. Aggregates found in storage (read)

CON-13 aggregates (values that combine across entries/sessions):

| Key | Where | What |
|---|---|---|
| `ledger_blocks` | `ledger.dart` | Count of finished blocks. **Also drives flow:** Why screen (>= 1), cue question (>= 2). Shown in the Ledger screen tally and export. |
| `ledger_minutes` | `ledger.dart` | **"Total minutes committed"** - confirmed. Shown in the Ledger screen ("ledgerTally") and export. |
| `session_count` | `recents.dart` | Hand-offs completed. Drives the obstacle field (>= 3). |
| `protocol_use_count` | `recents.dart` | Per-protocol counts ("id:n,..."). Drives `mostUsed`. |
| per-entry `successes` (inside `v3|...` records) | `ledger.dart` | A per-entry counter (not a cross-entry aggregate by the glossary; `heldMs - atMs` span is per-entry). |

Other stored per-person state, not aggregates but removed or reduced by the SRS: `protocol_used_at` (per-protocol timestamps), `last_protocol_id`, `last_target` (+ `_at_ms`), `last_plan` (+ `_at_ms`), `last_recall` (+ `_at_ms`), `sc_<drill>` (staircase state), `rt_history` (reaction-time history), `lock_*` keys (block state), settings keys (`block_minutes`, `sound_on`, `haptics_on`, `reduce_motion`, `seen_first_run`, `seen_why`, `review_pace`, `open_blocks`), cue keys (`cue_asked`, `cue_hour`, `cue_minute`, `cue_on`). No palette or Mood key is persisted (Mood is a hard-coded `Mood.buzzing` constant in `app.dart`).

Ledger record format: `v3|atMs|minutes|successes|dueMs|heldMs|text` (v2 and v1 also decode). **No plan text, no subject, no protocol id is stored per entry.**

---

## 10. Contrast ratios and touch targets

### 10a. Contrast (computed from the palette constants, WCAG relative luminance; **read** - no screen was sampled)

| Colour | On `0A0C0F` (background) | On `141920` (surface) |
|---|---:|---:|
| text `E8E6E1` | 15.70 | 14.15 |
| textDim `8B929B` (also `bodyMedium`) | 6.23 | 5.62 |
| neutral accent `8791A0` | 6.14 | 5.54 |
| buzzing accent `64C6BC` | 9.65 | 8.70 |
| foggy accent `E5A85C` | 9.41 | 8.48 |
| sport accent `5FA8E0` | 7.61 | 6.86 |
| lock screen `8A939D` | 6.29 | - |
| lock screen `6E767F` (Focus mode link) | 4.25 | - |
| **lock screen `5A6169` (Exit link, back line)** | **3.12** | - |
| **lock screen `41474F` ("nothing here" line)** | **2.09** | - |
| textDim at 75% alpha (Why/guidance lines) | 3.93 | - |
| textDim at 70% / 60% / 42% alpha | 3.58 / 2.91 / 2.00 | - |
| stroke `212831` vs background (non-text) | 1.32 | - |

Below 4.5:1 for text: the **Exit** link (3.12), the "nothing here" line (2.09), the Focus-mode link (4.25), several dimmed guidance/hint lines (alpha 0.42-0.75). INV-5's exit control on the lock screen is the weakest text on its screen. The lock-screen background is pure black (`Colors.black`) with the atmosphere layer; ratios on black are slightly higher (Exit 3.35).

### 10b. Touch targets (read, from padding and font size; not measured on a device)

No screen sets a minimum tap size and there is **no `Semantics` / `semanticLabel` use anywhere in `lib/`** (grep count 0). Text links are `Press` (an opaque `GestureDetector`) around padded `Text`; height = text line height + vertical padding. Smallest:

| Control | Approx. height | Where |
|---|---:|---|
| Phase "Skip" | ~27 dp (14.5 sp x 1.55 + 2+2) x ~38 wide | `protocol_runner.dart:603` |
| "Another" (plan) | ~34 dp | `plan_screen.dart:236` |
| Obstacle offer | ~38 dp | `plan_screen.dart:251` |
| Lock-screen Exit / Focus mode | ~38 dp | `lockout_screen.dart:462,475` |
| "Pick a warm-up instead" | ~42 dp | `start_screen.dart:228` |
| Settings icon (15 px glyph in `IconButton`) | 48 dp (default constraints) | `start_screen.dart:245` |

Primary buttons are ~60 dp tall. Text scale is clamped to 0.85-1.3 (`app.dart:65`).

---

## 11. Re-entry and other behaviours relevant to later WPs (read)

- **Re-entry during the block** (lock screen): one tap offers 20 s breathing then the person's own plan sentence for 4.5 s, max 2 per block. This is not the SRS "re-entry card" (which sits between plan and block).
- **Break card** exists for blocks >= 50 min (`S.blockBreakTitle`); the SRS removes it (OD-11; WP3 "Removes: any break prompt").
- **No pause** in the block: only Exit ("Something came up") and, in open mode, Done. `LockoutService` has no pause state.
- **Mood** is not asked (hard-coded `Mood.buzzing`); the Mood symbols and all four palettes still exist (`theme.dart`, `session.dart`).
- **Cue/notification body** (`cue.dart` + `app.dart:_recorded`): after a closing sentence, `cue.reschedule(plan: recall)` is called, so the notification body is the **closing sentence**, not the plan. The `CueAsk` last-plan line prefers the recall too. This contradicts FR-CUE-02/OD-14 (body = own last plan text only). Notification is `Importance.low`, no sound; no lock-screen visibility set (no `visibility: private`). `cue.dart` also reads the `last_plan` key written by `recents.dart` directly.
- **Android package** is `com.align.align` (namespace and applicationId); `platform/README.md` and `bootstrap.dart` assume `com.align.app`; the copied `AlignWidgetProvider.kt` in `android/` uses `com.align.align`.

---

## 12. Answers to `30-gap-analysis.md` section 7

1. **`tool/bootstrap.dart`:** a Dart script that wires the native Android pieces from `platform/` (widget provider, layout, resources, manifest receiver and intent filter, `MainActivity` method channel) into a freshly generated `android/` folder; idempotent, `--dry-run` supported. Not used by the app at runtime. **`cue.dart` does not hold the audio cue map** - that is `audio.dart` (`Sfx` constants, 10 files).
2. **`atmosphere.dart` / `effects.dart`:** `Atmosphere` draws three layers in one `CustomPaint`: aurora (2-3 large radial washes on slow Lissajous paths, 24 s drift), vignette (radial corner darkening) and grain (96x96 noise tile at ~3% opacity, `BlendMode.overlay` via `saveLayer`, drifting 1-2 px/s). `effects.dart` holds `Press`, `PulseRing`, `Motes`, `Arrive`, `Halo`, `Hairline`. **Per-frame cost: not measured** (needs a profile run on a device). Read: grain uses `saveLayer` every frame, the most expensive layer. A seeded grain texture (`Random(20260827)`).
3. **Widget <-> `home_shortcut.dart`:** `AlignWidgetProvider.kt` sets a PendingIntent to `alignwidget://quick` (manifest has the matching `<intent-filter>`). `HomeShortcut` listens (`clicks`, `launchedFromWidget`) and `AlignRoot._openQuick` starts `quick_ready` (blocked while locked or at the closing question). It does **not** skip the plan step: it enters the full `quick_ready` warm-up, then the plan. The widget passes no subject or intent beyond `host == quick`; it displays one line (`align_widget_line`, the last recall or plan) and a label.
4. **Streak / XP / coin / score mechanic:** none in `lib/` (matches are comments that refuse them, and "score" in drill/`TapScorer` code which is removed with the drills). `docs/GAME_LAYER.md` refuses streaks/XP/coins/leagues (section 3) but section 4 describes the Ledger as "the streak mechanic, pointed somewhere else", accumulating "investment" (sentences written): framing to audit in CL-06/OQ-022. The Ledger still shows block count and total minutes (aggregates, see section 9).
5. **Onboarding:** one screen: title + body, two switches (sound - default off; vibration - default on) and one Begin button. **3 interactive elements, 1 required tap** added before study; shown once.
6. **Ladder intervals and cap:** section 8.
7. **Session length asked?** Not on the main path. Block length lives only in Settings (25/45/50/90 or "until done"); default 45; the plan screen shows the first segment's minutes. No decision about length is counted in N-02. (`openBlocks` changes what the plan screen asks.)
8. **analyze / test result:** section 1.

---

## 13. Other notes for the owner

- `S.reviewGoneMove` ("Say back: {text}") replaces the plan pre-fill when the re-ask card is answered "Not any more".
- `Intention` carries `goal` (= the Start field text) as well as `firstMove` and `obstacle`; `lock_goal` stores the Start text for the block (a "subject-like" value).

---

# OD-16 precondition report (for owner approval)

Nothing was deleted. Items follow `30-gap-analysis.md` section 8. Marked **read** unless stated.

## 1. Importers

| File | Imported by |
|---|---|
| `lib/core/intent_router.dart` | `lib/app.dart`, `lib/main.dart`, `lib/ui/start_screen.dart`; tests `flow_test.dart`, `intent_router_test.dart` |
| `lib/core/first_moves.dart` | `lib/app.dart`, `lib/core/protocol.dart`, `lib/core/session_plan.dart`, `lib/ui/lockout_screen.dart`, `lib/ui/plan_screen.dart`; tests `copy_test.dart`, `first_moves_test.dart`, `session_plan_test.dart` |
| `lib/core/recents.dart` | `lib/app.dart`, `lib/main.dart`, `lib/ui/protocol_runner.dart`, `lib/ui/start_screen.dart`; test `flow_test.dart` |
| `assets/data/taxonomy.json` | `lib/main.dart` (loaded as an asset), `pubspec.yaml` (asset entry), tests `copy_test.dart:348`, `flow_test.dart:35`, `intent_router_test.dart:20`; docs `INTENT_ROUTER.md` |

Not importers: `home_shortcut.dart`, `cue.dart` (but `cue.dart:134` reads the raw `last_plan` key that `recents.dart` writes), `AlignWidgetProvider.kt`, `tool/*`, `platform/*`.

**Structural dependency:** `first_moves.dart` also defines `MoveSets` (and `MoveKind`/`FirstMove`), which `protocol.dart` imports to validate a protocol's `moves` value, and `session_plan.dart`/`plan_screen`/`lockout_screen` use for the method steps. Deleting the file removes more than suggestions; WP2 must keep or relocate the `MoveSets` identifiers or collapse them with the protocols.

## 2. Protocol selection

`StartScreen._chosen` = `IntentRouter.route(text).protocolId` -> `ProtocolRepository.byId`, else `quick_ready`. So **yes, the router output picks the protocol that runs**, and with an empty field the fixed fallback is `quick_ready` (track `quick`).

`quick_ready` is **not a study protocol**: 27 s cyclic sigh, 26 s lights-out reaction drill, plan; closing kind `none` (**no closing question is asked**). The study protocols are `study_*` (8), reached only through the router or the Library. Names the study path would need: the closest fit is `study_standard` (breath 30 s + plan 30 s, move set `recall`, closing `recall`). **Owner decision needed:** which protocol id is the fixed study path for WP2 (suggested `study_standard`); otherwise `protocols.json` collapses to a protocol with a closing kind `none`, which would remove the closing sentence (FR-CLS) from the default path.

## 3. Where subject and protocol keys are stored or read

| Key / value | Stored by | Read by |
|---|---|---|
| `last_target` + `last_target_at_ms` (Start text, <7 days) | `recents.setLastTarget` (app `_begin`) | `start_screen` (pre-fill) |
| `last_protocol_id` | `recents.setLastProtocol` | no caller of `lastProtocolId` outside `recents.dart` (grep) |
| `protocol_use_count` | `recents.setLastProtocol` | `recents.mostUsed`, no caller outside `recents.dart` (grep) |
| `protocol_used_at` | `recents.markUsed` | `recents.lastUsedAt` -> `FirstMoves.isSpacedGap` (spaced-gap first move in the plan) |
| `lock_goal` (= Start text), `lock_first_move`, `lock_obstacle`, `lock_closing_kind` | `LockoutService.begin` | lock screen re-entry, `ReturnView` (shows `goal` under the closing prompt, `closingKind`) |
| `last_plan` + `_at_ms`, `last_recall` + `_at_ms` | `recents.setLastPlan/Recall` | `start_screen` continuity line, `cue_ask`, `cue.dart:134` |
| Ledger entries | - | contain **no** subject, protocol id or plan text (section 9) |
| Export | - | blocks + total minutes + entries (`ledger_export.dart:79-86,162`); no subject |
| Widget | `HomeShortcut.push` | line = plan or recall; label ("ALIGN"/"LAST TIME") |

Migration (DR-02): drop `last_target*`, `last_protocol_id`, `protocol_use_count`, `protocol_used_at`, `session_count`, `sc_*`, `rt_history`, `ledger_blocks`, `ledger_minutes`; keep entries.

## 4. Plan snapshot

**v3 Ledger entries do not store the plan text.** Each v3 record is `v3|atMs|minutes|successes|dueMs|heldMs|text` where `text` is the closing sentence. So for every migrated entry the re-ask prompt can show the **date only**, not "On 3 Oct you planned: ...". From WP1b the v4 record can store the plan snapshot.

## 5. Neutral default

There is **no single neutral default string** today. The plan field is pre-filled from `SessionPlan.forSet(moveSet, ...).firstMove` = step 1 of the method for the protocol's move set (for `recall`: "Close everything. Write what you already remember." - `session_plan.dart` `_methods`), with `FirstMoves._recall` (4 suggestions, first "Close the book and write what I remember") feeding the "Another" cycle. Two parallel sources for the same idea. FR-PLN-02 needs one string; choose one in WP1a/WP2.

## 6. Shortcut and widget

`AlignWidgetProvider.kt` and `home_shortcut.dart` pass **no subject or intent**: the only datum is the URI host `quick`. The widget displays the last recall/plan line. Entering through the widget starts `quick_ready` (closing kind `none`) with an empty target and **does not skip the plan step**.

## 7. First-session detection

- Onboarding: `Settings.seenFirstRun` (boolean).
- Obstacle field: `Recents.sessionCount >= 3` (aggregate `session_count`).
- Why screen and cue question: `Ledger.blocks >= 1` / `>= 2` (aggregate `ledger_blocks`).
- Continuity line / pre-fill: presence of `last_recall`/`last_target` and their 7-day freshness.
- There is no re-entry card today, so nothing decides "first session" for the card. WP1b/WP2 must replace `session_count`/`ledger_blocks` with a boolean or entry presence (FR-LED-09, CON-13).

## 8. Taxonomy use

Read by `main.dart` (loaded and validated against the protocol ids at startup) and by three tests (`copy_test` scans it for banned words, `flow_test`, `intent_router_test`); the `pubspec.yaml` asset entry must go with it. Nothing else (no copy, no tools).

Tests affected if the four items are removed (derived by reading imports, **not run**): 5 test files import them - `flow_test.dart`, `intent_router_test.dart`, `first_moves_test.dart`, `copy_test.dart`, `session_plan_test.dart` - 63 `test(` declarations in total (8 + 15 + 13 + 16 + 11). `intent_router_test` and `first_moves_test` (28) go with their code; the other three must be edited. Since lib code also imports them (`app`, `main`, `start_screen`, `plan_screen`, `lockout_screen`, `protocol_runner`, `protocol`, `session_plan`), the build breaks until those are changed in the same WP.

## 9. Copy that mentions the router, subject or suggestions (`strings.dart`, read)

`startTitle` ("What are you working on?"), `startHint` ("Calculus past paper"), `startBegin`, `startLibrary` ("Pick a warm-up instead"), `startRoutedTo` ("{name} · {minutes}", the router confirmation), `planAnother` ("Another" - cycles first-move suggestions), `libraryTitle` ("The warm-ups"), `continuityRecall` (not router-related; uses the last recall), `reviewGoneMove`, and a comment block at line ~299 on the library. Also `protocols.json` hints and the move-set text in `session_plan.dart`/`first_moves.dart`. Roughly 6-8 string constants plus the library screen strings; the full list should be taken when WP2 plans the deletion.

## Verdicts for the owner to confirm

- The preconditions hold with three caveats: (a) `MoveSets` lives in `first_moves.dart` and is used by protocol validation; (b) the default path must not be `quick_ready` (closing `none`) - choose the fixed study protocol; (c) `session_count`/`ledger_blocks` drive flow and must be replaced first.
- Router, taxonomy, first-move suggestions, subject label: **REMOVE confirmed, subject to your approval of this report.** Recents: **REDUCE** to the one-record last-plan store (WP2 may reduce rather than delete), as the gap analysis already allows.

---

# Addendum (WP1a): merged manifest permissions

Measured 2026-10-23 from the manifest-merger report of `flutter build apk --debug` (`build/app/outputs/logs/manifest-merger-debug-report.txt`). **The build itself failed** after the manifest step, in the Kotlin compile of `share_plus` (an incremental-cache error: the project is on `D:` and the pub cache on `C:`, so Kotlin cannot relativise paths). That is a Windows environment issue, not something in this repo's code; it is recorded, not fixed. A **release** merged manifest was not produced; the release set below is the debug set minus the permission from `android/app/src/debug`.

| Permission | Added by | In release |
|---|---|---|
| `POST_NOTIFICATIONS` | the app (`src/main`) | yes |
| `INTERNET` | `android/app/src/debug` (Flutter's hot-reload template) | **no** (debug and profile only) |
| `VIBRATE` | `flutter_local_notifications` | yes |
| `WAKE_LOCK` | `androidx.work:work-runtime:2.7.1` | yes |
| `ACCESS_NETWORK_STATE` | `androidx.work:work-runtime:2.7.1` | yes |
| `RECEIVE_BOOT_COMPLETED` | `androidx.work:work-runtime:2.7.1` | yes |
| `FOREGROUND_SERVICE` | `androidx.work:work-runtime:2.7.1` | yes |
| `com.align.align.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | `androidx.core:core:1.13.1` (own-package signature permission) | yes |

Findings for the owner (EI-06: any addition beyond the source manifest needs a decision):
- The v7 source manifest declares only `POST_NOTIFICATIONS`. Four more permissions arrive with `androidx.work` (a plugin dependency). None is `INTERNET`, accessibility, usage-stats, overlay or exact-alarm, but `RECEIVE_BOOT_COMPLETED`, `FOREGROUND_SERVICE` and `WAKE_LOCK` are not needed by a once-a-day silent reminder. Options: accept and list them, or remove them with a `tools:node="remove"` entry in the source manifest (a manifest change, which is yours to approve).
- `pubspec.lock` holds the `http` package, pulled in by `audioplayers`. The app has no INTERNET permission in release and plays bundled assets only. CON-01 reads "no HTTP client in `pubspec.lock`": replace the audio package or waive. The test freezes it as a named exception.
- `test/manifest_test.dart` records the release set in `test/support/manifest.dart` and, when a local build exists, compares its merged manifest to the record.

---

# WP7 (2026-10-25): visual craft and accessibility

Marks as above: **read**, **measured** (a tool was run), **not measured**.

## Contrast (measured, flutter test, rendered pixels)

Each text's colour against the pixels the real `Atmosphere` renders under it, with button tints and field surfaces composited on top, over 12 frames of the 24 s drift and 9 points per line of text. 360 x 640 logical px, Roboto. This replaces the colour-constant figures in section 10a for the v4 screens. Lowest per screen: Start 5.50, Plan 5.15, Re-entry card 5.14, Breathing 5.14, Block 5.14, Paused 5.15, Re-ask 5.15, Reveal 5.10, Closing 5.15, Ledger 5.15, Settings 5.09, About 5.20, Age picker 5.60. All at or above 4.5. The foreground is the resolved style colour, not anti-aliased glyph pixels. OD-13 images and per-state figures: `docs/visual/`.

## Touch targets (measured, flutter test)

Every `SpecControl` on 15 screen states measures at least 48 x 48 logical px, so the 24 px Must floor and the 48 dp convention (NFR-ACC-05, a platform convention, not evidence) both hold. Section 10b is superseded for v4 (the 27 dp Skip no longer exists).

## Text scale and long strings (measured, flutter test)

Core flow, 360 x 640: no overflow at text scale 2.0; none with strings twice as long at scale 1.0; none with strings 1.4 times as long at scale 2.0; none with 2x strings at 2.0 either (report only). The text scale ceiling was 1.3 in v7 (`app.dart`) and is now 2.0.

## Cold start and transitions (not measured)

No Android device or emulator was connected (`flutter devices` listed Windows, Chrome and Edge), and `adb` was not on PATH, so cold start is **not measured**. The WP0 baseline recorded no figure either, so the first measurement will be the baseline, not a regression test. To measure, on a connected device (three runs, force-stop between):

    adb shell am force-stop com.align.align
    adb shell am start -W -n com.align.align/.MainActivity

Record `TotalTime` (and `WaitTime`) of each run, with the device model. Transition durations are unchanged (`lib/core/motion.dart` not touched): **read**, declared only.

## Not verified

TalkBack on a device, real frame times, the effect of removing grain on frame time (read: it removes one `saveLayer` per frame).

