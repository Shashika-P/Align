# 10 - Constraints (CON-)

Format and legend: see `00-index.md`. "Would change our mind" is omitted where the dossier gives none. Constraints are enforced by the tests named in `20-traceability.md` section A4.

### CON-01 [M] Offline, no accounts, no analytics
- **Shall:** The app shall have no INTERNET permission and shall make no network call. It shall have no accounts, analytics, ads or third-party SDKs that transmit data.
- **Rationale:** Offline, no-account, no-ads, no-paywall matches the complaint clusters (price, ads, lost data). Play Data safety form answers "none".
- **Source:** CR-025, RJ-007, MG-004, MG-009, LG-007; project rule.
- **Acceptance:** The merged Android manifest requests no INTERNET permission. `pubspec.yaml` and `pubspec.lock` contain no package on the denylist (HTTP clients, analytics, crash reporting, ad SDKs).
- **Verification:** unit test (NFR-TST-09); inspection of `pubspec.lock`.
- **INV check:** none.

### CON-02 [M] The app locks only itself
- **Shall:** The app shall lock only itself. It shall not block other apps, and shall not request accessibility, usage-stats or overlay permissions. It shall say so in plain words (FR-BLK-02).
- **Rationale:** Blocking other apps needs permissions with real privacy weight and a Play declaration, and the product cannot honestly claim it.
- **Source:** CR-024, RJ-006, MG-007, PS-04.
- **Acceptance:** The permission allowlist test passes; no code path references the accessibility or usage-stats services.
- **Verification:** unit test (NFR-TST-09); inspection.
- **INV check:** INV-7 (no claim beyond what the app does).

### CON-03 [M] INV-1 (amended): pause rules
- **Shall:** Opening-phase [OD-01] steps shall not be pausable and shall each be skippable. The locked block shall be pausable with no loss of progress.
- **Rationale:** ICO Standard 5 recommends a pause that loses no progress; the opening phase [OD-01] is short enough that a pause adds nothing.
- **Source:** RUL-1, EV-089, CR-018.
- **Acceptance:** No pause control exists on the re-entry card or the breathing offer; each has a skip control. The block has a pause control (FR-BLK-03).
- **Verification:** widget test (NFR-TST-01).
- **INV check:** INV-1, INV-5.

### CON-04 [M] INV-2 (re-scoped): difficulty rises only on demonstrated success
- **Shall:** A re-ask ladder rung shall rise only after the person marks an item "I remembered it". It shall never rise on a skip, on an unmarked attempt, or because time has passed.
- **Rationale:** Self-marking is imperfect (EV-005, EV-006) but is the only success signal the app has without comparing text; rising only on explicit success keeps difficulty bounded by what the person reported. The original staircase (drills) is removed with `staircase.dart`; the original "ceiling latches below a level missed twice" clause belonged to it and is retired by owner ruling (2026-10-22).
- **Source:** CR-009, AD-02, OD-12; project rule.
- **Acceptance:** For every sequence of outcomes (remembered, not remembered, unmarked, skipped), a unit test shows the rung rises only after "remembered" and never otherwise.
- **Verification:** unit test (NFR-TST-02).
- **INV check:** INV-2.

### CON-05 [M] INV-3 (re-scoped): a session ends on its easiest item
- **Shall:** The closing step shall end on its easiest item (FR-CLS-06).
- **Rationale:** Peak-end: the last moment shapes how the session is remembered.
- **Source:** project rule; DP.
- **Acceptance:** In a property test over random due sets, the sequence of rungs asked is non-increasing and ends at the new-sentence step (rung 0).
- **Verification:** unit test (NFR-TST-03).
- **INV check:** INV-3.

### CON-06 [M] INV-4: no judging copy
- **Shall:** No string shall contain judging language, an exclamation mark, or a banned word (fail, wrong, missed, lost, score, streak, points, rank, must, lazy, procrastinat-). No screen shall use red.
- **Rationale:** Autonomy-supportive, non-controlling copy; controlling requests increase frustration in 14-17-year-olds.
- **Source:** CR-023, CR-016, ES-15 (verified), UX-008; project rule.
- **Acceptance:** The copy-lint test passes over every string source (`strings.dart`, notification text, store listing, export text, accessibility labels). The theme defines no red token.
- **Verification:** copy-lint test (NFR-TST-04, NFR-CPY-01).
- **INV check:** INV-4.

### CON-07 [M] INV-5: a working exit on every screen
- **Shall:** Every screen, card, dialog and the locked block shall have a visible, working exit.
- **Rationale:** A lock without an exit is coercive; ICO Standard 5.
- **Source:** CR-018, EV-089, BC-12; DP.
- **Acceptance:** The flow-walk visits every route and finds an exit control that leaves the screen within one tap.
- **Verification:** flow-walk test (NFR-TST-05).
- **INV check:** INV-5.

