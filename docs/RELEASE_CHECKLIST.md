# Release checklist (WP10: RC-01..RC-08, NFR-REL-01)

Status of this file, 2026-10-25: first record, for the release candidate built from WP10. The form is held by `test/release_checklist_test.dart`; the open mandatory items are read by `flutter test test_release` (`test_release/release_gate_test.dart`), which fails while any is open. That failure is the gate working: the owner closes or waives each item, and a waiver is written in `CHANGELOG.md` with the metric or item, the reason and the date.

Status values: **done** (evidence exists and is named), **waived** (owner waiver in `CHANGELOG.md`), **open** (an owner or counsel action remains). This is not legal advice.

Candidate: version `7.0.0+14` in `pubspec.yaml` (not bumped by WP10; RC-08 asks for an incremented version code at the release commit). Tag `srs-wp10` marks the records, not a published release.

## 1. Release items

| ID | Requirement | Owner action | Evidence required | Status | Notes |
|---|---|---|---|---|---|
| RC-01 | Store listing passes the app copy-lint | None for the current text. Re-run after any edit to `STORE_LISTING.md`. | `test/docs_test.dart` (lines tagged, linted, mapped in `docs/STORE_CLAIMS.md`) and the listing case in `test_release/release_gate_test.dart` | done | Category, keywords and feature graphic are not published lines and are still the owner's choice. The Play policy text has not been read against the copy. |
| RC-02 | Target audience 13 and over; Families check for ages 13-17 | In Play Console, declare the audience 13 and over. Record the Families-requirements check and its result in the section 3 record. | The declaration answer and the Families check result, written in section 3 | open | The age picker flag is off (`docs/FLAGS.md`), so no text describes it. Whether a neutral age screen is needed for an app without ads is an inference, not a Google statement. |
| RC-03 | Data safety form says "none" and matches the manifest | Fill the form with the answers in section 3 and tick them against the release merged manifest. | Section 3 answers, plus a passing `flutter test test_release` on a fresh release build | open | Answers drafted below. Whether Play treats on-device-only data as not collected is believed, not verified. Any new permission needs a form review. |
| RC-04 | Content rating answers recorded | Complete the questionnaire in Play Console and record the answers in section 3. | The answers, matching the shipped feature set | open | Draft answers below follow the behaviour of the app; the questionnaire wording was not read. |
| RC-05 | Privacy-policy URL exists (OD-08) | Choose where the page is hosted, publish it, and record the URL in section 3. | The URL, and its text passing the copy-lint | open | Hosting is the owner's decision. No URL is invented here. The page states `PS-05` facts and nothing the app does not do. |
| RC-06 | Relayed figures spot-checked before any external use (OQ-010) | Check each relayed figure or quote still quoted anywhere outside the repo against its original page. Log each item and result in `docs/research/relayed_figures_log.md`. | That log | open | WP10 did not search the repository for relayed figures; the listing lines carry none. Owner action. |
| RC-07 | This checklist, completed for the release | Close or waive every mandatory row below; add the "removed in this release" entry; set the version and tag. | This file with no open mandatory row, the CHANGELOG top entry with a Removed line, analyze, test and `check_dart.py` clean | open | Mandatory rows: RC-01..RC-07 and NFR-REL-01. |
| RC-08 | Signed Android App Bundle, incremented version code, tagged commit, allowlisted permissions only | Follow the signing steps in section 4. Record tag, version, key alias (never the key) and the manifest check. | Release record in section 4 | open | `android/app/build.gradle.kts` still signs the release type with the debug key; WP10 did not change signing. Should-level item, not gating. |
| NFR-REL-01 | Release gate: Class A by tests, Class B by round R3 or waiver | Run round R3 with the pack in `docs/research/R3_facilitator_pack.md`, or write a waiver in `CHANGELOG.md` for each Class B metric. | Class A: green tests. Class B: `docs/research/round_3.md` or waivers | open | Class A is covered by the test suite. Round R3 has not been run. Per the test plan, time regressions go to the owner's judgement; count regressions fail. |

## 2. Privacy, backup and language items

