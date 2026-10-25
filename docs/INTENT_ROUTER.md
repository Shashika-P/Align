# Saying it instead of finding it

> **Status (WP9 audit, 2026-10-25): superseded.** The router, the 419-keyword taxonomy and first-move suggestions were removed (RMV-18, OD-16). Kept only as history. See `docs/DOC_AUDIT.md`.

*Why Align asks what you are about to work on, and how a 419-word table
answers it without a network. Written 2026-08-27 for v5.2.*

---

## The problem the library created

Twenty-two protocols is a good library and a bad menu.

Every version since v2 has fought this. The picker went two levels deep to stop
being a scroll of twenty-two rows, the resume card exists so the daily user
never sees a list at all, and the widget exists so they never even see the app.
All three are workarounds for the same thing: **a person who already knows what
they are about to do should not have to work out which of our names describes
it.**

So the picker now leads with a field:

> **What are you about to work on?**
> `Calculus past paper. Batting. Thesis chapter.`

Type "operational research" and it sets up the problem-sets protocol before you
finish the word. This is fewer decisions than a menu, not more — it *replaces*
the choosing rather than sitting in front of it. Type nothing and the screen is
exactly what it was.

---

## 1. What typing the target actually does — and what it does not

The tempting claim is **affect labelling**: putting a looming task into words
dampens the amygdala response. It is a real effect and it is the wrong
citation. That literature is about naming *emotions* — the effect depends on an
affect word being present — and "Excel Solver optimisation" contains none.
Claiming it anyway would be precisely the species of overreach INV-7 exists to
stop, and INV-7 is the rule with a $2M FTC precedent behind it.

Three mechanisms do apply, and all three are already load-bearing elsewhere in
this app:

**Masicampo & Baumeister — the Zeigarnik effect is discharged by planning, not
by finishing.** An unfinished goal keeps intruding on unrelated work. Their
participants stopped being distracted by it once they had *written down how
they would meet it* — the task was still unfinished, and the intrusions
stopped anyway. Typing the target is the first half of that plan. The hand-off
is the second. This is also why the text is carried through rather than asked
for again three minutes later: re-asking would undo the thing that just worked.

**Locke & Latham — specific beats "do your best".** "Revise" is do-your-best.
"Laplace transforms, past paper 3" is a goal.

**Gollwitzer — the if–then needs a subject.** The hand-off already asks for an
implementation intention. It now has something to attach to, in the person's own
words, pre-filled and editable rather than requested twice.

---

## 2. The matcher, and the four rules it obeys

`assets/data/taxonomy.json` is **419 keywords across 20 routes**, 11 KB. It
follows the same contract as `protocols.json`: content, not code. Adding a
subject is an edit to a JSON file; adding a *mechanism* is still a code change.

**Word boundaries, never substrings.** The whole matcher is one trick: the
input is lowercased, everything that is not a letter or digit becomes a space,
runs collapse, and the result is padded with a space at each end. A keyword is
then searched for as `" calculus "`. That single detail is the difference
between this being useful and it routing *"start studying"* to the racing grid.
Seven traps are in the test file for exactly this — `the art of war`,
`my paperwork`, `i need to press on`, `passport application` — and all of them
must route nowhere.

**Longest match wins**, then weight, then file order. In *"read the problem
set"*, both "reading" and "problem set" are present; the two-word phrase wins,
because the person said more about it and specificity is the only signal
available offline.

**No match means no route.** It returns null and the list is shown. A menu
cannot be wrong. A confident mis-route can, and it spends trust at the exact
moment the app is being relied on — so the router is built to decline. Seven
non-inputs in the test suite must all return null, including plausible-looking
ones like `stuff` and `the thing i have to do`.

**Whatever it picks is visible and one tap from being overruled.** The screen
says *"Set up for Problem sets and maths"* with *from "problem set"* underneath
it, and the full list is still there below the field. A router the person
cannot see is a router they cannot trust, and the first time it guesses wrong
silently is the last time anyone types into it.

A fifth rule, enforced at load rather than by review: **no keyword may be
claimed by two protocols.** That is not a routing decision, it is a coin flip
wearing one, and `IntentRouter.parse` throws on it.

### How it routes real coursework

| Typed | Route | Matched on |
|---|---|---|
| Calculus | Problem sets and maths | `calculus` |
| Operational Research | Problem sets and maths | `operational research` |
| Excel Solver optimization | Problem sets and maths | `excel solver` |
| unified logging for microservices | Deep reading | `unified logging` |
| Turnitin viva proposal | Writing | `proposal` |
| report authenticity system | Writing | `authenticity` |
| anki spanish vocab | Memorising | `spanish` |
| exam tomorrow | Exam morning | `exam` |
| indoor cricket | Cricket — batting | `indoor cricket` |
| MMA solo | Boxing and martial arts | `mma` |
| overwhelmed | The long way in | `overwhelmed` |

The last row is the one worth noticing. **State outranks subject**, because
state is the more urgent fact: somebody who types "overwhelmed" is not asking
for the maths protocol, whatever else is in the sentence.

---

## 3. The keywords are copy

This was not obvious until it was. The screen quotes the matched words back —
*from "aim training"* — so every keyword in the table is a string the app can
be caught displaying next to a protocol name.

Running the INV-7 ban list over the taxonomy found three on the first pass:
`aim training`, `ranked`, `training session`. Each reads as Align endorsing a
training claim rather than repeating a word somebody typed. All three were
reworded (`aim lab`, `kovaaks`, `solo queue`, `gym session`, `skills session`),
and `copy_test` now scans the taxonomy so it cannot come back.

That makes three places the tone rules reach that they did not a week ago:
`strings.dart`, `protocols.json`, and now `taxonomy.json`. The pattern is worth
naming — **a rule that was true when it was written keeps getting narrower as
the architecture moves under it**, and this architecture deliberately moves
content out of Dart.

---

## 4. What it costs, and what it does not

No network. No model. No latency. Nothing typed here leaves the phone, and
nothing is persisted — a target is about *this* hour, and a stale one is worse
than none, so it lives for one protocol and is gone.

The honest limitation: it is a lookup table, so it knows what it was told. It
will not route a subject nobody put in the file, and it will never infer. That
is a real ceiling, and it is the right trade for an app whose entire promise is
that it works on a plane, in a lecture theatre, with no account and no internet
permission in the manifest.

The cheapest future improvement is not a smarter matcher — it is more keywords,
which is a content edit anybody can make.

---

## Sources

- Masicampo, E. J. & Baumeister, R. F. — *Consider it done: plan making can
  eliminate the cognitive effects of unfulfilled goals*, **JPSP** (2011).
  Unfinished goals intrude until a plan is made; the intrusions stop on the
  plan, not on completion.
- Gollwitzer, P. M. — implementation intentions; cue→action if–then structures
  outperform goal intentions.
- Locke, E. & Latham, G. — goal-setting theory; specific and difficult goals
  outperform "do your best".
- Lieberman, M. D. et al. — affect labelling. Cited here for what it is *not*:
  the amygdala effect depends on naming an emotion, which is why this feature
  does not claim it.
- FTC v. Lumos Labs (Lumosity), 2016 — the reason INV-7 has no exceptions,
  including for words the person typed themselves.
