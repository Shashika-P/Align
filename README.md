# Align

**A three-minute warm-up that hands you off into studying.**

You do not walk into a gym and attempt a max lift cold. Align is the working set
before the working set: sixty seconds of paced breathing, ninety seconds of a
light spatial memory task to get working memory online, and thirty seconds to
write down one thing and the first move towards it. Then the phone goes down and
the app locks itself out.

Full rationale, citations and tuning: [`DESIGN_DOC.md`](DESIGN_DOC.md).
Play Store copy: [`STORE_LISTING.md`](STORE_LISTING.md).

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
| `lib/core/protocol_engine.dart` | The 180-second state machine. One ticker drives every phase so they cannot drift. |
| `lib/core/clock.dart` | Injectable time. Every timing test runs on a `FakeClock`. |
| `lib/grounding/breath_pacer.dart` | Raised-cosine breath curve; 6 breaths/min when wired, even tempo when foggy. |
| `lib/grounding/tap_scorer.dart` | Turns twelve taps into exactly one number the user never sees. |
| `lib/activation/corsi_engine.dart` | The span ladder. Bounded by success, never by failure. |
| `lib/lockout/lockout_service.dart` | Self-lockout, with an exit that always works. |
| `lib/core/strings.dart` | Every user-visible string. Scanned by a test. |
| `tool/simulate_ladder.py` | 32 000 simulated Phase 2s. Run it after touching the ladder. |

## The rules that hold the product together

Four invariants. If a future change breaks one, the app still runs and stops
working:

1. **Grounding is 60 s and activation is 90 s.** Not configurable, not skippable.
   A warm-up you can shorten is a decision you have to keep making.
2. **The ladder never climbs past a span already missed twice.** Difficulty is
   bounded by what the player has demonstrated, never by pushing to failure.
3. **The last trial is always easier than the peak.** Peak–end: if Phase 2 ends
   on a miss, the whole warm-up is remembered as "the thing I'm bad at", and
   that is what gets carried to the desk.
4. **No string judges the person, and nothing is ever red.** Enforced by
   `test/copy_test.dart`, which also bans *dopamine*, *detox*, *cure*, *treat*,
   *ADHD* and *anxiety* — claims we do not make, in the app or the listing.

And one product rule that is not in code: **no streaks, ever.** A streak turns
a tool into an obligation, and a broken streak is a reason to delete the app.
This has to work equally well on day one and after a six-week gap.

## Testing

```bash
flutter test          # 5 suites: timing, breath, ladder, lockout, copy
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
