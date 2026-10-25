# The Game Layer

> **Status (WP9 audit, 2026-10-25): superseded in part; defect recorded (OQ-022).** No streak, XP, points or leaderboard exists in the app, and the document refuses them (section 3, RJ-005). Defect: section 4 frames the Ledger as "the streak mechanic, pointed somewhere else" (an investment engine) and its sample shows "12 blocks · 9 hours", a count and sum that the never-aggregate rule forbids (CON-13, DR-08; removed in WP5). Read section 4 as history. Sections 5 to 7 describe v4 to v5.4 features and a monetization plan the SRS does not carry (OD-09). See `docs/DOC_AUDIT.md`.

*What Align takes from games, what it refuses, and what a realistic path to
scale looks like. Written 2026-08-27 for v4.0.*

---

## 1. The distinction everything else follows from

The brief was "make it addictive." Here is the one line that decides how:

> **Duolingo can gamify because the app *is* the learning. Align is the door to
> the room.**

Duolingo's streak works because every day it pulls you back, you do the thing
it exists to make you do. Their DAU went from about 5 million to 40 million on
retention engineering rather than acquisition spend, and the streak is the
load-bearing piece.

Align is not the learning. It is ninety seconds of breathing and a plan, and
then it locks itself. **Every unit of engagement the warm-up wins is a unit
stolen from the studying.** An Align that people compulsively open has failed
at the only thing it does.

So "addictive" splits into two things, and they get opposite answers:

| | Verdict |
|---|---|
| **Addictive mechanics** — streaks, XP, coins, leagues, loss aversion aimed at *opening the app* | **No.** Documented to produce shame in exactly this audience, and pointed at the wrong behaviour. |
| **Addictive craft** — how it looks, sounds, moves and answers your finger | **Yes, without limit.** This is what "way too basic" actually meant, and it costs the product nothing. |

Everything in v4.0 comes out of that split.

---

## 2. What v4.0 took from game development

Games have spent forty years learning how to make a screen feel like a place.
None of it is gamification.

**Sound is the most underused feedback channel.** It was also the largest single
gap in Align: three versions with no audio at all. There are now ten
synthesised tones (`tool/make_audio.py`), all drawn from **one pentatonic
scale** so nothing the app plays can be sour against anything else it plays, and
the whole pack is 761 KB. The one rule that mattered more than any of them:
**Align mixes and never takes audio focus.** Half the people opening a study app
are already playing something, and an app that silences their music for a 200 ms
chime is uninstalled by Thursday.

**Something under the thumb should move while it is under the thumb.** Every
tappable thing in the app now scales three per cent on press, on a sharp curve.
Games use fifteen per cent. Three is the version that reads as *responsive*
rather than as *cute*.

**Overshoot versus settle.** The old rule was "sinusoidal, never overshoots",
which kept the app calm and also kept it lifeless. The distinction that
actually matters is not speed, it is whether a thing crosses its target and
comes back. A bounce says *look at me*. A fast approach with a hard deceleration
says *this is real and it has weight*. Nothing in Align bounces; plenty of it
now arrives. `Motion.settle` covers 95% of its distance in the first half of its
duration, and a test asserts no curve in the app exceeds 1.0.

**Grain is the cheapest depth there is.** Flat dark gradients band badly on OLED,
and banding is the single most "unfinished" looking artefact a dark app can
have. One 96×96 noise tile, generated once, repeated, drifting a couple of
pixels a second at 3% opacity over an overlay blend. It costs one texture and
it is the difference between a rectangle and film.

**Layers, not colours.** Three soft aurora washes on slow Lissajous orbits, a
vertical lift, a vignette. They never resolve into shapes and are never fast
enough to notice directly. The drills change the *temperature* of that
background rather than switching a theme — the lights-out drill runs the room at
0.95 energy, the cyclic sigh at 0.0.

---

## 3. What v4.0 refused, and the $2 million reason

**Lumosity paid a $2 million FTC settlement** for advertising that its brain
games would "improve performance on everyday tasks, in school, at work, and in
athletics", and for claiming scientific studies proved it. The FTC's line was
blunt: *Lumosity simply did not have the science to back up its ads.*

That is almost word-for-word the claim `INV-7` has banned in Align's own source
since v2.0, enforced by a test that scans every string for *train, improve your,
sharper, boost, reflexes*. It was written as a matter of honesty. It turns out
to also be the difference between scaling and a consent order.

