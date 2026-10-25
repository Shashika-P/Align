# The first build

> **Status (WP9 audit, 2026-10-25): superseded.** Describes a first build with no compiler. The app now builds and tests clean (`flutter analyze`, `flutter test`, `tool/check_dart.py`); `README.md` has the current steps. See `docs/DOC_AUDIT.md`.

*Twenty thousand lines of Dart that have never been through a type checker.
Written 2026-08-29 for v5.4.*

---

## What you are walking into

Be clear-eyed about this: **every line of this app was written without a
compiler.** Verification so far has been structural — a bracket, duplicate-
argument and missing-import checker, Python mirrors of every engine, string and
reference graph scans. That has caught ten real defects. It cannot catch a type
error, a wrong named argument, or an API that changed in a package version.

So the honest expectation for `flutter analyze` on the first run is **tens of
errors, not zero**. That is not a bad sign. Nearly all of them will be
mechanical — a nullable where a non-null was wanted, an argument renamed in a
package update — and each is a one-line fix.

**The plan is: get the list, send it to me, I fix it.** Do not grind through
them by hand. Steps 1–5 below get you the list.

---

## Step 1 — Install Flutter (once)

You need the Flutter SDK. For `analyze` and `test` that is *all* you need — no
Android Studio, no emulator, no JDK.

1. Download the Flutter SDK for Windows from **flutter.dev/docs/get-started/install/windows**
2. Unzip to a path with **no spaces and not inside Program Files** — e.g.
   `C:\src\flutter`
3. Add `C:\src\flutter\bin` to your PATH (Start → "Edit environment variables
   for your account" → Path → New)
4. Open a **new** terminal and check:

```powershell
flutter --version
```

`flutter doctor` will complain about Android toolchain and Visual Studio. **For
steps 2–5, ignore all of it.** You only need those for Step 6.

---

## Step 2 — Generate the native folders

From the repo root (`D:\Personal Projects\Mobile Apps\align`):

```powershell
flutter create . --org com.align --project-name align
```

This writes `android/`, `ios/` and friends. It will not touch `lib/`, `test/`
or `assets/` — those are yours and they already exist.

> If it asks to overwrite anything in `lib/`, stop and tell me. It should not.

---

## Step 3 — Wire the native side

```powershell
dart run tool/bootstrap.dart
```

This does everything in `platform/README.md` for you: copies the widget's
Kotlin and layouts, merges the three strings, adds the `<receiver>`, the
`alignwidget://quick` deep link, `POST_NOTIFICATIONS`, portrait lock, the Do
Not Disturb channel in `MainActivity.kt`, and core-library desugaring in
Gradle — in whichever of `build.gradle` / `build.gradle.kts` your Flutter
generated.

It is idempotent, so re-running after a `flutter clean` is safe. Use
`--dry-run` first if you want to see what it would touch.

Doing this by hand is eight file operations and four XML insertions, and the
failures are silent: a missing `<receiver>` does not error, the widget just
never appears in the picker and you lose an evening.

---

## Step 4 — Dependencies

```powershell
flutter pub get
```

**This is the first place it can genuinely fail**, and the failure is
informative rather than alarming. The pubspec pins nine packages at versions
chosen without access to pub.dev. If any are wrong you will get a clear
resolution error naming the package and the acceptable range.

If that happens:

```powershell
flutter pub upgrade --major-versions
```

Then send me what changed — a package that jumped a major version may have
renamed something the Dart code calls, and I would rather know than guess. The
most likely candidates are `flutter_local_notifications` (which changes its
scheduling API regularly) and `home_widget`.

---

## Step 5 — The two commands that matter

```powershell
dart fix --apply
flutter analyze
flutter test
```

**Run `dart fix --apply` first.** `analysis_options.yaml` turns on
`prefer_const_constructors` and `require_trailing_commas`, neither of which has
ever run over 13,000 lines of Dart. Without this you will get several hundred
mechanical lints burying the twenty real errors. `dart fix` resolves both
classes automatically and leaves the real problems standing alone.

Then **send me the full output of `flutter analyze` and `flutter test`.** Paste
it whole, errors and all. That is the fastest path from here to a running app,
and it is the thing I have been unable to do for six versions.

---

## Step 6 — Run it on a phone

Only once analyze and test are clean.

For this you *do* need the Android toolchain: install **Android Studio**, open
it once, let it install the SDK, then run `flutter doctor --android-licenses`
and accept them all.

On the phone: Settings → About phone → tap **Build number** seven times →
Developer options → **USB debugging** on. Plug it in, tap "Allow" on the
prompt, then:

```powershell
flutter devices
flutter run
```

`flutter run` gives you hot reload — press `r` after an edit and the change
appears without losing state. It is the difference between an evening of
iteration and an evening of waiting.

---

## What I expect to break, in order

These are the places I would look first, because they are the parts that were
never run and could not be reasoned about from a text editor:

1. **`pursuit_view.dart` — the gyroscope axis mapping.** Which way the ball
   moves when you turn the phone is a sign convention I had a 50% chance of
   getting right, and it is different in portrait on some devices. If the ball
   runs away from your turn instead of tracking it, that is one minus sign.
2. **`occlusion_view.dart` — `timingBandMs = 120`.** A number chosen on paper.
   It decides whether "you read the timing right" is generous or impossible. It
   will need to be felt and adjusted.
3. **Package API drift** — see Step 4.
4. **The audio pack.** Ten WAVs generated by `tool/make_audio.py`. If they are
   silent or clipped on a real speaker, regenerate with
   `python3 tool/make_audio.py`.
5. **Text overflow at 1.3× scale.** The app promises to honour text scaling to
   1.3 and that promise has never been rendered. Turn font size to maximum in
   Android settings and walk through every screen.

---

## After it runs: the two weeks that matter more than the code

From `docs/GAME_LAYER.md`, unchanged and still true:

1. **Live with it for two weeks.** Nothing below matters until the app has been
   used at 11pm by someone who did not want to study — and you are that person.
   Use it for your own coursework. If it annoys you once, that is a bug report
   from the most qualified tester you have.
2. **The 20-person diary study** (`docs/PRE_MORTEM.md`). One question now gates
   two features: *does anyone actually type into the closing retrieval, or does
   everyone tap "nothing comes to mind"?* If it is the latter, the Ledger stays
   thin, v5.3 has nothing to schedule and v5.4's finish path earns nothing.
3. **Twelve testers, fourteen continuous days** — the Play production gate. Not
   optional and not skippable; start recruiting during week one, because the
   fourteen days are consecutive and the clock does not start until you have
   twelve.

---

## Quick reference

```powershell
flutter create . --org com.align --project-name align   # once
dart run tool/bootstrap.dart                            # once (idempotent)
flutter pub get
dart fix --apply
flutter analyze
flutter test
flutter run                                             # needs Android SDK

flutter clean                                           # when Gradle misbehaves
python3 tool/check_dart.py lib                          # the structural check
```
