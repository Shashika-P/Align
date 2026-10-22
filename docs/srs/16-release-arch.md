# 16 - Release, compliance and architecture (RC-, ARC-)

Format and legend: see `00-index.md`. Release items are for Android and Google Play only (CON-20). This is not legal advice; the legal questions in the dossier (OQ-004..OQ-009) are open and stay with the owner and counsel. Architecture items are decisions with reasons, not code.

## Release and compliance

### RC-01 [M] Store-listing copy passes the same copy-lint
- **Shall:** The store listing text (title, short and full description, screenshots' captions, release notes) shall pass the same copy-lint as the app (NFR-CPY-01, NFR-CPY-02): no performance claim, no effect size, no research statement, no comparison with other apps or students. Each listing line shall carry a Permitted-statement tag.
- **Rationale:** The listing is a public claim and the FTC settlement the project cites concerned advertising. The relayed research figures are not verified for external use (OQ-010).
- **Source:** CR-015, CR-023, CON-09, CON-14, OQ-010.
- **Acceptance:** `STORE_LISTING.md` passes the lint in CI; a seeded banned phrase fails it.
- **Verification:** copy-lint test.
- **INV check:** INV-4, INV-7.

### RC-02 [M] The Play target-audience declaration matches the real audience
- **Shall:** The declared target audience shall be 13 and over, consistent with the app's behaviour and copy. The owner shall record the Families-requirements check for ages 13-17, which Google says may be considered to include children in some locales. If the age picker is enabled (OD-04), no text shall describe it as age verification.
- **Rationale:** Misdeclaration risks removal. The app has no ads or SDKs, so the Families requirements are cheap to meet. Whether a neutral age screen is required for an app without ads is an inference, not a Google statement.
- **Source:** CR-015, LG-001, LG-002, LG-007, OQ-004..OQ-009, RUL-3.
- **Acceptance:** `docs/` holds the declaration answers, the Families checklist result and the open legal questions with owner or counsel status.
- **Verification:** inspection.
- **INV check:** none.

### RC-03 [M] The Data safety form says "none" and matches the manifest
- **Shall:** The Play Data safety form shall declare no data collected or shared, consistent with the permission allowlist (EI-06) and the absence of network access. Any permission added later shall trigger a form review.
- **Rationale:** Consistency between form, manifest and behaviour is a Play requirement. Treatment of on-device-only data by the form is believed but not verified.
- **Source:** CR-015, CON-01, EI-06, LG-007.
- **Acceptance:** The form answers file in `docs/` is reviewed against the merged manifest at each release.
- **Verification:** inspection; unit test (NFR-TST-09).
- **INV check:** none.

### RC-04 [M] The content rating answers are recorded
- **Shall:** The content-rating questionnaire answers shall be recorded in `docs/` and re-checked when features change.
- **Rationale:** Required for listing; must match behaviour.
- **Source:** CR-015.
- **Acceptance:** The recorded answers match the shipped feature set.
- **Verification:** inspection.
- **INV check:** none.

### RC-05 [M] A privacy-policy URL exists (OD-08)
- **Shall:** A privacy-policy page shall exist at a URL the owner controls, stating the privacy facts (PS-05) and nothing the app does not do. The hosting choice is an owner decision.
- **Rationale:** Play requires a policy URL even for an offline app. The page is outside the app and the app never loads it.
- **Source:** CR-015, PS-05, OD-08.
- **Acceptance:** The URL is recorded in `docs/` and its text passes copy-lint.
- **Verification:** inspection; copy-lint test.
- **INV check:** INV-7.

### RC-06 [M] Relayed figures are spot-checked before any external use
- **Shall:** Every relayed quote or figure from the research dossier shall be checked against its original page before it appears in any external text (store listing, README, privacy policy, a talk). Until then no such figure shall appear (CON-14).
- **Rationale:** All fetches in the research went through a summarising tool.
- **Source:** OQ-010, dossier section 2.
- **Acceptance:** A log in `docs/` lists each checked item and its result.
- **Verification:** inspection.
- **INV check:** INV-7.

### RC-07 [M] The release checklist
- **Shall:** Each release shall pass a checklist in `docs/` containing: analyze, test and `check_dart.py` clean; the permission-allowlist test; Class A results of the release gate and either the Class B round or the owner waiver (NFR-REL-01); the "removed in this release" entry (NFR-MNT-02); copy-lint on the listing; RC-02..RC-05 current; and the version and tag.
- **Rationale:** Makes the gate and the subtraction rule routine.
- **Source:** NFR-REL-01, NFR-MNT-02, CR-022.
- **Acceptance:** The checklist file exists, is completed for each tagged release, and a release with an unticked mandatory item is blocked.
- **Verification:** inspection.
- **INV check:** none.

### RC-08 [S] The release artefact
- **Shall:** The release build shall be a signed Android App Bundle with an incremented version code, built from a tagged commit, with no permission beyond the allowlist.
- **Rationale:** Play publishes bundles; reproducibility.
- **Source:** CON-20, EI-06.
- **Acceptance:** The release record in `docs/` names the tag, version, signing key alias (not the key) and manifest check.
- **Verification:** inspection.
- **INV check:** none.

## Architecture

### ARC-01 [M] Layered boundaries
- **Shall:** The code shall be organised in four layers with dependencies pointing inward: **domain** (pure Dart: session flow, plan rules, closing step, ladder, AgeProfile, record rules), **data** (the `KeyValueStore` implementation, migration, record v4), **presentation** (screens, painters, theme, motion, strings) and **platform** (adapters for notifications, haptics, audio, shortcut and widget). Domain shall import nothing from Flutter or the platform; presentation and platform shall depend on domain ports.
- **Rationale:** Deterministic tests of every invariant without widgets, and a clear place for each change. Today only `cue.dart`, `haptics.dart`, `motion.dart`, `settings.dart` and `theme.dart` import Flutter-side code, so the move is small.
- **Source:** CL-09, CON-16; DP.
- **Acceptance:** The import-lint test passes (CL-09); each module in `30-gap-analysis.md` has a layer.
- **Verification:** unit test; inspection.
- **INV check:** none.

### ARC-02 [M] Ports for storage, clock, audio, haptics and notifications
- **Shall:** Storage (`KeyValueStore`), clock, audio, haptics and notifications shall each be a port (an abstract interface in domain) with a real adapter in platform or data and a fake for tests. All ports shall be injected at one composition root (`app.dart`).
- **Rationale:** `cue.dart` calls flutter_local_notifications directly today; a port lets tests assert channel, visibility and body (FR-CUE-02) without a device.
- **Source:** CON-16, EI-01, EI-04, EI-05; DP.
- **Acceptance:** No domain or presentation file imports an adapter package; each port has a fake used by at least one test.
- **Verification:** unit test; inspection.
- **INV check:** none.

### ARC-03 [M] AgeProfile and content are data
- **Shall:** AgeProfile (session lengths, wording set, closing format, re-ask cap), protocols (the study path and the breathing offer) and the strings registry shall be data files validated at load. Adding a protocol shall be a content edit; adding a drill mechanic or screen shall be a code change.
- **Rationale:** Matches the project convention; lets the owner change defaults after testing (OD-05, OD-06) without code.
- **Source:** CON-16, FR-AGE-01, FR-AGE-02, OD-05.
- **Acceptance:** A malformed data file fails the load test with a message naming the file and field.
- **Verification:** unit test.
- **INV check:** none.

### ARC-04 [M] Copy-lint is driven by a tagged strings registry
- **Shall:** Every user-visible string shall be an entry in a registry carrying its text and the Permitted-statement tag (PS-01..PS-09) it belongs to. The copy-lint test shall fail on any string without a tag, any tag not on the allowlist, and any banned word, banned topic, exclamation mark, effect-size pattern or citation pattern. Notification text, the store listing and the export text shall use the same registry or tagged lines. A transitional list of untagged legacy keys may exist only until it is empty; it shall never grow.
- **Rationale:** "Matches a permitted kind" must be decidable by a test; classifying free text is not. Tagging by key makes the check mechanical. `copy_test.dart` is the base.
- **Source:** CR-023, NFR-CPY-01, NFR-CPY-02, PS list, CON-12.
- **Acceptance:** The test fails on an untagged seeded string and on a seeded growth of the transitional list; the list is empty at release.
- **Verification:** copy-lint test.
- **INV check:** INV-4, INV-7.

### ARC-05 [M] Subtraction rule
- **Shall:** Each release shall name what it removed in the top entry of `CHANGELOG.md`, and a test shall fail when the top entry has no "Removed" line.
- **Rationale:** Ten versions of pure addition is how the app became a corridor.
- **Source:** NFR-MNT-02, RC-07; project instructions.
- **Acceptance:** The test passes on the repo and fails on a seeded entry without the line.
- **Verification:** unit test.
- **INV check:** none.

### ARC-06 [M] The interaction ceiling is checked from declared screen specs
- **Shall:** Each screen shall declare a spec listing its inputs (id, kind, skippable, pre-filled, required) and exits. The flow-walk test shall walk the declared navigation graph for every scenario (SC-01..SC-07), count required inputs, and fail above two. A widget test per screen shall also fail when the real widget tree contains an input or exit the spec does not declare.
- **Rationale:** Counting from declared specs makes the ceiling a test of the design; the per-screen check stops the specs from drifting from the code.
- **Source:** CON-11, CON-07, NFR-TST-05, NFR-TST-08, NFR-TST-11.
- **Acceptance:** Seeding a third required input, or removing a declared exit, fails the build.
- **Verification:** flow-walk test; widget test.
- **INV check:** INV-5; CON-11.

### ARC-07 [M] The session flow is an explicit state machine in domain
- **Shall:** The session (plan, re-entry card, block running or paused, closing re-asks, new sentence, done) shall be an explicit state machine in domain. Interruption, pause, resume, skip and timeout are events. Presentation renders states and sends events; it holds no flow logic.
- **Rationale:** INV-1, INV-3, FR-OPN-03, FR-BLK-03 and FR-BLK-04 become unit tests with `FakeClock`, and the flow-walk can walk the machine directly.
- **Source:** CON-03, CON-05, FR-OPN-03, FR-BLK-03, FR-BLK-04, FR-CLS-06; DP.
- **Acceptance:** Every transition in SC-01..SC-07 is covered by a unit test on the machine alone.
- **Verification:** unit test.
- **INV check:** INV-1, INV-3.

### ARC-08 [M] Feature flags are compile-time constants in one file
- **Shall:** Feature flags (the age picker at least) shall be compile-time constants in one file, each with an owner, a purpose and a removal criterion in a comment.
- **Rationale:** Both states are testable and no runtime configuration can leak into a release; a flag with no exit becomes permanent.
- **Source:** FR-AGE-03, FR-AGE-05, CL-10.
- **Acceptance:** The flag file lists every flag with its criterion; tests exercise both states.
- **Verification:** inspection; widget test.
- **INV check:** none.

### ARC-09 [M] Persistence is versioned, atomic and namespaced
- **Shall:** Persisted data shall be versioned JSON in `KeyValueStore`. Each write shall be write-then-swap so an interrupted write leaves the previous value readable. The v4 data shall use its own key namespace until the migration (DR-02, DR-03) ships, so v3 data is never overwritten by an early v4 build.
- **Rationale:** Lost data is a top complaint cluster, and the owner uses real v3 data on the device during development.
- **Source:** DR-02, DR-03, MG-009.
- **Acceptance:** A test interrupts each write and finds the previous value readable; a v4 build run on a v3 store leaves v3 keys unchanged.
- **Verification:** unit test.
- **INV check:** none.

### ARC-10 [S] Test strategy
- **Shall:** Tests shall follow the pyramid: domain unit tests with fakes (the invariants), widget tests per screen (specs, copy, targets, contrast), the flow-walk (ceiling, reachability, exits), the copy-lint, the manifest test and the schema test. Device or integration tests are not part of the gate.
- **Rationale:** Everything in the SRS that can be decided by a machine is decided by a fast test; people decide the rest in moderated rounds (`50-test-plan.md`).
- **Source:** NFR-TST-01..NFR-TST-11, CR-022.
- **Acceptance:** Each NFR-TST item maps to a named test file in `docs/` or the test directory.
- **Verification:** inspection.
- **INV check:** none.
