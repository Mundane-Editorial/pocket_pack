# P1 · Interactive design study

Run `flutter run -t lib/prototype.dart` on a connected Flutter target. The default app stays separate. Close and relaunch the demo to reset all progress.

## Screen map

| Entry | Interaction and outcome |
| --- | --- |
| Splash → welcome | Simulated loading. Try the practice bag or skip to Home. Replay via Settings. |
| Home → Chapters | Inspect three chapters of ten slots. Each win unlocks the next slot. Switching away from an unfinished level asks for confirmation. |
| Home → Play or Continue | Place a camera, book and bottle on the 4×4 study board. Each packed item leaves a check in its tray slot. |
| Pack → Pause | Resume, confirm restart or go home. Continue restores the campaign layout in memory. Practice and Daily use separate temporary layouts. |
| Pack → Packed! | See stars and new coins. Replay, advance or return home. Bonus demonstrates an unavailable ad without blocking play. |
| Home → Daily puzzle or Achievements | Inspect reset time, a sample streak and earned badges. The daily puzzle can pay once per demo run. |
| Home → Shop | Preview Sunset, cancel or confirm a 50-coin purchase, then switch the tray accent. |
| Home → Settings | Toggle sound, haptics and menu motion. Inspect privacy or trigger a simulated save error without clearing progress. |

## Walkthrough

1. Try packing. Drag the camera over the lower right square. The cross and rejection message should appear. Release and verify the count stays at three.
2. Drag it to the top left. Rotate the selected book and tap the third square in the top row. Place the bottle in the fourth square to finish practice.
3. Start level one. Try Hint, Undo after placement, then pause and return home. Continue and finish the bag. Check that replay awards no duplicate first-clear coins.
4. Compare the smallest screen with a tall phone. Observe finger occlusion, recognition of the selected item and whether the remaining count makes sense without coaching.

## Boundaries

This study uses the P1 palette, Material icons and platform typography. The camera is 2×2, book 2×1 and upright bottle 1×2. The pointer targets the upper left cell. Only the book changes footprint. Rotate previews a new orientation until placement. Hint highlights a locally valid anchor without solving or charging. The shop price is reduced to exercise purchase confirmation immediately.

All slots reuse the same fixture. Stars, coins, simulated loading, daily state and errors demonstrate presentation only. Sound and haptics switches store preferences in memory. No SDKs, real ads, database, audio, daily scheduler or production assets are involved. P3 targets a 6×6 board. Physical-device and prospective player observations are still pending.
