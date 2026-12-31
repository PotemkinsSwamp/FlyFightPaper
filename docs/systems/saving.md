# Saving

## What the player sees
Your Paper, XP, level, owned parts, five saved builds and settings are kept between visits. Nothing you earned is
lost if a save fails for a moment; it retries without stopping the match for everyone else.

## Leaving a match early
Your downed planes and deaths go into your profile the moment you leave a match, to the menu or out of the game
(2026-12-22, `RoundRuntime:saveLeaver`). Before, the match's end saved them, and a room with one real player closes when
that player quits, so they were lost. The end of the match pays only what came after, so a rejoin never counts twice.
Paper and XP were already saved as they are earned. A played match, a win, missions, the time capsule and the pilot
rating still need the match played to its end. Leaving with a plane counts as one death, as before.
Checked in Play: two downed planes, 0 in the save before leaving, 2 right after; [tests](../../tests/unit/RoundRuntime.spec.luau) cover the rejoin.

## Where it stands (2026-11-18)

Schema 17 adds `emotes`. Its `owned` map holds paid emote IDs with value `true`. `leader` and `runnerUp` hold
the equipped IDs. New and older saves start with `{ owned = {}, leader = "ToyPilot", runnerUp = "GoodGame" }`.
An invalid equipped pick falls back to its free emote when the save loads.
[Emote rules and Player attributes](economy-and-shop.md#emotes).

Schema 16 adds `missions` and removes the retired chest progress counter. Existing saves start with empty mission lists and retain all earned and purchased chest stock. A missed gift day resets the next claim. The server saves ownership or a duplicate refund with the Paper charge or consumed chest. It records the latest opening number so repeat clicks cannot spend twice. A paid chest receipt grants the unopened chest and receipt ID together before it is acknowledged. [Chest rules](economy-and-shop.md#classroom-treasure-chests).

A separate index counts distinct owners from saved collections across servers. It imports older collections in batches and retries interrupted updates. The reveal shows the recorded count once available. Reopening the same item never adds a second owner. Studio keeps its counts in memory for the Play session.

Skin and trail use separate equipment slots. Existing owned trails carry forward, and Mythical skin owners receive their matching trail. [Ownership checks in Studio](../playtests/2026-11-18-legendary-trails.md).

Schema 12 adds `giftIds`, an ordered list of the newest 200 received gift IDs, defaulting to empty for new and
older saves. IDs are nonempty UTF-8 strings bounded by `max_id_bytes`; duplicate IDs, malformed lists and more than
200 entries are rejected. Gift delivery has written unit tests and awaits Claude's Studio run.
Schema 11 adds `doubleLocks` for the [match-double receipt](economy-and-shop.md#products).
`statistics.duelWins` (2026-12-31, duels won; missing means none) and `rank` ({season, points, best}: [Rank Points](duels.md#rank-points); missing or another season means 0) are optional too: no migration, but shut down old servers when publishing.
`chests.misses` (2026-12-15) is optional: each chest's openings in a row without its good rarity, for the [climbing chance](economy-and-shop.md#classroom-treasure-chests); missing means none, so no migration, but an old server refuses a save that has it: shut down old servers when publishing (below).
Schema 10 (2026-11-12) adds `paperJarMilli`: integer Paper subunits held in the jar, from 0 to the configured
cap in milliunits. New and older saves start at 0; malformed or over-cap values are rejected. Jar fill and breaks
share the reward/receipt transaction and its duplicate protection. [Jar rules](economy-and-shop.md#products).
Schema 9 (2026-11-12) adds the [shop save fields](economy-and-shop.md#products), with defaults for older saves.
Schema 8 (2026-11-11) adds `unlocksSeen`: the highest level whose unlocks you've opened in the [unlock backpack](../plan/UNLOCK-PLAN.md).
It only rises, never past your level (`RoundAction` "unlocksSeen"); older saves and prestige set it to the current level,
so nothing old piles up. Shut down old servers when publishing it (below).
Schema 7 adds the Range's own five builds (`rangePresets`, any part allowed) and the last Range build flown (`rangeSlot`); the shut-down-old-servers rule applies.
Schema 25 (2026-12-19) adds `keptBoosts`, the boosts not started yet ([what they are](economy-and-shop.md#boosts-you-keep-2026-12-19)); an older save's running boost time becomes one kept boost of each kind. The shut-down-old-servers rule applies.
Schema 27 (2026-12-25, branch `part-upgrades`) adds `upgrades` ({Stronger, Steadier, Paper spent, tokens used} for each part; FFP Test's two-number saves load Crumpled with their tokens back), `tokensBought` and `unfolds` ([the rules](../plan/PART-UPGRADES-PLAN.md)). A part already in `ownership` arrives Mint. If a save ever holds more upgrades than its level gives, the tokens and Paper all come back and it still loads.
Schema 26 (2026-12-20) may hold `firstMatch`, a stamp of the player's first finished match for the telemetry (folds, times folded, device, lessons first or not, the UTC day; set once, [what it is for](../plan/TELEMETRY-PLAN.md#what-else-would-help-players-experience-alans-yes-2026-12-20-build-all-seven-including-the-save-stamp-built-the-same-day)). Nothing changes in an older save but its number, but a server still on older code can't read a 26 save: restart the servers after the publish, and never roll back.
The save now keeps which lessons you've finished (schema 6, `lessons`: the [Training board](tutorial.md)'s ticks; a
new lesson name only widens `ProfileSchema.LESSONS`, no migration; Match Tips save there too, one tick each, from any room:
`ProfileSchema.TIPS`) and a prestige rank (schema 5). The Match tips switch is `settings.matchTips` (optional: missing
means on, so older saves need no migration) and a prestige rank (schema 5). **Before publishing a new schema, shut down all old servers**: an
old server can't read a newer save and would kick a player sent to it (Codex review 2026-10-19). Prestige: its rules are on [Economy and shop](economy-and-shop.md#prestige).
Built on ProfileStore (Stage 5, Codex's lane) and tested with a fake save store. In Studio, progress lasts one
Play session only. Published privately on 2026-10-17 ([how](../decisions/2026-10-07-private-publish.md)); real
saving, rejoin, server hop and multi-player tests are next, played on Roblox itself.
Live-only risks from the 2026-10-17 review (Codex, checked by Claude). Fixed (306 tests): a server move waits for
the real final save (a read of that saved version; a failed read doesn't block), gives up after 60 s, and refreshes
the new room's record just before sending.
Rewards earned after a player left (a late assist) are posted to their save with ProfileStore's offline messages
and applied once on their next join (Codex, reviewed; 318 tests). Rare gap: rejoining the same server while an older
reward message waits can skip that message. Still open: two players can
be sent to the same last seat (Roblox then refuses the full room and the move fails safely). Fixed: a slow friend
check can't start two moves; the room search reads 100 rows, so stale ones can't hide open rooms.

## How it works
*Moved from the old README.*

Stage 5 uses the official vendored ProfileStore library in `src/server/Packages/`. Live servers use
`PPD_ProfileStore_DEV_v1`; the older `PPD_DEV_v1` store is untouched. Studio always uses ProfileStore.Mock,
which cannot grant simulated purchases to a live profile, even when Studio API access is enabled.
Saving is configured in `config/server.json`: about one autosave per player per minute, plus join and leave.
Rewards and their operation IDs change together in the same profile. Recent session IDs store the last applied
operation sequence; retries from the active session cannot pay twice, and old sessions cannot write.
Receipt IDs have a dedicated profile field: a paid product and its receipt ID change in the same save, and the
receipt is acknowledged only once that save has reached Roblox ([economy and shop](economy-and-shop.md)). Switched off
until Alan says live.

**Purchase record (2026-12-06):** each real receipt's value is its record, `"product key,Robux paid,unix time"` (for
example `part_eraser_skip_7,919,1765000000`; Robux from the receipt's `CurrencySpent`, so Plus and country prices
show); older and Studio practice buys keep `true`. Forever passes need no record: `boosts.permanentXP` / `permanentPaper`
say it. It is in the player's ProfileStore save, so Open Cloud can read it (the full game's carry-over; the key needs
data-store read). An old server can't read a record, so these servers must be out before sales go live (they are: no
sales before then). The size check counts plain words (ids, records) at their real size and anything else at the worst
case; 1,000 records with real receipt names fit (`ProfileSchema.spec`). Ceiling: 1,000 receipts a player; the buy box
stays shut from 990 (`receipt_cap` in `CommerceService:prompt`) so buys already paid still fit; never evict a record.

## The test account (the owner and listed testers, live)
[Decision](../decisions/2026-12-15-live-test-account.md). `ProfileRuntime:testAccount(player, "all" | "paper" | "off")`, from the
Dev menu (`RoundAction` "devTest", server-checked `Dev`, main menu only). On: the player's entry points at a copy of the save
under its own account key, whose `Save` does nothing; `e.real` keeps the real profile, its session still open. `endTest` puts
it back, and runs first on leaving, on a server move or shutdown and when the session is lost.
- Who: `Dev` (the owner) or `profiles.isTester` (`Testers.has`: the live setting `testers`, read on the server; a fault means nobody). A tester's choice is kept on the
  real save (`settings.testAccount`, only ever written by the server) and `resumeTest` turns it on again at the next load, if they are still on the list.
- Anything that asks whose save this is checks `entry.real` on the server, or the `TestAccount` Player attribute.
- "The classroom is loaded" goes to the real save even while the copy is on (`ProfileRuntime:mapReady`, 2026-12-21): a save that was never
  told holds the first reward for ever, and every one behind it ([what a tester lost](../playtests/2026-12-21-a-tester-on-an-old-mac.md)).
- Rewards carry a `test` flag (`RoundRuntime:reward`: this round was flown on the test account). Such a reward is dropped once the
  real profile is back; an unflagged one waits for it (`RewardQueue`, `ProfileRuntime:enqueue`).
- The real save's `seenAt` still moves with each autosave, so a crash is not "15 minutes away" (tally marks, treasure map).
- `CommerceService` refuses prompts, receipts (Roblox asks again later) and pass grants while it is on.

## Daily and weekly missions

The save keeps the current UTC day and week, both lists, swap counts, finished-daily total, calendar and fixed-card claim. Card validation checks the saved shape and its progress, so tuning new counts and thresholds preserves existing cards. The server picks cards from the player's ID and the gear their catalog and level say they own. Losing gear replaces an unfinished card for free. A finished card remains claimable.

- The profile sent to the client and each Claim or Swap use refreshed missions. A UTC reset pays finished, unclaimed cards and saves the new lists together. An older server clock leaves a newer saved period in place.
- `statistics` uses the match completion time for mission progress. An earlier-day, ineligible or invalid summary leaves mission progress alone. Match statistics and other rewards still settle. Freshly finished cards go to that player via `MissionsFinished` after the operation is accepted.
- A goal finished mid-match is saved at once (`missionBank`, `Missions.bank`; 2026-12-23), so Claim! works before the match ends and the menu shows what the hangar shows. The match's end adds nothing to it again.
- `missionClaim` pays the saved card's reward and marks it claimed together. Paper counts as earned Paper, XP goes toward levels, and chests enter earned stock.
- `missionSwap` replaces the card and deducts the Paper together at the server's price. Each operation uses the saved sequence to handle retries.
- `Dev: finish missions` marks the current cards ready to claim on Studio's practice profile. It also fills the fixed card's daily count. `Dev: finish one daily` finishes the next open daily as a real finish (the 15, the day's star at 2 of 3).

[Mission rules and rewards](../decisions/2026-11-18-daily-and-weekly-missions.md).

## Friend gift delivery
The selected ProfileRuntime store handles checks and messages, so Studio uses its mock store throughout.
`MessageHandler` accepts validated `kind="gift"` messages beside reward messages and queues
`giftReceived` with `{giftId,from,fromName,key}`. It calls `processed()` only after the operation succeeds.
The grant and saved gift ID change together; a repeated gift ID succeeds without granting or showing it twice.
Oldest IDs are removed when the history passes 200 entries.

Received packs add their normal amount as purchased Paper. Timed boosts are kept until used
(`keptBoosts`), or pay Paper when a forever pass already covers that resource. Receiving changes no `firstBuys`,
`paperJarMilli`, `buysToday` or `receiptIds`, so the recipient's starter offer remains eligible.
Sender receipts use `giftSent`, which only records the receipt and one daily buy, without giving an item.
[Checkout and failure handling](economy-and-shop.md#friend-gifts) live on the shop page.
The requested memory-only recipient has one crash gap: if delivery succeeds but the giver's receipt has not
saved, a server restart can grant the fallback item to the giver as well. The waiting-gift check is a snapshot;
concurrent senders can pass it before any of their messages arrive, so it is not a reservation of the tenth slot.

After a new grant, session memory appends `{from=fromName,key=baseKey}` to the recipient's inbox.
`Runtime:update` publishes it as JSON in the Player attribute `GiftInbox`, explicitly `[]` when empty.
`giftSeen` removes the first nonnegative whole count, capped at the inbox length. The inbox is never saved;
the reward is already granted even if its moment is never seen.

## Bounty Paper
The rules are in the [plan](../plan/PLAYER-INTERACTION-PLAN.md), part B.3. Built 2026-12-16 (rule tests only, not yet seen in Play). Each step is one change to one save,
so a server that stops at any point neither loses nor doubles the Paper:
1. **Set:** the Paper leaves the wallet and `bounty` { id, amount } notes it in the same change. A note still there at the next join is given back.
2. **Given back** (round over, target or setter gone): the Paper returns and the note goes.
3. **Claimed:** the note becomes `bountyPayout` { id, amount, to }. From here it can't be given back.
4. **Paid:** once the setter's own save says so, the winner gets a message in their save, as a gift does, wherever they are by then (a second or two). Then the
   setter's note goes. `bountyPaid` keeps the winner's newest 50 ids, so a message that arrives twice pays once.

A bot's bounty has no setter's save: it is paid on the spot. After publishing, restart the servers: an old server refuses a save with the new fields.

## Deletion requests (Roblox's right to be forgotten, 2026-12-20)
When a player asks Roblox to forget them, Roblox deletes whatever matches a template in Creator Hub > Configurations >
Data stores manager > RTBF Deletion ([docs](https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten)).
A template only finds the account number in a fixed spot of a store's or key's name, so every store that keeps one is laid
out that way, and the rest keep none. **All nine templates are in** (made 2026-12-20 at Alan's ask, each preview checked):

| Store | What holds the account number | Template |
|---|---|---|
| `PPD_ProfileStore_DEV_v1` (the save) | key `Player_<id>` | Standard Key, key `Player_{UserId}` |
| `PPD_ProfileStore_DEV_v1_LookOwners1` | key `Owner_<id>` (the owner's random code for the skin count) and `pick:<id>` (the deal they pressed) | Standard Key `Owner_{UserId}`; Standard Key `pick:{UserId}` |
| `BugReports_<id>` (feedback, one store per player) | the store's name | Standard Data Store `BugReports_{UserId}` |
| `Wins`, `Folds` (ordered: the leaderboards' numbers), `PaperEarned`, `HighestLevel` (no longer written since 2026-12-31, their old numbers stay) | key `<id>` | Ordered Key `{UserId}`, one for each of the four |
| `DuelWins`, `RankPoints1` (ordered: duels won, Rank Points of season 1; a new store every season; from 2026-12-31, not published) | key `<id>` | **still to be made before it goes public:** Ordered Key `{UserId}`, one each |
| `MatchLevel` (each player's highest level for Roblox's matchmaking, from 2026-12-20, not yet published) | key `<id>` | Standard Key `{UserId}` (made 2026-12-20, [settings](../decisions/2026-12-20-matchmaking-mix.md#creator-hub-settings-made-2026-12-20-at-alans-ask-each-checked-after-saving)) |
| `LoadTimes`, `MatchRecords` | none: a throwaway code per visit | none |

Left over from before: the skin count's old rows `0:*` to `6:*` and `backfill` in the LookOwners store (keyed by account
number) are removed once the new count (`c0:*`..`c6:*`) has filled on the live game; the old store `BugReports` (keys
`<day>_<id>`) empties as `tools/read_feedback.py` reads it. Memory stores (rooms, come-back notes) expire on their own.

## Code
| File | What it does |
|---|---|
| `src/server/Testers.luau` | Who besides the owner may use the test account: account numbers from the game's live settings; and the second list, `creators` ([what they get](../decisions/2026-12-27-creators-get-everything-unlocked.md)) |
| `src/server/ProfileRuntime.luau` | One save session per player: load, autosave, final save, Studio mock |
| `src/server/CosmeticOwners.luau` | Counts saved owners per cosmetic (by a random owner code) and imports older collections. `tests/unit/CosmeticOwners.spec.luau` covers repeats, interrupted updates and the code. |
| `src/server/Leaderboards.luau` | Each player's wins, folds, Rank Points (the only number that also goes down) and duels won (`statistics.duelWins`), in four ordered stores for the chalkboard; the level also in the plain store `MatchLevel` for Roblox's matchmaking. Every 5 minutes it reads each store's top 1000 (Studio reads them too but never writes; workspace `DevPretendBoard` swaps in pretend rows with a 20-letter name and 1.2M): the top 5 with names go to every client (workspace attribute `TopPilots`), each player's place to their own `<name>Place` attributes. `tests/unit/Leaderboards.spec.luau` |
| `src/shared/TopPilots.luau` | How the chalkboard writes numbers (in full to 99,999, then 120K, 1.2M, 3.4B) and places (1st... exact under 1,000 ahead, then 1000+). `tests/unit/TopPilots.spec.luau` |
| `src/server/ProfileService.luau` | Changes to a save (rewards, missions, boosts, refolds), each applied exactly once |
| `src/server/RewardQueue.luau` | Retries a failed reward without blocking the round |
| `src/shared/ProfileSchema.luau` | What a save file may contain |
| `tests/unit/ProfileService.spec.luau` | Save changes, mission claims and swaps, rollover, prestige and duplicate requests |
| `tests/unit/ProfileRuntime.spec.luau` | Reward and gift message acknowledgments, session inbox and practice self-delivery |
| `tests/fixtures/FakeProfiles.luau` | Controllable saves and mailbox reads/sends for unit tests |
| `src/server/Packages/` | ProfileStore library (third party, unmodified) |

## Tuning numbers
`config/server.json` `profiles`, `schema`, `rewards`.

## Related
- [Saving uses ProfileStore](../decisions/2026-10-07-profilestore-saving.md)
- [The game stays private](../decisions/2026-10-07-private-publish.md)
- [Economy and shop](economy-and-shop.md)
- [Milestones, Stage 5](../plan/MILESTONES.md)
- [Testing](../workshop/testing.md)

Back to [HOME](../HOME.md)
