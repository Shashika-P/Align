# Changelog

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
