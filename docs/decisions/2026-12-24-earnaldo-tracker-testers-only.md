# Earnaldo's tracker goes in for paid testers only

**Decided:** 2026-12-24 (Alan: "I would like to put the script in for testers only.")
**Status:** agreed, not built; row 19 of [the open list](../plan/BETA-ROADMAP.md). The main session builds it, Alan publishes.

## Decision
- **Testers only.** Ordinary players are never reported: no id, no scrambled id, no buttons, no device.
- **How it can tell without sending names:** Earnaldo sends our server a scrambled list of its testers; our server scrambles each player who joins the same way and compares, by itself. Only a match is reported, under a throwaway code.
- **Why it is wanted:** to see that paid testers really played.

## What to build
Start from Alan's **first** download, `EarnaldoTracker.rbxmx` of 2026-12-22; the second one, `EarnaldoTracker (1).rbxmx`, has every player's tracking switched on.
1. `INCLUDE_ORGANIC_ANALYTICS` stays `false` (line 15).
2. **The key comes out of the script.** The script already looks first for a [Roblox secret](https://create.roblox.com/docs/cloud-services/secrets) named `EarnaldoKey`; `KEY` becomes an empty text, so nothing private reaches the repo or GitHub.
3. **Script errors are not sent** (server and client): they describe our code and nobody needs them to check a tester.
4. **Two milestones from our own code,** `_G.Earnaldo.milestone(player, ...)`: first takedown, match finished. It ignores everyone but testers. The script otherwise looks for walking, tools and map areas, and our players are planes with no character.

## Alan's own steps
- Creator Dashboard > the game > **Secrets** > Create Secret: name `EarnaldoKey`, the key from his file, domain `earnaldo.com` (then Roblox sends it nowhere else).
- Studio > File > Experience Settings > Security > **Allow HTTP Requests** on.
- Publish, then **one tester first**: does Earnaldo count that person's time right? Two things could spoil it: planes don't walk, and a beginner is moved to another server while loading, which may look like leaving.

## What still goes out, and what is still not certain
- About once a minute, testers or not: the game's and server's ids, its version, and how many players are in it. For a tester: time, taps and keys, device, frame rate, screens, buttons and number stats such as XP.
- **Earnaldo's server decides who is on the list.** Nothing in our script can prove a name on it is a tester. If their dashboard shows more people than he pays for, it comes out.
- **Roblox has not ruled on it;** testers only is a grey area ([what was read](../research/GROWING-THE-GAME-2026-12-22.md#rules-checked-the-same-evening)). To undo it: delete the script, turn HTTP requests off, delete the secret.

Back to [decisions](README.md)
