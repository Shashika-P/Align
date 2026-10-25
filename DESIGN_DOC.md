# Align - design doc

Status (WP9, 2026-10-25): rewritten to match the shipped app (CL-04). The v6/v7
design (a three-minute warm-up with a grounding, an activation task and a
hand-off, two tracks, Mood, a home widget) is gone; its text is in git history
(tags `sport-track-v7`, `srs-wp7`). Requirements are in `docs/srs/`; this file
only explains how the app is put together. It makes no research claim (CON-14);
the reasoning behind each choice is in `docs/EVIDENCE_REVIEW.md`, whose figures
carry the verification marks from the research dossier.

## 1. What the app is

Offline, Android only (CON-20), no account, no network, no analytics (CON-01).
A person confirms one first move, studies in a locked block of 45 minutes (the
shipped AgeProfile), and closes by writing one sentence. Earlier sentences come
back later as re-asks. Everything else is in service of those moments.

## 2. The flow

`lib/domain/session_flow.dart` is an explicit state machine; screens render
states and do not decide flow (ARC-07).

```
Start -> Plan (confirm the first move)
      -> re-entry card (<= 10 s, skippable; only when a last sentence exists)
           -> breathing offer (optional, ignorable)
      -> Block (locked; pause, finish, exit)
      -> Closing (re-asks of due sentences, then one sentence of your own)
      -> Start
```

Required interactions are capped at two (confirm the first move; write a
sentence, or "nothing comes to mind", or skip). `test/flow_walk_test.dart` counts
them from the declared screen specs; a third fails the build (CON-11).

- **Opening phase [OD-01].** The step between plan and block. It cannot be
  paused and is individually skippable; backgrounding ends it and returns to the
  plan step with no record (INV-1).
- **The block.** Pausing releases the lock and keeps the position; a killed app
  restores it (`lib/data/v4_block_store.dart`). There is no break card (RMV-15).
- **Re-asks.** A typed attempt comes before the original is shown. A rung rises
  only after "I remembered it"; an unmarked or skipped item holds its rung
  (INV-2). A small cap per session and a single "skip these" control keep it
  light (FR-CLS-05, FR-LED-05). A session ends on its easiest item (INV-3).
- **The record.** The Ledger holds the person's sentences with dates and the
  plan snapshot in force when each was written. Nothing is summed, counted or
  averaged (CON-13); the person can delete one sentence or everything.

## 3. The lock, honestly

The app locks only itself. It does not block other apps, and holds no
accessibility, usage-stats or overlay permission (CON-02); the block screen says
so in plain words (PS-04). There is always a way out (INV-5). The manifest
allowlist test (`test/manifest_test.dart`) guards the permissions.

## 4. Architecture

Four layers, dependencies pointing inward (ARC-01); `test/import_lint_test.dart`
and `test/layer_map_test.dart` enforce them.

| Layer | Path | Holds |
|---|---|---|
| domain | `lib/domain/` | state machine, plan and closing rules, ladder, AgeProfile, ports, flags. Pure Dart. |
| data | `lib/data/` | v4 record and stores, atomic writes, v3 to v4 migration |
| platform | `lib/platform/` | audio, haptics, screen lock, notifications, `SystemClock`, `PrefsStore` |
| ui | `lib/ui/` | screens, neutral theme, motion, string registry, settings, background effect |

- Time goes through an injectable `Clock` (`SystemClock` in `lib/platform/`,
  a fake in tests). Storage goes through `KeyValueStore` (`shared_preferences`
  behind it); v4 data has its own namespace and is written atomically.
- Every string is in the tagged registry (`lib/ui/copy.dart`); the copy-lint
  runs over it (`docs/COPY_STATEMENTS.md`).
- Content is data: `assets/data/age_profile.json` is validated at load.
- Every visual is a `CustomPainter` or a built-in widget; there are no image
  assets. Audio is synthesised by `tool/make_audio.py`, mixes with other audio
  and never takes audio focus. Every state change has a sound, a haptic and a
  visual cue (CON-17).
- One neutral palette. The background effect is the aurora only; grain and
  vignette were removed (OD-13, WP7).

## 5. Rules enforced by tests

No judging copy, nothing red, no exclamation marks, no performance claim, no
comparison, no streaks or points, no aggregates, no network. See `CLAUDE.md`
(Invariants) for the list and `docs/srs/20-traceability.md` for the test that
enforces each.

## 6. Not in v1

The sport track, drills, the router and subject label, Mood, onboarding,
the break card, the home shortcut and widget (removed in WP9; WP8 was skipped),
the film-strip export, segment marks, iOS and other platforms, monetization.
`docs/DOC_AUDIT.md` records each removal.
