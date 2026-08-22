# Align — Design Doc

**A three-minute warm-up that hands you off into studying.**

Version 1.0 · 2026-08-16 · Flutter/Dart · offline · no accounts · no network calls

---

## 1. The problem, stated precisely

The felt problem is "I can't get started." The mechanism underneath it is not
laziness and not (despite the popular framing) dopamine depletion. It is three
separable things, and each one has its own fix:

| What's actually happening | Established name | What fixes it |
|---|---|---|
| Your brain is still configured for the last task. Switching costs time even when nothing is stopping you. | **Task-set reconfiguration cost** (Rogers & Monsell, 1995) | A *preparation interval*. Switch cost shrinks measurably when you're given time to reconfigure before the new task starts. Studying cold gives you zero preparation interval. |
| Fragments of the previous activity keep intruding on the new one. | **Attention residue** (Leroy, 2009) | A "ready-to-resume" plan. Leroy & Glomb showed that a brief, explicit plan for the *incoming* task removes most of the residue effect. |
| Unfinished intentions loop in working memory. | **Zeigarnik effect / intrusive goal thoughts** | Writing a concrete plan. Masicampo & Baumeister (2011): committing a goal to a specific plan discharges the intrusion — the goal stops nagging even though it isn't done. |

Notice all three fixes are *the same shape*: a short, structured interval,
ending in a concrete plan. That is the entire product.

**Align is a preparation interval with a plan at the end of it.**

### The muscle analogy, checked

The analogy in the brief is sound and has a literal counterpart in the motor
learning literature: **warm-up decrement** (Adams, 1961) — performance drops
after a rest interval and is recovered by a few non-taxing practice trials, not
by extra rest. The recovery is of *set*, not of strength. That is exactly the
claim Align makes: you are not tired, you are unset.

### One thing we will not say

The brief describes "lowering the dopamine baseline." The mechanism is real —
after high-reward-density input, low-reward-density input feels aversive by
comparison (contrast/opponent-process and attentional capture effects) — but
"dopamine detox" is not a supported neurochemical account and a three-minute
game does not reset a neurotransmitter system.

**We keep the design and drop the claim.** Store copy says "for the first two
minutes, nothing much happens on purpose." It never says dopamine, detox,
rewiring, or treatment. This matters twice: it's honest, and health claims
attract Play Store policy review that a puzzle game does not.

---

## 2. Two states, not one

The single biggest design change from the brief. "Can't start studying" arrives
in two opposite physiological states, and the same warm-up is wrong for both:

- **Wired** — just came off a feed, heart rate up, thoughts scattering, high
  arousal / low control. Needs *down*-regulation.
- **Foggy** — tired, flat, 2pm, low arousal. Needs *up*-regulation.

Yerkes–Dodson: performance is best at moderate arousal, and both ends fail. A
warm-up that only calms will put a foggy student to sleep.

So Align opens with exactly one question, two taps, ~3 seconds:

> **How's your head right now?** ·  Buzzing  ·  Foggy

This is the only choice in the entire app, and it changes the breath tempo, the
accent colour, and the haptic weight. Everything downstream adapts silently.

| | Buzzing | Foggy |
|---|---|---|
| Breath cycle | 4 s in / 6 s out (exhale-dominant → parasympathetic) | 4.5 s in / 4.5 s out (even, mildly activating) |
| Cycles in Phase 1 | 6 × 10 s | 6 × 9 s + a 6 s brightening tail |
| Accent | cool teal `#5FB8B0` | warm amber `#E0A458` |
| Haptic | heavy-slow, like a resting heartbeat | lighter, brisker |
| Grid reveal speed (Phase 2) | slower, calmer | slightly quicker |

Exhale-dominant breathing at roughly 6 breaths/min is the well-supported piece
here (slow-paced breathing / HRV biofeedback, Lehrer & Gevirtz 2014): lengthened
exhale increases vagal influence on heart rate. A 10-second cycle = 6 breaths
per minute, sitting in the resonance band.

---

## 3. The protocol

**180 seconds. Fixed. Non-skippable, non-extendable.** The fixed length is the
feature — an activity that could go on longer is a decision you have to keep
making, and decisions are the thing we're removing.

