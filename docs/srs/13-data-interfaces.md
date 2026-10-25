# 13 - Data requirements and external interfaces (DR-, EI-)

Format and legend: see `00-index.md`. Record format v3 has not been read in this chat. The v4 field lists below are the intended content and are confirmed against the v3 code in WP0.

## Data requirements

### DR-01 [M] Record format v4
- **Shall:** Persisted data shall be versioned (format v4) and shall contain only these per-entry or single-record items, all on the device through `KeyValueStore`:
  - **Ledger entry:** id, sentence text, created date, plan snapshot (the plan text in force when it was written, OD-16), rung, last-asked date, next-eligible date, and `easierNext` (a per-entry boolean, set only by "I did not remember it" and cleared by any later ask; it carries the FR-LED-04 cue; added in WP4, default false, not an aggregate).
  - **Last plan:** one record of text and date (DR-09).
  - **Block state:** state (running or paused), counted time, position, plan snapshot, needed for pause and interruption (FR-BLK-03, FR-BLK-04).
  - **Settings:** cue enabled, cue time, picker flag state, age band (only if the picker is enabled), a "first session done" boolean.
  No aggregate (CON-13) shall be a field.
- **Rationale:** Smallest data that supports the loop; never aggregate.
- **Source:** CR-008, CR-014, FR-LED-01, CON-13.
- **Acceptance:** A schema test compares the serialised keys with this list and with the aggregate denylist.
- **Verification:** unit test (NFR-TST-06).
- **INV check:** INV-6.

### DR-02 [M] Migration from v3 to v4 is lossless for entries and drops aggregates
- **Shall:** On first launch of the v4 build, the app shall migrate v3 data to v4. Ledger sentences and their dates shall be preserved. Where v3 re-ask state cannot be mapped to a rung, the entry shall start at rung 1 with next-eligible date equal to the migration date plus the rung-1 interval. The migration shall delete aggregates (`session_count`, per-protocol use counts, "Total minutes committed" and any similar field), the palette and Mood keys, staircase and drill state, protocol history, the onboarding-seen flag, and any router, recents or subject-label state. v3 entries have no plan snapshot unless v3 stored one (WP0 checks); entries without one show the date only. The migration shall be idempotent.
- **Rationale:** The person's sentences are the product; aggregates, removed features' state and the old palette keys have no home in v4.
- **Source:** FR-LED-09, FR-VIS-01, RMV-04, RMV-08, RMV-16, RMV-17.
- **Acceptance:** Fixture tests with real-shaped v3 data show every sentence and date survive, every listed field is absent after migration, and a second run changes nothing.
- **Verification:** unit test.
- **INV check:** INV-6.

### DR-03 [M] A failed migration never destroys v3 data
- **Shall:** The v3 data shall be kept untouched until the v4 data is written and verified. If migration fails or is interrupted, the app shall start from the intact v3 data on the next launch.
- **Rationale:** Lost data is a top complaint cluster.
- **Source:** MG-009, CR-008.
- **Acceptance:** A test interrupts the migration at each write and finds v3 readable and no partial v4.
- **Verification:** unit test.
- **INV check:** none.

### DR-04 [M] Delete one sentence
- **Shall:** The person shall be able to delete any single Ledger sentence, which removes its text and ladder state.
- **Rationale:** The record is the person's.
- **Source:** CR-008, FR-LED-07.
- **Acceptance:** After deleting, the entry is absent from storage and from every screen.
- **Verification:** unit test; widget test.
- **INV check:** INV-5.

### DR-05 [M] Delete all data
- **Shall:** The person shall be able to delete all app data in one action from Settings, with a single plain confirmation and an exit.
- **Rationale:** Privacy; no accounts, so the device is the only copy.
- **Source:** FR-SET-01, PS-05.
- **Acceptance:** After the action, storage holds no Ledger entry, last plan, block state or settings beyond defaults.
- **Verification:** unit test; widget test.
- **INV check:** INV-5.

