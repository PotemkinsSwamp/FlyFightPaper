# What the Adam Does Roblox vault has for us (2026-12-30)

Alan's folder `D:\AdamVaultRoblox`: about 1,300 notes on building Roblox games, plus free models, sounds and icons. Scanned with Windows Defender:
no threats. Nothing in it was run or copied into the game. About 15 of the notes were read in full or in part, then the performance part (34 notes, second evening look, below); the rest by title only.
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

## Speed and slow phones (the 34 performance notes, read the same night)
Alan: "Performance is a thing, performance and optimization ... we should really look thoroughly through that." Every idea was held against our code and our match records.
**All five are on the [backlog](../plan/RELEASE-BACKLOG.md) (K1 to K5; Alan, 2026-12-31: "built at some point later"); no note holds a big win we had missed.** The [slow phones plan](../plan/SLOW-PHONES-PLAN.md) stays the plan. Best first:

1. **See-through pieces near the camera** (puffs, smoke, trails). The notes and [Roblox](https://create.roblox.com/docs/performance-optimization/improve) both say a phone paints the same spot again for each layer.
   It fits our records: of 443 phone matches of the 1.75 to 3.2 group under 45 frames (versions 2515 on), the graphics chip alone was too slow for 45 in 163. Alan's PC can't show this cost. Fair test: low mode for half the
   slow phones with fewer layers, half as today, then compare. Pictures and his yes first.
2. **Phone memory and crashes.** The match record has frame times but no memory, so we can't say whether cheap phones run out of it. One number more in the record (`Stats:GetTotalMemoryUsageMb`). Finds a problem, speeds nothing up.
3. **Maybe a bug: other players' Popper shots may not show.** The Popper throws 14 leads at once, sent five to a message on the fast channel (`CombatService` `flush`). Roblox
   [throws away](https://create.roblox.com/docs/reference/engine/classes/UnreliableRemoteEvent) such messages over 1,000 bytes; five leads come to about 980 to 1,090. **Worked out, not measured.** Check: fire it in Studio, where the Output says
   when a message is too big. Cure if so: four or three to a message. The hits themselves are not touched. The Popper flew in 170 of the last 1,661 matches.
4. **What everybody downloads before the game starts.** Roblox sends all of ReplicatedStorage first: ours holds 3,970 pieces, about 2,900 of them skin looks (counted in FFP Test and `skin-looks.rbxmx`). Studio's "Print Join Size Breakdown" tells
   what they weigh. If much: send a skin when it is needed. Gain unknown until measured.
5. **Phones that get hot.** The notes say to test 15 minutes. Our records: 27 phones 9 to 15 minutes into a visit needed about 10% longer a frame than in their first match; too few to be sure, and nearly nobody stays longer yet.

**Already done:** shots reused instead of built anew, many pieces moved in one call, far things updated less often, big jobs split over frames, effects on the player's own device, plainer picture that switches itself on, boards that switch off by distance.
**Doesn't help us:** cleaning up script memory (0.06 ms a frame on the PC), compiled or many-core scripts (our time goes into Roblox's own calls), stricter streaming (the town stays loaded on purpose), smaller textures (the look).
**Where they disagree with us:** they say to leave physics on "adaptive". Ours is fixed at 240 steps for a reason: [the shake](../playtests/2026-12-13-the-shake-measured-in-alans-flights.md).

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
