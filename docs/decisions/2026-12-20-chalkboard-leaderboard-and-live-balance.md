# The leaderboard goes on the chalkboard; live balance as a safety net; Paper per match is needed

**Decided by:** Alan, 2026-12-20 evening, after the talk-through of Configs, the physical leaderboard and matchmaking.

> "I suppose we can put it just in case there's some like game breaking thing that we can adjust on the fly ... Maybe we should add it."
> "We should have the paper earned in the save ... we need to know how much people are earning per match ... that's extremely necessary."
> "I think we should move from the bell tower to being on the chalkboard ... we don't want it taking up the whole chalkboard, but we also have 4 different boards."
> "lets make sure the leaderboards are large able to be seen from across the room."

## What it means
- **Live balance is built as a safety net, not the way balance changes** (those come in updates): the Configs entry `balance`, from the next match, within half to double ([how](../systems/weapons.md#tuning-numbers)).
- **Paper earned:** the save's `earnedPaperMilli` (match Paper, kept since saves began) is the leaderboard's number; every match record keeps each pilot's Paper and `tools/read_matches.py` reports what a match pays by level ([telemetry plan](../plan/TELEMETRY-PLAN.md#the-match-record-2026-12-20)).
- **The town leaderboard is on the classroom chalkboard**, not the bell tower or the arches (and on every later map's chalkboard, the Flight Lab's too): four boards (wins, folds, Paper earned, highest level), each with the mini profile's avatar picture, large enough to read from across the room, not covering the whole board. Concept pictures first, then the build after his OK.
- **The look (Alan, after the first concepts):** "I like the way B looks ... made up of chalk ... the pictures are there, and I like the structure of it. However ... it needs to be top 5. And then at the bottom, show you your ... spot ... generated specifically on the client." So: concept B's chalk columns with pinned avatar photos, **the top 5 in each column**, and **a last row per column with the viewer's own place and number, drawn on each player's own screen** ([concepts](../../.planning/chalkboard-board/)).
- **Build it (Alan, on the top-5 concept):** "the concept is fine ... I think it should be built that way", on the bigger board (about 1.5 times wider and taller, the alphabet banner up, the drawings and Class Rules poster moved out). His worry, "if someone has a really long name and then the score is really long ... millions of paper ... how are you going to fit all that in?", is answered by the fit rule: **numbers in full up to 99,999, then 120K, 1.2M, 3.4B** (never more than six characters, a fixed-width column); **names take the rest of the row, shrink to fit down to a smallest readable size, then end in "…"** (Roblox names are at most 20 characters). The YOU row follows the same rule. Build notes: first place a little bigger; your place is counted (exact while fewer than 1,000 players are ahead, then "1000+").
- **Alerts:** Roblox locks them until 100+ players a day (the page says so); nothing to set up yet.
- **The eight deletion templates** were made by Claude at his ask ([which](../systems/saving.md#deletion-requests-robloxs-right-to-be-forgotten-2026-12-20)).
- **Roblox's own leaderboard: skipped** (Alan: "skip Roblox's own leaderboard"); the chalkboard shows the numbers. The ordered stores stay: the chalkboard reads them.
- **Matchmaking: talk before any build, after the chalkboard is finished** (Alan: "we'll discuss ... the matchmaking, all the settings it has, all the weights it has, and what's beneficial using it over what we currently have ... it's going through actual Roblox servers. Ours is just, we're forcing the Roblox servers to comply."). He leans toward Roblox's custom matchmaking. For the talk: every Roblox signal and weight, custom attributes and signals, and what moving to it would change (today our own picker moves players into reserved rooms; Roblox's only places joins among public servers).

Back to [decisions](README.md)