```
0:00 ──────────── 1:00 ──────────────────── 2:30 ──── 3:00
   PHASE 1              PHASE 2                PHASE 3
   Grounding            Activation             Hand-off
   breath + tap         spatial span           the plan
   ↓ arousal            ↑ working memory       ↓ into the desk
```

### Phase 1 — Grounding (0:00–1:00)

Near-black screen. One circle. It expands through the inhale, holds a beat,
contracts through the exhale. **Tap at the top of the breath and at the bottom.**
Twelve taps across six cycles. That is all.

- Tracking one slow predictable object is *soft fascination* (Attention
  Restoration Theory, Kaplan 1995) — it occupies attention without demanding
  directed attention, which is the resource you're about to spend.
- The tap is not decoration. Pure breathing instruction is easy to disengage
  from while thinking about something else; a light motor commitment every five
  seconds keeps you in the room.
- **Haptics carry the tempo.** A slow heavy pulse at each turning point, so the
  pacing works with the phone face-down in your palm and works if you close your
  eyes.

Accuracy is measured (mean |tap − target| in ms, and its variance) and is
**never shown**. It is used for exactly one thing: choosing the Phase 2 starting
span. Steady taps → start at span 4. Scattered taps → start at span 3.

### Phase 2 — Activation (1:00–2:30)

The circle dissolves into a grid. Cells light in a sequence; the sequence fades;
you retrace it by tapping.

This is **Corsi block-tapping** — a standard clinical measure of visuospatial
working memory span, chosen deliberately over the N-back in the original brief:

> **Why not N-back.** N-back is used across cognitive psychology as a *load*
> task — its job in experiments is to consume working memory so researchers can
> measure what breaks. Continuous-performance updating under time pressure is
> depleting, and the near-transfer/far-transfer evidence for N-back training is
> contested at best. We want the prefrontal cortex *online*, not *spent*. Corsi
> is self-paced, has a natural span ladder, produces a clean success on almost
> every trial, and takes about eight seconds a go.

**The ladder, and why it never hurts:**

- Start span: 3 or 4 (set by Phase 1).
- Correct → span + 1. Miss → replay the *same* sequence once, no penalty, no
  red, copy reads "watch it once more."
- Second miss on a span → step down one and **latch the ceiling there**. The
  ladder never climbs past a span you've already missed twice. Difficulty is
  bounded by demonstrated success, never by pushing you to failure.
- Hard cap at span 6. Typical adult Corsi span is ~5; 6 is a good day. There is
  no reason to go further and every reason not to.
- **The last 15 seconds are always one trial at (peak span − 1).** You finish on
  something you comfortably win.

That closing trial is the single most important tuning decision in the app.
**Peak–end rule** (Kahneman): a remembered experience is dominated by its most
intense moment and its ending, not its average. If Phase 2 ends on a miss, the
whole warm-up is remembered as "the thing I'm bad at" and you carry that into
the textbook. It must end on *capable*.

No score. No timer visible. No "level." The span number is never displayed.

### Phase 3 — Hand-off (2:30–3:00)

The grid resolves and dims. Two fields, in this order:

1. **"One thing. For the next 45 minutes."** → e.g. *Finish chapter 4*
2. **"First move?"** → e.g. *Open the book to page 82*

Then the screen composes them into one sentence and holds it for four seconds:

> **When I sit down, I will open the book to page 82.**
> *Then: finish chapter 4.*

That format is not stylistic. **Implementation intentions** (Gollwitzer, 1999)
are specifically *if–then* structures binding a situational cue to a concrete
action, and the meta-analytic effect on goal attainment is large (d ≈ 0.65)
relative to goal intentions alone ("I'll study hard tonight" does almost
nothing). The second field exists because the failure point is never chapter 4 —
it's the thirty seconds before page 82.

Placing this *after* Phase 2 is deliberate: working memory is warm, so the plan
is formed sharply rather than vaguely, and the act of committing it is what
discharges the residue and the Zeigarnik loop.

Then: black screen, white text.

> **Time to run. See you in 45.**

---

## 4. The lock, honestly

