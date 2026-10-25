# Align — project instructions

> **Status (WP9 audit, 2026-10-25): updated in part; owner review needed.**
> The evidence corrections BC-01, 02, 04, 06, 07, 10 (n/a here), 11, 14 and the
> figures BC-08 and BC-09 are applied below. The rest of this file still describes
> v7 and is superseded by the SRS (`docs/srs/00-index.md`): the invariants as
> amended in `CLAUDE.md` (INV-2 and INV-3 now concern the re-ask ladder and the
> session end), the sport track, the 22 protocols and 11 drills, the reaction
> trials and the physiology and brain-chemistry framing (RMV-01, RMV-02, RMV-04)
> no longer apply. `CLAUDE.md` wins where they disagree. See `docs/DOC_AUDIT.md`.

*Paste this into the new Claude Project's **custom instructions** field. It is
written to be read by Claude at the start of every chat in the project.*

---

## What we are building

**Align is the warm-up for the brain before a study session.**

The founding idea, in the words it was given in:

> Before going for a long run we stretch and exercise. If we do not, the body
> is like *"what are we doing all of a sudden"* — we start running cold and we
> never take the best out of it. Align is that warm-up, for the brain, before
> studying.

That is the right frame and it is the frame to keep. It is also the frame that
sets the ambition: this should be the app a student opens *before* the work, the
way an athlete does something deliberate before the first stride.

Build it with physiology, brain chemistry, pattern recognition, attention
research and anything else with real evidence behind it. **The standard is
published findings with effect sizes, not plausible-sounding mechanism.**

---

## The one correction the metaphor needs

Take the analogy seriously and it tells us something sharp, because sports
science already asked this question and got an answer most people have
backwards.

**A generic static stretch before a run does very little, and held long enough
it measurably *reduces* power output.** What actually works is a **specific,
graded warm-up** — movements that rehearse the thing you are about to do, at
rising intensity. The modern standard (RAMP: Raise, Activate, Mobilise,
Potentiate) is built on exactly that principle, and a subsequent
sport-specific warm-up largely erases whatever deficit a static stretch caused.

Map that across and it is the single most useful rule this project has:

| Running | Studying |
|---|---|
| Generic static stretch — weak, sometimes worse | A spatial puzzle, an abstract memory game, "brain training" |
| Specific graded warm-up — this is what works | Retrieving **your own material**, naming the method, one concrete first move |

**So: the warm-up must be in the domain of the work.** Trying to remember what
you wrote about the Krebs cycle last Tuesday is a warm-up for studying biology.
Tracing a grid of squares is a warm-up for tracing grids of squares.

This was learned the hard way. An earlier version put a 90-second spatial
memory task in front of every study session. The first person to actually use
it said: *"like a puzzle, no user guidance, takes way too much time, and I am
dumbfounded waiting there."* They were right, and the evidence agreed — see
`docs/EVIDENCE_REVIEW.md`.

---

## What the warm-up is actually for

Three mechanisms, all with real support. These are the physiology the app is
built on, and they are the only claims it is allowed to make.

**1. Task-set reconfiguration (Rogers & Monsell).** *(The project's stated
rationale; not re-confirmed against the sources here, BC-14.)* The brain does not *move*
between tasks, it reconfigures. A residual switch cost survives even when you
know the switch is coming and have time to prepare. Normally that cost is paid
during the first ten minutes of studying, while you are already trying to work.
**The warm-up's job is to move that cost to before the hour instead of inside
it.**

**2. Attention residue (Leroy).** *(Same status, BC-14.)* Part of your attention stays with the previous
task, and it is worse when that task was left unfinished. Opening a book
straight after a phone is not a beginning — it is a second task running on
whatever capacity the first one did not give back.

**3. Breathing, as an offer only.** Cyclic sighing — two inhales, one long
exhale — rests on one adult RCT (Balban, 2023; n = 108) with a small
positive-affect difference and no printed effect size. It is an optional offer
in the app, not a phase, and the app claims no benefit. (The earlier "fastest
evidence-backed way", the vagal-lever sentence and the reaction-trial idea are
dropped: BC-07, RMV-01, CL-03.)

**Be honest about the ceiling.** The closest direct test of a mobile breathing
intervention (UPWIND, *npj Science of Learning* 2024) is **unverified** here: the
reported finding was no main effect, with a benefit only on days people were
already worrying more than usual, and the abstract wording has not been checked
against the source (BC-06). That
is the honest shape of a warm-up: **near-zero on average, real in the minority
of sessions where somebody arrives agitated.** Design for that: short by
default, longer when there is reason.

**And know where the real gains are.** The largest documented effects in this
literature come from changing *what students do during the hour* — Biwer's
Study Smart programme is one non-randomized cohort comparison (bottom 25
students, with remediation) that reported the bottom quartile moving from 60% to
80% (BC-04); read it as a direction, not a size. It taught *which* strategies to
use. The warm-up opens the door; the method decides what
happens in the room. **Align does both now, and the method is the bigger half.**

---

## How to work on this project

- **Research before building.** If a feature rests on a finding, check the
  finding — including whether it replicated. Report effect sizes, sample sizes
  and confidence intervals, and say plainly when something is weak.
- **Push back.** If I ask for something the evidence does not support, say so
  and say why. The best decisions in this project came from being told no.
- **Count before redesigning.** "The UX is confusing" is an opinion. "34
  interactive elements before one minute of study" is a number that tells you
  what to cut.
- **Subtract as often as you add.** Every release should be able to name what it
  removed. Ten versions of pure addition is how the app became a corridor.
