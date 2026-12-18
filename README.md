# Pocket Pack · Sort & Fit

An offline, portrait Android puzzle about fitting everyday objects into small spaces. Working title only. The default entry point is still the starter project.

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

Install Flutter with its bundled Dart SDK and Android SDK. From the project root, run the following with an Android emulator running or a USB debugging device connected.

```sh
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

The default run command targets the scaffold. Production features remain planned.
