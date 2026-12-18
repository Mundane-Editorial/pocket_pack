# V1 scope and acceptance

Priority order for planning. Any expansion requires recording the reason and affected tests.

| Priority | Deliverable | Pass condition |
| --- | --- | --- |
| First playable | One offline portrait 6×6 suitcase | From a cold start, drag or tap to place, rotate, reposition, undo, restart and win. Invalid drops preserve the entire session. |
| Alpha | Tutorial and campaign | A new player can complete the guided drop and finish independently. All 30 levels across three chapters validate and solve. Each win unlocks the next level if present. |
| Alpha | Saves and hints | Resume the last committed move after process death. Every offered placement leads to a solution. No charge on failed search. |
| Beta | Progression | Stars improve on replay. Coin grants survive duplicate callbacks exactly once. Unlock an achievement and equip a purchased cosmetic offline. |
| Beta | Daily | Same date and generator version yield the same puzzle across devices. One daily reward per date. Missing a day preserves campaign progress. |
| Release | Comfort and accessibility | Mute audio, disable vibration and reduce motion independently. All choices persist. Complete a level without relying on color or dragging. |
| Release | Optional rewarded ads and privacy | Decline, cancellation, offline and load failure all allow uninterrupted play. Validate disclosure and reward flow before enabling the SDK. |

Defer cloud sync, multiplayer, iOS, purchases, leaderboards, endless and Zen modes, additional chapters and fragile/heavy adjacency. Analytics remains optional. No production code is needed for P0.
