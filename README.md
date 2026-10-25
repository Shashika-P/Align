# Align

An offline Android study-session companion. Before a study block you confirm one
first move; after it you write one sentence of your own. Everything in between
serves those two moments. Earlier sentences are asked again later.

The requirements are in [`docs/srs/`](docs/srs/00-index.md) (start with
`00-index.md`). [`CLAUDE.md`](CLAUDE.md) is the short version for working on the
code. If this file and the SRS disagree, the SRS wins.

## Platform support

Align v1 is **Android only** (Google Play). The `ios/`, `macos/`, `linux/`,
`windows/` and `web/` folders are **unsupported scaffolds for v1**: they are not
built, tested or maintained, and nothing in the app is promised to work there.
They are kept in the tree for now and their removal is deferred (SRS CL-11).

## Getting it running

```bash
flutter pub get
flutter analyze
flutter test
python tool/check_dart.py
flutter run
```

The three checks (`flutter analyze`, `flutter test`, `python tool/check_dart.py`)
are the definition of done for every work package. `android/` is checked in;
`platform/README.md` records what the native side holds and why.

A fresh clone needs the Gradle wrapper regenerated: `gradle-wrapper.jar`,
`gradlew` and `gradlew.bat` are ignored by `android/.gitignore`. Run
`flutter create .` once (it leaves `lib/`, `test/` and `pubspec.yaml` alone) or
`gradle wrapper` inside `android/`.

The app asks for `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` only (the
optional daily reminder). There is no `INTERNET` permission, no account and no
analytics; `test/manifest_test.dart` enforces it. Build a release
(`flutter build apk --release`) and re-run that test before a release gate.

## Layout

| Path | What lives there |
|---|---|
| `lib/domain/` | Pure Dart: the session state machine, plan and closing rules, the re-ask ladder, AgeProfile, the ports (clock, store, audio, haptics, notifications) and the flag list. No Flutter. |
| `lib/data/` | The v4 record, its stores, and the one-way v3 to v4 migration. |
| `lib/platform/` | Adapters behind the ports: audio, haptics, the screen lock, the reminder notification, `SystemClock`, `PrefsStore`. |
| `lib/ui/` | Screens (`ui/session/`), the neutral theme, motion, the string registry (`copy.dart`), settings, and the background effect (`ui/fx/`). |
| `lib/app.dart`, `lib/main.dart` | The composition root. |
| `assets/data/age_profile.json` | The one AgeProfile that ships (block length, closing format, re-ask cap). |
| `assets/audio/` | Seven tones synthesised by `tool/make_audio.py`. |
| `tool/check_dart.py` | A structural check for Dart sources. |
| `test/` | Includes the enforcing tests: layer map, copy-lint, manifest allowlist, no-streak, flow-walk, aggregate denylist. |

## The rules that hold the product together

Stated in full in `docs/srs/10-constraints.md` and summarised in `CLAUDE.md`.
Tests enforce them; none depends on memory.

- No judging copy, nothing red, no exclamation marks; no performance claim.
- No comparison with anyone. A number is only ever the person's own, and nothing
  is summed, counted or averaged across entries or sessions.
- No streaks, points, levels or leaderboards.
- At most two required interactions: one before the work, one after.
- A working exit on every screen. The app locks only itself and says so.
- A re-ask rung rises only after "I remembered it".

## Documents

[`docs/DOC_AUDIT.md`](docs/DOC_AUDIT.md) says what each document is today (kept,
updated, superseded or archived). The sport track is preserved in the git tag
`sport-track-v7`; the home shortcut and widget were removed in WP9 and are
recoverable from that tag and `srs-wp7`. Play listing: [`STORE_LISTING.md`](STORE_LISTING.md),
with its claim table in [`docs/STORE_CLAIMS.md`](docs/STORE_CLAIMS.md). Feature flags:
[`docs/FLAGS.md`](docs/FLAGS.md).

## Before you ship

See the WP10 release checklist (`docs/srs/16-release-arch.md`, RC-07). Not yet
done: the release merged-manifest check after the WP9 dependency removals, a
device build after the WP9 file moves, the privacy policy URL, and the Play
declarations.