### CON-08 [M] INV-6: no comparison
- **Shall:** The app shall show no norm, percentile, ranking, leaderboard or comparison with others. Any number shown is the person's own, per entry.
- **Rationale:** Comparison is a pressure to optimise; MG-008 backlog guilt; ICO and DSA guidance.
- **Source:** RJ-005, EV-089, EV-090, MG-008.
- **Acceptance:** Copy-lint finds no comparative string; no data field represents another person or a population.
- **Verification:** copy-lint test; unit test (NFR-TST-06).
- **INV check:** INV-6.

### CON-09 [M] INV-7: no performance claim
- **Shall:** No string, store-listing text, README or export shall claim or imply that the app improves performance. The words train, improve your, sharper, boost, reflexes and enhance your are banned.
- **Rationale:** The Lumosity FTC settlement ($2M) concerned exactly this kind of claim. No direct evidence supports a warm-up effect at any age (ES-12 null at 16-19).
- **Source:** CR-023, ES-12, ES-25; project rule.
- **Acceptance:** Copy-lint passes over every user-facing text file including `STORE_LISTING.md` and `README.md`.
- **Verification:** copy-lint test (NFR-TST-07).
- **INV check:** INV-7.

### CON-10 [M] No streaks, points or loss framing
- **Shall:** The app shall have no streak, XP, coins, leagues, leaderboards, badges or loss framing, and no code identifier or stored field that implements one.
- **Rationale:** Aimed at app-opening, which the product wants less of. Tangible rewards reduce intrinsic motivation (d = -0.28 to -0.40, relayed). ICO and DSA guidance.
- **Source:** RJ-005, ES-22, EV-088, EV-089, EV-090, MG-008.
- **Acceptance:** A static check finds no denylisted identifier (`streak`, `xp`, `coin`, `league`, `badge`, `leaderboard`) in `lib/`; no string uses them.
- **Verification:** unit test (NFR-TST-10); copy-lint test.
- **INV check:** INV-4, INV-6.

### CON-11 [M] At most two required interactions
- **Shall:** A session shall contain at most two required interactions: one before the work (FR-PLN-01) and one after (FR-CLS-01). An interaction that can be skipped, left alone or is pre-filled is not required. A third required interaction shall fail the build.
- **Rationale:** Setup friction is a top abandonment cause; the first user's complaint was time and lack of guidance.
- **Source:** MG-005, ES-19; owner pre-answer 1; DP.
- **Acceptance:** The flow-walk test counts non-skippable, non-prefilled inputs on every path (first session, repeat, due re-asks, interrupted, paused) and fails if any path has more than two.
- **Verification:** flow-walk test (NFR-TST-08).
- **INV check:** INV-5.

### CON-12 [M] Record, not claim
- **Shall:** The app shall show the person's own record. It shall not say what the app does for the person's results.
- **Rationale:** "You wrote this 19 days ago" is a record; "Align makes you sharper" is a claim.
- **Source:** PS-01, PS-03; project rule.
- **Acceptance:** Every string maps to a Permitted-statement kind (PS-01..PS-09) in the copy-lint allowlist.
- **Verification:** copy-lint test (NFR-CPY-01).
- **INV check:** INV-7.

### CON-13 [M] Never aggregate
- **Shall:** The app shall not store, compute for display, export or notify any aggregate. An aggregate is any figure that combines values across more than one entry or session: sum, count, average, minimum, maximum, rate, streak length, rank or percentile. A per-entry date, or the number of days since one entry's date, is not an aggregate. A transient in-memory counter used only to enforce a per-session limit (FR-LED-05) is allowed if it is never persisted or shown.
- **Rationale:** An aggregate is a number to optimise, and a number to optimise is a number to fall behind on.
- **Source:** CR-008, CR-010, MG-008; project rule. Known aggregates in v7: `session_count` and per-protocol use counts in `recents.dart`; "Total minutes committed" in `ledger.dart` (to be confirmed in WP0). They are removed by FR-LED-09.
- **Acceptance:** A schema test over every persisted JSON (record, settings, recents) finds no key on the aggregate denylist and no field derived across entries; a string scan finds no total, count or average in any screen text.
- **Verification:** unit test (NFR-TST-06); copy-lint test.
- **INV check:** INV-6.
- **Would change our mind:** If testers ask for a count to feel progress, log what they say and what it does to their behaviour; do not build (CR-008).

