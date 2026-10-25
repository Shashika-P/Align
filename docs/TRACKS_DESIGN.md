# Align — Two Tracks: Study and Sport

> **Status (WP9 audit, 2026-10-25): archive.** The sport track is out of v1 (OD-03, CL-01) and preserved in the git tag `sport-track-v7`. Kept as an archive; nothing here describes the shipped app. See `docs/DOC_AUDIT.md`.

*Design doc for v2.0. Written 2026-08-22.*

Your cricket instinct is right, and the research says something stronger than
you probably expected. It also says one thing that should change how the whole
feature is sold.

---

## 1. The finding that reframes the feature

There is a meta-analysis of **pre-performance routines** in sport — 112 effect
sizes across pre-post and experimental designs. Routines produced **g = 0.64**
in low-pressure conditions and **g = 0.70** under pressure. Those are large
effects for a psychological intervention.

The important part is the moderator analysis:

> The effects were **not moderated by type of routine, age, gender, skill
> level, or intervention characteristics.**

Read that carefully. **The specific content of the routine is not what carries
the effect. Having a consistent routine is.** Comprehensive routines and
single-component ones (a quiet-eye instruction, a handgrip squeeze) worked
about equally well.

This cuts two ways for Align.

**The good way.** One app can legitimately serve cricket, F1, archery and
organic chemistry, because the mechanism is shared. The claim "Align gets you
ready" is defensible across all of them.

**The disciplined way.** Align must be sold as a **routine**, not as *training*.
The evidence for generic perceptual "brain training" transferring to real
performance is much weaker than the marketing around it. A 2025 meta-analysis
of stroboscopic visual training found decent lab effects (reaction time
SMD = −0.61, accuracy SMD = 0.73) across 12 RCTs and 415 athletes — and then
said plainly that "the extent to which SVT translates into actual competitive
success remains an open question," on small samples with inconsistent blinding.

So the line Align must never cross:

> **We say:** this gets you ready for the thing you are about to do.
> **We never say:** this makes you faster, sharper, or better at your sport.

Same discipline as dropping the dopamine claim. It is also, conveniently, the
only version that survives a Play Store policy review.

### Why sport-specific drills still matter, given the above

If the routine's content doesn't drive the effect, why not give everyone the
same three minutes? Because of the *other* mechanism.

Wulf & Lewthwaite's **OPTIMAL theory** identifies three independent, additive
contributors to motor performance: **enhanced expectancies** (believing this
will go well), **autonomy support** (having chosen it), and an **external focus
of attention**. A cricketer who picks "Cricket — Batting" and sees a ball
bounce believes the routine is for them, and has chosen it. Both of those are
active ingredients, not packaging.

**Sport-specificity is a delivery mechanism for belief and autonomy — which are
themselves mechanisms.** That's an honest reason to build twelve protocols
instead of one.

---

## 2. What your cricket example actually is (and why the naive version is wrong)

"Follow the ball with your hand so the eye adjusts" is the right instinct with
the wrong mechanics. When researchers put eye trackers on elite batters, they
do **not** smoothly follow the ball.

From the PLOS One study of elite versus club batters:

- Elite batters **couple head rotation to the ball** — head-ball alignment
  2.4° ± 1.7° versus 3.7° ± 1.4° for club players.
- They make **two predictive saccades**: one that jumps ahead to the *bounce
  point*, another to the *bat–ball contact point*. Club players make one, with
  inconsistent timing.
- Elite gaze is **ahead of the ball for 30.5% of ball flight**, versus 8.2%
  for club players.
- Saccades fire 280–440 ms after release, on a ball travelling 33.3 m/s over
  17.7 m.

So the skill being warmed up is not tracking. **It is prediction** — jumping
your eyes to where the ball *will be* and waiting for it there. Which means the
drill is not "follow the dot." It is:

> A ball is released. It disappears behind an occluder partway through flight.
> **Tap where and when it would have arrived.**

That is temporal occlusion — the standard method in sports expertise research —
and it trains exactly the predictive behaviour that separates elite from club.
It is also far better as a phone drill, because a phone can't move a real ball
through your peripheral vision, but it can absolutely hide one and ask you to
predict.

And the head-coupling half is available too, using hardware nobody thinks to
use for this: **the gyroscope.** Hold the phone up, keep it pointed at the
moving ball by turning your head and shoulders rather than your thumbs. That is
head-ball coupling, measured directly.

---

## 3. What your F1 example actually is (and the trap in it)

