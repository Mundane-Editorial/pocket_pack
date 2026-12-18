# Planned boundaries

Flutter screens own navigation, accessible controls and settings. Flame renders the board and translates pointer coordinates into candidate commands. Riverpod provides session state and injects repositories. Neither rendering nor widgets decide validity.

Pure Dart owns level parsing, masks, validation, command history, scoring, deterministic generation and solving. A session controller serializes commands, rejects stale gestures and publishes immutable snapshots. The solver uses the same rules and discards results if the session revision changed.

SQLite repositories own durable progress. Commit the session and related grants together before displaying a reward. On failure retain the last durable snapshot and offer retry. Pause input and sound on backgrounding. Preferences store settings only. Wrap ads and optional telemetry behind replaceable adapters with offline defaults. No server dependency.

## P2 implementation

The default entry point creates a Riverpod scope. GoRouter serves Home at `/` and the board at `/game`. Both await the same startup provider. A failed load exposes a retry without clearing local data. The sound toggle writes a SharedPreferences setting. Audio playback and optional services remain separate interfaces.

The local library reads the profile balance from SQLite and the first board from the Flutter asset bundle. SQLite migration 1 creates a single profile with 100 coins. Migration 2 adds level progress. Further tables belong to P5. Migrations run in order, with foreign keys enabled and destructive downgrades refused.

The P2 board fixture supplies only metadata, dimensions and blocked cells. Level parsing is pure Dart. Flame draws this data inside a controlled GameWidget. P3 will introduce a session and commands. P4 will validate complete object definitions. The standalone P1 demo and its temporary wallet never write to production storage.

## P3 · Playable session

The route injects the SQLite save repository. The gameplay screen owns one pure Dart Session. Flame draws the suitcase under a Flutter touch and preview layer. UI state holds the selected inventory orientation and finger position. Only the session accepts moves and decides completion. No motion is required to play. A tap on a highlighted hint applies its placement.

The board derives occupancy from committed moves. A zone limits allowed cells. Compartments require every occupied cell to belong to one common compartment. The weekend fixture exercises a restricted upright item. A bounded search over 36-bit masks looks for a continuation from the current board. A missing suggestion leaves the hint count unchanged and offers undo. P4 will extend this search for generated content.

SQLite migration 3 adds one snapshot per level for the single local profile. Version 1 snapshots retain successful moves still in history, cumulative move count including undone moves, hints and elapsed play time. Restore replays history through the validator. Unreadable snapshots require explicit replacement. Completion and best results share a transaction. Coin rewards are deferred to P5.
