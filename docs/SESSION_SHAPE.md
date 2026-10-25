# The Shape of a Block

> **Status (WP9 audit, 2026-10-25): superseded in part.** Breaks and break cards are removed (RMV-15, FR-BLK-06); pause covers rest. Proximal segment marks are a Could item (FR-BLK-07) and are not built. The micro-break figures quoted here are the dossier's and are not app copy. See `docs/DOC_AUDIT.md`.

*Why Align divides a study block the way it does, and why it is not a Pomodoro.
Written 2026-08-27 for v5.0.*

---

## The brief

> *Guide them how to break sessions using timings and goals rather than blind
> focus.*

Right instinct. The obvious implementation — chop the block into 25/5
Pomodoros — turns out to be half-supported and half-contradicted by the
evidence. What follows is the half that survived.

---

## 1. A 45-minute goal is a distal goal, and distal goals lose

Bandura & Schunk gave 40 children with serious arithmetic deficits seven
self-directed sessions on the same material. The only thing that differed was
how the goal was framed.

| Condition | Arithmetic, % correct | Self-efficacy (0–100) | Chose to keep going |
|---|---|---|---|
| **Proximal** — about six pages *per session* | 5% → **75%** | → **85** | **90%** |
| **Distal** — all 42 pages by session seven | 5% → 45% | → 72 | ~40% |
| **No goal** — work productively | 5% → 42% | → 68 | ~40% |

Same total work. Same material. Same time. The difference is entirely in
whether the target was near or far.

**Align was shipping the losing arm of that experiment.** The hand-off asked
*"One thing. For the next 45 minutes."* — one goal, at the far end of the block.

### What changed

The hand-off now asks about **the first segment**, not the block:

> **One thing.**
> For the next 15 minutes.
> *45 minutes in all, in 3 parts.*

One substitution, no new field, no extra screen. And during the block, each
segment boundary produces **one silent haptic pulse** — no sound, no screen,
nothing to read. A proximal mark should cost nothing to receive while you are
in the middle of working.

`SessionShape` never produces more than four parts. Sub-goals nobody can hold
in their head are not sub-goals.

---

## 2. Short breaks help how you feel — not, on this kind of work, how you perform

This is the finding that stopped Align becoming a Pomodoro app.

The micro-break meta-analysis covers 22 samples and 2,335 people, with breaks
from 8 seconds to 10 minutes:

| Outcome | Effect |
|---|---|
| **Vigor** | d = .36, significant |
| **Fatigue** | d = .35, significant |
| **Performance (overall)** | d = .16, **not significant** |
| Performance, clerical tasks | d = .56 |
| Performance, creative tasks | d = .38 |
| **Performance, cognitive tasks** | **d = −0.09** |

And break length predicted the performance effect (b = .07, p = .006): *the
longer the break, the greater the boost.* The authors note that recovering from
highly depleting tasks "may need more than 10-minute breaks."

Read the cognitive-task row again. Chopping a study block into five-minute
breaks is not supported for the thing Align's users are actually doing. It also
hands somebody their phone every twenty-five minutes, which is the one outcome
this entire app exists to avoid.

### What changed

- **Nothing under fifty minutes gets a break at all.** It gets segment marks
  instead: proximal goals with no interruption.
- **Fifty minutes and above get a real break** — six to twelve minutes, sized
  to the block — and it is **offered, not imposed**. There is a *Keep going
  instead* on the card.
- Breaks never open or close a block.

| Block | Shape |
|---|---|
| 25 min | 12 + 12 |
| **45 min** | **15 + 15 + 15** |
| 50 min | 22 + *break 6* + 22 |
| 90 min | 25 + *break 8* + 25 + *break 8* + 25 |

---

## 3. Willpower is not a battery, and Align must not pretend it is

Almost every piece of popular study advice rests on ego depletion: self-control
draws on a finite resource, that resource runs on glucose, and you should
ration it.

It does not survive testing.

| Replication | Labs | People | Result |
|---|---|---|---|
| Hagger et al., 2016 | 23 | 2,141 | **d = 0.04**, CI −0.07 to +0.15 |
| Vohs et al., 2021 | 36 | 3,531 | **d = 0.06**, not significant |

Both pre-registered, both multi-lab, both favouring the null. The glucose
account was rejected outright — mental tasks consume a negligible amount
against baseline brain metabolism, and the restoration findings did not
replicate. What remains is a small attention-control effect (d ≈ 0.20) and the
entirely real *subjective* experience of feeling tired.

**Design consequence.** Align does not work by conserving a resource, and must
never say it does. No "save your willpower for the hard part", no depletion
meter, no glucose advice. It works by cutting switch cost and setting a plan —
which is what it has always said, and now there is a reason to keep saying only
that.

It also means the breaks above are not "recharging". They are for vigor and
fatigue, which is what the evidence actually shows they move.

---

## What this looks like in the app

1. The hand-off asks for the first segment.
2. A silent pulse at each boundary. No screen, no sound.
3. The block screen carries one extra line — *2 of 3* — for anyone who looks.
4. On blocks of fifty minutes or more, a break card appears at the break, with
   an equal-weight way to skip it.
5. Nothing anywhere claims a resource is being restored.

---

## Sources

- Bandura, A. & Schunk, D. H. — *Cultivating competence, self-efficacy and
  intrinsic interest through proximal self-motivation*, **JPSP** (1981).
  Proximal 75% vs distal 45% vs no-goal 42% on performance; self-efficacy and
  voluntary interest split the same way.
  [PDF](https://uploads-ssl.webflow.com/59faaf5b01b9500001e95457/5bc552d85141987915dab842_Bandura%20&%20Schunk,%201981.pdf)
- Albulescu, P. et al. — *"Give me a break!" A systematic review and
  meta-analysis on the efficacy of micro-breaks*, **PLOS ONE** (2022). 22
  samples, 2,335 participants; vigor d = .36, fatigue d = .35, performance
  d = .16 n.s., cognitive tasks d = −0.09; break length b = .07.
  [PLOS ONE](https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0272460) · [PubMed](https://pubmed.ncbi.nlm.nih.gov/36044424/)
- Hagger, M. et al. (2016) and Vohs, K. et al. (2021) — pre-registered
  multi-lab replications of ego depletion, d = 0.04 and d = 0.06.
  [Summary of the replication record](https://atticusli.com/replication-crisis/ego-depletion/) · [Replicability Index](https://replicationindex.com/2016/04/18/rr1egodepletion/)
- Biwer, F. et al. — *Understanding effort regulation: comparing 'Pomodoro'
  breaks and self-regulated breaks*, **BJEP** (2023). The counterweight:
  systematic breaks beat self-chosen ones on concentration and fatigue, which
  is why Align schedules its marks rather than leaving them to the person.
  [Wiley](https://bpspsychub.onlinelibrary.wiley.com/doi/10.1111/bjep.12593)
- Locke, E. & Latham, G. — goal-setting theory; specific and difficult goals
  outperform "do your best".
  [Retrospective PDF](https://med.stanford.edu/content/dam/sm/s-spire/documents/PD.locke-and-latham-retrospective_Paper.pdf)