You already identified the key parameter: **the delay must be random or people
time it.** Real F1 does exactly this — five lights come on at ~1-second
intervals, then all extinguish at a **random point between 0.2 and 3.0 seconds**.

The numbers worth building against:

| Quantity | Value |
|---|---|
| F1 grid average start reaction (2020–24) | ~200 ms |
| Elite drivers at their best | 150–200 ms |
| Typical healthy adult, simple visual RT | ~250 ms |
| **F1 jump-start threshold** | **< 100 ms** — treated as anticipation, because neurophysiology cannot deliver a genuine visual response faster |
| Choice RT penalty (more than one possible response) | +100–250 ms |

**The trap.** A leaderboard chasing 0.000 is a game, and a game is what Align
exists to *not* be. Everything in `PRE_MORTEM.md` about scores and shame
applies here with extra force, because reaction time is the most comparable
number in the app.

**The resolution.** Reaction time is shown — hiding it would be absurd and it's
genuinely motivating — but it is compared **only to the user's own recent
median**, never to a global figure, never to another person, never stored as a
record to be broken. And the anticipation case is handled with the app's
existing voice:

> Under 100 ms → *"That one was a guess — nobody sees that fast. Wait for it."*

Not "FALSE START." Not red. A fact, delivered kindly, that also teaches
something true about the nervous system.

---

## 4. Architecture: drills are code, protocols are data

The mistake would be writing a `CricketBattingScreen`. Twelve sports become
twelve screens and the app dies of its own weight.

Instead: **a small library of drill engines, and protocols as a JSON asset** —
the same move One More Room made with `affirmations.json`. Adding a sport
becomes a content edit, not a release.

### The drill library (engines — written once)

| # | Drill | What it engages | Feeds which sports |
|---|---|---|---|
| 1 | **Breath pacer** *(built)* | Down-regulation, ~6 breaths/min | Everything |
| 2 | **Cyclic sigh** *(new)* | Double inhale + extended exhale | Stress branch, exam morning, pre-final |
| 3 | **Span path** (Corsi) *(built)* | Visuospatial working memory | Study, tactical sports |
| 4 | **Lights out** *(new)* | Simple RT, random 0.2–3.0 s hold | F1, sprint, swim start, esports |
| 5 | **Go / No-go** *(new)* | Response inhibition, choice RT | Boxing, tennis return, goalkeeping |
| 6 | **Occlusion** *(new)* | Predictive timing — ball vanishes, predict arrival | Cricket, tennis, baseball, badminton |
| 7 | **Pursuit + head coupling** *(new, gyroscope)* | Head-target coupling, smooth tracking | Cricket, tennis, hockey |
| 8 | **Multi-object tracking** *(new)* | Divided attention, peripheral awareness | Football, basketball, rugby, netball |
| 9 | **Tempo sync** *(new)* | Cadence entrainment | Running, rowing, swimming, music |
| 10 | **Aim & hold** *(new)* | Quiet-eye duration before release | Golf, archery, darts, snooker, shooting, free throws |
| 11 | **Left-hand squeeze** *(new — instruction card, no drill)* | A documented standalone PPR component | Any high-pressure moment |
| 12 | **Imagery** *(new — 20 s guided)* | Rehearsal of the first action | Both tracks |

Eleven engines cover every sport below and every study mode. That is the whole
build.

### Protocols (data)

```jsonc
{
  "id": "cricket_batting",
  "track": "sport",
  "name": "Cricket — Batting",
  "blurb": "For the walk out, or the over before you're in.",
  "totalMs": 180000,
  "slots": [
    { "drill": "breath_pacer",   "ms": 45000, "params": { "ratio": "4:6" } },
    { "drill": "pursuit_head",   "ms": 35000, "params": { "gyro": true } },
    { "drill": "occlusion",      "ms": 55000, "params": { "bouncePoint": true } },
    { "drill": "lights_out",     "ms": 25000, "params": { "trials": 4 } },
    { "drill": "intention",      "ms": 20000, "params": {
        "prompt": "One thing to watch.",
        "hint": "Watch the seam out of the hand." } }
  ]
}
```

Note the intention hint is an **external focus cue** ("watch the seam"), never
an internal one ("keep your head still"). External focus is one of OPTIMAL's
three factors and it is free to get right at authoring time.

---

## 5. The protocols

### Sport track

