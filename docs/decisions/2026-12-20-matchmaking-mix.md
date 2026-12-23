# Matchmaking: Roblox's scoring for everyone past beginner, beginners first play with bots

**Decided by:** Alan, 2026-12-20 evening, after the talk-through of Roblox's custom matchmaking.

> "What Roblox does better than ours is actually extremely good, and we kind of need that. And we kind of want people who have voice chat in the same room. And we also kind of want to push people who are by their device type in the same rooms if we can."
> "If they're playing alone, that's the whole point of the bots ... to get them used to the game and get them confident ... before they go in and start facing ... players that are going to just destroy them."
> "We recommend playing one beginner match to learn the game before joining other players ... a button that says ignore this recommendation and join friend and play beginner match ... if they didn't join a friend and they just join the lobby, they don't even get that."
> "The matchmaking weights for Roblox, those look good to me. Graduating, I wouldn't say after 5 matches, probably after 2."

## What it means
- **Everyone past beginner joins public servers picked by Roblox's custom matchmaking** (no room move, one loading screen). Our reserved regular rooms go. The practice room stays ours.
- **The weights (his OK):** Friends 40 (above all the others added up, so friends always land together), a custom Experience signal from the player's level 10, Latency 6, Voice Chat 5, Device Type 5, Occupancy 3, Text Chat 3, Language 2, Age 1 ([how Roblox scores](https://create.roblox.com/docs/matchmaking/scoring)). Setting it up on Creator Hub is his go.
- **A beginner playing alone plays alone with bots** in a room of their own (moved there during the first loading screen; Alan: "Alone with bots"). **Only friends share a beginner's room** (Alan, later the same evening: "we can put 2 beginner friends in a beginner lobby ... the beginner can go in there too and not get the message because it's a beginner match"; asked, he chose friends only, never strangers): a beginner whose friend is already in a beginner's room joins them there, with no message.
- **A beginner who came for a friend** is told "we recommend playing one beginner match to learn the game before joining other players", with two buttons: join the friend anyway, or play the beginner match. The message shows in the friend's server as they arrive (Alan: "show the message in the friend's server"), so joining the friend needs no second trip; the beginner match moves them. A beginner who came alone gets no message.
- **A beginner graduates after 2 matches**, not 5 (changed 2026-12-22: [3 with 15 takedowns, else 5](2026-12-22-beginner-wins-feel-earned.md)). Saves already counting up to 5 must stay valid when the number drops.

## Built (2026-12-20, not published)
How the rooms work now is on the [tutorial page](../systems/tutorial.md) ("Rooms: the matchmaking mix"). My own calls
inside it, for Alan to reverse: a beginner whom Roblox's matchmaking puts beside a friend (Friends weight 40) is asked
too, as if they had followed them; the question only comes before a beginner's first counted match ("one beginner
match"); after that match counts, the next round or Play takes them back to the friend, so nobody is stranded with bots.

## Creator Hub settings (made 2026-12-20 at Alan's ask, each checked after saving)
1. **Deletion template** (Data stores manager > RTBF Deletion): Standard Key, `MatchLevel / global / {UserId}`. The game
   writes each player's highest level there (key = account number, value = the level). The attribute page only offers
   plain data stores (the ordered `HighestLevel` is not offered), which is why this store exists. The store first
   showed up after one row was written from Studio: Alan's own level, 25.
2. **Attribute** (Custom matchmaking > Attributes): Player Attribute `Level`, Double, default 1, data store
   `MatchLevel`, key template `{UserId}`, no value path (the value is the number itself), global scope.
3. **Configuration "Fly Fight mix"**, applied to the place at once (Roblox suggested an A/B experiment first; too few
   players for one): custom signal "Experience" (player numerical on `Level`, Average, differences beyond 20 levels
   score 0, my number). Weights: Friends 40, Experience 10, Latency 6, Voice Chat 5, Device Type 5, Occupancy 3, Text
   Chat 3, Language 2, Age 1, Play History 0. An older "Unnamed Custom Configuration" (4:28 PM, applied nowhere) was
   left alone. Adding a custom signal resets the page's weights, and a weight typed last may not save: re-open and check.
- Live now for public servers, even before the publish (harmless to the old version: it only picks which public server).
  Players' levels fill `MatchLevel` once the new version is published; until then everyone else reads as level 1.
  Can't be tried in Studio: a live test with a second person proves it. Not yet known: whether Roblox's scoring also
  picks the server when we send a graduate from their own room to a public one.

Back to [decisions](README.md)
