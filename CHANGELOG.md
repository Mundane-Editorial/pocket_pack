# Changelog

## Unreleased · 2026-12-18

- Established the P0 design, scope, technical contracts, market review and paper playtest using the Pocket Pack development blueprint v1.0.
- Pending prospective player observations and brand clearance. No runtime changes.

### P1 · UI and interaction prototype

- Added a standalone Flutter preview with onboarding, suitcase interactions, chapter progression, daily and reward previews, shop, settings and recovery dialogs.
- Added widget coverage at 320×568, 390×844 and 430×932 logical pixels.

### P2 · Android foundation

- Replaced the counter app with a Riverpod and GoRouter shell, persisted sound preference, offline profile and Flame suitcase preview.
- Added versioned SQLite setup, board asset parsing, service interfaces, migration and navigation tests, and Android CI pinned to Flutter 3.50.3.

### P3 · Playable Weekend Getaway

- Added a six-piece suitcase with touch and tap controls, placement previews, rotation, repositioning, undo, restart, pause, hints and scoring.
- Added SQLite session recovery and best results, plus engine, database and interaction tests.