| Protocol | Composition | The idea |
|---|---|---|
| **Cricket — Batting** | breath → pursuit+head → occlusion (bounce) → lights out → intention | Prediction, not tracking. Your original instinct, corrected by the eye-tracking data. |
| **Cricket — Bowling / Fielding** | breath → tempo (run-up) → multi-object → aim & hold → intention | Rhythm first; catching is divided attention. |
| **Motorsport / Karting** | breath → **lights out ×6** → go/no-go → intention | The real thing: random 0.2–3.0 s, sub-100 ms named as a guess. |
| **Tennis / Badminton / Squash / Table tennis** | breath → occlusion (read direction early) → go/no-go → pursuit → intention | Serve-reading is occlusion; the return is inhibition. |
| **Football / Basketball / Rugby / Netball / Hockey** | breath → multi-object → go/no-go under tempo → intention | Invasion sports are divided attention plus inhibition. |
| **Golf / Archery / Darts / Snooker / Shooting** | breath → **aim & hold** (quiet eye) → imagery → intention | Quiet-eye duration is the trained variable in aiming sports. |
| **Sprint / Swim start** | breath → lights out with a *gun* cue → tempo → intention | Same engine, different skin, honest about the 100 ms floor. |
| **Boxing / Martial arts** | breath → go/no-go **with feints** → lights out → intention | Feints make it an inhibition task, which is what a fight is. |
| **Esports** | breath → lights out → go/no-go → multi-object → intention | The one audience that will measure everything; give them their own median and nobody else's. |
| **Any sport (general)** | breath → lights out → aim & hold → intention | Because the meta-analysis says the routine matters more than its content. |

### Study track

| Protocol | Composition | For |
|---|---|---|
| **Standard** *(built)* | breath → span path → intention | The default three minutes. |
| **Deep reading** | longer breath → span path (short) → intention | Low arousal, long haul. |
| **Problem sets / maths** | breath → span path → light arithmetic ladder → intention | More working memory, since that's the bottleneck. |
| **Memorisation / language** | breath → paired-associate mini-drill → intention | Rehearsal-shaped warm-up for a rehearsal-shaped task. |
| **Writing** | long breath → imagery → intention (*"first sentence"*) | Arousal down; the blank page is the enemy. |
| **Exam morning** | **cyclic sigh** → light activation → imagery of the room → intention | Stress-first, performance-second. |
| **Late night / tired** | brisk breath → lights out → span path → intention | The foggy protocol, up-regulating. |
| **Back from a break** | 45 s: breath → the plan read back | The re-entry from `ROADMAP_V1_1.md`. |

### Quick Ready — 75 seconds

> cyclic sigh ×3 → lights out ×4 → one span trial → one intention

For vivas, labs, interviews, driving tests, presentations, a job task, the
thing in ten minutes. This is the mode most people will use most often, and it
is the one to put first on the picker.

---

## 6. Levels, done properly

You asked for configurable levels because people have different processing
speeds. The right answer is not a difficulty slider — it is the method
psychophysics has used for sixty years to find an individual's threshold
without asking them anything.

### The staircase

Every drill runs a **1-up / 2-down adaptive staircase**: two consecutive
correct responses make it harder, one miss makes it easier. That rule
converges on the difficulty where a person is right about **70.7%** of the
time — hard enough to require attention, easy enough that most trials succeed.
It self-calibrates in six to eight trials and it fits any processing speed
without the user declaring anything.

Applied per drill:

| Drill | What the staircase moves |
|---|---|
| Span path | sequence length |
| Occlusion | occluder width / flight time hidden |
| Lights out | nothing (RT is measured, not titrated) — instead the *hold* range widens |
| Go / No-go | stimulus duration and no-go proportion |
| Multi-object | number of targets and speed |
| Aim & hold | required hold duration before release |

The staircase state persists per drill, so the app is calibrated to you by the
third session and stays calibrated.

### And a manual override, on purpose

Five named tiers — *Gentle, Easy, Steady, Sharp, Severe* — settable per drill,
overriding the staircase.

Most users will never touch it. It exists anyway because **autonomy support is
one of OPTIMAL's three factors**: in these experiments, even incidental
choices — which of two colours, what order to do things in — improved motor
learning. The choice is an active ingredient, not a settings screen.

The same logic says: let the user pick which of two drills to do next,
occasionally. It costs nothing and it is doing real work.

### Never shown

The staircase level, the span number, the accuracy percentage. Reaction time is
the sole exception, and only against the user's own recent median.

---

## 7. Feedback, and why "always positive" is literally the evidence

Your instinct here is backed by a specific experimental literature, not just
good manners. Under OPTIMAL theory's **enhanced expectancies**:

- Giving feedback **after good trials only** — the same trials, just reporting
  the better ones — improved self-efficacy *and* learning versus feedback after
  poor trials.
