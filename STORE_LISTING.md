# Align - Play Store listing

Status (WP9, 2026-10-25): rewritten to match the app at `srs-wp7` plus the WP9
cleanup. It replaces the v7 listing, which described features that no longer
ship (see `docs/DOC_AUDIT.md`; the old text is in git history). Each published line below carries
a Permitted-statement tag (`docs/COPY_STATEMENTS.md`) and has one row in
`docs/STORE_CLAIMS.md` naming the behaviour that backs it. `test/docs_test.dart`
lints the lines and checks the table (RC-01, CL-04).

The listing makes no health claim, no performance claim and no research
statement (INV-7, CON-14). Read the Play policy text in the Play Console before
submitting; it has not been checked against this copy.

Items marked **open** are owner decisions or release records (WP10, OD-09,
RC-02..RC-05), not claims.

## Title (30 character limit)

[L1 label] Align

## Short description (80 character limit)

[L2 ps02] Confirm one first move, work in a timed block, write one sentence.

## Full description

[L3 ps02] You confirm one first move, then work in a timed block of 45 minutes.
[L4 ps04] This app locks only itself. It does not block other apps.
[L5 ps02] You can pause the block, and there is a way out on every screen.
[L6 ps03] Afterwards you write one sentence about what you worked on.
[L7 ps01] Your sentences are saved with their dates. You can read them and delete them.
[L8 ps03] Later, an earlier sentence comes back: write what you remember, then check it.
[L9 ps07] An optional slow breathing pace to follow. Skip any time.
[L10 ps09] An optional daily reminder at a time you choose.
[L11 ps05] Everything stays on this device. This app has no internet access.
[L12 ps05] No account, no ads and no tracking.

## Screenshot captions

[L13 ps02] Your first move
[L14 ps04] This app locks only itself.
[L15 ps03] Write one sentence about what you worked on.
[L16 ps01] Your sentences, with their dates.

## Open items (not claims)

- **Category, keywords and feature graphic: open.** The v7 category and
  keywords do not describe this app and are dropped. The owner chooses a
  category; the health-content policy must be checked for it.
- **Monetization: none in v1.** The v7 ad and purchase are not built and cannot
  be (no network, CON-01). OD-09 is outside the SRS.
- **Data safety form, content rating, target audience (13 and over), privacy
  policy URL: open (RC-02..RC-05, WP10).** The Data safety answer "none"
  follows from the permission allowlist (`test/manifest_test.dart`); the form
  itself is reviewed against the release merged manifest at each release.
- **Under 12 MB** (v7 claim): not re-measured. It is not a published line.
