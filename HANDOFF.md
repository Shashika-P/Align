# Align — project handoff

*Everything needed to continue this app in a new chat, with nothing else to
hand. Written 2026-10-19 at version `7.0.0+14`.*

---

## 0. Read this first: where the code is

Two folders on disk contain Align. **They are not the same.**

| Folder | Version | Has `android/` | Has `.git` | Use it? |
|---|---|---|---|---|
| `D:\Personal Projects\Mobile Apps\align` | 7.0.0+14 | **yes** | **yes** | **← this one** |
| `D:\Personal Projects\Align\align` | 7.0.0+14 | no | no | source-only copy |

**Use `D:\Personal Projects\Mobile Apps\align`.** The source in both is
identical, but only that one has the generated Flutter platform folders
(`android/`, `ios/`, …) and the git history, so only that one can run on a
phone without redoing `flutter create .` and `dart run tool/bootstrap.dart`.

`D:\Personal Projects\Align\align` is a clean 120-file source copy made on
2026-10-19. Keep it as a backup or delete it, but do not develop in it — a
second working copy of the same app is how two versions of a file end up both
being "the latest".

### The uncommitted work

`git log` in the live repo ends at **v5.4.1**. Everything after it — v6.0, v6.1
and v7.0 — exists on disk and **has never been committed**: 31 changed paths,
three releases, including three deleted files and six new ones. Commit before
touching anything else.

---

## 1. What Align is

**A study-session companion.** It gets a student from *wanting to study* to
*actually studying* in under a minute, tells them what to do with the hour, and
keeps what they learned so it can be asked about again later.

The sequence, end to end:

```
   START              WARM-UP              PLAN           BLOCK        CLOSE
┌───────────┐    ┌──────────────┐   ┌───────────────┐  ┌─────────┐  ┌─────────┐
│ What are  │    │ 45–85s        │   │ Here is the   │  │ dark    │  │ One     │
│ you       │───►│ guided, timed │──►│ hour:         │─►│ quiet   │─►│ thing   │
│ working   │    │ explained,    │   │ 5/30/10 min   │  │ current │  │ you can │
│ on?       │    │ skippable     │   │ three steps   │  │ step    │  │ say now │
│  ▸ Begin  │    └──────────────┘   │  ▸ Start      │  └─────────┘  └─────────┘
└───────────┘                        └───────────────┘
 1 required         0 required           1 required          0         1 offered
```

**It used to be a warm-up app.** The founding line was *"Align is a door to the
room, not the room itself."* That constraint was retired in v7.0, deliberately,
for two independent reasons: the evidence says the warm-up is the weakest part
of the whole idea, and the first person to actually use it said the warm-up was
confusing, slow and unexplained. Both are recorded below.

### Non-negotiables of the product

- **No account, no internet, no analytics.** There is no `INTERNET` permission
  in the manifest and the Play Data safety form answers "none" to everything.
- **No image assets.** Every visual is a `CustomPainter`; the whole audio pack
  is ten synthesised WAVs at 780 KB.
- **It locks itself, never other apps.** Blocking other apps needs accessibility
  or usage-stats permissions, which carry real privacy weight and a Play
  declaration. Align does not ask and does not pretend.
- **No streaks, ever.** See INV-6/INV-7 and §5.

---

## 2. Current state

- **Version** `7.0.0+14`. Flutter 3.47.2 / Dart 3.13.2 on Windows.
- 62 lib files (12,598 lines), 17 test files, 22 protocols, 419 routing
  keywords, 10 audio cues (780 KB), 12 docs.
- `python3 tool/check_dart.py lib` and `… test`: **0 problems**.

### Compile status — the one real risk

The app compiled cleanly **once**, at v5.4.1: five errors across 20,000 lines
that had never seen a compiler, all mechanical, all fixed. Since then **v6.0,
v6.1 and v7.0 have all been written without a single `flutter analyze`.** That
is three releases of unverified change, including a full rewrite of the flow
layer.

**First action in the new chat:**

```powershell
cd "D:\Personal Projects\Mobile Apps\align"
dart fix --apply
flutter analyze
flutter test
```

Expect real errors. Paste the output rather than grinding through them.

### What is built