- Novice golfers putting to a **larger circle** (so more attempts counted as
  successes) outperformed a small-circle group on later transfer tests. The
  task was identical. Only the definition of success changed.
- Telling people a task is learnable, or that peers do well at it, improved
  outcomes.

So the rules, straight out of that:

1. **Comment on good trials. Acknowledge the rest without describing them.**
   A miss gets *"again"* — never *"missed"*, never a count.
2. **Set success bands generously.** Occlusion within ±120 ms is a hit. That
   band is the larger circle, and it is doing measurable work.
3. **Compare only to the person's own recent median**, and only for RT.
4. **Close every drill on a success** — the peak–end rule already enforced in
   Phase 2 (`INV-3`) now applies to every drill in the library.
5. **External focus in every cue.** *"Watch the seam"*, *"send it to the
   target"* — never *"keep your wrist firm"*.
6. **No global norms anywhere.** The F1 numbers in §3 belong in the "why this
   works" screen, never next to the user's own result.

---

## 8. The stress branch

You asked: if they look stressed, help them release it. Two halves — noticing,
and doing something.

### Noticing, honestly

No sensors, no camera, no claims. Four signals the app already has or can get
for free:

| Signal | What it suggests |
|---|---|
| Breath-tap **jitter** (already computed in `TapScorer`) | Scattered attention / high arousal |
| **RT variability** (coefficient of variation across trials) | Intra-individual variability rises with arousal and attention lapses — a well-established marker |
| **Premature responses** (sub-100 ms taps, tapping before the go signal) | Anticipatory urgency |
| **One optional tap** — the existing wired/foggy question, plus a third: *"honestly, a bit wound up"* | Self-report, which is free and often more accurate than inference |

**What the app must never do** is display a stress score, or tell the user they
are stressed. It is a guess, it might be wrong, and a "your stress: HIGH"
readout is both a health claim and a way to make someone more stressed. This is
the same discipline as §1.

### Doing something: the Reset

When the signals cluster, the app does not announce a diagnosis. It offers a
door, in its own voice:

> **"Let's take the long way in."**

Tapping it replaces the protocol with **Reset — 90 seconds, no performance
drills at all**:

> five **cyclic sighs** → one long exhale → the intention prompt, shortened to
> a single line

Why cyclic sighing specifically: in a 108-person randomised trial of five
minutes a day for 28 days, **exhale-focused cyclic sighing produced greater
mood improvement and a greater reduction in respiratory rate than mindfulness
meditation** — and it was the best of the three breathwork conditions tested.
It is a double inhale through the nose followed by a long, slow exhale, and it
is the highest evidence-per-second intervention available to a phone app.

Reset is always reachable by hand, too — one small word on the mood screen —
because the person who most needs it is the person the algorithm will most
likely misread.

### The pressure case

For a genuinely high-stakes moment (exam hall, final, penalty), one extra
element with its own evidence base: **squeeze something in your left hand for
30 seconds.** It appears in the pre-performance-routine literature as a
standalone intervention associated with reduced choking under pressure. It
needs no drill and no screen — just an instruction card inside the Pressure
protocol, and it costs one paragraph to ship.

---

## 9. The picker, without becoming a menu

Align's UX rule 1 is **no main menu** — a menu is a decision, and decisions are
the thing being removed. A two-track app with twenty protocols is, on its face,
a menu. Resolution:

- **The default path has zero decisions.** Cold open goes straight into the
  protocol you used last, after a 1.5-second card naming it, with one tap to
  change. Do the same thing daily and you never see a list.
- **The list exists behind that one tap**, and its top row is **Quick Ready**,
  then your three most-used, then Study / Sport as two headers.
- **First run only** asks the two-way question you described: *Study or Sport?*
  — then never again unless asked.

That satisfies both your requirement and the invariant: the *choice* is
available, the *decision* is not compulsory.

---

## 10. What this does to the invariants

| Invariant | Status |
|---|---|
| `INV-1` fixed 150 s of timed protocol | **Amended.** Protocols declare their own total. New rule: a protocol's slots must sum exactly to its declared total, and no protocol may be paused, skipped or extended once started. Enforced in the loader. |
| `INV-2` ladder bounded by success | **Generalised.** Every staircase-driven drill obeys it, not just the span path. |
| `INV-3` peak–end: end on a win | **Strengthened.** Applies to every drill, and every protocol's last performance slot must be a closing trial. |
| `INV-4` no judging copy, nothing red | **Unchanged and extended** to the new strings, including the sub-100 ms case. |
| `INV-5` a working exit always | **Unchanged.** |
| **`INV-6` (new)** | **No global comparison.** No leaderboard, no percentile, no norm shown beside a user's own result. Reaction time compares only to that user's own recent median. |
| **`INV-7` (new)** | **No performance claim.** No string may assert that Align improves reaction time, vision, or sporting ability. It prepares; it does not train. Add these words to `copy_test.dart`'s ban list: *train, improve your, faster reflexes, sharper, boost, enhance your*. |

