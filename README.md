# Align

**A warm-up that hands you off into the thing you are about to do.**

You do not walk into a gym and attempt a max lift cold. Align is the working set
before the working set: a short, fixed routine that lowers arousal, brings the
relevant system online, and ends by making you name one thing and the first move
towards it. Then the phone goes down and the app locks itself out.

Two tracks. **Study** warms up working memory before you read or revise.
**Sport** warms up whatever the next hour actually asks of you — predicting a
bounce, reacting to a light, holding a target, keeping three of eight things in
mind at once. Eleven sports ship; protocols are data, so a twelfth is a JSON
edit rather than a screen.

The evidence line this product does not cross: **Align is a routine, not
training.** Pre-performance routines have solid effect sizes and are not
moderated by what the routine contains. Perceptual drills transferring to real
sporting performance is a much weaker claim, and we do not make it.

Full rationale and citations: [`DESIGN_DOC.md`](DESIGN_DOC.md) (study),
[`docs/TRACKS_DESIGN.md`](docs/TRACKS_DESIGN.md) (sport),
[`docs/PRE_MORTEM.md`](docs/PRE_MORTEM.md) (what will go wrong and the answers),
[`docs/LEARNING_LAYER.md`](docs/LEARNING_LAYER.md) (what the study evidence
supports), [`docs/GAME_LAYER.md`](docs/GAME_LAYER.md) (what Align takes from
games, what it refuses, and the $2M reason),
[`docs/SESSION_SHAPE.md`](docs/SESSION_SHAPE.md) (why a block is divided the
way it is, and why it is not a Pomodoro).
Play Store copy: [`STORE_LISTING.md`](STORE_LISTING.md).

---

## Platform support

Align v1 is **Android only** (Google Play). The `ios/`, `macos/`, `linux/`,
`windows/` and `web/` folders are **unsupported scaffolds for v1**: they are not
built, tested or maintained, and nothing in the app is promised to work there.
They are kept in the tree for now and their removal is deferred (SRS CL-11).

---

## Getting it running

This package contains `lib/`, `test/` and `tool/` only — the platform folders
are generated, not checked in.

```bash
cd align
flutter create .          # generates android/ ios/ etc. around this package
flutter pub get
flutter analyze
flutter test
flutter run
```

`flutter create .` will not overwrite `lib/`, `test/`, `pubspec.yaml` or
`README.md`.

> **Not yet compile-verified.** There was no Dart toolchain in the session that
> wrote this. Content and balance are verified through the Python mirror in
> `tool/`; expect to fix first-compile errors on the first `flutter analyze`.

## Optional: the Do Not Disturb button

The lockout screen offers one button that opens the system's own Do Not Disturb
settings. Align asks for no permissions of its own — the OS does the silencing,
with the user's consent, where it belongs. The button no-ops silently until the
platform side is wired up. In `android/app/src/main/kotlin/.../MainActivity.kt`:

```kotlin
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "align/focus")
            .setMethodCallHandler { call, result ->
                if (call.method == "openDoNotDisturb") {
                    startActivity(Intent(Settings.ACTION_ZEN_MODE_PRIORITY_SETTINGS))
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
```

No internet permission is needed or requested. The app works in airplane mode,
which is where it should be used.

## What the pieces do

