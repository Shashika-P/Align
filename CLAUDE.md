# Align - instructions for Claude Code

Align is an offline Android study-session companion (Flutter/Dart). Before a study block the person confirms one first move; after it they write one sentence. Everything in between serves those two moments. The requirements live in `docs/srs/`; this file is the short version. If this file and the SRS disagree, the SRS wins; say so and ask.

## How to work

- **One work package per session.** The packages are in `docs/srs/40-build-plan.md`. Do the one you are told to, nothing else. Anything extra you notice goes in your report as a question.
- **Plan mode first.** Show the plan and wait for approval before editing.
- **Ask before anything token-heavy or long-running:** reading many files, bulk deletions, large refactors, document audits, device builds, simulations. Running the three commands below is always allowed.
- **Tests first.** Write the tests the work package lists, see them fail for the right reason, then implement.
- **Subtract as often as you add.** Every work package names what it removes. The top `CHANGELOG.md` entry must have a "Removed" line (a test checks this).
- **Never claim what you did not check.** Say what was run, what was not, and what could not be verified.
- **Commit once per work package and tag it** `srs-wp<N>`. No force-push, no history rewrites, no pushing unless asked.
- Commit messages carry no co-author or attribution lines.

## Definition of done (every work package)

```
flutter analyze
flutter test
python tool/check_dart.py
```

All three clean. Then the report: requirement IDs done, what was removed, what is not verified, questions for the owner.

## Invariants (amended; tests enforce them)

- **INV-1:** The opening phase cannot be paused; it is individually skippable. Backgrounding or interruption during it ends it and returns to the plan step with no resume, no penalty and no record. The study block can be paused with no loss of progress.
- **INV-2:** A re-ask ladder rung rises only after the person marks "I remembered it". An unmarked or skipped item holds its rung and returns no sooner than its current interval.
- **INV-3:** A session ends on its easiest item.
- **INV-4:** No judging copy. Nothing red. No exclamation marks anywhere. Banned words include: fail, wrong, missed, lost, score, streak, points, rank, must, lazy, procrastinat-.
- **INV-5:** A working exit on every screen.
- **INV-6:** No comparison with anyone. A number is only ever the person's own.
- **INV-7:** No performance claim. Banned outright: train, improve your, sharper, boost, reflexes, enhance your. No effect sizes or research statements in app copy.
- **No streaks, XP, points, leaderboards, loss framing.**
- **At most two required interactions:** one before the work (confirm or edit the first move), one after (write a sentence, or "nothing comes to mind", or skip). The flow-walk test counts them from declared screen specs; a third fails the build.
- **Record, not claim.** The app may show what the person did ("You wrote that 19 days ago"). It never says what the app does for them.
- **Never aggregate.** No total, average, longest, count of sessions or per-protocol counts: nothing that combines values across entries or sessions. A per-entry date or days-since-entry is fine. A transient in-memory counter is fine if never persisted or shown. A denylist test covers the stored schema.
- **No network, accounts or analytics.** No `INTERNET` permission; no network package. The manifest allowlist test enforces it.
- **The app locks only itself** and says so. No accessibility or usage-stats permission, no app blocking.
- **Audience 13 and over.** An `AgeProfile` policy object holds band-dependent parameters; one profile ships; the first-run picker is behind a flag, off.
- **No subject is captured, derived or stored** (OD-16: default, confirmed after the WP0 report). No intent router, taxonomy or first-move suggestions.
- **Positioning term:** "opening phase" is a placeholder (OD-01). Use it in code comments and strings only where the SRS does, and tag it `[OD-01]`.

## Architecture rules

- Layers: `domain` (pure Dart: state machine, ladder, plan, closing, AgeProfile) -> ports -> `data` and `ui`. `domain` imports no Flutter. Only the cue/notification adapter, haptics, motion, settings and theme touch Flutter-side plugins. An import-lint test enforces it; its exclusion list for legacy files may only shrink.
- Time goes through an injectable `Clock` (`SystemClock`/`FakeClock`). Never call `DateTime.now()` outside it.
- Storage goes through `KeyValueStore` (`shared_preferences` behind it). v4 data uses its own namespace and is versioned and written atomically. Never overwrite or migrate v3 data before WP5.
- Every string is in the tagged registry; copy-lint runs over it. A new string without a tag fails the build.
- Session flow is an explicit state machine in `domain`; screens render states, they do not decide flow.
- Features behind compile-time flags are listed in one place; a flagged-off feature has tests in both states.
- Protocols and content are data. Adding a protocol or content is a content edit; adding a mechanic is a code change.
- Every visual is a `CustomPainter` or a built-in widget; no image assets. Audio is synthesised by `tool/make_audio.py`; audio mixes and never takes audio focus. Every state change has sound and haptic cues (sound, haptic and visual, CON-17).
- One palette, neutral. No palette setting.
- Comments explain why, not what. Decisions go in code comments and `docs/`.

## Where things are

- Requirements and plan: `docs/srs/00-index.md` (start here), `10`-`16` (requirements), `20-traceability.md`, `30-gap-analysis.md`, `40-build-plan.md`, `50-test-plan.md`.
- `HANDOFF.md` is stale until CL-05 (WP9); do not rely on it. Use the SRS.
- Baseline: `docs/UX_BASELINE.md` (created in WP0). The release gate compares against it.
- Reasoning: `docs/EVIDENCE_REVIEW.md` first, then `docs/FLOW_V6.md`, `docs/RELEARNING.md`, `docs/SESSION_SHAPE.md`.
- Evidence rule: a requirement cites a register ID (ES/EV/UX/MG/LG/RJ/RM/PS) or is marked DP (design principle). Nothing rests on an unverified figure alone. Do not add research claims to the app.

## Files and actions never to touch without asking

- `D:\Personal Projects\Align\align` (a source-only copy; do not develop there).
- `_to_delete/` (deletion needs the owner's permission; do not delete or move things into it).
- Any real user data, including the owner's v3 store; never run a migration on it without asking.
- `android/app/src/main/AndroidManifest.xml` permissions (the allowlist test guards them), signing config and keystores, and Play listing files, except in the work package that names them (WP0 may update the verdicts in `docs/srs/30-gap-analysis.md`).
- `docs/srs/` requirement files (`10`-`16`, `20`; and `30` except the WP0 verdict updates): propose changes in your report; the owner or the requirements session edits them.
- `git` history: no rebase, reset or force-push; the tag `sport-track-v7` stays where it is.
- The v3 storage keys and anything listed as "do not touch" in a work package.