| Area | File(s) | State |
|---|---|---|
| Start screen | `ui/start_screen.dart` | one field, one button, pre-filled |
| Offline intent router | `core/intent_router.dart`, `assets/data/taxonomy.json` | 419 keywords, 20 routes |
| Protocol engine | `core/protocol.dart` + `assets/data/protocols.json` | 22 protocols, 11 drills |
| Guided phases | `core/phase_guide.dart`, band in `ui/protocol_runner.dart` | label, countdown, bar, why, skip |
| Session method | `core/session_plan.dart` | 6 methods × 3 steps |
| Block / lockout | `lockout/lockout_service.dart`, `ui/lockout_screen.dart` | timed + open-ended, shows current step |
| Session shape | `core/session_shape.dart` | proximal segments, earned breaks |
| Closing retrieval | `ui/return_view.dart` | one question, skippable |
| Ledger | `core/ledger.dart`, `ui/ledger_screen.dart` | output not attendance, record format v3 |
| Spaced review | `core/review.dart`, `ui/review_view.dart` | 4 paces, no debt possible |
| Personal record | `heldMs` / `heldDays` in `core/ledger.dart` | the span, per entry, never aggregated |
| Film-strip export | `ui/ledger_export.dart` | 360×640, share sheet |
| Daily cue | `core/cue.dart`, `ui/cue_ask.dart` | one silent notification, inexact |
| Home widget | `core/home_shortcut.dart`, `platform/android/` | cold + warm launch paths |
| Why screen | `ui/why_screen.dart` | 161 words, after first block |
| Craft | `core/theme.dart`, `core/motion.dart`, `ui/fx/` | 4 palettes, grain, aurora, vignette |
| Audio + haptics | `core/audio.dart`, `core/haptics.dart`, `tool/make_audio.py` | 10 cues, fully paired |
| Native bootstrap | `tool/bootstrap.dart` | one idempotent command |

### What is deliberately NOT built

1. **Phase 2 mechanic rotation** — for the documented three-week habituation
   curve. Only matters once somebody has used it for three weeks.
2. **A licensed variable font** (~200 KB) — everything is the platform default.

---

## 3. The research base

This is the part worth carrying forward in full. Every number below was checked
against a source, and the negative findings matter as much as the positive ones.

### 3.1 What the evidence says to do

**Self-regulated learning training — Theobald (2021).** 49 studies, 5,786
participants, 251 effect sizes. Overall **g = 0.38**; academic performance
g = 0.37; metacognitive strategies g = 0.40; resource management g = 0.39;
cognitive strategies g = 0.32. Specific strategies ranged 0.23 (rehearsal) to
**0.61 (attention/concentration)**.

> **The sharpest split in the whole literature for this app: training built on
> metacognitive theory hit g = 0.63 on achievement; study-skills training hit
> g = 0.28.**

Moderators that *increased* effects: **feedback**, cooperative learning,
learning protocols (especially for time management), and including at least one
method of metacognitive reflection (b = 0.29, p = .012).

**Getting students to actually use retrieval — Carpenter (2023).** Five
intervention types reviewed. The finding that should drive the roadmap:

> *"Informing students about the benefits of retrieval, and even providing
> opportunities to directly experience retrieval, are **not sufficient** for
> getting students to engage with retrieval when they have the choice."*

What does work: **reducing the effort/error cost of retrieving**,
**individualised performance feedback showing concrete learning benefit**, and
**multifaceted programmes** (education + planning + sustained practice +
reflection). Barriers: effort aversion, misattributed effort (difficulty read as
poor learning), preference for fluency, and poor self-directed choices.

**Retrieval practice in real classrooms — Agarwal et al. (2021).** 50
experiments, n = 5,374: **57% showed medium or large benefits**. Only 6% of
experiments were in non-WEIRD countries.

**Teaching strategy use — Biwer et al. (2022), "Study Smart".** Students
shifted away from highlighting and rereading toward interleaving, elaboration
and distributed practice; the belief change held at **12 weeks**. Exams went
**79% → 94%** against a stable 85% control, and the **bottom quartile moved
60% → 80%**. The authors cannot fully isolate the mechanism — take the
direction, not the decimal.

**Proximal vs distal goals — Bandura & Schunk (1981).** 40 children, identical
material, seven sessions. Proximal (per-session) goals: 5% → **75%** correct,
self-efficacy 85, **90% chose to continue**. Distal: 5% → 45%, 72, ~40%. No
goal: 5% → 42%, 68, ~40%.

