# What actually helps students

*A high-level evidence review, and what it says Align should become.
Written 2026-09-06, after v6.0.*

> **Status (WP9 audit, 2026-10-25): kept, with corrections.** The roadmap in this
> review pre-dates the SRS (`docs/srs/`), which wins. Corrections applied from the
> research dossier: BC-04, 05, 06, 08, 10, 13. Figures marked *unverified* could
> not be confirmed against a primary source. See `docs/DOC_AUDIT.md`.

---

## The one finding that should change the roadmap

Carpenter's 2023 review (*unverified: the paper could not be located*, BC-13) asked a narrow question with an uncomfortable answer:
what makes students actually *use* retrieval practice when nobody is making
them? Five intervention types have been tried. The verdict:

> **"Informing students about the benefits of retrieval, and even providing
> opportunities to directly experience retrieval, are not sufficient for getting
> students to engage with retrieval when they have the choice."**

Telling them does not work. **Letting them feel it work does not work either.**

Three things do:

1. **Reducing the effort and error cost** of retrieving.
2. **Individualised performance feedback showing concrete learning benefit.**
3. **Multifaceted programmes** — education *plus* planning *plus* sustained
   practice *plus* reflection, over time.

Align does (1) well: one sentence at the end of a block is about as cheap as
retrieval gets. It does (3) partially. **It does (2) not at all — and has
explicitly banned it since v2.0.**

That is the central tension in this product and it is worth stating plainly.

---

## The tension: INV-7 versus the evidence

`INV-7` forbids performance claims. It exists because Lumosity paid a $2M FTC
settlement for exactly that, and it has been the right rule. `INV-6` forbids
comparison to anyone but yourself. Also right.

But the two together have been read, in this codebase, as **"never show the
person anything about how they are doing"** — and Theobald's meta-analysis of
49 SRL training studies (5,786 students; overall g = 0.38 is *unverified*, BC-05) found that **feedback was the moderator
that predicted larger effects** across metacognitive strategies, resource
management and motivation. Carpenter found the same thing from the other
direction.

The resolution is a distinction the invariants never made:

| Banned, correctly | Not banned, and currently missing |
|---|---|
| "Align makes you sharper" | "You could say this on the 12th, and again on the 19th" |
| "Your reaction time improved 14%" | "Three weeks ago you couldn't; last Tuesday you could" |
| Comparison to other users | The person's own retrieval history on their own material |

**A claim about the app is a claim. A record of what the person did is not.**
Align already stores the second thing — every graded review in `ledger.dart`
writes `successes` and `dueMs` — and shows the person none of it.

This is the highest-leverage change available, it costs no new research, and it
is compatible with every invariant once the distinction above is written down.

---

## Scoring the app against the evidence, part by part

### The warm-up — the weakest part, and the one the app is named after

The most relevant direct test is UPWIND, reported in *npj Science of Learning*:
a mobile breathing-exercise intervention for schoolchildren reportedly found
**no main effect on negative affect** (*unverified*: the abstract wording has not
been checked, BC-06). It worked only on the days children were worrying
more than usual.

That is the honest picture of a breathing phase: **near-zero on average,
genuinely useful in the minority of sessions where somebody arrives agitated.**

It does not follow that it should go — it follows that it should be
*proportionate*. Ninety seconds of breathing in front of every session, on a
mechanism that averages nothing, is the app spending its scarcest resource
(patience before the work) on its weakest component.

### The plan — real, but it decays

Implementation intentions remain well supported, and v6 puts one specific
sentence in front of every block. But Bellhäuser et al. titled their finding
*"Self-regulation prompts promote the achievement of learning goals — but only
briefly."* The npj review adds a sharper warning: simple study reminders
"created an over-reliance on the external prompts."

Two design consequences. **Plan for decay** — an intervention that works for
three weeks and then stops is the normal case, not a failure. And **prompt for
the person's own plan rather than supplying one** wherever possible: the PROMPT
study found planning prompts helped *only when students created high-quality
plans themselves*. v6 pre-fills the first move to remove friction; that is
right for night one and wrong for month three, and the app should notice the
difference.

### The closing retrieval — the strongest asset in the product

This is the thing to build around. It is cheap, it is the person's own words,
it is already collected, and it is the input to everything else.

### The spaced review — real, but do not oversell it

v5.3 leaned on Cepeda and Rawson & Dunlosky, and those are sound. But a 2024
set of single-paper meta-analyses across **nine introductory STEM courses** is a
useful corrective: spaced retrieval produced a mean improvement of **2.06%** on
course exams, with the eight-course version **not significant** (1.50%, CI
crossing zero) and heterogeneity around I² = 89%. Two of nine courses showed a
significant benefit.

Agarwal's systematic review of 50 classroom experiments is more positive — 57%
showed medium or large benefits — but "57% showed a benefit" is also "43% did
not."

**Keep the feature. Stop treating it as the load-bearing claim.**

### What is missing entirely: the hour itself

Align is a door. The evidence says most of the value is in the room.

The Study Smart programme at Maastricht taught students *which* strategies work
and why. Students shifted measurably away from highlighting and rereading and
towards interleaving, elaboration and distributed practice, and the belief
change held at 12 weeks. Exam performance is reported as going from 79% to 94% against a stable
85% control — and **the bottom 25% from 60% to 80%**. This is one non-randomized
cohort comparison, bottom 25 students, with remediation (BC-04).

