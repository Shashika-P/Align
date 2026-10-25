# Align — Pre-Mortem

> **Status (WP9 audit, 2026-10-25): kept as history.** Written before any user touched the app; its failure modes still inform the SRS but its answers refer to removed features (Mood, drills, widget, streak complaint #10 stays valid: the app has no streak). Not re-audited line by line. See `docs/DOC_AUDIT.md`.

*Written 2026-08-22, before a single user has touched it.*

The exercise: assume Align shipped, got 20,000 installs, and settled at 3.1
stars. Work backwards and write the reviews people left. Then answer each one
in the design instead of in a reply.

Every claim below is marked **[documented]** (traceable to a study or a public
review corpus) or **[inferred]** (my read of the mechanism, not measured).
Sources at the end.

---

## The competitive graveyard, by mechanism

Not by company — by *what the app did to the user*, because that is what
carries over to Align. Each row is a mechanism Align shares or deliberately
refuses.

| Mechanism | Who does it | Its known failure mode | Align's exposure |
|---|---|---|---|
| **Gamified stake** (a tree dies, a pet is sad) | Forest, Flora, Finch, Habitica | Shame. Neurodivergent students report *comparing focus durations and feeling ashamed* **[documented — UBC]**. The stake becomes the reason to avoid opening the app on a bad day. | **None by design.** No score, no streak, no stake. This is Align's strongest structural advantage and must never be traded away for retention. |
| **Fixed-interval timer** (25/5) | Every Pomodoro app | Assumes one right way to focus; ignores time blindness; *increases* anxiety for some users **[documented — UBC]**. But: systematic breaks beat self-chosen breaks on concentration and fatigue **[documented — Biwer 2023]**. Both are true. | **High.** Align ships a fixed 45-minute block with no visible relationship to the actual task. See complaint #2. |
| **Pre-action friction** (a delay before you can open Instagram) | one sec, Opal, Clearspace | Works, then habituates: opens fall exponentially for ~3 weeks, then plateau, and the effect *does not persist beyond application* — pause the app, usage spikes on return **[documented — Haliburton CHI 2024]**. | **Very high.** Align is a friction ritual. Assume the same decay curve. See complaint #1. |
| **Hard blocking** (you cannot open the app) | Freedom, Opal, Cold Turkey | Users disable it to reach content that actually regulates them — "digital stimming" **[documented — UBC]**. Also invites bypass wars and permission scrutiny. | **None.** Align blocks nothing. Already the right call; now say so louder. |
| **Ambient audio as the product** | Brain.fm, Focus@Will, Endel | Subscription for something the user can approximate free. Value is real but hard to feel. | **None.** Sound is off by default. |
| **Commodity timer** | hundreds of free Pomodoro apps | No moat, race to zero, ad-stuffed clones. | **Medium** — as a *discovery* problem, not a product one. See complaint #8. |

---

## The reviews, ranked by (likelihood × damage)

### 1. "It was great for two weeks. Now I just tap through it." ★★

**Why it happens.** This is the single best-documented failure of everything in
Align's family. Haliburton et al. tracked 1,039 real users of a friction app
over an average of 13.4 weeks: the intervention's effect fell off exponentially
in the first three weeks and then flattened, and users who paused it saw their
old behaviour return immediately **[documented]**. A ritual whose whole power
is *interruption of automaticity* becomes automatic itself.

**Why it is worse for Align than for a blocker.** A blocker keeps working
mechanically even when you stop noticing it. Align has no mechanical effect at
all — if the user stops attending, there is nothing left.

**The answer: bounded variation.** The *structure* stays identical (that is the
ritual) while the *surface* varies enough that attention cannot fully
automate. Concretely, in priority order:

- **Phase 2 rotates between three mechanics on a fixed cycle** — Corsi path,
  symmetry completion, odd-one-out — all low-load, all span-laddered, so the
  difficulty model is untouched. Novelty lives in the mechanic, not the demand.
- **Phase 1 varies the breath ratio slightly** (4/6, 4.5/5.5, 5/5 within the
  resonance band) so the tempo is never *predicted*, only *followed*.
- **Phase 3 escalates over the first month** (see §"Progressive disclosure" in
  the roadmap) — the plan prompt gets deeper as the ritual gets shallower.

**And the honest one:** build the decay into the copy. Around session 20, one
screen: *"This works less well the more automatic it gets. Try it at a
different time of day, or take a week off — it comes back."* An app that names
its own half-life buys more trust than one that pretends it doesn't have one.
**[inferred]**

---

### 2. "Why 45 minutes? I finished in 20 and it still wouldn't open." ★★

**Why it happens.** Align's block is a wall-clock timer with no relationship to
the work. UBC's interview study found exactly this class of complaint: apps
"assume a single right way to focus" using fixed intervals, and participants
with time blindness found the timers *increased* anxiety **[documented]**.

**The tension worth being honest about.** The other finding cuts the other way:
Biwer et al. found students given systematic breaks reported better
concentration and motivation than students choosing their own break timing,
who were more fatigued and more distracted **[documented, via secondary
summary — verify the primary before quoting it publicly]**. So "let the user
decide" is not automatically kinder.

**The answer: keep the structure, free the end condition.** Two block types,
chosen at the hand-off in one tap:

- **Until the clock** (current behaviour, default)
- **Until it's done** — the block ends when the user says the first move is
  finished. No timer to fail, no clock to watch. This is precisely what UBC
  recommends: *replace timers with task-based rules* **[documented]**.

The block still has structure — you still committed, the app still refuses to
entertain you — but the finish line is the work, not the wall.

---

### 3. "It asked if it 'landed' and I said no and felt worse than before." ★★★

**Why it happens.** The return question is the one moment Align evaluates the
user. Both answers are worded as equals, which is right, but the *act of being
asked* is an evaluation. On a bad day this is the screen that gets the
one-star. **[inferred, but it is the same shape as the documented shame
finding.]**

**The answer, three parts.**

- **Ask about the block, not the person.** "How did that block go?" is a report;
  "Did it land?" is a verdict. Small wording change, different psychological
  object.
- **Make skipping frictionless and equal.** A third option with no valence:
  *"I'd rather not say."* Present from day one, not buried.
- **Never ask twice in a row after a "no."** If the last block didn't land, the
  next one ends silently. The app notices without commenting — which is what a
  good study partner does.

---

### 4. "I open it, do the three minutes, then go straight back to my phone." ★★★

**Why it happens.** Align's model ends at the doorway. The documented failure
point for study sessions is not minute zero, it's minute 15–20, when attention
residue and boredom arrive together and the app has already excused itself.
**[inferred]**

**The answer: the re-entry.** Right now, opening Align mid-block shows a black
screen and a countdown — correct, but it wastes the single highest-intent
moment in the whole product. *The person has picked up the phone and chosen
Align over Instagram.* That deserves more than nothing.

Offer one thing, and only one: **20 seconds.** Two breath cycles, then the
user's own sentence read back to them — *"When I sit down, I will open the book
to page 82"* — then straight back to black. No new content, no new decision,
nothing to consume. Re-reading one's own plan is the documented mechanism for
clearing attention residue **[documented — Leroy]**, and it costs the user
almost nothing to accept.

This is the highest-value single feature in this document.

---

### 5. "Nice idea but I couldn't tell if it did anything." ★★

**Why it happens.** No score, no streak, no chart — by design — which also
means no felt evidence. Users abandon what they can't perceive working.
**[inferred]**

**The answer: continuity, not measurement.** At the *start* of the next
session, one dim line above the mood question:

> *Last time: open the book to page 82.*

That is not a statistic. It is the thread picked back up — and it exploits the
same unfinished-goal pull that makes people return to interrupted tasks.
**[inferred, mechanism from Zeigarnik/Masicampo]**

For the small group who genuinely want proof, offer a **14-day self-experiment**
that runs entirely on-device and is never uploaded: one week with the warm-up,
one week where the app hands you straight to the plan without Phases 1–2, and
at the end it shows *your own* two numbers. Most users will ignore it. The ones
who don't will write the review that sells the app.

---

### 6. "It's just breathing and a memory game. £2.99?" ★★

**Why it happens.** The value is invisible: three minutes of nothing much,
which is exactly the design intent and exactly what makes it look thin next to
a free Pomodoro timer with a to-do list.

**The answer: charge at the moment of proof, not in a settings screen.** The
purchase prompt appears once, after a block the user said went well, phrased as
what it is — a tip for a tool that just worked, not a gate. Nothing is ever
locked. **[inferred]** For context on why volume matters: productivity apps
retain roughly 40–45% at day 1 and 13–18% at day 30, versus 3–5% day-30 for
games **[documented, secondary]** — the category is kind, but a one-time
low-price IAP still needs real install volume.

---

### 7. "Doesn't work for me — I have ADHD." ★★★

**Why it happens.** This is the population most likely to seek out a
"can't start studying" app, and the population every incumbent is documented to
serve badly **[documented — UBC]**. If Align gets this wrong it gets it wrong
loudly, in the exact communities that would otherwise be its best advocates.

**The answer, taken straight from what those users asked for.**

- **Task-based end condition** (complaint #2) — their explicit request.
- **Shorter default block available and visible** — 15 and 20 minutes added to
  the ladder; a 2024 trial reported focus improvements for ADHD users with
  *shortened* sessions and movement breaks **[documented, secondary]**.
- **Never block the calming thing.** Align already blocks nothing; make that a
  headline in the listing rather than a footnote, because it is a genuine
  differentiator for this audience.
- **Language as scaffold, not crutch.** UBC's third recommendation verbatim.
  Align's copy rules already forbid judgment; add the positive half — nothing in
  the app should imply the user will always need it.
- **A movement option in Phase 1.** One toggle: instead of tapping, stand up and
  breathe. Same tempo, same haptics, no screen.

---

### 8. "Never found it." (the review nobody writes) ★

**Why it happens.** Nobody searches "study warm up." They search *study timer*,
*focus timer*, *pomodoro*. Align's differentiation is also its
undiscoverability. **[inferred]**

**The answer: enter the category, then differentiate inside it.** The listing
should lead with the thing people search for — a study block timer — and
present the warm-up as *how it starts*, not as the category. The current
`STORE_LISTING.md` title, `Align — Warm Up to Study`, is honest and invisible.
Something closer to **`Align — Study Timer That Starts You`** keeps the promise
and enters the search.

---

### 9. "It vibrated through my whole lecture / woke my roommate." ★

Small, cheap, and the kind of thing that generates one-stars out of proportion
to its severity. Haptics are on by default and Phase 1 pulses twelve times.
**Answer:** first run offers one line — *"This uses vibration to keep time.
Fine here?"* — with a silent option. One tap, once, ever. **[inferred]**

---

### 10. "Lost my streak / lost my progress." — *the review Align will never get*

Worth stating explicitly so no future release engineers it back in. Every
retention mechanic that would produce this review is also the mechanic that
produces complaints #1, #3 and #7. **The absence of streaks is not a missing
feature. It is the product.**

Meta-analytic work on gamification is more nuanced than "it doesn't work" — it
does improve intrinsic motivation, autonomy and relatedness, while having
minimal effect on competence **[documented]**. But those gains are for engaging
people *with the gamified activity*. Here the gamified activity is the warm-up,
and every unit of engagement it wins is a unit stolen from studying. Align is
the rare case where the literature's upside is the product's downside.

---

## What to instrument (without collecting anything)

Align has no analytics and should keep none. But the team still needs answers,
so buy them honestly:

- **A 20-person diary study before launch.** Fourteen days, one WhatsApp message
  a day: *did you open it, did you study, one sentence why not.* This will find
  the habituation curve and complaint #4 faster than 10,000 anonymous installs.
- **Ship an in-app "tell us" that composes an email** the user can read and edit
  before sending. Opt-in, no telemetry, and the text arrives with context
  attached because the user wrote it.
- **Read the one-stars weekly and map each to a row in this document.** Anything
  that doesn't map is new information and deserves a design response, not a
  reply.

---

## Sources

- McGrenere, Chow & Hariadi (UBC, June 2026) — interviews with 27 neurodivergent
  students on focus apps: fixed intervals, time blindness, shame from duration
  comparison, blocked "digital stimming", recommend task-based rules and
  scaffold framing. [UBC News](https://news.ubc.ca/2026/06/focus-apps-are-failing-neurodivergent-minds-new-research-finds/) · [The Conversation](https://theconversation.com/focus-apps-are-failing-neurodivergent-minds-new-research-finds-282330)
- Haliburton et al., *A Longitudinal In-the-Wild Investigation of Design
  Frictions to Prevent Smartphone Overuse*, CHI 2024 — 1,039 users, ~13.4 weeks;
  exponential decay over 3 weeks then plateau; no persistence beyond
  application. [ACM](https://dl.acm.org/doi/full/10.1145/3613904.3642370) · [PDF](https://www.medien.ifi.lmu.de/pubdb/publications/pub/haliburton2024chi/haliburton2024chi.pdf)
- Grüning et al., *Directing smartphone use through the self-nudge app one sec*,
  PNAS 2023 — pre-action friction as a self-nudge. [PNAS](https://www.pnas.org/doi/10.1073/pnas.2213114120)
- Biwer et al., *Understanding effort regulation: comparing 'Pomodoro' breaks
  and self-regulated breaks*, British Journal of Educational Psychology 2023.
  [Wiley](https://bpspsychub.onlinelibrary.wiley.com/doi/10.1111/bjep.12593) — **read the primary before quoting; the summary used here is secondary.**
- Gamification meta-analysis, *Educational Technology Research & Development*
  2023 — gains in intrinsic motivation, autonomy, relatedness; minimal effect on
  competence. [Springer](https://link.springer.com/article/10.1007/s11423-023-10337-7)
- Mental contrasting with implementation intentions vs. positive thinking for
  academic procrastination, RCT. [ScienceDirect](https://www.sciencedirect.com/science/article/pii/S0001691825014829)
- Retention benchmarks by category (Adjust / Sensor Tower data, reported
  secondhand). [Apsteq](https://apsteq.com/blog/app-retention-benchmarks/)
- Pomodoro evidence roundup incl. Aeon & Aguinis 2021 time-management
  meta-analysis and a 2024 ADHD trial — **secondary source, verify before
  citing publicly.** [Peakflow](https://getpeakflow.pro/blog/pomodoro-technique-science)
