# Feature flags (CL-10, CLAUDE.md architecture rules)

Compile-time flags are listed in one place: `lib/domain/flags.dart`
(`Flags.all`, `Flags.removalCriterion`). This table matches it;
`test/docs_test.dart` fails when they differ. A flagged-off feature has tests in
both states.

| Flag | Default | Owner | Purpose | Removal criterion |
|---|---|---|---|---|
| `agePicker` | off | the product owner | The first-run age picker (FR-AGE-03..05, RMV-11, OD-04). Set with `--dart-define=ALIGN_AGE_PICKER=true`, only for the OQ-015 test round. | Remove the picker (screen, flag, band setting, tests) if OQ-015 shows testers notice no difference between bands, or if it causes abandonment (CR-013). Review point: after the first moderated round (OD-06), before any decision to enable it (OD-04). See `docs/AGE_PICKER.md`. |

Tests for both states: `test/ui/age_picker_test.dart`, `test/flow_walk_test.dart`.

No other flags exist. Removed with the widget (WP9): none was behind a flag.