**Spacing — Cepeda et al. (2006).** 254 studies, 317 experiments, ~14,000
participants. The 2008 follow-up put the optimal gap at roughly **10–20% of the
interval you want to still remember it over**.

**Retrieval beats restudy — Karpicke & Roediger (2008), Science.**

**Successive relearning — Rawson & Dunlosky.** Retrieval to criterion repeated
*across* sessions. The largest applied effect in this literature.

**Implementation intentions — Gollwitzer.** Cue→action if–then structures;
d ≈ 0.65 on goal attainment. "I'll study hard tonight" is a goal intention and
does almost nothing.

**Plan making discharges the Zeigarnik effect — Masicampo & Baumeister (2011).**
Unfinished goals intrude until a **plan** exists; the intrusions stop on the
plan, not on completion.

**Goal specificity — Locke & Latham.** Specific and difficult beats "do your
best".

**OPTIMAL theory — Wulf & Lewthwaite (2016).** Enhanced expectancies, **autonomy
support** (including incidental choice), external focus of attention.

**Post- beats pre-testing**, d = 0.74 against 0.35, which is why the retrieval
question sits at the *end* of the block.

**Task-set reconfiguration — Rogers & Monsell.** A residual switch cost survives
preparation. **Attention residue — Leroy.** Part of attention stays with the
previous task, worse when it was left unfinished. These two are the entire
justification for a warm-up existing at all.

**Cyclic sighing — Balban (2023).** Two inhales, one long exhale; the fastest
evidence-backed arousal-down manoeuvre.

### 3.2 What the evidence says NOT to do

**Do not build the "strategic resource use" reflection.** Chen et al. (2017)
found a self-administered prompt to plan which resources you'd use was worth
about a third of a letter grade (d = 0.38–0.47). It is the obvious next feature
for an app like this. **A preregistered multisite replication (Verkoeijen et
al., 2024) failed to find it:** final-exam d = **0.03** (CI −0.15 to 0.21),
compliant-only d = −0.00, pass rates d = 0.15 n.s. Upper bounds sit well below
the original.

**Do not oversell spaced review.** Single-paper meta-analyses across **nine
introductory STEM courses (2024)**: mean improvement **2.06%** (significant with
nine courses), **1.50% and not significant** across eight, I² ≈ 88%, and only
**2 of 9** courses individually significant.

**Do not model willpower as a battery.** Ego depletion failed two preregistered
multi-lab replications: Hagger et al. 2016 (23 labs, 2,141 people, **d = 0.04**)
and Vohs et al. 2021 (36 labs, 3,531, **d = 0.06**). The glucose account was
rejected. No "save your willpower", no depletion meter, no glucose advice.

**Do not chop study blocks into five-minute breaks.** Micro-break
meta-analysis (Albulescu et al. 2022; 22 samples, 2,335 people): vigor d = .36
and fatigue d = .35 are real, but **performance on cognitive tasks came out at
d = −0.09**. Break length predicted the effect (b = .07) — a break worth taking
is not ninety seconds. Counterweight: Biwer et al. (2023, BJEP) found systematic
breaks beat self-chosen ones, which is why Align *schedules* its marks.

**Do not make performance claims.** **Lumosity paid a $2M FTC settlement** for
advertising that brain games improve performance "in school, at work, and in
athletics". The FTC's line: *Lumosity simply did not have the science to back up
its ads.* This is why INV-7 exists and why it is a moat rather than a
constraint — every competitor in the category is one marketing hire from a
consent order.

**N-back was rejected in favour of Corsi block-tapping** at the start of the
project, and the spatial task was removed from the study track entirely in v7.

### 3.3 Why the warm-up was demoted

The closest direct test of a mobile breathing intervention is **UPWIND**,
reported in *npj Science of Learning* (2024): **no main effect on negative
affect.** It helped only on days children were worrying more than usual.

That is the honest picture: **near-zero on average, genuinely useful in the
minority of sessions where somebody arrives agitated.** Ninety seconds of
breathing in front of every session spends the app's scarcest resource —
patience before the work — on its weakest component.

### 3.4 Why guidance and progress are not decoration

