# Verification plan · unexecuted game tests

Start with the [paper protocol](PLAYTEST.md). For Android, test a low-memory small phone at the chosen minimum OS, a midrange physical phone and a tall device on the target OS. Record model, OS, build, result and evidence. Repeat with large text, reduced motion and airplane mode.

| Exercise | Expected observation |
| --- | --- |
| Rotate asymmetric boot four times and try rotating bottle | Original mask restored and bottle unchanged |
| Drop over edge, obstacle, another piece and own prior cells | First three rejected without mutation. Legal self-overlap accepted |
| Drag with second finger, cancel, undo and restart | One active gesture, no phantom moves, initial layout after restart |
| Win with spare cells and replay with fewer hints | Best stars improve and each eligible grant occurs once |
| Solve every shipped level and force search timeout | All have verified solutions. Timeout spends nothing |
| Kill after placement, migrate old save and simulate write failure | Last durable state recoverable and balance consistent |
| Repeat daily seed, cross midnight, replay earned callback | Stable puzzle per date and no duplicate payout |
| Decline ads, lose network, mute and relaunch | Play continues and preferences persist |

## P2 physical Android smoke test

1. Select the authorized phone with `flutter devices`. Run `flutter run -d DEVICE_ID` with the default entry point.
2. On first install, confirm the 100-coin balance and Weekend Getaway title. Toggle the sound preference.
3. Open the suitcase. Check for six rows, six columns and crosses in the upper two rightmost cells. Return with Android Back.
4. Relaunch. Verify the selected preference persists and that the balance is unchanged. Restore the original preference.
5. Record device, Android version, build mode and any exceptions. This checks rendering and local bootstrap only.

### P2 result · 18 December 2026

Passed on CPH2381, Android 14, ARM64 debug build with Flutter 3.50.3 and JDK 17. Verified the 100-coin home screen, navigation to the rendered 6×6 board, both upper-right blocked cells, return navigation, and the muted setting across a cold restart. Restored sound afterward. The device build used `flutter build apk --debug --target-platform android-arm64 --no-pub`.

## P3 result · 18 December 2026

On CPH2381 with Android 14, upgraded the P2 installation in place. Dragged the bottle to the first column, restarted the process and confirmed the placement and move count persisted. Completed all six objects in six moves without hints, including a twice-rotated shirt whose empty corner overlaps the camera. Verified three stars and replayed to a clean board. This test recorded a local best score.

Automated coverage includes bounds, collision, self-overlap, blocked spaces, symmetry, restricted orientations, zones, compartments, undo history, corrupt snapshots, hint completion, SQLite persistence, invalid and valid drag, pause, restart and the six-move replay.