**This is not a constraint on growth. It is the moat.** Every competitor in the
cognitive-training category is one aggressive marketing hire away from that
settlement. Align cannot make the claim by construction.

Still refused, and now with a file explaining why:

| Refused | Because |
|---|---|
| Streaks, XP, coins, leagues | Aimed at app-opening, which is the behaviour we do not want more of. And the shame findings in `docs/PRE_MORTEM.md` came from precisely this audience. |
| Leaderboards, friends, study rooms | Duration comparison is the documented source of shame here. INV-6 forbids showing anyone a number that is not their own. |
| Loot boxes, variable rewards, near-misses | These work by making the *app* the reward. |
| Any performance claim | See above. |
| Push notifications as a volume game | Duolingo treats notifications as a **finite trust budget** and personalises send time to each user's own practice window. Anything else accelerates uninstalls and OS-level mutes. |

---

## 4. The Ledger: the streak mechanic, pointed somewhere else

Duolingo's streak is powerful because it manufactures **investment** —
something accumulates that you would lose by stopping. The mechanic is not the
problem. What accumulates is.

A streak accumulates **attendance**. The Ledger accumulates **sentences you were
able to write down at the end of an hour's work**.

```
yesterday
Krebs cycle nets 2 ATP per glucose, the rest comes from NADH

3 days ago
The integral was by parts — u = ln x is the trick

12 blocks · 9 hours
```

Same engine, different fuel, and it survives every rule this product has:

- **No streak.** A gap costs nothing and breaks nothing.
- **No chart, no average, no goal.** No number to optimise is no number to fall
  behind on.
- **Nothing is ever removed for inactivity.**
- **Nothing is shared, and there is nobody to compare to.**
- **It can be wiped** — a private record nobody can delete is not private.

It is also the only genuinely shareable artefact the app produces. Nobody
screenshots a streak that isn't theirs. People do screenshot a month of things
they learned.

> If a future release adds a graph to that screen, it has become the thing it
> was built to avoid.

---

## 5. What Duolingo does that Align *can* copy

Three of their four pillars transfer once you point them at the block instead of
the app:

**Repair, not perfection.** Duolingo added streak freezes because a single
missed day would otherwise collapse a habit irreversibly. Align's version is
already structural: nothing to lose, an exit on every screen, and a Ledger that
does not care about gaps. The lesson is the same — *design for the day it goes
wrong*, because that is the day people quit.

**One cue, at their time, carrying their own words.** **Built in v5.0**
(`lib/core/cue.dart`). At
the end of the first block, ask what time they usually try to study; then one
silent notification a day at that time, carrying their last plan and nothing
else. Opt-in, one tap off forever, never a badge, never "you haven't opened
Align in 3 days". It is itself an implementation intention — a specific cue
bound to a specific action — which is the same mechanism the app teaches. A
generic re-engagement push is not, and is the moment Align becomes one of the
apps it exists to replace. **One notification. Never two.**

**A widget.** **Built in v5.0.** One line — the last thing you wrote — and a tap
that opens Quick Ready. No timer, no count, no streak on it. Kotlin, layout and
manifest entries are in `platform/`, to be copied in once after
`flutter create .`.

Both launch paths are handled, which is the part that is easy to ship half of:
a cold start reads the launch URI, and a tap arriving while the app is still in
memory comes through `HomeWidget.widgetClicked`. Android keeps a recently-used
app resident for a long time, so the warm path is the *common* one — a widget
wired only for cold start would drop the person on whatever screen they left
behind, two times in three.

The fourth pillar, leagues, does not transfer and never will.

---

## 6. Ten million, realistically

Forest is the benchmark, because it is the closest thing to Align that got
there: **10M+ Play Store downloads**, founded 2014, and the growth story credits
four things — gamification, a single very simple core feature, *optional*
rewarded ads placed after the session rather than during it, and community
(a subreddit, challenges, study buddies).

Three of those four Align already has or has decided on. The first one it
deliberately does not, and that is a real cost worth naming rather than
pretending away.

**What ten million actually requires.** At category-typical rates, ten million
installs is not one thing going right. It is roughly: a listing that converts
its store visits at above category median, a retention curve good enough that
the store keeps surfacing you, and *one* channel that compounds. Forest's
compounding channel was community. Align's is more likely the Ledger and the
"why that worked" screen — the two things people screenshot.

