# Changelog

## 2.1.0 — 2026-08-22

The drill library is complete: eleven engines, twenty-two protocols, eleven
sports.

- **Go / no-go**, with feints for the sports where a feint means something.
  Not "lights out but harder" — a different system, and the one that matters
  when the wrong move costs more than a slow one.
- **Multiple object tracking** — divided attention for invasion sports.
  Deliberately untimed; hurrying is not the skill.
- **Tempo sync** — cadence entrainment for run-ups, stroke rates and pacing.
  Nothing here is scored and nothing gets harder; the parameter is the sport.
- **Aim and hold** — the quiet-eye drill. Drift restarts the hold silently;
  the only outcome that exists is a completed one.
- **The re-entry.** Tapping the lockout screen offers twenty seconds: two
  breaths, then your own sentence read back, then straight to black. Twice per
  block at most. The moment someone picks up the phone and opens Align rather
  than a feed was previously spent on a countdown.
- **The obstacle line.** A third hand-off field from the fourth session
  onward, composing a second if–then: *If I reach for my phone, I will come
  back to opening the book to page 82.* Closes the Wish+Plan → WOOP gap.
- Corsi's closing window now follows its slot length instead of a fixed 90
  seconds — without it, any span slot shorter than the original Phase 2 would
  quietly have stopped honouring INV-3.
- Protocols: eight study, eleven sport, three quick (including a Pressure
  protocol carrying the left-hand-squeeze instruction).

## 2.0.0 — 2026-08-22

Two tracks: Study and Sport. **Protocols are now data, not code** — adding a
sport is a JSON edit; adding a mechanic is the only thing that needs Dart.

- `ProtocolRepository` loads and validates `assets/data/protocols.json`. The
  invariants that used to live in Dart constants now live in the loader:
  slots must sum exactly to `totalMs`, every protocol ends with exactly one
  hand-off, and a scored drill needs room to close on an easier trial.
- **Lights Out** — the F1 start. Five lights, then a gap of a random
  0.2–3.0 s that cannot be timed. Under 100 ms is named as a guess, not a
  false start, because the nervous system cannot go faster.
- **Cyclic Sigh** and the **Reset** branch. Two agreeing signals offer a door;
  the app never tells anyone how they are feeling.
- **Occlusion** — the cricket drill, in its correct predictive form. The ball
  vanishes mid-flight, and at higher levels goes dark *before it pitches*.
- **Pursuit + head coupling** — gyroscope, with a thumb fallback.
- `Staircase`: 1-up/2-down, converging on ~70.7% correct, persisted per drill.
  Five manual tiers behind it, because choice is an active ingredient.
- A picker that is not a menu: a cold open resumes the last protocol behind a
  1.5 s card. Quick Ready first, then what you use, then the two tracks.
- v1.1 quick wins folded in: the continuity line, and the return question
  reworded to ask about the block rather than the person, with a
  valence-free third answer.
- New invariants: **INV-6** no global comparison, **INV-7** no performance
  claim. Both enforced in `copy_test.dart`, which now also scans
  double-quoted strings.
- Removed `ProtocolEngine` and the fixed three-phase screen — `ProtocolRunner`
  supersedes both.

## 1.0.0 — 2026-08-16

First complete build. Design doc, protocol engine, all four screens, five test
suites, ladder simulator.

- Two moods (buzzing / foggy) drive breath tempo, palette, haptics and grid speed
- Phase 1: raised-cosine breath pacer, 6 breaths/min when buzzing, 12 tap targets
- Phase 2: Corsi span ladder with a latched ceiling and a deliberately easy
  closing trial (peak-end)
- Phase 3: two-field implementation intention, held for four seconds as one
  if-then sentence
- Self-lockout with an always-available exit; optional OS Do Not Disturb handoff
- Copy test bans judging language and health claims across every source string
- 32,000 simulated Phase 2 runs: zero INV-3 violations

Not yet compile-verified — no Dart toolchain in the authoring session.
