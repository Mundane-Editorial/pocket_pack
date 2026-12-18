# Planned boundaries

Flutter screens own navigation, accessible controls and settings. Flame renders the board and translates pointer coordinates into candidate commands. Riverpod provides session state and injects repositories. Neither rendering nor widgets decide validity.

Pure Dart owns level parsing, masks, validation, command history, scoring, deterministic generation and solving. A session controller serializes commands, rejects stale gestures and publishes immutable snapshots. The solver uses the same rules and discards results if the session revision changed.

SQLite repositories own durable progress. Commit the session and related grants together before displaying a reward. On failure retain the last durable snapshot and offer retry. Pause input and sound on backgrounding. Preferences store settings only. Wrap ads and optional telemetry behind replaceable adapters with offline defaults. No server dependency.