---

## 11. Build order

1. **`Drill` interface + protocol loader + JSON schema.** Nothing else can be
   built first, and it is what makes sports a content problem.
2. **Lights out** — your F1 drill. Cheapest new engine, most immediately
   compelling, and it validates the staircase-free RT path.
3. **Cyclic sigh + the Reset branch.** Highest evidence-per-line in the
   document.
4. **Occlusion** — your cricket drill, in its correct predictive form.
5. **Aim & hold**, **go/no-go**, **multi-object**, **tempo** — one each, all
   sharing the staircase.
6. **Pursuit + head coupling** last: the gyroscope is the only piece here with
   real device-compatibility risk.
7. Protocol JSON for the ten sport and eight study modes. Content, not code.
8. Extend `copy_test.dart` for INV-7, and the staircase tests for INV-2/3
   across every drill.

Rough estimate: eleven engines plus loader ≈ 2,500–3,000 lines of Dart, and
roughly doubles the app.

---

## Sources

- **Pre-performance routines meta-analysis** — 112 effect sizes; g = 0.64
  (low pressure), g = 0.70 (pressurised); *not* moderated by routine type, age,
  gender or skill level. [Taylor & Francis](https://www.tandfonline.com/doi/full/10.1080/1750984X.2021.1944271) · [Univ. Vienna record](https://ucrisportal.univie.ac.at/en/publications/the-effectiveness-of-pre-performance-routines-in-sports-a-meta-an/)
- **Elite cricket gaze** — head-ball coupling 2.4° vs 3.7°; two predictive
  saccades; gaze ahead of ball 30.5% vs 8.2% of flight. [PLOS One](https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0058289) · foundational: [Land & McLeod, *Nature Neuroscience* 2000](https://www.nature.com/articles/nn1200_1340)
- **Stroboscopic visual training meta-analysis** — 12 RCTs, 415 athletes;
  RT SMD = −0.61, accuracy SMD = 0.73; transfer to competition explicitly
  unresolved. [Scientific Reports 2025](https://www.nature.com/articles/s41598-025-10393-4)
- **Vision-training systematic review** — the wider, more sceptical picture.
  [Int. Review of Sport & Exercise Psychology 2024](https://www.tandfonline.com/doi/full/10.1080/1750984X.2024.2437385)
- **OPTIMAL theory** — enhanced expectancies, autonomy support, external focus;
  additive; feedback-after-good-trials and larger-success-circle experiments.
  [Wulf & Lewthwaite 2016](https://gwulf.faculty.unlv.edu/wp-content/uploads/2014/05/Wulf-Lewthwaite-2016-OPTIMAL-Theory.pdf) · [Current Directions 2021](https://gwulf.faculty.unlv.edu/wp-content/uploads/2021/11/Wulf_Lewthwaite_OPTIMAL_Current_Directions_2021.pdf) · [Triple play, 2017](https://pubmed.ncbi.nlm.nih.gov/28056637/)
- **Cyclic sighing** — 108 participants, 5 min/day, 28 days; exhale-focused
  cyclic sighing beat mindfulness meditation on mood and respiratory rate.
  [Cell Reports Medicine 2023](https://pmc.ncbi.nlm.nih.gov/articles/PMC9873947) · [PubMed](https://pubmed.ncbi.nlm.nih.gov/36630953/)
- **Adaptive staircases** — 1-up/2-down converges on 70.7% correct.
  [Adaptive procedures review](https://link.springer.com/content/pdf/10.3758/BF03204988.pdf)
- **F1 start data** — grid average ~200 ms, elite 150–200 ms, jump-start
  threshold < 100 ms, lights out at a random 0.2–3.0 s.
  [Reaction time analysis](https://reactiontimetests.org/blog/f1-driver-reaction-time-vs-average-person)
- **Quiet eye meta-analysis** — gaze duration before execution as a trainable
  variable in aiming tasks. [Meta-analysis PDF](https://pdfs.semanticscholar.org/4332/717c1bf565b1c1c4f1325c1800baee40e4a3.pdf)