| ID | Requirement | Owner action | Evidence required | Status | Notes |
|---|---|---|---|---|---|
| NFR-PRV-01 | Nothing leaves the device except the person's own share action | None | `test/manifest_test.dart` (no INTERNET in the source manifest, no network package apart from the `http` waiver) | done | The export and shortcut were removed in WP9 (OD-07), so there is no outbound path at all. |
| NFR-PRV-02 | Age band only, never a birthdate | None | `test/domain/age_profile_test.dart`, `test/ui/age_picker_test.dart` | done | The picker is behind a flag, off. |
| NFR-PRV-03 | Backup setting decided and documented | Owner may reverse (OD-08). | `android:allowBackup="false"` in the source manifest, read by `test/manifest_test.dart`, and in the release merge by `test_release/release_gate_test.dart` | done | Decision 2026-10-25: backup off for v1, which fits "everything stays on this device" and a Data safety answer of "none". Trade-off: sentences are not restored on a new phone, and a person who wants a copy has no way to make one in v1. No `dataExtractionRules` or `fullBackupContent` were added; whether Android 12 and later also blocks device-to-device transfer is not verified on a device. |
| NFR-I18N-03 | Sinhala and Tamil are an open question, not a v1 requirement | None | `docs/srs/00-index.md` section 6 (OQ-018) | done | Recorded as OQ-018 below; not tested in v1. |
| OD-06 | Provisional N-series targets | After round R3 (and the earlier rounds if run), write targets labelled "not evidence-based, set by the owner". | The targets in `docs/research/round_3.md` | open | Until then the acceptance is no worse than the WP0 baseline (`docs/UX_BASELINE.md`). |
| OD-08 | Backup setting and privacy-policy URL hosting | Backup: decided above. Hosting: decide. | Backup: see NFR-PRV-03. Hosting: the URL (RC-05) | open | Open until the URL is recorded. |

## 3. Compliance records (owner enters the results)

**Target audience (RC-02).** Declared audience: 13 and over. Families check for 13-17: _owner to record_. The app has no ads, no accounts, no network permission and no third-party SDK that sends data.

**Data safety draft (RC-03).** Data collected: none. Data shared: none. Encryption in transit: not applicable (no network). Deletion request: not applicable (nothing leaves the device); the person can delete one or all of their sentences in the app. Reviewed against the release merged manifest on the date of the last passing `flutter test test_release`: _owner to record the date and the result_. Permissions in that manifest are listed in section 5.

**Content rating draft (RC-04).** No violence, sexual content, profanity, controlled substances, gambling, user-to-user communication, location sharing, purchases or ads. The app has no user-generated content shared with others. _Owner to enter the real questionnaire answers and the resulting rating._

**Privacy-policy URL (RC-05).** _Open (OD-08)._ Draft facts the page may state, each from the app's own copy tags: everything stays on this device; the app has no internet access; no account, no ads, no tracking; the sentences are saved with their dates and can be deleted; an optional daily reminder at a time the person chooses.

**Families check result (RC-02).** _Owner to record._

## 4. Signed bundle: steps for the owner (RC-08)

WP10 did not create, read or edit a keystore, `key.properties` or any signing configuration. The steps are the owner's:

1. Create an upload keystore outside the repo (keep it out of git). Back it up in two places. Record the alias only.
2. Create `android/key.properties` (git-ignored: confirm with `git check-ignore android/key.properties`) holding the store path, alias and passwords.
3. Replace the debug signing line for the release type in `android/app/build.gradle.kts` with a `signingConfigs.release` that reads `key.properties`. Review that diff before committing.
4. Raise the build number in `pubspec.yaml` (`7.0.0+14` becomes `7.0.0+15` or higher), commit, and tag the commit.
5. Build from the tagged commit: `flutter build appbundle --release`.
6. Re-run `flutter test test_release` against that build's merged manifest (section 5), then upload the bundle to a Play testing track.
7. Fill the release record: tag, version name and code, key alias, date, and the result of step 6.

Release record: _tag:_ — _version:_ — _alias:_ — _manifest check date and result:_ (empty until the owner builds).

## 5. Release merged manifest (checked 2026-10-25)

