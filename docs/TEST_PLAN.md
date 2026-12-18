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