Align **cannot** stop you opening Instagram, and any app that claims otherwise
on Android is asking for accessibility-service or usage-stats permissions that
carry real privacy weight and a special Play Store declaration. We do not ask
for them.

What Align does instead:

- **It locks itself out.** For the block length, opening Align shows only the
  black screen and the remaining time. There is no round to play, no menu, no
  settings. The one thing you *can* do with this app is the one thing that
  doesn't help you right now, and it's gone.
- **There is always an exit,** stated plainly: *"Something came up — end the
  block."* One tap, no friction, no guilt copy. An app that traps the user is
  hostile, and a trap gets uninstalled the first time real life happens.
- **Optional handoff to the OS.** A single button deep-links to Android's own
  Do Not Disturb / Focus settings, so the actual blocking is done by the system
  with the user's own consent, where it belongs.

Block length is settable: 25 / 45 / 50 / 90 minutes. Default 45.

**When the block ends:** one question, two taps — *"Did it land?" · Yes · Not
really.* Nothing is stored beyond the last answer. There is no history screen,
no chart, no streak. (See §5.)

---

## 5. UX rules — the ones that break normal mobile game design

1. **No main menu.** Cold open → the breath circle within ~2 seconds. A menu is
   a decision, and the user came here because decisions are hard right now.
2. **No score, no leaderboard, no XP, no coins, no unlockables.** If the warm-up
   is rewarding, it competes with studying — which is the exact failure mode of
   every "focus app" that gamified itself into a game.
3. **No streaks.** Streaks convert a tool into an obligation, and a broken
   streak is a reason to stop using the app entirely. This app must be equally
   usable after one day and after a six-week gap.
4. **Nothing is ever red.** No failure vocabulary anywhere in the string table —
   enforced by a test (`test/copy_test.dart`) that scans for banned words.
5. **Motion is sinusoidal and never overshoots.** Nothing bounces, nothing
   springs, nothing is faster than 300 ms. Overshoot reads as excitement and
   we're going the other way.
6. **Haptics never exceed `mediumImpact`.** They carry tempo, not feedback.
7. **Sound off by default.** Optional soft tones; the app must be complete in
   silence because half of studying happens where you can't make noise.
8. **Off-white on near-black, never pure white on pure black** — full-contrast
   text on OLED black haloes and is tiring to read.
9. **Reduce-motion is respected.** With it on, the breath circle becomes a
   colour and brightness fade at the same tempo; the protocol is unchanged.
10. **No account, no network, no analytics.** Everything is `SharedPreferences`
    on-device. The app works in airplane mode, which is where it should be used.

---

## 6. Architecture

Flutter, single package, no plugins beyond `shared_preferences`. All visuals are
`CustomPainter` — no image assets, which keeps the APK tiny (target < 12 MB) and
makes every colour respond to the wired/foggy state.

```
lib/
  main.dart                     entry; routes to lockout or protocol
  app.dart                      MaterialApp, theme wiring
  core/
    clock.dart                  Clock interface + SystemClock + FakeClock (tests)
    protocol_engine.dart        the 180 s state machine; the spine of the app
    session.dart                Mood, SessionResult, phase boundaries
    settings.dart               persisted prefs
    strings.dart                every user-visible string, in one file
    haptics.dart                capped haptic wrapper
    theme.dart                  palette derived from Mood
  grounding/
    breath_pacer.dart           breath curve, targets, cycle math
    tap_scorer.dart             tap → nearest target, steadiness → start span
  activation/
    corsi_engine.dart           sequence generation, span ladder, closing trial
  handoff/
    intention.dart              the if–then model + validation
  lockout/
    lockout_service.dart        persisted lockUntil, early exit, expiry
  ui/                           screens + painters
test/                           5 suites
tool/simulate_ladder.py         ladder simulation (mirrors corsi_engine.dart)
```

**The clock is injected everywhere.** Every timing test runs against a
`FakeClock`, so the 180-second protocol is verified deterministically in
milliseconds without a single real-time `await`.

### What the simulation says (`tool/simulate_ladder.py`, 2 000 runs per cell)

Modelling players with true spans from 3.5 to 6.5, across both moods and both
entry points:

