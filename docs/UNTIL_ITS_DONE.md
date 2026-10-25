# The block that ends when the work does

> **Status (WP9 audit, 2026-10-25): superseded.** The open-ended block is not in the v1 SRS; the block length comes from the AgeProfile (FR-BLK-01). Kept as history. See `docs/DOC_AUDIT.md`.

*Why Align has a fifth block option with no length on it, why that is not the
same as removing the timer, and what it does instead. Written 2026-08-29 for
v5.4.*

---

## The request

"Task-based blocks — until it's done" has sat at the top of the not-built list
since `docs/PRE_MORTEM.md` was written. It is the single most consistent ask
from neurodivergent users of every focus app in this category, and Align has had
no answer for it through five releases.

The reasons it is asked for are specific and they pull in opposite directions,
which is why it is easy to build badly:

- **A countdown is itself the stressor** for a lot of people. Watching thirty-one
  minutes become thirty is not neutral information.
- **Ending mid-flow throws away more than it protects.** An hour that was
  actually working, cut at the timer, costs the re-entry it took to get there.
- **And yet** working without any clock is how three hours disappear. Losing
  track of elapsed time is the documented cost, and the planning fallacy is the
  documented reason "until it's done" is a bad *estimate* even when it is a good
  *rule*.

An honest feature has to serve the first two without pretending the third is
not real.

---

## What it actually is

Not "the timer removed". Three things change together.

### 1. The hand-off asks a different question

This is the load-bearing part. "Until it's done" is a **vague goal**, and vague
goals lose to specific ones — that is the oldest finding in goal-setting theory
and Align already leans on it everywhere else. So choosing an open block does
not remove the question, it changes it:

> **What does done look like?**
> For as long as it takes.
> *Name the finish line and you will know when you have crossed it.*
>
> `The three integrals are worked`

That converts an unbounded session into a bounded one without putting a clock on
it. The finish line moves from the minute hand to the work, which is exactly
what was asked for, and it stays a finish line.

### 2. The number counts up, not down

Same information, different message. **A number going down is a deadline; a
number going up is a record of what you have already done.** The block screen
says *37 minutes in*, and it says nothing about how much is left, because there
is no such quantity.

### 3. The silent mark keeps running

A timed block gets one silent haptic pulse at each segment boundary. An open
block gets one every sixteen minutes, indefinitely.

This is the part that serves the person the mode was built for. It says *time is
passing* without saying *time is running out* — an external clock for somebody
whose internal one is not tracking, at a cost of nothing to receive while you
are working. No screen, no sound, nothing to read.

---

## The two things it must not become

**A trap.** An unbounded lock is a trap, and INV-5 has said since v1 that there
is always a working exit. An open block is still bounded — four hours, a hard
ceiling that is never shown as a target and never framed as a goal. It exists
because the mode has to survive somebody falling asleep, and because a lock with
no end is a battery drain.

**A place to lose the afternoon.** Past two hours the screen says one thing,
once: *"You have been at this a while. There is no prize for longer."* Not a
warning, not a limit, and it does not repeat. It is the only honest thing to say
to somebody who has been going for two hours, and saying it once is the
difference between a note and a nag.

---

## Done is not abandoned

The timed block has always had one exit — *"Something came up — end the block"* —
which deliberately skips the closing question. There is no sentence worth asking
for at the end of an hour that did not happen.

An open block needs a **second** exit and it is a different event entirely:

| | Ends the block | Closing question | Recorded |
|---|---|---|---|
| **It is done — close it out** | yes | **yes** | at what it actually took |
| Something came up | yes | no | not recorded |

Collapsing those two would have been the easy bug: every finished open block
would have silently skipped the retrieval, and the Ledger — which v5.3 now
schedules from — would have quietly stopped filling for anybody using this mode.
`finishNow()` and `endEarly()` are separate methods for that reason, and the
test file states the distinction in its own words.

`blockMinutes` on a finished open block reports the real elapsed time, not the
ceiling, because the Ledger records minutes against the entry.

---

## What it does not change

- The warm-up is identical. INV-1 governs the protocol, not the block, and the
  protocol still runs its declared length unpausable.
- The lockout still locks. Align still closes itself; the phone still goes down.
- No breaks. `SessionShape` describes a block of known length and an open block
  has none, so the break card simply does not apply.
- Nothing about the mode is shown to anybody who has not chosen it.

---

## Sources

- Locke, E. & Latham, G. — goal-setting theory; specific goals outperform
  "do your best". The reason the mode asks what *done* looks like rather than
  asking nothing.
- Buehler, R., Griffin, D. & Ross, M. — the planning fallacy; systematic
  underestimation of task duration, robust even among people who know about it.
  The reason an open block still marks time rather than hiding it.
- Zeigarnik / Masicampo & Baumeister — an unfinished task keeps intruding until
  a plan exists for it. A named finish line is that plan.