### CON-14 [M] No effect size or research statement in app copy
- **Shall:** No effect size, citation ("et al."), study result or research statement (PS-10) shall appear in any app string, notification, store listing or export.
- **Rationale:** PS-10 is prohibited in v1 by owner ruling; the relayed figures are not verified for external use (OQ-010) and sit close to INV-7.
- **Source:** RUL-2, PS-10, ES-01..ES-30 (tags), OQ-010.
- **Acceptance:** Copy-lint pattern checks (digits adjacent to d, g, r, p, CI, "et al.", "study", "research", "evidence") find none. The Why screen is audited sentence by sentence (FR-WHY-01).
- **Verification:** copy-lint test (NFR-CPY-01); inspection.
- **INV check:** INV-7.

### CON-15 [M] Audience is 13 and over
- **Shall:** v1 shall target people aged 13 and over. Under-13 support is deferred until the dossier section 5 criteria are met.
- **Rationale:** Self-directed retrieval, typing demands and the legal position under 13 are unstudied or unresolved. Declaring 13+ is a store declaration; it does not stop younger children installing (OQ-009).
- **Source:** RUL-3, RUL-4, RM-10, LG-002, OQ-004..OQ-009.
- **Acceptance:** The Play target-audience declaration and all copy are consistent with 13+ (RC-02); no under-13 UI path exists.
- **Verification:** inspection.
- **INV check:** none.

### CON-16 [M] Stack and conventions
- **Shall:** The app shall be Flutter/Dart. Every visual shall be a `CustomPainter` or a Flutter widget with no image assets. Audio shall be synthesised by `tool/make_audio.py`. Storage shall be `shared_preferences` behind `KeyValueStore`. Timing shall use an injectable `Clock` (`SystemClock` / `FakeClock`). Protocols shall be data in `assets/data/protocols.json`, validated at load.
- **Rationale:** Deterministic tests, no backend, content as data where content exists (age profile and strings; WP2 removed `protocols.json` because the study path is the state machine and the breathing offer is code, so there is no protocol content to edit).
- **Source:** project instructions; DP.
- **Acceptance:** `assets/` contains no image files; no `DateTime.now()` call outside `SystemClock`; `age_profile.json` validates at load.
- **Verification:** inspection; unit test.
- **INV check:** none.

### CON-17 [M] Audio mixes; every state change has three cues
- **Shall:** Audio shall mix and never take audio focus. Every state change shall be announced by sound, haptics and a visual cue.
- **Rationale:** Half the people opening a study app already have audio playing. With sound and haptics off, an app that asks for no taps reads as frozen. The visual fallback is an inference (no evidence on haptic-off users).
- **Source:** CR-020, EV-091; project rule; OQ-016.
- **Acceptance:** The audio port requests no audio focus; for each state-change event the test records one audio call, one haptic call and one visual state change.
- **Verification:** unit test with fake ports; moderated user test (OQ-016).
- **INV check:** INV-5.
- **Would change our mind:** If testers with sound and haptics off report confusion (CR-020).

### CON-18 [M] Evidence rule
- **Shall:** Every requirement shall cite register IDs or say `DP`. No requirement shall rest on ES-26..ES-30 alone.
- **Rationale:** ES-26..ES-30 are unverified or the citation could not be located.
- **Source:** dossier section 2.
- **Acceptance:** Every requirement block in this SRS has a Source line; no Source line cites only ES-26..ES-30.
- **Verification:** inspection.
- **INV check:** none.

### CON-19 [M] Positioning term is a placeholder
- **Shall:** The neutral term "opening phase [OD-01]" shall be used for the step before the block, with a glossary entry. Every use shall carry the tag `[OD-01]`.
- **Rationale:** The evidence supports plan, lock and own-sentence recall more than a "warm-up"; the owner has not decided the final term.
- **Source:** RUL-6, OD-01.
- **Acceptance:** A text search for "opening phase" finds the tag on every occurrence in the SRS; the word "warm-up" appears in the SRS only in this requirement, the glossary and quoted source material.
- **Verification:** inspection.
- **INV check:** INV-7.

### CON-20 [M] Android and Google Play only
- **Shall:** v1 shall target Android and the Google Play Store only. iOS and Apple Kids Category are deferred. The `ios/`, `macos/`, `linux/`, `windows/` and `web/` folders are unsupported scaffolds.
- **Rationale:** Scope control; Apple Kids Category and Declared Age Range API apply only if iOS is added.
- **Source:** owner scope decision; LG-007.
- **Acceptance:** The release build is an Android App Bundle; the README states the other platforms are unsupported (CL-11).
- **Verification:** inspection.
- **INV check:** none.