The user's verdict on v6 was: *"like a puzzle, no user guidance, takes way too
much time, and I am dumbfounded waiting there."* Three of those four complaints
are one failure, and it has a name.

**Maister, *The Psychology of Waiting Lines* (1985)** — four laws:

1. Occupied time feels shorter than unoccupied time.
2. **Uncertain waits feel longer than known, finite waits.**
3. **Unexplained waits feel longer than explained waits.**
4. Anxious waits feel longer.

**Nielsen's response-time thresholds** (from Miller 1968): past **10 seconds**,
attention is lost without a percent-done bar *and* a time estimate. Align's
phases ran 20–100 seconds with neither, and never said why.

**Myers (1985), CHI:** 86% of 48 students preferred a percent-done bar even
though it shortened nothing. They were not asking for speed, they were asking to
know. **Harrison et al. (CMU):** decelerating, backward-moving ribbing was
perceived as 11% faster at identical real duration; users react worst to stalls.

### 3.5 Mobile interventions, honestly

From *Realizing the potential of mobile interventions for education*, npj
Science of Learning (2024):

- **PROMPT:** children studied more on prompt days — but planning prompts only
  worked when students produced **high-quality plans themselves**.
- **Simple reminders created over-reliance on the external prompt.**
- Design principles: just-in-time adaptivity, context-dependence, **promote
  agency**, **adaptively reduce support as students progress**, and integrate
  human support.
- **Bellhäuser et al. (2021):** *"Self-regulation prompts promote the
  achievement of learning goals — but only briefly."*

> **Every source on sustained behaviour change lands on the same caveat: mobile
> interventions work better with human support.** A solo app is the hardest
> version of this problem. Align cannot add a teacher; what it can do is stop
> pretending the app is the intervention. The app is a cue and a record. The
> intervention is what the person does with the hour.

---

## 4. The five ranked recommendations (two done, three open)

From the evidence review, in order of leverage:

1. ~~**Show the person their own retrieval record.**~~ **Built in v6.1.**
   Carpenter's most effective lever and Theobald's strongest moderator.
2. **Reframe from study skills to metacognition.** *Still open and still the
   biggest one.* g = 0.63 vs g = 0.28. In practice it means closing the loop:
   **plan → do → look at what happened → adjust.** Align now has plan, do, and a
   real look. **It has no adjust.** Nothing the app learns about this person
   changes what it offers them next.
3. ~~**Reach one step into the hour.**~~ **Built in v7.0** as the session
   method. Could go further: the method is currently fixed per subject type and
   never adapts.
4. **Make the warm-up proportionate.** Partly done — v7 cut study warm-ups from
   180s to 45–85s. Not done: expanding when `ResetSignal` has reason to think
   it is needed, which is the context-dependence UPWIND actually found.
5. **Design for decay.** Not started. Prompts work for about three weeks. Week
   four's job should differ from week one's: **less pre-filling, more of the
   person's own plan, fewer supports rather than more.** The npj recommendation,
   and the opposite of what most apps do.

---

## 5. The invariants

These are enforced by tests, not by memory. `test/copy_test.dart` scans
`strings.dart`, `protocols.json` **and** `taxonomy.json`.

| | Rule |
|---|---|
| **INV-1** | A protocol runs its declared length. *Relaxed in v7:* phases are now individually skippable, because an unexplained unskippable wait was the single biggest usability failure. The protocol still cannot be paused. |
| **INV-2** | The difficulty ladder is bounded by demonstrated success; the ceiling latches below a level missed twice. |
| **INV-3** | Peak–end: the closing trial of a drill is always easier than its peak. |
| **INV-4** | No judging copy. Nothing red. **No exclamation marks anywhere.** Banned words include *fail, wrong, missed, lost, score, streak, points, rank, must, lazy, procrastinat-*. |
| **INV-5** | There is always a working exit, on every screen. |
| **INV-6** | No global comparison. No norm, percentile or leaderboard. A number is only ever the person's own. |
| **INV-7** | **No performance claim.** *Train, improve your, sharper, boost, reflexes, enhance your* are banned outright. |

Plus four product rules of equal weight:

- **No streaks, ever.** A streak accumulates *attendance*; the Ledger
  accumulates *output*. If a future release adds a graph to the Ledger, it has
  become the thing it was built to avoid.
