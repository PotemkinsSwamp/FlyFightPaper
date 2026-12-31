# What the Adam Does Roblox vault has for us (2026-12-30)

Alan's folder `D:\AdamVaultRoblox`: about 1,300 notes on building Roblox games, plus free models, sounds and icons. Scanned with Windows Defender:
no threats. Nothing in it was run or copied into the game. About 15 of the notes were read in full or in part, the rest by title only.
Everything under "Worth taking" was checked on Roblox's own pages or in our code; the "0.5" and "nothing decided" words are Claude's advice until Alan says yes.
Back to [HOME](../HOME.md).

**Alan, the same evening:** codes come out before the first creator's video, the extra line with the duels, and the free try gets fixed instead of left off
([how each works](../plan/COME-BACK-TOMORROW-PLAN.md#codes-the-extra-line-and-the-free-try-of-a-2x-pass-alan)).

## Worth taking
1. **Codes** (their Codes System note and TikTok playbook). We have none. One code per creator, typed in the game for a small gift: it also counts players who search
   the name instead of using the [share link](https://create.roblox.com/docs/production/promotion/share-links). Used once per player, checked by the server, with an end date.
2. **Where each player came from** (`AnalyticsService:GetPlayerSegmentsAsync`, [Roblox](https://create.roblox.com/docs/reference/engine/classes/AnalyticsService)).
   The game can ask whether a player first came from an ad, Home, a friend, search or somewhere else, and whether they are new or back after a break. We don't use it.
   Put on our match records it would show whether ad players leave faster than the others. Share links count as "Other"; a brand-new player can still say "not known yet".
3. **Promotional text** ([Roblox, beta since 2026-11-03](https://devforum.roblox.com/t/beta-promotional-text/4973915)): an extra line under the game's name for things
   like "Duels". Free, set in Creator Hub > Game details. Roblox is still testing where it shows, and may shorten names with brackets for some players; ours has "[BETA]".
4. **Creators should say "paid" out loud or on the screen,** not only turn on the app's label (their note on marketing to kids and teens, which points to the US FTC's guidance; not legal advice).

## Careful
- **Free trials for passes** ([Roblox, since 2026-12-02](https://devforum.roblox.com/t/introducing-pass-free-trials/4995943)): leave them off until the fix is live. Our two passes are given for good the moment
  the game sees them (`passGrant` in `CommerceService`), so the code has to tell a trial from a purchase first.

## Agrees with what we already plan
- Duels: Rivals, a big Roblox shooter, is built on short duels, first to 5, with a quick start, a rematch and watching others. Its lesson is no long waits.
- Few players online: small rooms, bots, nothing that waits for a full room.
- Fix the first minutes and the reason to come back before spending on ads; one change at a time.

## Not for us
- The models, icons and most sounds: other styles than our hand-made paper. The sounds are free for any use (CC0) if we ever need a click or a thud.
- The basic coding, simulator, pet and tycoon notes, and the prompts: we are past them or they are other kinds of games.
- Its flight code: a simple beginner version; ours is further.
- Its numbers marked "rule of thumb" are opinions, and the notes themselves say their code was read, not run.

**Credit, if we ever reuse the text:** Adam Does Roblox (CC BY-NC 4.0) and LihFolk Vault V2 (CC BY 4.0); the assets are CC0.
