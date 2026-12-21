# Matchmaking: Roblox's scoring for everyone past beginner, beginners first play with bots

**Decided by:** Alan, 2026-12-20 evening, after the talk-through of Roblox's custom matchmaking.

> "What Roblox does better than ours is actually extremely good, and we kind of need that. And we kind of want people who have voice chat in the same room. And we also kind of want to push people who are by their device type in the same rooms if we can."
> "If they're playing alone, that's the whole point of the bots ... to get them used to the game and get them confident ... before they go in and start facing ... players that are going to just destroy them."
> "We recommend playing one beginner match to learn the game before joining other players ... a button that says ignore this recommendation and join friend and play beginner match ... if they didn't join a friend and they just join the lobby, they don't even get that."
> "The matchmaking weights for Roblox, those look good to me. Graduating, I wouldn't say after 5 matches, probably after 2."

## What it means
- **Everyone past beginner joins public servers picked by Roblox's custom matchmaking** (no room move, one loading screen). Our reserved regular rooms go. The practice room stays ours.
- **The weights (his OK):** Friends 40 (above all the others added up, so friends always land together), a custom Experience signal from the player's level 10, Latency 6, Voice Chat 5, Device Type 5, Occupancy 3, Text Chat 3, Language 2, Age 1 ([how Roblox scores](https://create.roblox.com/docs/matchmaking/scoring)). Setting it up on Creator Hub is his go.
- **A beginner playing alone plays in a room with bots** (moved there during the first loading screen). Two beginner friends share one.
- **A beginner who came for a friend** is told "we recommend playing one beginner match to learn the game before joining other players", with two buttons: join the friend anyway, or play the beginner match. A beginner who came alone gets no message.
- **A beginner graduates after 2 matches**, not 5 (`rookie_qualifying_matches`). Saves already counting up to 5 must stay valid when the number drops.
- Not settled yet: whether a solo beginner is alone with bots or shares with other beginners plus bots (Claude's reading of "their own": alone), and where the friend message appears (in the beginners' room as he said, or before the move so "join friend" needs no second trip).

Back to [decisions](README.md)
