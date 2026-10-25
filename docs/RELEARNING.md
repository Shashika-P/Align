# The sentence you already wrote

> **Status (WP9 audit, 2026-10-25): superseded.** The four-level review and its intervals are replaced by the OD-12 ladder (FR-LED-03): a rung rises only after "I remembered it"; an unmarked or skipped item holds its rung. Re-asks now happen in the closing step (FR-CLS-05), not before the block. See `docs/DOC_AUDIT.md`.

*Why Align asks about an old line before you start a new block, why the queue
can never grow, and what the four levels actually change. Written 2026-08-27
for v5.3.*

---

## The thing the app was throwing away

Since v3.0 every block has ended with one question: *one thing you can say now
that you could not an hour ago.* That sentence goes to the Ledger, the widget
and the daily cue — and is then **never asked about again**.

It is the most valuable object in the product and it was being used as
decoration. It is in the person's own words, about their own material, on their
own device, and it is already known to have been retrievable once. There is a
large, boring, extremely well-replicated literature on what to do with such a
thing, and Align was doing none of it.

- **Karpicke & Roediger (2008).** Retrieval is what produces retention; further
  *study* of the same material is close to inert by comparison. Their key
  contrast is the one Align was making: items dropped from further retrieval
  after a single success were the ones that fell apart a week later.
- **Cepeda et al. (2006).** 254 studies, 317 experiments, roughly 14,000
  participants. Spacing beats massing, and the benefit grows with the gap up to
  an optimum. Their 2008 follow-up put that optimum at roughly **10–20% of the
  interval you want to still remember it over** — which is why the gaps here
  expand rather than repeat.
- **Rawson & Dunlosky — successive relearning.** Retrieval to criterion,
  repeated *across* sessions rather than within one. It is the largest applied
  effect in this literature: real courses, real exams, durable gains. It is also
  structurally the one thing an app that sees somebody three times a week is
  positioned to do and almost nothing else is.

---

## Where it appears: one card, in the hand-off

Not a new screen, not a review mode, not a second app inside the app. One card
in the hand-off, between the goal field and the first move:

> **Still there?**
> From 3 days ago. Say it before you look.
>
> *"Krebs cycle nets 2 ATP per glucose, the rest comes from NADH"*
>
> `Yes`  `Not any more`

The placement is the design. By that point the person has named what they are
here for, so the question lands in the right domain. And the answer, if it is
*not any more*, **is the first move** — the field below fills with *"Say back:
…"*. Relearning something you have demonstrably lost is a better use of the
next ten minutes than anything a suggestion list could offer, and nothing else
in the app knows what you have lost.

Both answers are the same size, the same weight and the same colour. A styled
primary and a quiet secondary would be the app telling somebody which answer it
wants; the honest answer is that it wants whichever one is true, and the "gone"
branch produces the better hour.

**Never on the sport track.** Asking a cricketer about the Krebs cycle four
minutes before they walk out to bat is not spaced retrieval, it is the app
failing to read the room.

---

## The rule that matters most: there is no debt

Nothing accumulates. Nothing is ever "overdue". **No screen anywhere counts what
is waiting.** At most one item surfaces per session — the pace sets the cap, and
the app takes the first of that — and everything else silently waits.

This is not a performance concern. It is the documented failure mode of every
spaced-repetition product ever shipped: a backlog of four hundred cards is a
monument to having stopped, and the audience in `docs/PRE_MORTEM.md` is
precisely the audience that quits on seeing one. The moment this feature can
make somebody feel behind, it has become the thing the Ledger was built to
avoid.

An item nobody sees this week is not a failure. It is an item with a longer gap
than we planned, which is the direction the evidence says errs safely anyway.

Two smaller rules follow from the same place:

- **A miss does not punish.** It steps back one level, never to zero, and comes
  back sooner. That is the *relearning* half of successive relearning.
- **Nothing is scored, deleted or counted.** The Ledger entry keeps its original
  text and date through every grading. It is a schedule, not a report card.

---

## The four levels

The choice is the point twice over. It sets a real schedule — a taught course
with an exam at the end wants shorter gaps than a long reading project — and
**offering the choice at all is autonomy support**, which Wulf & Lewthwaite's
OPTIMAL framework finds improves performance and retention on its own, including
when the choice is incidental to the task. Align already leans on that framework
for enhanced expectancies and external focus; this is the third leg.

| | First gap | Growth | Cap | Per session |
|---|---|---|---|---|
| **Never** | — | — | — | 0 |
| **Now and then** | 4 days | ×2.4 | 90 days | 1 |
| **Steady** *(default)* | 2 days | ×2.0 | 60 days | 2 |
| **Often** | 1 day | ×1.7 | 45 days | 3 |

The gaps each level actually produces, in days:

```
Now and then   4 · 9.6 · 23 · 55 · (retired)
Steady         2 · 4 · 8 · 16 · 32 · (retired)
Often          1 · 1.7 · 2.9 · 4.9 · 8.4 · 14 · 24 · 41 · (retired)
```

**On expanding versus equal intervals, honestly:** Karpicke & Roediger (2007)
found equal intervals matching or beating expanding ones in several conditions,
so the defensible position is that *whether* it is spaced matters far more than
the shape of the expansion. These ratios reach a sensible ceiling in a handful
of retrievals. No curve was fitted to anything and the file says so.

Past the cap an item retires permanently. It has been retrieved four or five
times across two or three months; continuing to ask is the app serving itself.

---

## Upgrading without losing anybody's sentences

The Ledger record format changed to carry `successes` and `dueMs`. Anybody
upgrading has up to sixty v1 records on their phone, and two things had to be
true: **none of them may be lost**, and **all sixty must not arrive at once**.

The v1 format was `atMs|minutes|text` with any surplus fields joined back into
the text, so appending numbers is unparseable and inserting them before the text
would silently misread any sentence beginning with digits and a pipe. The new
format leads with a version tag — `v2|atMs|minutes|successes|dueMs|text` —
which cannot be confused with either. A v1 record decodes with `successes = 1`
(writing it down *was* a retrieval, and a successful one) and `dueMs = 0`,
meaning "never scheduled", which schedules it from the day it was written rather
than dumping it on the person the first time they open the new build.

---

## What this does not become

Align is still the door, not the room. The card costs about eight seconds and
one tap, and it either sends somebody into the hour with a better first move or
it does not. If a future release adds a review *screen*, a session count, a
"cards due" badge, or anything that can be finished, it has stopped being a door.

---

## Sources

- Karpicke, J. D. & Roediger, H. L. — *The critical importance of retrieval for
  learning*, **Science** (2008).
- Cepeda, N. J. et al. — *Distributed practice in verbal recall tasks: a review
  and quantitative synthesis*, **Psychological Bulletin** (2006); and
  *Spacing effects in learning: a temporal ridgeline of optimal retention*,
  **Psychological Science** (2008).
- Karpicke, J. D. & Roediger, H. L. — *Expanding retrieval practice promotes
  short-term retention, but equally spaced retrieval enhances long-term
  retention*, **JEP:LMC** (2007). The counterweight, and why the ratios here
  are modest.
- Rawson, K. A. & Dunlosky, J. — successive relearning; retrieval to criterion
  across sessions, and its effect on real course performance.
- Wulf, G. & Lewthwaite, R. — *Optimizing performance through intrinsic
  motivation and attention for learning: the OPTIMAL theory*, **Psychonomic
  Bulletin & Review** (2016). Autonomy support, including incidental choice.
