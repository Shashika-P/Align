#!/usr/bin/env python3
"""Python mirror of lib/activation/corsi_engine.dart.

Same trick as One More Room's tool/*.py: there is no Dart toolchain in the
session that wrote this, so the balance questions are answered here and the
answers are then asserted in the Dart tests.

Questions this answers:
  1. Does a 90-second Phase 2 actually fit enough trials to warm anyone up?
  2. Where does a typical player end up, and does anyone hit the span-6 cap?
  3. Does the closing trial ever turn out to be the hardest thing in the
     session? (INV-3 — if this is ever non-zero, the peak-end rule is broken.)
"""

import random
import statistics
from dataclasses import dataclass

GROUNDING_MS = 60_000
ACTIVATION_MS = 90_000
CLOSING_MS = 15_000
CLOSING_START = ACTIVATION_MS - CLOSING_MS

MAX_SPAN = 6
MIN_SPAN = 2

REVEAL_CELL = {"buzzing": 620, "foggy": 520}
REVEAL_GAP = {"buzzing": 240, "foggy": 200}


def reveal_ms(span, mood):
    return span * (REVEAL_CELL[mood] + REVEAL_GAP[mood]) + 400


def trial_ms(span, mood):
    return reveal_ms(span, mood) + span * 900 + 700


@dataclass
class Ladder:
    start_span: int
    mood: str

    def __post_init__(self):
        self.span = self.start_span
        self.peak = 0
        self.ceiling = MAX_SPAN
        self.misses_at_span = 0
        self.hardest_shown = 0
        self.attempts = 0

    def serve(self):
        self.hardest_shown = max(self.hardest_shown, self.span)
        return self.span

    def cleared(self, span):
        self.attempts += 1
        self.peak = max(self.peak, span)
        self.misses_at_span = 0
        self.span = min(self.span + 1, self.ceiling, MAX_SPAN)

    def missed(self, span):
        self.attempts += 1
        self.misses_at_span += 1
        if self.misses_at_span == 1:
            return "watch_again"
        self.ceiling = max(MIN_SPAN, span - 1)
        self.span = max(MIN_SPAN, min(self.span - 1, self.ceiling))
        self.misses_at_span = 0
        return "settle"

    def closing_span(self):
        basis = self.peak if self.peak > 0 else self.start_span
        s = max(MIN_SPAN, min(basis - 1, MAX_SPAN))
        if self.hardest_shown and s >= self.hardest_shown:
            s = max(MIN_SPAN, min(self.hardest_shown - 1, MAX_SPAN))
        return s


def p_correct(span, ability):
    """Logistic recall probability. `ability` is the player's true span."""
    return 1 / (1 + pow(2.718281828, 1.6 * (span - ability)))


def run(ability, start_span, mood, rng):
    lad = Ladder(start_span, mood)
    t = 0
    trials = 0
    while t + trial_ms(lad.span, mood) <= CLOSING_START:
        span = lad.serve()
        t += trial_ms(span, mood)
        trials += 1
        if rng.random() < p_correct(span, ability):
            lad.cleared(span)
        else:
            outcome = lad.missed(span)
            if outcome == "watch_again":
                # The replay costs time but is nearly always cleared.
                t += trial_ms(span, mood)
                trials += 1
                if rng.random() < min(0.95, p_correct(span, ability) + 0.35):
                    lad.cleared(span)
                else:
                    lad.missed(span)

    closing = lad.closing_span()
    return {
        "trials": trials + 1,
        "peak": lad.peak,
        "hardest": lad.hardest_shown,
        "closing": closing,
        "closing_is_hardest": closing >= lad.hardest_shown,
        "time_used": t,
    }


def main():
    rng = random.Random(20260816)
    rows = []
    # Adult Corsi span is centred around 5. Model a spread either side.
    for ability in (3.5, 4.5, 5.5, 6.5):
        for mood in ("buzzing", "foggy"):
            for start in (3, 4):
                results = [run(ability, start, mood, rng) for _ in range(2000)]
                rows.append(
                    {
                        "ability": ability,
                        "mood": mood,
                        "start": start,
                        "trials": statistics.mean(r["trials"] for r in results),
                        "peak": statistics.mean(r["peak"] for r in results),
                        "capped": sum(r["peak"] >= MAX_SPAN for r in results)
                        / len(results),
                        "closing": statistics.mean(
                            r["closing"] for r in results
                        ),
                        "inv3_breaks": sum(
                            r["closing_is_hardest"] for r in results
                        ),
                        "slack": ACTIVATION_MS
                        - statistics.mean(r["time_used"] for r in results),
                    }
                )

    print(
        f"{'ability':>8} {'mood':>8} {'start':>6} {'trials':>7} {'peak':>6} "
        f"{'hit 6':>7} {'close':>6} {'INV-3':>6} {'slack s':>8}"
    )
    breaks = 0
    for r in rows:
        breaks += r["inv3_breaks"]
        print(
            f"{r['ability']:>8} {r['mood']:>8} {r['start']:>6} "
            f"{r['trials']:>7.1f} {r['peak']:>6.2f} {r['capped']:>6.1%} "
            f"{r['closing']:>6.2f} {r['inv3_breaks']:>6} "
            f"{r['slack'] / 1000:>8.1f}"
        )

    print()
    print(f"INV-3 violations across all runs: {breaks}")
    assert breaks == 0, "the closing trial must never be the hardest of the session"
    assert all(r["trials"] >= 5 for r in rows), "not enough trials to warm up"
    assert all(r["trials"] <= 14 for r in rows), "too many trials; this is a game now"
    print("Phase 1 breaths:", GROUNDING_MS // 10_000, "at 6/min (buzzing)")
    print("all assertions hold")


if __name__ == "__main__":
    main()
