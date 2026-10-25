# The Learning Layer

> **Status (WP9 audit, 2026-10-25): superseded in part.** Kept as the reasoning behind the closing sentence and re-asks. Its first-move suggestions, reaction-time median, staircase and protocol-recency parts were removed (RMV-04, RMV-08, RMV-18). Research figures here are not app copy and are not re-verified (CON-18). See `docs/DOC_AUDIT.md`.

*What the evidence on studying says, what I got wrong on the way, and what
Align does about it. Written 2026-08-22 for v3.0.*

---

## The gap this closes

Through v2.1, Align was a very good answer to *starting*. It did nothing about
the forty-five minutes after the hand-off — which is where almost all of the
learning-science evidence actually lives.

The temptation is to fix that by becoming a study app: a planner, a flashcard
deck, a technique tutorial. That would destroy the product. Everything in
`docs/PRE_MORTEM.md` about focus apps growing a to-do list until the tool
becomes the work applies here with force.

So the whole learning layer had to fit into surfaces Align already has: **the
first-move field, and the moment the block ends.** Nothing else was added.

---

## The four findings that decided the design

### 1. Telling people what works does not change what they do

This is the finding that shaped everything else, and it is the one most study
apps ignore. Carpenter's review examined five kinds of intervention aimed at
getting students to actually use retrieval practice:

| Intervention | Result |
|---|---|
| Informing students of the benefits | **Not sufficient** |
| Letting them directly experience retrieval | **Not sufficient** |
| Reducing the effort and error of doing it | **Promising** |
| Personalised feedback showing their own gain | **Promising** |
| Multifaceted combinations | Some promise |

Students can recognise the better strategy and still avoid it, because
retrieval feels effortful and produces a *weaker* sense of learning than the
easier alternative.

**Design consequence.** Align has no tutorial, no tips screen, no "did you
know". It does exactly the two things that worked:

- **Reduce the effort to one tap.** The first-move field now sits above four
  suggestions, already written, matched to the protocol. Choosing the good
  move costs a tap; typing your own still works.
- **Show the person their own result.** Whatever they retrieve at the end of a
  block comes back at the top of the next session: *Last time you finished
  with: "…"*. That is the only evidence the app ever offers anybody, and it is
  personal rather than general.

### 2. The old placeholder was the worst possible suggestion

Align's first-move field shipped with the placeholder **"Open the book to page
82."** It was written as a nice concrete example of an implementation
intention. It is also, precisely, a cue for **rereading** — the technique
Dunlosky and colleagues rated **low utility**, alongside highlighting and
summarising, while only **practice testing** and **distributed practice**
earned high utility.

Meanwhile Bjork's work on the illusions of learning explains *why* students
choose it anyway:

- **76%** of students reread.
- **72%** of people who demonstrably learned better from spacing still believed
  massing had worked better.
- Confidence based on retrieval fluency is *inversely* related to later recall
  in some tasks — the more sure people were they'd remember, the less often
  they did.
- Only **18%** of students who self-test do it believing it aids learning;
  **70%** use it merely to check themselves.

Ease of processing is mistaken for learning. Rereading feels like progress and
mostly is not.

**Design consequence.** The placeholder is now a retrieval cue, every
suggestion set leads with retrieval or generation, and one dim line appears
under the field when what has been typed looks like rereading:

> *Reading it again feels like more than it is.*

It never blocks, never turns red, and appears at the moment the choice is being
made rather than in an onboarding screen — because, per finding 1, information
on its own does nothing. It works only because the one-tap alternative is
sitting directly above it.

### 3. The retrieval belongs at the **end** of the block, not the start

This is where I was wrong, and it is worth recording.

My starting hypothesis was the **pretesting effect** — guessing before you
study helps, even when the guesses are wrong. It is a real effect, it is
beautifully on-brand for a warm-up app, and I expected to build the whole
feature around it.

A direct comparison says otherwise. In a 285-person study with a seven-day
retention test:

| | Effect on tested material | Transfer to untested material |
|---|---|---|
| **Post-testing** (quiz after reading) | **d = 0.74** | **d = 0.32** |
| **Pre-testing** (quiz before reading) | d = 0.35 | d = −0.01 |

Pre-testing works, but post-testing works roughly twice as well *and* transfers
to material the quiz never covered, which pre-testing did not do at all. The
authors' conclusion is blunt: testing time is better spent after than before.

**Design consequence.** The warm-up stays a warm-up — no quiz was added to it.
The retrieval went where the evidence puts it: the block's closing screen. And
that screen was already the weakest thing in the app.

### 4. Retrieval practice is not domain-general, and maths is the exception

A 2025 meta-analysis of spacing and retrieval for **mathematics** found:

- **Spacing:** g = 0.28 overall (0.43 isolated, 0.24 course-embedded) — small
  to medium and robust.
- **Retrieval/testing:** g = 0.18 with a confidence interval **crossing zero**.
  Not robust for maths.

Interleaving shows the same pattern of domain-dependence — g = 0.42 overall
across 238 effect sizes, but driven by *categorisation* material (paintings
g = 0.67), with **no significant effect for expository text** and blocking
actually beating interleaving for word learning (g = −0.39).