The authors are careful that they cannot fully isolate the mechanism. Take the
direction, not the decimal: **the biggest available gains come from changing
what students do during the hour, and they land hardest on the students doing
worst.** Align currently influences the first ten seconds of that hour and then
locks itself.

---

## What the evidence says *not* to build

**The "strategic resource use" reflection.** Chen et al. (2017) is the famous
one — a self-administered prompt to plan which resources you would use, worth a
third of a letter grade. It is the obvious feature for an app like this.

**A preregistered multisite conceptual replication in 2024 failed to find it.**
Final-exam scores: *d* = 0.03 (CI −0.15 to 0.21; partly unverified, BC-08). Compliant-only: *d* = −0.00.
Pass rates: *d* = 0.15, n.s. The upper confidence bounds sit well below the
original *d* = 0.38–0.47.

Do not build it. This is exactly the trap Align was designed to avoid, and it
would have been easy to walk into on the strength of a headline.

**More warm-up drills.** Eleven drills already serve twenty-two protocols. The
marginal drill adds content to the weakest-evidenced part of the app.

**Anything claiming transfer.** Unchanged since v2.0, and the FTC file is why.

---

## The five things worth doing, ranked

**1. Show the person their own retrieval record.**
Carpenter's most effective lever and Theobald's strongest moderator, and Align
already has the data. Not a chart, not a score, not a streak — the sentence and
the dates it survived. *"You wrote this on the 3rd. You still had it on the
12th, and again on the 26th."* That is a fact about them, not a claim about the
app, and it is the one thing shown to convert knowing into doing.

**2. Reframe from study skills to metacognition.**
Theobald's sharpest split: SRL training built on **metacognitive theory hit
g = 0.63 on achievement; study-skills training hit g = 0.28**. Align is
currently a study-skills tool wearing metacognitive vocabulary. The difference
in practice is a closed loop — *plan → do → look at what happened → adjust* —
and Align has plan and do, a weak look, and no adjust.

**3. Reach one step into the hour.**
Not by blocking apps or timing tasks — by making the *strategy* explicit at the
door. The first-move suggestions already do this implicitly; Study Smart's
result says making the reasoning visible, once, is what shifts behaviour and
belief together. This is the largest untapped gain and it lands hardest on the
students who need it most.

**4. Make the warm-up proportionate.**
The breathing phase should be short by default and expand when the app has
reason to think it is needed — which `ResetSignal` can already detect. UPWIND
says the average effect is nil and the conditional effect is real; the app
should be built that way round.

**5. Design for decay from the start.**
Prompts work briefly. Treat three weeks of effect as the expected outcome, and
make the app's job at week four different from its job at week one — less
pre-filling, more of the person's own plan, fewer supports rather than more.
"Adaptively reduce support as students progress" is the npj recommendation and
it is the opposite of what most apps do.

---

## The uncomfortable one

Every source above that discusses sustained behaviour change lands on the same
caveat: **mobile interventions work better with human support.** Teachers,
parents, peers. A solo app is the hardest version of this problem.

Align cannot add a teacher. What it can do is stop pretending the app is the
intervention: the app is a *cue and a record*, and the intervention is what the
person does with the hour. Everything above follows from taking that seriously
rather than adding another screen.

---

## Sources

- Theobald, M. (2021). *Self-regulated learning training programs enhance
  university students' academic performance, self-regulated learning
  strategies, and motivation: A meta-analysis.* 49 studies, 5,786 participants,
  251 effect sizes. Overall g = 0.38 (unverified, BC-05); achievement g = 0.37; metacognitive
  strategies g = 0.40; attention/concentration 0.61; **metacognitive-theory
  programmes g = 0.63 vs study-skills g = 0.28**; feedback a positive moderator.
- Carpenter, S. K. (2023) — could not be located (BC-13). *Encouraging Students to Use Retrieval Practice: a
  Review of Emerging Research from Five Types of Interventions.* Informing and
  experiencing are insufficient; effort reduction, individualised performance
  feedback and multifaceted programmes work.
- Agarwal, P. K. et al. (2021). *Retrieval Practice Consistently Benefits
  Student Learning: a Systematic Review of Applied Research in Schools and
  Classrooms.* 50 experiments, n = 5,374; 57% showed medium or large benefits.
- *Single-paper meta-analyses of spaced retrieval practice in nine introductory
  STEM courses* (2024). Mean improvement 2.06% (nine courses, significant);
  1.50% n.s. across eight; I² ≈ 89%.
- Verkoeijen, P. et al. (2024). *Assessing the Generality of a Self-Administered
  Strategic-Resource-Use Intervention: A Multisite, Preregistered Conceptual
  Replication of Chen et al. (2017).* d = 0.03 on final exams; failed to
  replicate.
- Biwer, F. et al. (2022). *Study smart — impact of a learning strategy training
  on students' study behavior and academic performance.* Strategy and belief
  change held at 12 weeks; 79% → 94% vs stable 85% control; bottom quartile
  60% → 80% (one non-randomized cohort comparison, bottom 25 students, with
  remediation).
- *Realizing the potential of mobile interventions for education*, npj Science
  of Learning (2024). PROMPT and UPWIND; breathing reportedly showed no main effect (unverified, BC-06);
  just-in-time adaptivity, agency, reducing support over time, human support.
- Bellhäuser, H. et al. (2021). *Self-regulation prompts promote the achievement
  of learning goals — but only briefly.*