- **Two required interactions** — one before the work, one after.
  `test/flow_test.dart` fails the build on a third.
- **A claim about the app is a claim; a record of what the person did is not.**
  This is what lets the personal record coexist with INV-7. "Align makes you
  sharper" is banned; "you wrote that 19 days ago and it is still there" is
  their own record.
- **No aggregate over the record.** No total, no average, no longest. A test
  asserts those identifiers do not exist, because an aggregate is a number to
  optimise and a number to optimise is a number to fall behind on.

---

## 6. Architecture

**Flutter, no backend.** `shared_preferences` behind a `KeyValueStore`
abstraction so every persistence path is testable with `MemoryStore`. An
injectable `Clock` (`SystemClock` / `FakeClock`) so all timing is deterministic
in tests.

**Protocols are data.** `assets/data/protocols.json` holds 22 protocols composed
from 11 drill mechanics; `ProtocolRepository.validate()` enforces invariants at
load and throws rather than degrading. **Adding a subject or sport is a content
edit; adding a mechanic is a code change.** This paid for itself in v7 — cutting
the study warm-up from 180s to 60s was a JSON edit.

**Key modules**

```
lib/core/
  protocol.dart       22 protocols, 11 drills, load-time validation
  intent_router.dart  419 keywords → protocol, word-boundary, declines to guess
  session_plan.dart   the method for the hour (6 × 3 steps)
  session_shape.dart  proximal segments; breaks only above 50 min
  phase_guide.dart    one label + one reason per drill
  ledger.dart         output history, record format v3, held spans
  review.dart         4 spaced-retrieval paces, debt impossible
  staircase.dart      1-up/2-down adaptive, converges ~70.7%
  haptics.dart        the full sound+haptic map, including the latch
  theme.dart motion.dart strings.dart settings.dart recents.dart cue.dart
lib/ui/               start, plan, library, review, protocol_runner,
                      lockout, return, ledger, why, settings, fx/
tool/
  check_dart.py       structural check: brackets, duplicate args,
                      missing dart: imports, withOpacity, Paint-after-shader
  bootstrap.dart      wires the whole native Android side, idempotent
  make_audio.py       generates the 10-cue pack from scratch
```

**Verification method, because there is no Dart toolchain in the authoring
environment.** `tool/check_dart.py`, plus Python mirrors of every engine run
against the same assertions as the Dart tests before shipping. It has caught
ten real defects and **it cannot catch a type error.**

---

## 7. Sound and haptics

Every state change is announced in two channels. This is load-bearing, not
decoration: the warm-up requires no taps, and with nothing asked of the person,
silence plus stillness reads as a frozen app.

| Moment | Sound | Haptic |
|---|---|---|
| Begin pressed | `enter` | medium |
| Top of the inhale | `breath_in` | selection |
| Bottom of the exhale | `breath_out` | selection |
| Second inhale of a sigh | `sigh_top` | light |
| Phase change | `settle` | medium |
| Activation cell | `cell` | selection |
| A trial lands | `tick` | light |
| Plan committed | `commit` | heavy |
| **The door closing** | `close` | **medium ×2, 90 ms apart — the latch** |
| Segment mark, mid-block | *silent* | tick |
| Block ends | `enter` | medium |
| Retrieval saved | `commit` | light |

Two rules: **Align mixes and never takes audio focus** (half the people opening
a study app are already playing something), and **the mid-block mark is
silent** — it is the only cue that arrives while the person is working, and a
sound there is an interruption rather than a mark.

---

## 8. Build and test

```powershell
cd "D:\Personal Projects\Mobile Apps\align"

# already done in this repo — only needed on a fresh clone:
#   flutter create . --org com.align --project-name align
#   dart run tool/bootstrap.dart        # idempotent; takes --dry-run

flutter pub get
dart fix --apply          # clears prefer_const_constructors + trailing commas
flutter analyze
flutter test
flutter run               # needs Android Studio for the SDK + licences
```

The package is **`com.align.align`** (`--org com.align` + `--project-name align`
concatenate). `bootstrap.dart` reads it from Gradle rather than assuming.