Built with `flutter build apk --release` after the WP10 manifest edits; read by `flutter test test_release`. The permission set is unchanged from the WP9b record: `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED` and the package-scoped `com.align.align.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (added by AndroidX). No `INTERNET`. Receivers: `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`, both `exported="false"` (the boot receiver listens for BOOT_COMPLETED, MY_PACKAGE_REPLACED and the two QUICKBOOT_POWERON actions), plus the AndroidX profile-installer receiver. `allowBackup="false"`.

_The result of this run is recorded in the WP10 report and in the CHANGELOG entry._

## 6. Owner device checks (not verified)

The code and the manifest cannot show that a reminder fires. These two checks need a device and are the owner's.

| ID | Check | Owner action | Evidence required | Status | Verified |
|---|---|---|---|---|---|
| DEV-01 | The reminder fires at the chosen local time in Asia/Colombo | Install the release build, allow notifications, set a reminder two minutes ahead with the device time zone Asia/Colombo, close the app, wait. Note the time it fired. | Date, device, Android version, set time and fired time | open | not verified |
| DEV-02 | The reminder still fires after a device restart | Set the reminder as in DEV-01, restart the device without opening the app, wait. Note whether and when it fired. | Date, device, Android version, set time and fired time | open | not verified |

Before WP10 the source manifest asked for `RECEIVE_BOOT_COMPLETED` but declared neither plugin receiver, so a scheduled reminder had no receiver to deliver it, let alone to re-create it after a restart. That gap is closed in the manifest; whether the reminder now fires is what DEV-01 and DEV-02 settle.

## 7. Open legal questions

All are open and stay with the owner and counsel. Nothing in the SRS states which builds they do or do not affect beyond the test plan's "before release", so this record states only that they are open.

| ID | Question | Owner action | Evidence required | Status | Notes |
|---|---|---|---|---|---|
| OQ-004 | Legal question from the dossier (section 10) | Take to counsel | Counsel's answer | open | open, counsel |
| OQ-005 | Legal question from the dossier (section 10) | Take to counsel | Counsel's answer | open | open, counsel |
| OQ-006 | Legal question from the dossier (section 10) | Take to counsel | Counsel's answer | open | open, counsel |
| OQ-007 | Legal question from the dossier (section 10) | Take to counsel | Counsel's answer | open | open, counsel |
| OQ-008 | Legal question from the dossier (section 10) | Take to counsel | Counsel's answer | open | open, counsel |
| OQ-009 | Declaring 13 and over does not stop younger children installing (`docs/srs/10-constraints.md`) | Take to counsel | Counsel's answer | open | open, counsel |

The dossier text for OQ-004..OQ-008 is not in the repository, so the wording of each is not restated here.

## 8. Other open questions and items carried from WP9

| ID | Item | Owner action | Evidence required | Status | Notes |
|---|---|---|---|---|---|
| OQ-010 | Spot-check of relayed figures | See RC-06 | The log in RC-06 | open | Owner, manual, before any external use. |
| OQ-018 | Sinhala and Tamil | None for v1 | Listed in the SRS index | open | Not researched; not tested in v1. |
| WP9-01 | Boot receiver | Run DEV-01 and DEV-02 | Manifest declares both receivers (tests); device result is DEV-02 | done | Option A chosen: permission kept, both receivers added, not exported. The restart behaviour itself is not verified. |
| WP9-02 | `PROJECT_INSTRUCTIONS.md` still carries v7 text | Owner: rewrite against `CLAUDE.md`, or retire | The rewritten or retired file | open | Flagged by its status header. |
| WP9-03 | `lib/ui/settings.dart` stays in `ui/`, so two platform adapters import it | Owner: decide whether a settings port in `domain/` is worth a later logic change | A ruling, or a later work package | open | Recorded as a layer exception; the import-lint test lists it. |
| WP9-04 | BC-06 wording (the TeaP abstract) | Owner: supply the wording | The wording applied | open | Not applied in WP9. |
| WP9-05 | BC-03, BC-12 and BC-15..18 not found in the repo | Owner: confirm they are not needed, or supply them | A ruling | open | Recorded in `docs/DOC_AUDIT.md`. |
