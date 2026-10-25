# The flow, rebuilt

> **Status (WP9 audit, 2026-10-25): superseded.** Describes the v6 flow with Mood, onboarding and the protocol library, all removed (RMV-16, RMV-17, CL-02). The flow is now the state machine in `lib/domain/session_flow.dart` and SC-01 to SC-06 in `docs/srs/15-scenarios.md`. Its rule that a menu is a decision still stands. See `docs/DOC_AUDIT.md`.

*Why v6 removes most of the app, and the rule that makes the old flow illegal.
Written 2026-08-29.*

---

## The failure

Align's founding rule, written in v1 and never repealed:

> **A menu is a decision, and decisions are the thing being removed.**

Here is what the app actually asked a student to get through before one minute
of study:

| Screen | Elements |
|---|---|
| Onboarding | 3 |
| Resume card (auto-starts in 1.5s) | 1 |
| Picker, top level | 6 |
| Picker, track level | 11 |
| Mood question | 3 |
| Hand-off: goal field | 1 |
| Hand-off: review card | 2 |
| Hand-off: first move + 4 chips | 5 |
| Hand-off: obstacle field | 1 |
| Hand-off: confirm | 1 |
| **Total** | **34** |

Thirty-four. Every one of them defensible on its own, every one of them added by
a release that never removed anything. **This is not a psychology problem, it is
an arithmetic one.** An app that costs thirty-four decisions to reach the work is
not a door, it is a corridor — and a student who is already avoiding studying
will avoid a corridor.

Worse, several of those decisions are *asked at the worst possible moment*. The
mood question ("Buzzing / Foggy / Wound up") is put to somebody before they have
done anything, and requires them to introspect at the exact moment introspection
is what they are trying to escape. The resume card starts a protocol on its own
after 1.5 seconds — the app taking an action the person did not ask for is the
single most confusing thing it did.

---

## The rule

> **Two required interactions. One before the work, one after.
> Everything else is optional, silent, or gone.**

Not a guideline. A test asserts it (`test/flow_test.dart`), and any release that
adds a third required interaction fails the build.

What "required" means: an element the person *must* engage with to reach the
next state. A pre-filled field they can leave alone is not required. An offer
they can ignore is not required. A settings dot is not required.

---

## The new flow

```
   START                WARM-UP                 PLAN            BLOCK       CLOSE
┌───────────┐      ┌──────────────┐      ┌──────────────┐    ┌───────┐  ┌─────────┐
│ What are  │      │  settle      │      │ First move?  │    │       │  │ One     │
│ you       │ ───► │  sharpen     │ ───► │ [pre-filled] │───►│ dark  │─►│ thing   │
│ working   │      │              │      │              │    │       │  │ you can │
│ on?       │      │  no taps     │      │  ▸ I'm ready │    │ quiet │  │ say now │
│ [_______] │      │  at all      │      │              │    │       │  │         │
│  ▸ Begin  │      └──────────────┘      └──────────────┘    └───────┘  └─────────┘
└───────────┘
  1 required            0 required           1 required          0          1 offered
```

**Start.** One field, one button. The field is pre-filled with what you typed
last time, so the common case is *press Begin*. The router reads the field and
picks the warm-up silently — the protocol is never presented as a choice,
because "which of our twenty-two names describes my afternoon" is our problem,
not the student's. Type nothing and Begin still works.

**Warm-up.** Runs itself. Not one tap is required from end to end. It announces
each phase with a sound and a haptic and it gets out of the way. The mood
question is gone; in its place, the breath phase carries one offer — *"Take the
long way"* — that is there if you tap the screen and invisible if you do not.
An offer costs nothing. A question costs a decision.

**Plan.** One line, **pre-filled with a real first move** matched to what you
typed at the start. Zero typing required, and one keystroke replaces it — the
generation effect says a self-written plan beats a given one, but a given plan
beats no plan by far more, and nobody writes into an empty box at 11pm. The
obstacle field is behind one word and appears only from the fourth session.

**Close.** One question, and *offered* — "nothing comes to mind" has always been
a first-class answer and still is.

---

## What moved, and where it went

| Was | Now |
|---|---|
| Mood question, before anything | An offer inside the breath phase, invisible unless tapped |
| Resume card that auto-starts | Gone. The start field remembers instead; nothing runs unasked |
| Picker with 22 protocols, two levels | The router decides. The library is one line under the button, for anyone who wants it |
| Goal field in the hand-off | Gone — the thing typed at Start *is* the goal. Asking twice was duplication introduced in v5.2 and never removed |
| Review card in the hand-off | Moved into the warm-up, where it replaces the activation drill on the study track. Retrieving your own material is a better warm-up for studying than a spatial puzzle, and it costs no extra screen |
| 4 first-move chips | One pre-filled suggestion, with *another* to cycle |
| Ledger row on the picker | Settings |

Nothing was deleted for being wrong. Everything above still works and most of it
is still there — it is *sequenced* differently, and the difference between an
offer and a question is the whole redesign.

---

## Sound and haptics: the map

Every state change is announced in two channels. This is not decoration — it is
what lets the warm-up require no taps: if nothing is asked of you, something has
to tell you where you are. Silence plus stillness reads as a frozen app.

| Moment | Sound | Haptic |
|---|---|---|
| Begin pressed | `enter` | medium |
| Breath, top of the inhale | `breath_in` | selection |
| Breath, bottom of the exhale | `breath_out` | selection |
| Second inhale of a sigh | `sigh_top` | light |
| Phase change | `settle` | medium |
| Activation cell shown | `cell` | selection |
| A trial lands | `tick` | light |
| Plan committed | `commit` | heavy |
| **The door closing** | `close` | medium ×2, 90 ms apart |
| Segment mark, mid-block | *silent* | tick |
| Block ends | `enter` | medium |
| Retrieval saved | `commit` | light |

Two rules hold this together, and both predate v6:

- **Align mixes and never takes audio focus.** Half of the people opening a
  study app are already playing something.
- **The mid-block mark is silent.** It is the only cue that arrives while the
  person is working, and a sound there is an interruption rather than a mark.

The double pulse on the door closing is the one deliberate flourish in the app.
It is a latch, it happens once per session, and it is the moment the phone is
supposed to go down.

---

## What this is not

It is not a rewrite. The engines are untouched — 4,400 lines of drills,
staircase, protocol repository, ledger, review schedule, intent router and
session shape, all tested, all of which compiled clean on the first attempt.
**v6 replaces the 2,200 lines of flow sitting on top of them**, which is where
every one of the thirty-four decisions lived.

The psychology did not change either, because the psychology was never the
problem. Implementation intentions, task-set reconfiguration, attention
residue, proximal goals, post-testing, successive relearning, the physiological
sigh — all still here, all still cited. They were simply buried under an
interface that asked thirty-four questions before it let anybody use them.