### DR-06 [M] Skips, "nothing comes to mind" and interruptions write nothing
- **Shall:** Skipping any step, choosing "nothing comes to mind", and an interrupted opening phase [OD-01] shall write no record, no counter and no flag.
- **Rationale:** No penalty; no data that can become an aggregate.
- **Source:** FR-CLS-03, FR-OPN-03, FR-OPN-04, CON-13.
- **Acceptance:** Storage before and after each action is identical (except the held item's unchanged rung, which is existing state).
- **Verification:** unit test.
- **INV check:** INV-6.

### DR-07 [M] Settings are versioned
- **Shall:** Settings shall carry a version and migrate safely, and unknown keys shall be ignored.
- **Rationale:** Prevents a later release from corrupting settings.
- **Source:** DR-01, NFR-MNT-01.
- **Acceptance:** Tests load settings of version n-1 and of a future version without error.
- **Verification:** unit test.
- **INV check:** none.

### DR-08 [M] Palette and Mood keys are dropped
- **Shall:** The stored palette and Mood keys shall be removed in the v3 to v4 migration, and no code shall read them.
- **Rationale:** FR-VIS-01.
- **Source:** FR-VIS-01, RMV-16.
- **Acceptance:** After migration neither key exists; a search of `lib/` finds no reader.
- **Verification:** unit test; inspection.
- **INV check:** none.

### DR-09 [M] The last plan is one record
- **Shall:** The app shall keep the most recent confirmed plan as a single record (text, date), replaced on each confirmation. This record shall back the plan pre-fill (FR-PLN-02) and the cue notification body (FR-CUE-02). It shall be deleted with all data (DR-05).
- **Rationale:** One record, no list, no count.
- **Source:** FR-ENT-02, FR-PLN-02, FR-CUE-02.
- **Acceptance:** After two sessions the store holds exactly one last-plan record with the second plan's text.
- **Verification:** unit test.
- **INV check:** INV-6.

## External interfaces

### EI-01 [S] Notifications
- **Shall:** The cue notification shall use one silent (low-importance) channel, inexact scheduling, private lock-screen visibility with an app-authored public version, and the notification permission shall be requested only after the person opts in. If the schedule is restored after a device restart, any boot permission used shall be on the allowlist (EI-06).
- **Rationale:** Opt-in, quiet reminders; no exact-alarm permission.
- **Source:** CR-012, FR-CUE-01..03, PS-09, EV-089, EV-090.
- **Acceptance:** Channel settings and permission-request timing are asserted in tests with the notifications port faked (ARC-02).
- **Verification:** unit test; inspection.
- **INV check:** INV-4.

### EI-02 [C] Share sheet
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** The export shall use the OS share sheet, started by the person, after a preview of exactly what will be shared.
- **Rationale:** The person sends their own record by their own act; no INTERNET permission.
- **Source:** FR-EXP-01..03, CON-01.
- **Acceptance:** As FR-EXP-01 and FR-EXP-02.
- **Verification:** widget test; inspection.
- **INV check:** INV-7.

### EI-03 [C] Home shortcut and widget
- **Status (2026-10-25):** NOT BUILT in v1. Deferred with WP8 (OD-07); the code was removed in WP9 and is recoverable from tags `sport-track-v7` and `srs-wp7`. The requirement stays as a candidate for a later release.
- **Shall:** The home shortcut and the Android widget (`platform/android`) shall launch the app on cold and warm paths without extra permissions.
- **Rationale:** Lower taps to the locked block. Default keep (OD-07).
- **Source:** FR-HSC-01, FR-HSC-02, OD-07.
- **Acceptance:** Both paths reach the plan step or the pre-filled plan; the manifest allowlist is unchanged.
- **Verification:** widget test; inspection (WP0).
- **INV check:** CON-11.

### EI-04 [M] Audio
- **Shall:** Audio shall mix with other audio and never request audio focus.
- **Rationale:** Half the people opening a study app are already playing something.
- **Source:** CON-17.
- **Acceptance:** The audio port never requests focus; the platform configuration asserts mixing.
- **Verification:** unit test; inspection.
- **INV check:** none.

### EI-05 [M] Haptics
- **Shall:** Haptic cues shall go through a haptics port, and each shall have a visual counterpart.
- **Rationale:** Deterministic tests; the fallback for people with haptics off.
- **Source:** CON-17, NFR-ACC-04.
- **Acceptance:** Each cue event shows one haptic call on the fake and one visual change.
- **Verification:** unit test.
- **INV check:** none.

### EI-06 [M] Manifest permission allowlist
- **Shall:** The merged Android manifest shall request only the permissions on the allowlist: the set the v7 build needs for notifications and haptics, recorded in WP0 in `docs/UX_BASELINE.md`. Any addition shall need an owner decision. INTERNET, exact-alarm, accessibility and usage-stats permissions shall never be on the list.
- **Rationale:** One place that defines "no network, locks only itself" for the tests and the Play Data safety form. The exact list is not known until WP0 reads the manifest.
- **Source:** CON-01, CON-02, CR-015, RC-03.
- **Acceptance:** NFR-TST-09 passes against this list.
- **Verification:** unit test (NFR-TST-09); inspection.
- **INV check:** none.
