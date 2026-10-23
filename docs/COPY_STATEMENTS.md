# Copy statements

Source of truth for the copy-lint (`test/support/copy_lint.dart`) and for the tags in the strings registry (`lib/core/copy.dart`). Owner ruling, 2026-10-23, recorded in `CHANGELOG.md`.

Every user-visible string carries exactly one tag. A string that fits no tag is not allowed.

## Permitted statements

| Tag | Kind | Example |
|---|---|---|
| PS-01 | The person's own record | "You wrote this 19 days ago." |
| PS-02 | What a step is, how long, how to skip | "Step 2 of 4. About 30 seconds. You can skip this." |
| PS-03 | The method as an instruction, no outcome | "Write what you remember, then check it." |
| PS-04 | The tool's limits | "This app locks only itself. It does not block other apps." |
| PS-05 | Privacy facts | "Everything stays on this device. This app has no internet access." |
| PS-06 | Why the picker asks | "This sets wording and length. It is saved only on this device." |
| PS-07 | Breathing instruction, no effect claimed | "...here is a slow breathing pace to follow. Skip any time." |
| PS-08 | Neutral recall marking | "Here is what you wrote. Mark it: I remembered it / I did not remember it." |
| PS-09 | Reminders chosen by the person | "Remind me at 7:30 pm." |

## Prohibited by default

| Tag | Kind | Status |
|---|---|---|
| PS-10 | Research statements (effect sizes, citations, "studies show") | Prohibited. Needs an owner ruling to allow. |

## Control labels

Tag `label` is allowed for plain control labels ("Begin", "Skip", "Back").

- At most 3 words.
- No sentence: no full stop, question mark or colon.
- Still subject to the banned-word list and the exclamation-mark check.

## What the lint rejects in every tagged string

- A missing tag, an unknown tag, or `PS-10`.
- An exclamation mark. A null-assertion `!` inside a Dart `${...}` interpolation is code, not copy, and is not flagged.
- A banned word: fail, wrong, missed, lost, score, streak, points, rank, must, lazy, procrastinat- (INV-4); train, improve your, sharper, boost, reflexes, enhance your (INV-7).
- An effect-size or citation pattern: digits next to d, g, r, p or CI, "et al.", "study", "studies", "research", "evidence" (CON-14).
- A `label` that breaks the label rule above.

Not yet in the lint (WP6): the prohibited-topic list (NFR-CPY-02), the store listing, the export text, `protocols.json`.

## Legacy strings

`lib/core/strings.dart` (class `S`) predates the registry and is untagged. Its keys are frozen in `test/support/legacy_lists.dart`. The list may only shrink; a new key in `S` fails the build. It must be empty at WP6.
