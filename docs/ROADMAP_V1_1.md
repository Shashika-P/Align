# Align v1.1 — Making It Actually Work

> **Status (WP9 audit, 2026-10-25): superseded.** A v1.0 roadmap written before the SRS. Items such as mental contrasting, a count line and streak-adjacent ideas are not in v1. The SRS and `docs/srs/40-build-plan.md` are the plan. See `docs/DOC_AUDIT.md`.

Companion to `PRE_MORTEM.md`. That document defends the app; this one improves
it. Ranked by (effect on the user's actual studying) ÷ (cost to build).

A note on method before the list. Align v1.0 does **Wish + Plan**. The
best-supported protocol in this literature does **Wish, Outcome, Obstacle,
Plan** — mental contrasting *with* implementation intentions, which
outperforms implementation intentions alone and dramatically outperforms
positive thinking, including in trials aimed specifically at academic
procrastination. Half the upgrades below are consequences of closing that gap.

---

## Tier 1 — build these before launch

### 1. The re-entry · *20 seconds, the highest-intent moment in the product*

**Problem.** Studying fails at minute 18, not minute 0, and Align has already
left the building. Today, opening it mid-block shows a countdown and nothing
else — which wastes the one moment when the user picked up the phone and chose
*Align* over Instagram.

**Build.** On a mid-block open, offer exactly one thing: **two breath cycles,
then their own sentence read back**, then straight to black. No new content, no
choice, nothing to consume. Available at most twice per block; after that, the
countdown only.

**Why it works.** Re-reading one's own concrete plan is the documented route to
clearing attention residue (Leroy). And it is the only "engagement" this app
can ethically want, because the thing being engaged with is the user's own
commitment.

**Cost.** Small. `LockoutScreen` gains a state; reuses `BreathPainter` and the
held `Intention`. ~120 lines. Touches no invariant.

---

### 2. The obstacle line · *the biggest efficacy upgrade available*

**Problem.** Gollwitzer's if–then is strongest when the *if* is the obstacle,
not the armchair. "When I sit down, I will open the book" handles starting.
Nothing in v1.0 handles the thing that actually ends the session.

**Build.** A third Phase 3 field, introduced by **progressive disclosure** —
absent for the first three sessions (while the ritual is still forming), then
permanent:

> **What'll pull you away?** → *checking my phone*
> → *"If I reach for my phone, I will put it face-down and read one more
> paragraph."*

Two if–thens now hold the session: one to start it, one to save it.

**Why it works.** This is the O and the second half of the P in WOOP. Mental
contrasting — naming the wish *and* the obstacle — is what converts a wish into
energised action rather than a pleasant daydream.

**Design constraint.** Phase 3 must not become a form. Three short fields, one
per screen, big type, each skippable. The 30-second budget stretches; the
protocol's timed portion does not (INV-1 is untouched — Phase 3 was never on a
clock).

**Cost.** Medium-small. `Intention` gains two fields and a second sentence
form; `HandoffView` becomes a three-step; `session_count` needs persisting.
~200 lines.

---

### 3. Task-based blocks · *"until it's done", not "until the clock says"*

**Problem and evidence.** See pre-mortem #2 and #7. The single most-requested
change from the population most likely to install this.

**Build.** At the hand-off, one tap chooses the block's end condition: **until
the clock** (default) or **until it's done** (no timer; the lockout shows the
first move and one button, *"That's done"*). Both still refuse to entertain.

**Cost.** Small–medium. `LockoutService` gains a mode; the screen branches.
~150 lines. INV-5 (there is always an exit) unchanged and now doubly true.

---

### 4. The continuity line · *proof of effect without a single statistic*

**Build.** One dim line above the mood question, only if there was a previous
session in the last 7 days:

> *Last time: open the book to page 82.*

That is the whole feature. No count, no chart, no streak.

**Why it works.** It restores the thread rather than scoring the user —
unfinished-goal pull (Zeigarnik / Ovsiankina) instead of loss aversion. It is
also the cheapest thing in this document that makes the app feel like it knows
you.

**Cost.** Tiny. Two stored strings, one `Text` widget. ~40 lines.

---

### 5. Rewriting the return question

Per pre-mortem #3: ask about the *block*, not the person; add a valence-free
third option; never ask twice after a "no."

**Cost.** Tiny. Copy plus one boolean. ~30 lines.

---

## Tier 2 — build these in the first month after launch