| Path | What lives there |
|---|---|
| `lib/core/protocol.dart` | Protocol model, and the loader that enforces the invariants now living in JSON. |
| `lib/ui/protocol_runner.dart` | Runs any protocol. One ticker drives every slot so they cannot drift. |
| `lib/core/staircase.dart` | 1-up/2-down calibration, and the personal-median tracker INV-6 restricts comparison to. |
| `lib/drills/` | The eleven engines. Pure logic, no Flutter import, all testable without a device. |
| `assets/data/protocols.json` | Every protocol. Adding a sport is a content edit. |
| `lib/core/clock.dart` | Injectable time. Every timing test runs on a `FakeClock`. |
| `lib/grounding/breath_pacer.dart` | Raised-cosine breath curve; 6 breaths/min when wired, even tempo when foggy. |
| `lib/grounding/tap_scorer.dart` | Turns twelve taps into exactly one number the user never sees. |
| `lib/activation/corsi_engine.dart` | The span ladder. Bounded by success, never by failure. |
| `lib/lockout/lockout_service.dart` | Self-lockout, with an exit that always works. |
| `lib/core/first_moves.dart` | The one-tap suggestions and the fluency guard. The learning layer's whole surface. |
| `lib/core/strings.dart` | Every user-visible string. Scanned by a test. |
| `lib/core/motion.dart` | Durations and curves, grouped by what the movement is. Nothing overshoots. |
| `lib/core/audio.dart` | Ten cues, mixed never exclusive. Synthesised by `tool/make_audio.py`. |
| `lib/core/session_shape.dart` | How a block divides into proximal segments, and when a break is earned. |
| `lib/core/cue.dart` | One notification a day. Read the rules before touching it. |
| `platform/` | Widget, Do Not Disturb channel and manifest entries. Copy once after `flutter create .`. |
| `lib/core/ledger.dart` | What you were able to say at the end of a block. The streak mechanic, pointed elsewhere. |
| `lib/ui/fx/atmosphere.dart` | Aurora, grain and vignette. The whole depth budget. |
| `tool/check_dart.py` | Bracket balance and duplicate arguments, for a session with no Dart toolchain. |
| `tool/simulate_ladder.py` | 32 000 simulated Phase 2s. Run it after touching the ladder. |

## The rules that hold the product together

Eight invariants. If a future change breaks one, the app still runs and stops
working:

1. **A protocol runs exactly as long as it declares.** Slots must sum to the
   total; nothing can be paused, shortened or skipped. A warm-up you can cut
   short is a decision you have to keep making.
2. **The ladder never climbs past a span already missed twice.** Difficulty is
   bounded by what the player has demonstrated, never by pushing to failure.
3. **The last trial is always easier than the peak.** Peak–end: if Phase 2 ends
   on a miss, the whole warm-up is remembered as "the thing I'm bad at", and
   that is what gets carried to the desk.
4. **No string judges the person, and nothing is ever red.** Enforced by
   `test/copy_test.dart`, which also bans *dopamine*, *detox*, *cure*, *treat*,
   *ADHD* and *anxiety* — claims we do not make, in the app or the listing.
5. **No global comparison** (INV-6). Reaction time is shown, and only against
   this person's own recent median. No grid average, no percentile, no other
   human.
6. **No performance claim** (INV-7). Align prepares; it does not train. The
   evidence that perceptual drills transfer to real sporting performance does
   not support the claim, and a pre-performance routine does not need it.

7. **Nothing accumulates except what you learned.** No streak, no XP, no
   league, no chart. The Ledger holds sentences, and a gap costs nothing. See
   `docs/GAME_LAYER.md` for why this is the moat rather than the handicap.
8. **The app never lectures.** Informing students about better technique is
   documented as insufficient on its own, so there is no tutorial and no tips
   screen. There is one dim line under one field, and four suggestions that
   make the good move cost a single tap.

And one product rule that is not in code: **no streaks, ever.** A streak turns
a tool into an obligation, and a broken streak is a reason to delete the app.
This has to work equally well on day one and after a six-week gap.

## Testing

```bash
flutter test          # 12 suites
python3 tool/check_dart.py lib    # structure, before you have a toolchain
python3 tool/make_audio.py        # regenerate the sound pack
python3 tool/simulate_ladder.py
```

## Before you ship

- [ ] `flutter analyze && flutter test` clean
- [ ] Play it at 11pm when you actually don't want to study. That is the only
      real test of whether the hand-off works.
- [ ] Check the breath tempo against a metronome on a real device — the ticker
      is frame-driven and a 60 Hz assumption would drift.
- [ ] Six audio files if sound ships (see `DESIGN_DOC` §5, rule 7)
- [ ] Privacy policy URL — the app collects nothing, but Play still requires the
      Data safety form and a policy link
- [ ] 12 testers, 14 continuous days, for production access
