# Why screen audit (FR-WHY-01, WP6)

Every sentence that was on the Why screen, or is now, mapped to a permitted
statement kind (PS-01..PS-09, `docs/COPY_STATEMENTS.md`). A sentence with no
permitted kind is deleted, not reworded. PS-10 (research statements) is
prohibited in v1 (CON-14): no study names, no numbers, no claims.

`test/why_test.dart` holds this table and the registry (`lib/core/copy.dart`,
keys `why.*`) together: every kept row must be a registry entry with the same
text and kind, every sentence in the registry must have a kept row, and no
removed sentence may appear anywhere in `lib/`.

The screen is now titled "About this app" (it was "The switch you did not
make") and the Settings link says the same (it was "Read why this works", which
claimed an effect). Both are plain control or title labels, not sentences.

| Key | Sentence | Kind | Verdict |
|---|---|---|---|
| `why.plan` | You choose one first move, work in a timed block, then write one sentence. | ps02 | kept |
| `why.asks` | A sentence you wrote earlier can be asked again later. You can skip any of them. | ps02 | kept |
| `why.skip` | You can skip a step or leave at any time. | ps02 | kept |
| `why.limits` | This app locks only itself. It does not block other apps. | ps04 | kept |
| `why.privacy` | Everything stays on this device. This app has no internet access. | ps05 | kept |
| `removed.1` | Two minutes of reading, offered once. | none | removed |
| `removed.2` | Moving between two kinds of task is not a decision, it is a reconfiguration. | none | removed |
| `removed.3` | Rogers and Monsell timed it: even when people knew the switch was coming and were given time to prepare, the first stretch after it stayed slower than the rest. | none | removed |
| `removed.4` | That cost is usually paid inside the first ten minutes of studying, while you are already trying to work. | none | removed |
| `removed.5` | Leroy named the other half of it. | none | removed |
| `removed.6` | Part of your attention stays with the previous task, particularly when you left that task unfinished, so opening a book straight after a phone is not a beginning. | none | removed |
| `removed.7` | It is a second task running on whatever capacity the first one did not give back. | none | removed |
| `removed.8` | The warm-up moved that reconfiguration to before the hour instead of inside it, and the sentence you wrote gave the first minute somewhere to go. | none | removed |
| `removed.9` | Nothing about you changed. | none | removed |
| `removed.10` | The switch happened somewhere it cost less. | none | removed |
| `removed.11` | That is the whole idea. | none | removed |
| `removed.12` | There is nothing else here to unlock. | none | removed |
| `removed.13` | Read why this works | none | removed |

## Why each removed sentence has no permitted kind

- `removed.1` promises a length of reading and a one-time offer; the screen is no
  longer offered unprompted, so the sentence would be untrue (not a PS-02 step
  description).
- `removed.2`, `removed.4`, `removed.6`, `removed.7`, `removed.10`: statements
  about how attention or task-switching works. That is a mechanism claim, a
  PS-10 research-style statement, not a record, a step, a method, a limit, a
  privacy fact, a picker reason, a breathing instruction, a recall marking or a
  reminder.
- `removed.3`: names a study and describes its finding (PS-10, and RMV-09).
- `removed.5`: names a researcher (PS-10).
- `removed.8`: a claim about what "the warm-up" does for the person (INV-7,
  PS-10).
- `removed.9`: a negative claim about the person's change. It is still a claim
  about an effect, so it has no permitted kind either.
- `removed.11`, `removed.12`: closing remarks about the idea; no permitted kind.
- `removed.13`: the old Settings link, which claimed the app "works".

## Headings and labels (not sentences)

These are plain control or title labels of three words or fewer and are checked
by the label rule of the copy-lint, not by this table. Removed with the old
screen: "the switch", "the residue", "the three minutes", "The switch you did
not make". Now: "About this app" (`why.title`, `settings.about`), "Back"
(`why.close`).

## Also removed from the old Settings (not the Why screen)

`aboutBody` ("Three minutes to change gear..."), which described the removed
sport modes and the removed warm-up, and its heading. The facts it held that are
still true (the app locks only itself; no account, no internet) are the kept
sentences `why.limits` and `why.privacy`.
