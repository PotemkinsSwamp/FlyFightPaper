# Update 1 vault | pilot progress

[Playmat](playmat/README.md) is the Free Stage 25 Rare print. Pair it with [Rush Hour](rush-hour/README.md) on Premium 25. Install both local art caches.

[Update 1 backlog](BACKLOG.md) | [Integration checklist](INTEGRATION.md)

[Loose Threads](loose-threads/README.md) comes with Cursed Plush at Premium Stage 50 in ThreeMaps FlightTest.

## Current workspace rehearsal

Finish each fresh stage with the [approved art step](assets/README.md#rebuild) before running it. Earlier cache instructions below describe the source studies. The [Cursed Plush sounds](cursed-plush/sound/README.md) use approved Roblox IDs.

Run `python -B future/science-lab/rehearse.py --stage --three` in the sibling science-lab checkout. This stages the existing ThreeMaps trial. The --current switch in flight_test.py uses the archived First Fold classroom under Vault. The science-lab stage applies the December 19 base through future/science-lab/prebeta.py. Then run `python -B future/update-one/assets/bind.py --staged --apply` from this checkout with ThreeMaps closed. This includes the [December 20 refresh](assets/refresh_beta.py). Use `--checkpoint` alone on the saved export. It includes the showroom, per-plane looks and the pit stop fix for identical builds. Run PassChecks and PerkChecks while on the level account at the main menu before joining. Both use temporary accounts. The ordinary standalone profile build still uses its own source.

## Flight log

The [pilot journal](../../docs/decisions/2026-12-15-profile-journal.md) sits on the album desk. My profile and Level rewards share a left page. The pilot photo opens the album and the illustrated strip opens Titles. Rank badges and My perks stay available on both spreads. The level account's Test tab reveals practice actions in Studio. The unlocked account hides the tab. See the [button checks](../../docs/playtests/2026-12-15-profile-journal.md).

Blue figures cover the current Flight Pass. Green figures cover the pilot's full record. More stats opens a second sheet of records and averages. Flight log returns to the first sheet. Record changes appear when a match settles. Test match payout simulates currency and XP only.

FlightEconomy.luau reads the usual four lifetime totals from the profile and additional records from the trial ledger. FlightPass.luau keeps a separate log in the pass. The week off freezes that column. Replacing the pass clears it. Prestige leaves both intact. FlightTest itself keeps data only for this Play session.

In the combined export flight_pass.py adds flight intervals to MatchService. RoundRuntime includes the clipped duration in the existing statistics operation. ProfileView.luau displays ratios calculated from total folds and deaths, with a dash for no activity and Undefeated for folds with no deaths. Flight time shows seconds, minutes and seconds, then hours and minutes. See the [decision](../../docs/decisions/2026-12-15-flight-log.md) and [checks](../../docs/playtests/2026-12-15-flight-log.md).

## Pilot album

**Every new or revised pilot card starts with the [pilot card checklist](album/CARD-CHECKLIST.md).** [Full profile art](../../docs/decisions/2026-12-15-whole-profile.md) covers the entire ID and supplies the cropped, framed banner. Each theme also supplies ink, paper and XP colors. Follow the checklist before generating art.

The [integrated ID](../../docs/decisions/2026-12-15-integrated-id.md) in the main menu and My Profile uses the same artwork. The photo and rank stay above the card illustration. The title and stamp are optional. In My Profile the illustration opens Titles and the portrait opens Pilot cards. The two buttons on the right lead to the same places.

Choose Titles to browse achievement and Flight Pass titles together. Mint marks the current preview. The check stays on the title being worn until Wear title succeeds. Select that row and choose Remove title to clear it. A lock shows that a title can only be previewed. The left page gives its requirement. Switching to another tab keeps a preview available for Fold cam and Podium. Show equipped or leaving the book clears previews. See the [combination checks](../../docs/playtests/2026-12-15-integrated-id.md).

In the local combined FlightTest, open My profile > Pilot album or tap the card itself. The left page shows what is equipped or being tried on, and how to earn each item. Tap a card or stamp name to find it. Use the wheel, arrows or a swipe to change pages. Select an owned piece to equip it. Pass and Goal labels mark locked pieces. Try them without changing your equipped design. Show equipped cancels a preview. Remove clears an equipped stamp. Back returns to My Profile.

Use Dev > Account > Everything unlocked to try the entire collection, including achievements, titles and the completed pass on a level 50, Prestige 10 test pilot. Switch back to the level account to test locks, earning, purchases and resets. The collection, title, match record and progress return to the level account's prior values. [Test results](../../docs/playtests/2026-12-15-card-sheets.md).

For lifetime goals, open [Achievements > Album goals](ACHIEVEMENTS.md). The two moving thumbnails open larger views. Drag to rotate. Fold cam uses your selected build, skin and trail. Podium loads your avatar on the winner books. These are small 3D sets, independent of the live camera. Nothing persists after stopping Play.

With Studio running, run `./future/update-one/album_cache.ps1` from the vault checkout before the first Play and after Studio changes versions. The art lives under album and assets/ui. The script copies those files to a local content folder. Use -Clean only to retire the cache. See [the local checks](../../docs/playtests/2026-12-13-pilot-album.md).

## Flight Pass in the combined test

[Season 1 concept book](concepts/Toybox.pdf) | [Original drawings by stage](TOYBOX-PROPOSAL.md). These are references for future work.

The [eight album prizes in seven approved slots](TOYBOX-PROPOSAL.md) are connected. The same page lists chest placements and bonus titles. The colored fixtures and inspection keys have moved out of both Update 1 places.

Open [Toybox Takeover](board/ToyboxStart.jpg) on the main menu or the in-match clipboard. Drag the reward cards sideways, turn the mouse wheel, swipe on touch screens or use the arrows. Both rows [fade into the ruled paper during scrolling](board/ToyboxScroll.jpg) and settle on six complete stages. Tap any card for details. How to earn takes you back to your stage. My prizes holds saved boosts and links to [Titles](board/ToyboxTitles.jpg). Preview any of the five titles there. A player earns one every ten stages even without Premium. Wear one at a time and remove it or change it as often as needed. Chests opens the regular shelf.

From the menu, try +10 Stages and then Buy Premium. The first purchase advances the free track. The second grants earlier Premium prizes while keeping your stage. Both buttons show a quote and a confirmation. Both are simulations. A fresh pilot can also skip five times and activate Premium at Stage 50 to collect the [Golden Star at 48](board/ToyboxEnd.jpg). Nothing costs real Robux. Stop Play to start over. The pass has no test panel.

Open any earned emote on the main menu pass to equip it. Emotes > Toybox previews all five on the TV, including locked rewards. The two podium roles equip separately. [Reward checks](../../docs/playtests/2026-12-19-toybox-grants.md) cover the revised lineup.

### Emote prints

[Props](emote-prints/props.svg) has five independently editable groups. [The printer](emote-prints/print.cjs) adds pencil strokes and the skin catalogue's paper grain, checks edge clearance and exports [one sheet](emote-prints/Props.png). From the repo root with the [Playmat dependencies](playmat/README.md), set NODE_PATH to the absolute path of ../Vault/PlaymatTools/node_modules and run `node future/update-one/emote-prints/print.cjs`. For a single correction, append the SVG group name to the print command (for example, `RobotMode`) to preserve the other four cells pixel for pixel. Use [cache.ps1](emote-prints/cache.ps1) with Studio open to review a draft. Register the approved sheet as `Previews/EmoteProps.png` under the [asset rule](assets/README.md), rebuild the board, then retire the draft with `-Clean`. Matching registered files take precedence.

[PassBoard](PassBoard.luau) chooses a 200-pixel cell by emote ID. [PassTrack](PassTrack.luau) keeps the artwork below the tape. Both the grid and the loading picture use these icons. See [in-game checks](../../docs/playtests/2026-12-19-pass-preview.md).

[PassPreview](PassPreview.luau) handles the single hover picture and the detail sheet. [RewardScene](RewardScene.luau) runs the mini camera and reuses the actual emote, aircraft, trail and fold systems. The pass filters Secret rewards before building either view. See [replay checks](../../docs/playtests/2026-12-19-pass-preview.md).

The [Flight Pass calculator](../../future/update-one/FlightPass.html) supplies the two prize rows and default costs when building the combined export. Its controls only affect the forecast. [Print the full plan](../../future/update-one/FlightPass.pdf) or export the table to CSV from the calculator. See the [Studio checks](../../docs/playtests/2026-12-13-flight-pass.md).

FlightPass.luau handles stage costs, completed matches, mission XP, banked boosts and grants. PassBoard.luau draws the book. PassEndpoint.luau accepts only named actions in the Studio mock. flight_pass.py converts the worksheet into PassCatalogue and connects the combined export to game menus, the profile writer, match results and the boost clock. PassChecks.luau runs against disposable profiles on the Play server. [ContinuityChecks](ContinuityChecks.luau) returns a function to run on the same server. It exercises copied profiles, replayed rewards, season replacement and voting without changing the active pilot. [Unused boost minutes](../../docs/decisions/2026-12-19-pass-boosts.md) live in extensions.passBoosts. The FlightTest profile adapter moves the old season bank on load before it can be discarded. Keep the test routes out of live builds. PassTrack.luau handles the shared scroll position and builds only the nearby cards. PassNavigation.luau tests actual hit targets on a fresh local Play client and is excluded from the export.

The [roadmap](../../docs/plan/BETA-ROADMAP.md) sets the timing. The proposed pass uses [existing mission categories](../../docs/decisions/2026-11-18-daily-and-weekly-missions.md). Season-specific direct rewards would need a deliberate exception to the [shop and chest rules](../../docs/decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md). See [Alan's stage and prize direction](../../docs/decisions/2026-12-13-flight-pass.md). Page 5 shows the proposed stage costs, missed mission scenarios and the season references. Use the five-hour preset to compare the prior flat rate with the proposed climb. Check the final stage against real matches per hour and review production time for the 20 individual cosmetic items and five bonus titles. Leave career, Prestige and catalog items outside the pass.

## Vault guides

Use the [integration checklist](INTEGRATION.md) for the feature register, dependencies, release tests and rollback steps.

Try [pilot achievements](ACHIEVEMENTS.md) in the combined export. Launch once in a match, then go to My profile > Achievements. Select Wear title on First Flight. Scroll down through Titles to Career goals to compare the longer goals for titles, trails and matching skins.

**Start with [the Prestige ladder](PRESTIGE-PLAN.md), [saved plane capacity](HANGAR-PLAN.md), and [the future skin list](COSMETICS.md).** The local StartHere.html combines these notes with [the board](board/PrestigeBoard.png) and the [badge frame sheet](board/BadgeShelf.png).

## Combined FlightTest

Open `science-lab/FlightTest/UpdateOne-FlightTest.rbxlx` from the worktrees folder and press Play. The menu's Play button takes you to [Room 14](board/Room14.png). My profile works on the menu and the in-match clipboard. The match keeps going while the clipboard is open. My profile > [Rank badges](board/BadgeShelf.png) lets you choose a level symbol and a Prestige frame for your flight ID and plane. Clear preview restores the earned display. Selecting a badge changes its appearance only. Earning Prestige changes the flight account.

The combined test opens one in-memory pilot at level 9 with the first eight gifts paid. Try My profile > Test > Test level 50 and hold the green button for two seconds. In ThreeMaps, check [permanent unlocks](PRESTIGE-PLAN.md#permanent-unlock-tokens) and five usable loadouts, then open the earned Sticker and Blue Ribbon chests. Flight, missions, the calendar and the profile all use that same pilot. Test match payout adds practice Paper and XP without inventing match statistics. The blue hold below 50 tests an early reset for free and skips unearned level gifts. Preview ceremony changes nothing. Leave the match and use the level account for resets. Stop Play to discard the pilot.

The independent profile study still uses Play a sample match and Reset sample. In both places My profile > Prestige opens the reward board. Select any prize for details, or choose My perks > See examples. [FlightTest results and controls](../../docs/playtests/2026-12-12-flight-perks.md) cover the connected version.

## What is isolated

The standalone profile export is an independent place. There is no place loader, Studio sync, shop call, account save, badge, receipt handler, combat or live match code. It uses the player's Roblox display name and portrait on the sample ID. All numbers and purchase records are synthetic. The local server checks for Studio and place ID zero. Never publish this test place. Run it from the local file. The combined FlightTest retains the December lab game's menus, Studio mock profiles and local flight systems. Only this combined export installs the temporary rewards in the game. Neither export saves a player account. The combined test has audio enabled for ceremony review. Bots remain off. The source lab stays muted.

## Rebuild

From the isolated checkout in update-one/FlyFightPaper run `python -B future/update-one/build.py` while the preview is closed. The sibling Vault folder receives the playable place, StartHere.html, the saved Studio views, RewardPlan.html and the integration pieces in Profile. Keep the sibling checkout for the linked skin library. The optional --stage switch produces staged.rbxlx for comparison while testing. It leaves the open preview alone. Open RewardPlan.html in a browser to test daily pacing and early reset estimates. It has no connection to Studio. The template in this folder needs the build step.

For the combined test keep the independent science-lab checkout and its ScienceLab-FlightTest.rbxlx. Run `python -B future/update-one/flight_test.py` with the combined place closed. With --stage it exports a comparison file to Vault/trial-room.rbxlx instead. Add `--classroom` to build UpdateOne-Classroom-FlightTest.rbxlx from FlightTest.rbxlx or combine it with `--stage` for Vault/trial-classroom.rbxlx. Build the two versions one at a time. The builder preserves both source places.

With Studio running, run `./future/update-one/rank_cache.ps1` in the update-one checkout before Play and after a Studio update. The workshop draws ten transparent sheets with headless Chrome. Without the local textures the badges can appear blank. Use -Clean when retiring the preview. The former preview_frames.ps1 is only for the older two-sheet standalone study. Release needs approved asset IDs.

Run `./future/update-one/pass_cache.ps1` with Studio open before the first Play and after updating Studio. PassArt.html renders the notebook, title, two tickets and [toy sheet](toybox/Toys.png). The cache copies [daylight and rail](toybox/Day.png), [chest](toybox/Chest.png), [block fort](toybox/Castle.png) and [train](toybox/Train.png). ToyboxScene.luau positions the pieces, adds the original menu plane and moves them only while the pass is visible and motion is enabled. Keep the side groups separate when adapting to other screens. These layers use the firstfold_vault_paper subfolder. The Flight Pass and Looks share the [approved Flight Lab view](FlightLabWindow.jpg) through PaperUI.flightBackdrop. It loads by Roblox ID. Use -Clean to retire these layers. Obtain approved asset IDs before shipping.

## What can move later

- Progress.luau owns the new rules. It reads the existing EconomyRules, Catalog and level curve. Feed the server an ordered, validated match settlement with a per-player sequence cursor. A fresh level is counted once per climb. Supply an approved level table only after tuning. With no plan there are no payouts. The fixture in Checks.luau exercises rounding-free integer Paper and chest credits, including multi-level jumps and replays. Fixture numbers are not design choices.
- ProfileView.luau handles navigation and the hold to confirm. PrestigeBoard.luau and PrestigeFrame.luau use RankSheet.luau for badge art. BadgeShelf.luau and FlightBadge.luau are cosmetic test controls only. Remove them and the TrialLevel and TrialTier overrides before any release. Ladder.luau contains the proposed cumulative benefits and sample match bonus rules. The practice server credits match Paper, XP and LevelGifts.luau rewards. Ceremony.luau presents a confirmed reset or a separately marked preview. The independent study illustrates the other perks. FlightTest uses the game systems for them. The quick ID receives the sample's Paper and Prestige fields through two isolated substitutions in build.py. The other substitutions adjust the cap message and make space for the frame beside the photo. In a release use a real read-only profile snapshot and the existing main menu return flow, replace test values with approved rewards, and exclude all practice controls.
- Exclude Practice.client.luau, Preview.server.luau, Samples.luau and Checks.luau from a release. Checks run before the preview endpoint starts. The server chooses each practice result, checks the revision and enforces a two-second Prestige hold. Sample rounds are shortcuts, not a flight simulator.
- flight_perks.py adapts the Room 14 scripts at export time and checks each insertion point. FlightProgress.luau connects the menu to the local server's profile queue. FlightEconomy.luau applies bonuses and credits crossed levels before the normal profile validation. PerkChecks.luau is a server test for independent disposable profiles and stays outside the export. Keep all four out of live builds.

## Integration decisions still needed

1. Store the extra totals from Update 1 forward. Preserve real existing counters and label their start dates. Do not invent historical per-match details from analytics. Map trusted scored rounds to the six requested stats plus deaths, wins, podium finishes and best results. Add settled XP and Paper exactly once. During production integration process every source of XP, including late bonuses, through the reward cursor in the same save transaction.
2. Preserve proof of Robux purchases separately from the equipped set. Earlier purchases remain usable. Later purchases unlock again at their level without another purchase. Revalidate saved builds after restoring exempt gear. Audit old receipt coverage first. Never infer payment source from mere ownership. Show the new rule at purchase before enabling Prestige. The skip-only purchase path needs a separate review.
3. Use the actual profile writer, pending-refold check and menu-only server gate. Use a bounded migration and a persistent settlement journal to prevent duplicates on reconnect. Map earned chest entitlements to the approved opening flow. Check every device, party flow, reconnect and multiple players before release. The surrounding frames and existing calendar ladder are previewed. Rank-exclusive prizes, budgets, chest tiers and whether rewards repeat after each Prestige remain open.
4. Keep the other Update 1 ideas separate. The beta roadmap lists the season pass, mastery, cosmetics, weekly and surprise events, fold-card looks, the winners' emote link and a later group move. Recheck current beta coverage before starting any of them. The lab and weather have their own checkout.

## Orbit camera

In the existing ThreeMaps FlightTest, open Dev and select Orbit camera, or press V. Starts at the front quarter. Hold the right mouse button and drag to circle the plane. Release to keep the angle and resume mouse steering. Scroll to zoom. At the in-match desk, right-drag works directly on the invisible Launch button. With Checkmate equipped, Test > Replay Checkmate slam runs the animation locally without a launch. V toggles it off, F6 resets to chase. It works at the desk and in flight. The plane continues moving. While orbit is active right-click belongs to the camera. Close the menu to inspect the plane.

flight_test.py calls flight_orbit.py to add DevOrbit.luau to the local flight controller and connect the existing chase camera, combat input and Dev panel. Keep the builder step out of the release export. OrbitChecks.luau is a separate [Studio input check](../../docs/playtests/2026-12-16-dev-orbit.md).
