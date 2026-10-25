# Store listing: claim to behaviour (CL-04, RC-01)

Every published line in `STORE_LISTING.md` (`[L<n> <tag>] text`) has one row
here: the behaviour that backs it and one file that shows it (a test or the
code). `test/docs_test.dart` checks that the rows and the lines match, that each
named file exists, and that each line passes the copy-lint. A line with no
behaviour is deleted, not reworded.

Verification column: **test** means a test asserts the behaviour; **code** means
it is true by construction and was read, not tested; **not verified** means no
check exists.

| Line | Behaviour | File that shows it | Verification |
|---|---|---|---|
| L1 | The app is named Align | `pubspec.yaml` | code |
| L2 | Start, Plan confirm, block, closing sentence is the whole required flow | `test/flow_walk_test.dart` | test (ceiling of two required inputs) |
| L3 | The first move is confirmed on Plan; the block length is 45 minutes from the shipped profile | `assets/data/age_profile.json` | test (`test/domain/age_profile_test.dart`) |
| L4 | The lock is the app's own; no accessibility or usage-stats permission | `test/manifest_test.dart` | test |
| L5 | The block has Pause and Exit; every screen has an exit | `test/ui/session_screens_test.dart` | test |
| L6 | The closing step asks for one sentence, or "nothing comes to mind", or skip | `test/ui/session_screens_test.dart` | test |
| L7 | Sentences are stored with dates; the Ledger screen reads them; one or all can be deleted | `test/ui/ledger_screen_test.dart` | test |
| L8 | Earlier sentences are re-asked with a typed attempt before the original is shown | `test/ui/reask_screen_test.dart` | test |
| L9 | The breathing screen is optional, from the re-entry card, with an exit | `test/ui/session_screens_test.dart` | test |
| L10 | The reminder is opt-in at a time the person picks | `test/domain/cue_service_test.dart` | test |
| L11 | No INTERNET permission in the source manifest; the release merged manifest is checked at the WP10 gate | `test/manifest_test.dart` | test (source); release manifest not verified since the dependency removals |
| L12 | No account, no ads, no analytics package | `test/manifest_test.dart` | test (package denylist; `http` is a named waiver, transitive via audioplayers) |
| L13 | The Plan screen shows "Your first move" | `lib/ui/copy.dart` | code |
| L14 | The block screen shows the lock statement | `lib/ui/copy.dart` | code |
| L15 | The closing prompt text | `lib/ui/copy.dart` | code |
| L16 | The Ledger screen lists sentences with dates | `test/ui/ledger_screen_test.dart` | test |

Screenshots themselves are not produced in this repo; captions L13 to L16 are
claims about what the screens say, so they are checked against the registry.