**The honest sequencing, in order, no skipping:**

1. **Compile it, then live with it for two weeks.** Nothing below matters until
   the app has been used at 11pm by someone who did not want to study.
2. **The 20-person diary study** in `docs/PRE_MORTEM.md`. One question decides
   whether v3's learning layer is real or decorative: *does anyone actually type
   into the closing retrieval, or does everyone tap "nothing comes to mind"?*
3. **Twelve testers, fourteen continuous days** — the Play production gate.
4. **Enter the category people search.** Nobody searches "study warm up". They
   search *study timer*, *focus timer*, *pomodoro*. Lead the listing with the
   block; the warm-up is how it starts, not what it is.
5. **Then, and only then, spend on anything.**

**What would make it fail at 100k instead:** shipping without the notification
cue, so there is nothing bringing anyone back; shipping the sport track as
"training", so the listing gets reported or the FTC letter arrives; or losing
one argument internally and adding a streak, which would trade the moat for a
month of retention.

---

## 7. What is still not built

Ordered by how much each would move the number:

1. **Phase 2 mechanic rotation** — the answer to the documented three-week
   habituation curve.
2. **A real typeface.** Everything here is set in the platform default. A
   licensed variable font is roughly 200 KB and is the last obvious step
   between this and looking expensive.

**Built in v5.4: blocks that end when the work does.** A fifth block choice with
no length on it — the hand-off asks what *done* looks like, the number counts up,
and the silent mark keeps arriving. `docs/UNTIL_ITS_DONE.md`.

**Built in v5.3: spaced retrieval of the person's own sentences.** The closing
line from an earlier block comes back once, in the hand-off, on a schedule with
four levels and no possible backlog. `docs/RELEARNING.md`.

**Built in v5.2: the target field.** One line at the top of the picker replaces
the menu for anyone who already knows what they are about to do — an offline
keyword router, 419 terms, no network. `docs/INTENT_ROUTER.md`.

**Built in v5.1: the "why that worked" screen** (`lib/ui/why_screen.dart`).
Three passages on task-set reconfiguration and attention residue, offered once
after the first finished block and permanently available in settings after
that. It ends on *"Nothing about you changed. The switch happened somewhere it
cost less"* — the only account of itself INV-7 permits, and the reason a test
now guards that sentence. Building it also moved the cue question to the second
block, so the two post-block screens stop landing on the same evening.

---

## Sources

- Duolingo retention teardown — 5M → 40M DAU on retention engineering; streak
  repair mechanics; notifications as a finite trust budget; cohort-matched
  leagues; widgets as one-tap re-entry.
  [vmobify](https://vmobify.com/blog/how-duolingo-grew) · [StriveCloud](https://www.strivecloud.io/blog/gamification-examples-boost-user-retention-duolingo)
- **FTC v. Lumos Labs (Lumosity), 2016** — $2M settlement for claims that brain
  training improves performance "in school, at work, and in athletics";
  order requires competent and reliable scientific evidence for any future
  claim.
  [FTC press release](https://www.ftc.gov/news-events/news/press-releases/2016/01/lumosity-pay-2-million-settle-ftc-deceptive-advertising-charges-its-brain-training-program) · [FTC case file](https://www.ftc.gov/legal-library/browse/cases-proceedings/132-3212-lumos-labs-inc-lumosity-mobile-online-cognitive-game)
- Forest — 10M+ Play downloads; optional rewarded ad after the session;
  community as the compounding channel.
  [Growth analysis](https://medium.com/@heiko.damaske_86475/how-did-the-forest-app-do-it-673a5976f7b) · [AppSamurai case study](https://appsamurai.com/blog/mobile-app-success-story-forest-by-seekrtech/)
- Game feel and juice — input responsiveness windows under 150 ms, hit-stop at
  40–80 ms, easing on everything, and sound as the most underused juice channel.
  [Guide](https://egmatic.com/blog/how-to-make-your-game-feel-good) · [Game Developer](https://www.gamedeveloper.com/design/squeezing-more-juice-out-of-your-game-design-)
- The counterweight, worth reading before adding any more polish: juice as a
  crutch, and exaggerated feedback as a design problem in its own right.
  [Wayline](https://www.wayline.io/blog/the-juice-problem-how-exaggerated-feedback-is-harming-game-design)
