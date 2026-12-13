# Update 1 vault | pilot progress

**Start with [the Prestige ladder](PRESTIGE-PLAN.md), [physical hangars and achievements](HANGAR-PLAN.md), and [the future skin list](COSMETICS.md).** The local StartHere.html combines these notes with [the board](board/PrestigeBoard.png) and the [badge frame sheet](board/BadgeShelf.png).

## Combined FlightTest

Open `science-lab/FlightTest/UpdateOne-FlightTest.rbxlx` from the worktrees folder and press Play. The menu's Play button takes you to [Room 14](board/Room14.png). My profile works on the menu and the in-match clipboard. The match keeps going while the clipboard is open. My profile > [Rank badges](board/BadgeShelf.png) lets you choose a level symbol and a Prestige frame for your flight ID and plane. Clear preview restores the earned display. Only the selected artwork crosses over to flight.

The profile uses sample data in both tests. The sample starts at level 9. My Profile opens Prestige on a separate board. Tap any numbered prize or its badge for details. Use My perks to see current benefits. How to Prestige opens the reset review. Play a sample match to cross two level boundaries, or jump to level 50 and hold the green button for two seconds. Compare the equipment notes, then play one more sample match to reach level 5 again. Reset restores the sample. Stopping Play discards everything.

## What is isolated

The standalone profile export is an independent place. There is no place loader, Studio sync, shop call, account save, badge, receipt handler, combat or live match code. It uses the player's Roblox display name and portrait on the sample ID. All numbers and purchase records are synthetic. The local server checks for Studio and place ID zero. Never publish this test place. Run it from the local file. The combined FlightTest retains the December lab game's menus, Studio mock profiles and local flight systems. The sample profile does not grant flight currency or items. Bots and audio are off.

## Rebuild

From the isolated checkout in update-one/FlyFightPaper run `python -B future/update-one/build.py` while the preview is closed. The sibling Vault folder receives the playable place, StartHere.html, the saved Studio views, RewardPlan.html and the integration pieces in Profile. Keep the sibling checkout for the linked skin library. The optional --stage switch produces staged.rbxlx for comparison while testing. It leaves the open preview alone. Open RewardPlan.html in a browser to try a budget and mark chest levels. It has no connection to Studio. The template in this folder needs the build step.

For the combined test keep the independent science-lab checkout and its ScienceLab-FlightTest.rbxlx. Run `python -B future/update-one/flight_test.py` with the combined place closed. With --stage it exports a comparison file to Vault/trial-room.rbxlx instead. The builder preserves the two source places.

With Studio running, run `./future/update-one/rank_cache.ps1` in the update-one checkout before Play and after a Studio update. The workshop draws ten transparent sheets with headless Chrome. Without the local textures the badges can appear blank. Use -Clean when retiring the preview. The former preview_frames.ps1 is only for the older two-sheet standalone study. Release needs approved asset IDs.

## What can move later

- Progress.luau owns the new rules. It reads the existing EconomyRules, Catalog and level curve. Feed the server an ordered, validated match settlement with a per-player sequence cursor. A fresh level is counted once per climb. Supply an approved level table only after tuning. With no plan there are no payouts. The fixture in Checks.luau exercises rounding-free integer Paper and chest credits, including multi-level jumps and replays. Fixture numbers are not design choices.
- ProfileView.luau handles navigation and the hold to confirm. PrestigeBoard.luau and PrestigeFrame.luau use RankSheet.luau for badge art. BadgeShelf.luau and FlightBadge.luau are cosmetic test controls only. Remove them and the TrialLevel and TrialTier overrides before any release. Ladder.luau contains the proposed cumulative benefits and sample match bonus rules. The practice server only credits the extra match Paper and XP. The other perks are previews. The quick ID receives the sample's Paper and Prestige fields through two isolated substitutions in build.py. The other substitutions adjust the cap message and make space for the frame beside the photo. In a release use a real read-only profile snapshot and the existing main menu return flow, replace the planner with approved player-facing rewards, and exclude all practice controls.
- Exclude Practice.client.luau, Preview.server.luau, Samples.luau and Checks.luau from a release. Checks run before the preview endpoint starts. The server chooses each practice result, checks the revision and enforces a two-second Prestige hold. Sample rounds are shortcuts, not a flight simulator.

## Integration decisions still needed

1. Store the extra totals from Update 1 forward. Preserve real existing counters and label their start dates. Do not invent historical per-match details from analytics. Map trusted scored rounds to the six requested stats plus deaths, wins, podium finishes and best results. Add settled XP and Paper exactly once. During production integration process every source of XP, including late bonuses, through the reward cursor in the same save transaction.
2. Preserve proof of Robux purchases separately from the equipped set. Earlier purchases remain usable. Later purchases unlock again at their level without another purchase. Revalidate saved builds after restoring exempt gear. Audit old receipt coverage first. Never infer payment source from mere ownership. Show the new rule at purchase before enabling Prestige. The skip-only purchase path needs a separate review.
3. Use the actual profile writer, pending-refold check and menu-only server gate. Use a bounded migration and a persistent settlement journal to prevent duplicates on reconnect. Map earned chest entitlements to the approved opening flow. Check every device, party flow, reconnect and multiple players before release. The surrounding frames and existing calendar ladder are previewed. Rank-exclusive prizes, budgets, chest tiers and whether rewards repeat after each Prestige remain open.
4. Keep the other Update 1 ideas separate. The beta roadmap lists the season pass, mastery, cosmetics, weekly and surprise events, fold-card looks, the winners' emote link and a later group move. Recheck current beta coverage before starting any of them. The lab and weather have their own checkout.