| true span | trials in 90 s | peak reached | hit the 6 cap | closing trial | INV-3 breaks |
|---|---|---|---|---|---|
| 3.5 | 9.9 – 11.0 | 4.2 | 14% | 3.3 | 0 |
| 4.5 | 8.6 – 9.5 | 5.1 | 36% | 4.1 | 0 |
| 5.5 | 8.0 – 8.7 | 5.7 | 75% | 4.7 | 0 |
| 6.5 | 7.4 – 8.3 | 6.0 | 98% | 5.0 | 0 |

Eight to eleven trials is the right shape: enough repetition to get set, few
enough that it never becomes a session you want to continue. The closing trial
was never the hardest of the session in any of the 32 000 simulated runs, and
the entry point (span 3 vs 4) barely changes the outcome — which is the point.
Phase 1 chooses it, and if Phase 1 chooses wrong the ladder corrects within two
trials.

### The invariants worth protecting

These are the equivalent of One More Room's "nothing earned is ever taken away."
If a future change breaks one, the product stops working psychologically:

- `INV-1` Grounding is exactly 60 000 ms and activation exactly 90 000 ms, and
  neither can be paused, skipped or extended. (Phase 3 is deliberately *not* on
  a clock — once the prompt is up the screen waits for the person. Rushing
  someone who is typing their plan would undo the plan.)
- `INV-2` The Corsi span never exceeds 6, never exceeds the latched ceiling, and
  never exceeds `max(startSpan, peakSpan + 1)` — the ladder cannot climb into
  territory the player has not already earned.
- `INV-3` The final Phase 2 trial is at (peak span − 1) and is never the
  hardest trial of the session. **Peak–end.**
- `INV-4` No user-visible string contains failure, score, or streak vocabulary.
- `INV-5` The lockout always exposes a working exit.

---

## 7. Monetization (Play Store)

The project's goal is revenue, and this app's goal is to be used for three
minutes and then closed — which is roughly the worst possible ad-inventory
profile. Fighting that would wreck the product. So:

- **Zero ads inside the 180 seconds and zero on the lockout screen.** Both are
  load-bearing.
- **One optional rewarded ad**, only on the post-block "did it land?" screen —
  the moment the session is genuinely over and the user is not mid-transition.
  Framed as support, never as a gate. *Nothing in the app is behind it.*
- **One-time IAP, ~US$2.99, "Support Align"** — removes the single ad slot,
  unlocks custom block lengths and the sound pack. A tool people use daily at a
  fixed low price converts better than an ad-farmed three-minute session ever
  will.
- **Category: Games → Puzzle**, not Health & Fitness. Same reasoning as One More
  Room: health categorisation invites claim scrutiny, and Align makes no health
  claim.
- Store copy avoids *treat, cure, reduce, ADHD, anxiety, focus disorder,
  dopamine*. See `STORE_LISTING.md`.

---

## 8. References

- Rogers, R. & Monsell, S. (1995). Costs of a predictable switch between simple
  cognitive tasks. *JEP: General.* — preparation interval reduces switch cost.
- Leroy, S. (2009). Why is it so hard to do my work? *OBHDP.* — attention
  residue; ready-to-resume plans.
- Masicampo, E. J. & Baumeister, R. F. (2011). Consider it done! *JPSP.* —
  plans discharge unfinished-goal intrusion.
- Gollwitzer, P. M. (1999). Implementation intentions. *American Psychologist*;
  Gollwitzer & Sheeran (2006) meta-analysis, d ≈ 0.65.
- Kaplan, S. (1995). The restorative benefits of nature. *J. Env. Psych.* —
  soft fascination / directed attention fatigue.
- Adams, J. A. (1961). The second facet of forgetting: warm-up decrement.
- Corsi, P. M. (1972); Kessels et al. (2000) — block-tapping span norms (~5).
- Lehrer, P. & Gevirtz, R. (2014). Heart rate variability biofeedback: how and
  why does it work? *Frontiers in Psychology.* — resonance-frequency breathing.
- Kahneman, D. & Fredrickson et al. — peak–end rule in remembered experience.

*Cited for mechanism and design rationale. Align is not a clinical intervention
and makes no therapeutic claim.*
