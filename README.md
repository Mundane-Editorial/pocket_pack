# Pocket Pack · Sort & Fit

An offline, portrait Android puzzle about fitting everyday objects into small spaces. Working title only. The default app opens **Weekend Getaway**, a playable 6×6 suitcase. Choose **Open suitcase** to start or resume.

## P3 · How to play

Fit all six items around the two blocked spaces. Drag from the tray with the preview above your finger, or select a piece and tap its top-left anchor. Rotate changes the selected shape. The bottle must stay upright. Select a packed piece to move it. Undo is free, and restart requires confirmation.

Tap Hint and then a highlighted cell for a verified placement. Try for three stars in six moves without hints. There is no timer limit. Progress saves locally, including on pause. The single teaching level uses temporary icons and an in-code object set pending P4 content loading.

## P1 interactive prototype

Run `flutter run -t lib/prototype.dart` after setup. See the [screen map and test guide](docs/P1_PROTOTYPE.md) for the in-memory demo. Run `flutter test test/prototype_test.dart` to check the interaction flow.

## P0 planning baseline

Start with [market findings and name screen](docs/RESEARCH.md), [game design](docs/GAME_DESIGN.md) and [scope and acceptance](docs/REQUIREMENTS.md). Run the [paper playtest](docs/PLAYTEST.md) before locking the interaction.

| Area | Contracts |
| --- | --- |
| Gameplay | [Rules](docs/GAME_MECHANICS.md) · [Architecture](docs/ARCHITECTURE.md) |
| Data | [Levels](docs/LEVEL_FORMAT.md) · [Storage](docs/DATABASE_SCHEMA.md) |
| Presentation | [UI](docs/UI_GUIDELINES.md) · [Rights](docs/ASSET_LICENSES.md) |
| Business | [Monetization](docs/MONETIZATION.md) · [Privacy draft](docs/PRIVACY_POLICY.md) |
| Verification | [Tests](docs/TEST_PLAN.md) · [Release](docs/RELEASE_CHECKLIST.md) · [Changes](CHANGELOG.md) |

## Development

Install Flutter with its bundled Dart SDK, the Android SDK and a full JDK 17. Set `JAVA_HOME` to the JDK directory and check `"$JAVA_HOME/bin/javac" -version` before building. From the project root, run the following with an Android emulator running or a USB debugging device connected.

```sh
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Use Flutter 3.50.3 and the committed dependency lockfile for parity with CI. Run `flutter build apk --debug` for the Android debug package. The application ID remains provisional.