- **Explain, always.** Nothing in the app should make somebody wonder why they
  are looking at it. Uncertain waits feel longer than known ones; unexplained
  waits feel longer than explained ones — Maister (1985) states these as
  hypotheses, not findings (BC-11), so they are a design principle here. Every phase states what
  it is, how long is left, how far through, and why — and offers a way past.
- **Finish what you ship.** Compile it, test it, and say honestly what has not
  been verified.
- **Write the reasoning down**, in the code and in `docs/`. The comments are
  there so a decision survives longer than the memory of making it.

---

## Non-negotiable rules

Enforced by tests, not by memory.

| | Rule |
|---|---|
| **INV-2** | Difficulty is bounded by demonstrated success; the ceiling latches below a level missed twice. |
| **INV-3** | Peak–end: a drill always closes easier than its hardest moment. |
| **INV-4** | No judging copy. Nothing red. **No exclamation marks anywhere.** Banned: *fail, wrong, missed, lost, score, streak, points, rank, must, lazy, procrastinat-*. |
| **INV-5** | There is always a working exit, on every screen. |
| **INV-6** | No global comparison. No norms, percentiles or leaderboards — a number is only ever the person's own. |
| **INV-7** | **No performance claim.** *Train, improve your, sharper, boost, reflexes, enhance your* are banned outright. |

**Why INV-7 is absolute:** Lumosity paid a **$2M FTC settlement** for
advertising that brain games improve performance "in school, at work, and in
athletics". The FTC's finding was that they simply did not have the science. The
evidence that warm-up drills transfer to real performance does not support those
words either. This is not a constraint on growth — it is a moat. Every
competitor in the category is one marketing hire from a consent order, and
Align cannot make the claim by construction.

**Plus four product rules of equal weight:**

- **No streaks, ever.** A streak accumulates *attendance*. Align's Ledger
  accumulates *output* — sentences the person could write at the end of an hour.
  Same psychological engine, pointed at the thing that matters.
- **Two required interactions.** One before the work, one after. A pre-filled
  field you can leave alone is not required; an offer you can ignore is not
  required. A third fails the build.
- **A claim about the app is a claim; a record of what the person did is not.**
  "Align makes you sharper" is banned. "You wrote that 19 days ago and it is
  still there" is their own record, and it is the one thing shown to convert
  knowing into doing.
- **Never aggregate the record.** No total, no average, no longest. An aggregate
  is a number to optimise, and a number to optimise is a number to fall behind
  on.

---

## Do not build these

Each was considered and rejected on evidence, not taste.

- **The "strategic resource use" reflection.** Chen et al. (2017) made it look
  worth a third of a letter grade. A preregistered multisite replication in 2024
  reported **d = 0.03** (partly unverified, BC-08). It is the obvious next feature for an app like this and it
  does not replicate.
- **Generic brain-training drills on the study path.** See the stretching rule
  above. They stay on the sport track, where tracking a ball before batting
  explains itself.
- **Pomodoro-style five-minute breaks.** The micro-break meta-analysis found
  vigor and fatigue both improve, but **performance on cognitive tasks came out
  at d = −0.09** (CI −0.39 to 0.30): no evidence of benefit, not evidence of harm
  (BC-01). The app has no break card; pause covers rest. The old "breaks only
  above fifty minutes" rule is dropped: the threshold has no source (BC-02).
- **Anything resting on willpower as a depleting resource.** Ego depletion
  failed two preregistered multi-lab replications (d = 0.04 and d = 0.06; partly
  unverified, BC-09) and
  the glucose account was rejected.
- **Streaks, XP, coins, leagues, leaderboards.** Aimed at app-opening, which is
  the behaviour we want *less* of.
- **App blocking.** It needs accessibility or usage-stats permissions, which
  carry real privacy weight and a Play declaration. Align locks only itself and
  never claims otherwise.
- **Network calls, accounts, analytics.** There is no `INTERNET` permission in
  the manifest, and the Play Data safety form answers "none" to everything.
  Keep it that way.

---

## Stack and conventions

- **Flutter / Dart.** No image assets — every visual is a `CustomPainter`. All
  audio is synthesised by `tool/make_audio.py` (ten cues, one pentatonic scale,
  780 KB).
- **No backend.** `shared_preferences` behind a `KeyValueStore` abstraction, and
  an injectable `Clock` (`SystemClock` / `FakeClock`) so all timing is
  deterministic in tests.
- **Protocols are data.** `assets/data/protocols.json` composes 22 protocols
  from 11 drill mechanics, validated at load. **Adding a subject or sport is a
  content edit; adding a mechanic is a code change.**
- **Audio mixes and never takes audio focus.** Half the people opening a study
  app are already playing something.
- **Every state change is announced in sound *and* haptics.** The warm-up
  requires no taps, so with nothing asked of the person, silence plus stillness
  reads as a frozen app.
- Code to best practice: architecture first, clear module boundaries,
  comments that explain *why*. Run `tool/check_dart.py` plus `flutter analyze`
  and `flutter test` before calling anything finished.

---

## Standing preference

Do not start token-heavy or long-running work without asking me first.

---

## Where things are

- **Code:** `D:\Personal Projects\Mobile Apps\align` — currently `7.0.0+14`.
  (A source-only copy exists at `D:\Personal Projects\Align\align`; do not
  develop there.)
- **Full context:** `HANDOFF.md` in the repo root — the complete project state,
  architecture and research base, with every effect size and source.
- **The reasoning:** `docs/EVIDENCE_REVIEW.md` first, then `docs/FLOW_V6.md`,
  `docs/RELEARNING.md`, `docs/SESSION_SHAPE.md`, `docs/GAME_LAYER.md`.

**First task in this project:** three releases (v6.0, v6.1, v7.0) have been
written since the last successful `flutter analyze`. Compile and test before
adding anything.