**Known rough edges to check on a real device:** the gyroscope axis sign in
`ui/drills/pursuit_view.dart` (if the ball runs away from your turn, it is one
minus sign), the occlusion timing band (`timingBandMs = 120`, a number chosen on
paper), and text overflow at 1.3× font scale, which the app promises to honour
and which has never been rendered.

**Dependency note:** `share_plus` is pinned at `^10.1.2` and the code uses
`Share.shareXFiles`, which is correct for 10.x. Versions 11+ use
`SharePlus.instance.share(ShareParams(…))`. Upgrade as its own change, not
bundled into other work.

---

## 9. What actually matters next

In order. The first three are not code.

1. **Compile it.** Three releases of unverified change. One afternoon.
2. **Live with it for two weeks on real coursework.** Nothing below matters
   until the app has been used at 11pm by somebody who did not want to study.
   The v7 redesign exists because that happened once and produced four specific
   complaints.
3. **The 20-person diary study** (`docs/PRE_MORTEM.md`). One question now gates
   three features: **does anyone actually type into the closing retrieval, or
   does everyone tap "nothing comes to mind"?** If the latter, the Ledger stays
   thin, the spaced review has nothing to schedule, and the personal record has
   nothing to show. **This is the single most valuable unknown in the product.**
4. **Twelve testers, fourteen continuous days** — the Play production gate. Not
   skippable; the fourteen days are consecutive and the clock does not start
   until you have twelve.
5. **Then** recommendation #2 from §4: close the loop. Give the app an *adjust*.

### The commercial frame, briefly

Forest is the benchmark at 10M+ Play downloads, and its growth credits
gamification, one very simple core feature, optional rewarded ads *after* the
session, and community. Align has three of those four and deliberately refuses
the first. Its plausible compounding channel is the two things people
screenshot: the Ledger export and the "why that worked" screen.

Nobody searches "study warm up". They search **study timer, focus timer,
pomodoro** — lead the store listing with the block, and let the warm-up be how
it starts rather than what it is.

---

## 10. Repository documents

Read in this order if you want the reasoning rather than the summary:

| File | What it argues |
|---|---|
| `docs/EVIDENCE_REVIEW.md` | **Start here.** What helps students, scored against what the app does |
| `docs/FLOW_V6.md` | The 34-decision audit and the two-interaction rule |
| `docs/RELEARNING.md` | Spaced retrieval of the person's own sentences; why no debt |
| `docs/SESSION_SHAPE.md` | Proximal goals; why this is not a Pomodoro |
| `docs/INTENT_ROUTER.md` | The offline router; why it declines to guess |
| `docs/GAME_LAYER.md` | What Align takes from games and what it refuses; the $2M reason |
| `docs/LEARNING_LAYER.md` | Retrieval, spacing, interleaving and their domain limits |
| `docs/UNTIL_ITS_DONE.md` | Open-ended blocks; done vs abandoned |
| `docs/PRE_MORTEM.md` | How this fails, and the diary study |
| `docs/FIRST_BUILD.md` | The build walkthrough |
| `docs/TRACKS_DESIGN.md` | The sport track |
| `platform/README.md` | What `bootstrap.dart` implements, and the pre-ship checklist |
| `CHANGELOG.md` | Every release with its reasoning |

---

## 11. Five hard-won lessons

Worth carrying into any app, not just this one.

1. **A rule that was true when written keeps getting narrower as the
   architecture moves under it.** The tone rules covered `strings.dart` and
   nothing else while the architecture deliberately moved content into JSON.
   Extending them to `protocols.json` found a violation in 88 strings;
   extending to `taxonomy.json` found three in 419.
2. **Count before you redesign.** "The UX is confusing" is an opinion; "34
   interactive elements before one minute of study" is a number, and it told me
   exactly what to cut.
3. **An optional parameter that exactly one call site is supposed to supply is
   a parameter that will one day not be supplied.** Clearing the Ledger and
   switching off the daily cue were unreachable for three releases. Nothing
   broke. No test went red.
4. **Check the famous result before you build on it.** The strategic-resource-use
   intervention would have been the obvious next feature and it does not
   replicate.
5. **Ship the explanation after the experience, not before.** Every app in this
   category opens with a neuroscience carousel in front of somebody who has felt
   nothing yet. Told there, a mechanism is a claim; told after an hour that
   already happened, it is an account of something the person recognises.
