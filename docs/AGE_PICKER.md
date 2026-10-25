# The first-run age picker (FR-AGE-03..06, RMV-11, OD-04)

**Status: built, behind a flag, OFF.** `lib/domain/flags.dart` lists the flag
(`Flags.shipped.agePicker`, false unless built with
`--dart-define=ALIGN_AGE_PICKER=true`). Both states are tested
(`test/ui/age_picker_test.dart`, `test/flow_walk_test.dart`).

## What it is

When the flag is on and no band has been chosen and the picker has not been
shown before, the app opens on one screen instead of Start:

- Title "Your age group" and the reason it asks: "This sets wording and length.
  It is saved only on this device."
- Three options, exactly: 13-15, 16-18, 19 and over. None is selected. Nothing
  is stored until one is tapped.
- "Skip" leaves with nothing stored. The system back gesture does the same.
- Either way the picker is not shown again.

It is not a required interaction (the flow-walk ceiling stays at two), it is
saved as a label only on the device (`align4.s.age_band`), and nothing branches
on it: the one shipped AgeProfile is used whatever the band (FR-AGE-06). A test
fails if a file outside the picker, the settings store and the band type names
the band.

## Removal criterion (FR-AGE-05)

Remove the picker (its screen, the flag, the band setting and these tests) if
the OQ-015 test round shows testers notice no difference between bands, or if
the picker causes abandonment (CR-013).

- **Owner:** the product owner.
- **Review point:** after the first moderated round (OD-06), before any decision
  to enable it (OD-04).

The same text is in the doc comment of `lib/domain/flags.dart`.