### 6. Phase 2 mechanic rotation · *the answer to habituation*

Three low-load mechanics on a fixed cycle, sharing the span ladder: **Corsi
path** (built), **symmetry completion** (mirror the lit cells across an axis),
**odd-one-out** (one cell differs; find it as the count rises). Structure
constant, surface varying. Directly targets the documented 3-week decay curve.

**Cost.** Medium. Two new engines behind the existing ladder interface, two
painters. ~400 lines. INV-2 and INV-3 must hold for all three — extend the
existing tests rather than writing new ones.

---

### 7. One opt-in cue, and only one

The single highest-leverage retention lever that doesn't violate the product's
own rules: at the end of the first block, ask *"What time do you usually try to
study?"* Then one silent notification a day at that time, carrying the last
plan and nothing else. Opt-in, one tap to turn off forever, never a badge,
never a "you haven't opened Align in 3 days."

**Why it works.** It is itself an implementation intention — a specific cue
bound to a specific action — which is the same mechanism the app teaches. A
generic re-engagement push is not, and would be the moment Align became one of
the apps it is trying to replace.

**Cost.** Medium. `flutter_local_notifications`, a permission prompt, a Play
Data-safety line. ~250 lines. **This is the only feature here that could
damage the product if done carelessly. One notification. Never two.**

---

### 8. Shorter blocks, movement mode, haptics consent

15 and 20 minutes on the block ladder; a Phase 1 variant that says *stand up
and breathe* with the same tempo carried entirely by haptics and no screen; a
one-time first-run question about vibration. All three come from the
neurodivergent-user findings and all three are cheap. ~150 lines total.

---

### 9. "Why that worked" — explanation *after* the first block

No onboarding before the first session; the protocol is the onboarding. But
once the first block ends, offer one optional screen: three short paragraphs on
task-set switching, attention residue, and why the last puzzle was easy on
purpose.

**Why after.** Explanation before an experience is instruction; the same
explanation after it is insight, and insight is what people screenshot and send
to a friend. **This is the app's most likely organic-growth surface.** ~80 lines.

---

## Tier 3 — worth doing, not worth delaying for

### 10. The 14-day self-experiment
Opt-in, on-device, never uploaded: one week with the full warm-up, one week
that skips to the plan, then it shows the user their own two numbers. Most will
ignore it. The few who don't will write the review that sells the app.

### 11. Naming the half-life
Around session 20: *"This works less well the more automatic it gets. Try a
different time of day, or take a week off — it comes back."* An app that admits
its own decay curve is trusted more than one that pretends it hasn't got one.

### 12. Store repositioning
Enter the category people search (*study timer*), differentiate inside it.
Title toward `Align — Study Timer That Starts You`. Lead the description with
the block, not the breathing. Full argument in pre-mortem #8.

### 13. Charge at the moment of proof
The one purchase prompt appears once, after a block the user said went well —
framed as a tip for a tool that just worked. Never a gate; nothing is ever
locked.

---

## Deliberately not building

| Idea | Why not |
|---|---|
| Streaks, XP, levels, coins, plants, pets | Every one produces pre-mortem complaints #1, #3 and #7. The literature's upside — engagement with the gamified activity — is this product's downside, because the gamified activity would be the warm-up rather than the studying. |
| Leaderboards, friends, study rooms | Duration comparison is the documented source of shame in this exact population. |
| App blocking | Needs invasive permissions, invites bypass wars, and blocks the content some users genuinely regulate with. Not blocking is a *feature* — market it as one. |
| A to-do list | Every focus app grows one, and it is how the tool becomes the work. Align holds exactly one intention at a time on purpose. |
| Accounts, cloud sync, analytics | The Data-safety form currently answers "none" to everything. That is worth more than any dashboard. |
| AI study coach | The moment this app starts talking, it becomes something to read instead of something to pass through. |

---

## Suggested order of work

1. Continuity line (#4) and return-question rewrite (#5) — an afternoon, and
   they change how the app feels immediately.
2. Re-entry (#1) — the highest-value single feature in either document.
3. Obstacle line (#2) — the highest-value *efficacy* change.
4. Task-based blocks (#3).
5. Compile, test, then the 20-person diary study from the pre-mortem's
   instrumentation section **before** touching Tier 2. Two weeks of twenty real
   students will re-rank everything below this line, and that re-ranking is
   worth more than building from the list as written.
