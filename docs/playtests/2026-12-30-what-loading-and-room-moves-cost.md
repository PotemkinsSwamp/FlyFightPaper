# What loading and room moves cost (2026-12-30, public game, the 8 days to 2026-12-28)

**Asked by Alan:** "do our analytics say how long it takes someone to load in? ... This might be why people are leaving."
**Read with:** `tools/read_telemetry.py` (`RoomMove`, `JoinSeconds`, the first-minutes funnel; counts asked beside the sums) and the join log (`LoadTimes`, newest 50 lines).

| Room move | Sent | Arrived | Lost on the way | Average time, sent to save loaded |
|---|---|---|---|---|
| Every new player, to a beginner room (first loading screen) | 1,299 | 1,202 | 7% | 20 s |
| To a lesson room | 97 | 77 | 21% | 15 s |
| To a normal room | 137 | 124 | 9% | 28 s |

- "Lost" holds people who left and moves that failed: 28 sends to a lesson room and 34 to a beginner room were refused at first try; why is not known.
- **Loading in one room, until Play works:** phones 8.8 s on average, tablets 7.0 s, PC 7.3 s. In the newest 50 log lines most phones take 6 to 14 s; one took 51 s.
- **Free storage is not recorded,** so "low storage" can't be told from other slow phones.
- **First-minutes funnel (people, new players):** joined 1,204; classroom loaded 1,150; took off 1,137; first match finished 618. So about 5 in 100 go in the loading and nearly half in the first match.
- "Joined" is counted once the save is in: whoever leaves on Roblox's own loading screen is not in any of this.

Back to [playtests](README.md)
