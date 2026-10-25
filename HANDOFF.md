# Align - project handoff

Status (WP9, 2026-10-25): rewritten for v4. The earlier handoff described v7
(two tracks, drills, Mood, a widget, a research base with effect sizes); it is in
git history and no longer applies. **The requirements are in `docs/srs/`; start
at `docs/srs/00-index.md`.** `CLAUDE.md` is the short working guide. If this file
and the SRS disagree, the SRS wins.

## Where the code is

`D:\Personal Projects\Mobile Apps\align` is the working copy with git history.
`D:\Personal Projects\Align\align` is a source-only copy; do not develop there.

## What the app is

An offline Android study-session companion. Confirm one first move, study in a
locked block, write one sentence; earlier sentences are re-asked later. See
`DESIGN_DOC.md` for the flow and layers, `README.md` for how to run it.

## State at tag `srs-wp9`

Work packages WP0 to WP7 and WP9 are done; **WP8 (home shortcut, film-strip
export, segment marks) was skipped for v1** by owner decision, and the shortcut
and widget code was removed in WP9. WP10 (release candidate and the first
moderated round) is next.

| WP | Tag | What it delivered |
|---|---|---|
| 0 | `srs-wp0` | baseline (`docs/UX_BASELINE.md`), gap-analysis verdicts, tag `sport-track-v7` |
| 1a, 1b | `srs-wp1a`, `srs-wp1b` | skeleton, enforcing tests, SC-01 |
| 2 | `srs-wp2` | SC-02, the re-entry card, the big removals |
| 3 | `srs-wp3` | pause, interruption, kill-restore |
| 4 | `srs-wp4` | re-asks, ladder, cap, "skip these" |
| 5 | `srs-wp5` | v3 to v4 migration, deletion, the Ledger screen |
| 6 | `srs-wp6` | reminders, Settings, Why and About, copy completion |
| 7 | `srs-wp7` | one palette, aurora kept, grain and vignette removed, accessibility checks |
| 9 | `srs-wp9` | dead code, layer moves, documents (`docs/DOC_AUDIT.md`) |

## Documents

- `docs/DOC_AUDIT.md`: what every document is today and the outcome for each
  removal and cleanup requirement.
- `docs/FLAGS.md`: the feature flags. `docs/STORE_CLAIMS.md`: the listing's
  claim-to-behaviour table. `docs/EVIDENCE_REVIEW.md`: the reasoning, with the
  research dossier's corrections applied. `docs/COPY_STATEMENTS.md`: the copy
  tags and lint rules.
- Superseded design documents carry a status header and are kept as history.

## Open items for the owner

- WP10: sign the release with a real keystore (it signs with the debug key now,
  `android/app/build.gradle.kts`); run `flutter build apk --release` and re-run
  `test/manifest_test.dart`; the store listing, Data safety, rating, audience and
  privacy policy URL (RC-02..RC-05); the moderated round.
- Verify on a device after the WP9 moves; the pause and kill-restore behaviour
  from WP3 still needs a device check.
- Answers still owed from the WP9 report: see `docs/DOC_AUDIT.md`, section
  "Questions for the owner".