**Design consequence.** The suggestion sets are per-protocol, and the maths set
contains **no retrieval move at all** — it offers generation ("do question one
without looking at the worked example") and spacing ("redo the one you got
stuck on") instead. A test enforces this, because it would be very easy for a
future edit to make every set the same and quietly borrow an effect from a
domain where it was never measured.

The closing question changes too: maths and writing blocks end with *"Which
step did you get stuck on?"* rather than *"What can you say now?"*

---

## What the app does *not* do, and why

| Tempting | Why not |
|---|---|
| A flashcard deck or spaced-repetition scheduler | This is a warm-up. The moment Align holds your material, it is the work rather than the door to it — and the market for SRS is already served far better than we would serve it. |
| A study-technique tutorial or tips screen | Informing students is documented as **not sufficient**. It would be pure cost: a screen to skip, and a lecture from an app that otherwise never lectures. |
| Telling people their study method is wrong | One dim line at the point of decision is the entire budget. More than that is nagging, and nagging is what gets an app deleted. |
| A "learning styles" selector | Not supported. It would also be an extra decision, which is the thing this app removes. |
| Progress charts of what was retrieved | One line from the last block, then gone. A history becomes a score, and a score becomes a streak. |
| Pretesting inside the warm-up | Finding 3. It would be a worse use of the same seconds. |

---

## The two UX faults this release also fixes

Being honest about what shipped broken:

**The picker had become a menu.** v2 put twenty-two protocols in a single
scroll — precisely the thing UX rule 1 exists to prevent. It is now two levels:
the top shows what you were doing, Quick Ready, and the two tracks; a track
opens its own list. Most days a cold open still shows neither, because it
resumes what you used last.

**A running protocol had no exit.** INV-5 promises there is always a working
way out, and the lockout screen honoured it while the three minutes before it
did not. Three minutes with no exit is still a trap, just a short one. There is
now a small, dim *Not now* in the corner of every protocol.

---

## What is measured, and what is never shown

| Held | Shown | Never |
|---|---|---|
| The last retrieval, for seven days | Once, at the top of the next session | As a list, chart, or count |
| When each protocol was last run | Only to promote a spacing suggestion after a two-day gap | As a calendar or a streak |
| Reaction-time median, staircase levels | Reaction time only, against the person's own median | Against anyone else — INV-6 |

Nothing leaves the device. There is still no account, no network call and no
analytics, and the Data-safety form still answers "none" to everything.

---

## Sources

- Carpenter, S. K. — *Encouraging Students to Use Retrieval Practice: a Review
  of Emerging Research from Five Types of Interventions*, **Educational
  Psychology Review** (2023). Informing and experiencing are not sufficient;
  reducing effort and personalised feedback are the two that moved behaviour.
  [Springer](https://link.springer.com/article/10.1007/s10648-023-09811-8)
- Dunlosky, Rawson, Marsh, Nathan & Willingham — *Improving Students' Learning
  With Effective Learning Techniques*, **Psychological Science in the Public
  Interest** (2013). Practice testing and distributed practice rated high
  utility; highlighting, rereading and summarisation rated low.
  [Summary](https://www.psychologicalscience.org/news/releases/which-study-strategies-make-the-grade.html) · [Journal](https://journals.sagepub.com/doi/abs/10.1177/1529100612453266)
- Bjork, Dunlosky & Kornell — *Self-Regulated Learning: Beliefs, Techniques and
  Illusions*, **Annual Review of Psychology** (2013). Fluency illusions, the
  stability bias, and the gap between what students prefer and what works.
  [PDF](https://sanlab.psych.ucla.edu/wp-content/uploads/sites/13/2016/07/RBjork_Dunlosky_Kornell_2012.pdf)
- *Does pre-testing promote better retention than post-testing?* **npj Science
  of Learning** (2019). Post-testing d = 0.74 with transfer d = 0.32;
  pre-testing d = 0.35 with no transfer.
  [Nature](https://www.nature.com/articles/s41539-019-0053-1)
- Murray, Horner & Göbel — *A Meta-analytic Review of the Effectiveness of
  Spacing and Retrieval Practice for Mathematics Learning*, **Educational
  Psychology Review** (2025). Spacing g = 0.28; retrieval g = 0.18 with a CI
  crossing zero.
  [Springer](https://link.springer.com/article/10.1007/s10648-025-10035-1)
- Brunmair & Richter — *Similarity Matters: A Meta-Analysis of Interleaved
  Learning and Its Moderators* (2019). g = 0.42 over 238 effect sizes, with no
  benefit for expository text and a reversal for word learning.
  [PDF](https://www.psychologie.uni-wuerzburg.de/fileadmin/06020400/2019/Brunmair_Richter_in_press__2019_META-ANALYSIS_OF_INTERLEAVED_LEARNING.pdf)
- *Eye-movement markers of mind wandering during reading: a meta-analysis*,
  **Memory & Cognition** (2025). Mind wandering occupies roughly 20–40% of
  reading time — which is what the mid-block re-entry exists for.
  [Springer](https://link.springer.com/article/10.3758/s13421-025-01797-8)

*Cited for mechanism and design rationale. Align makes no therapeutic or
performance claim, and none of these findings are stated to the user as facts
about learning except the single line under the first-move field.*
