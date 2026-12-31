# Update 1 backlog

## Before release

### 01 | Redesign the five Toybox Takeover titles

**In FlightTest.** Alan chose the [classroom titles](../../docs/decisions/2026-12-15-toybox-titles.md). The [desktop picker check](../../docs/playtests/2026-12-15-flight-titles.md) covers all five. Finish the other screen checks before release.

Start with the [milestone lineup](TOYBOX-PROPOSAL.md), [current sheet](album/Milestones.png) and [sheet builder](album/Milestones.html).

- [x] Keep Toybox Rookie and replace the other four with the approved designs.
- [x] Check the Toybox King crown and gold letters at actual size in the picker and card.
- [ ] Check short names, a 20-character name and a particularly wide name. Keep the rank beside the name, the title on its own line and the card illustration and stamp visible.
- [ ] Review the picker, My Profile, Pilot album, fold cam, podium and aircraft labels in desktop and phone layouts. Compare at full size and in greyscale, then show Alan the old and new designs together.
- [ ] Get final art approval before release. Preserve earned IDs when replacing art. Follow the [integration checklist](INTEGRATION.md).

### 02 | Show season and lifetime stats in My Profile

- [x] Compare Season and Lifetime in [My Profile](README.md#flight-log). [FlightTest checks](../../docs/playtests/2026-12-15-flight-log.md) cover Prestige and replacing the pass.
- [ ] At release verify persistence across servers and the real season boundary. Mark any future season-only goals explicitly.

### 03 | Add a few map achievements

- [x] Link all three [career sets](ACHIEVEMENTS.md#career-goals). Preview the nine Looks rewards from their achievement cards before or after unlocking them.
- [x] Review the new Shredder titles and preview page with Alan. [Captured Pieces correction](../../docs/playtests/2026-12-22-pilot-journal.md#captured-pieces).

- [x] Award [Paper Scraps](paper-shredder/README.md#paper-slicer-trail) for Paper Slicer.
- [x] Equip [Paper Shredder](paper-shredder/README.md#full-flight) through Looks and grant it with Master Shredder.
- [x] Unlock [Cut to Pieces](fold-effects/README.md#cut-to-pieces) with the skin, select it independently and upload all three [Looks prints](paper-shredder/README.md#looks-images).
- [x] Keep Paper Shredder Legendary.
- [ ] Alan to judge the [short mechanical fold sound](paper-shredder/README.md#full-flight) in a match.

- [x] Six [named discoveries](ACHIEVEMENTS.md#discoveries-in-threemaps) with hidden rules and achievement notices. [Bonus challenges](ACHIEVEMENTS.md#bonus-rewards) are in the same list. Storm Chaser gives a single trial chest for the pair of survival goals.
- [x] Upload [white-plane rewards](album/weather/README.md) and verify them in FlightTest without local art.
- [x] Require [continuous flight](../../docs/playtests/2026-12-21-weather-album.md#continuous-flight-and-title-cards) for each of five complete events per weather title.
- [ ] Review targets against actual completions before rollout. Keep Snow Day goals out of the available list until the map is playable.
- [x] Show [six career titles](ACHIEVEMENTS.md#career-goals) without pending decoration rewards. Preserve lifetime credit for Update 2.

### 04 | Build the Toybox Takeover rewards

- [x] [Playmat](playmat/README.md) is available for Free Stage 25 in FlightTest. Alan approved the printed plane.
- [x] [Rush Hour](rush-hour/README.md) is on Premium 25 in the same local trial. Alan approved the pairing after the traffic speed pass.
- [x] Build [Wind-Up Rex](wind-up-rex/README.md) at Free 50 in FlightTest. Try Dev > Match > Preview Rex combo. Alan is reviewing the revised metal finish, tapered snout and red brackets.
- [x] [Measure Rex and Plush](../../docs/playtests/2026-12-19-toybox-polish.md) and test all 12 pilots wearing Rex. Use the gameplay motion in both Stage 50 previews.
- [ ] Finish the [release checks](wind-up-rex/README.md#before-release) for Rex, including real phone performance and weapon clearance.
- [x] Build [Snap Attack](snap-attack/README.md) with the Free Stage 50 set. Alan accepted the faster hardware.
- [x] First [Cursed Plush model](cursed-plush/README.md) in ThreeMaps FlightTest. Review the folded fins, moving ears, heartbeat and look-back in a live chase.
- [x] Bundle [Loose Threads](loose-threads/README.md) with Cursed Plush at Premium 50 in FlightTest.
- [x] Bind approved Loose Threads art and check the heartbeat in ThreeMaps.
- [x] Approve and upload the [voiced Plush shots, flyby and Awakening](cursed-plush/sound/README.md).
- [x] Try the [fold system and Stuffing Burst](fold-effects/README.md) on Free 35. The bear stamp moved to Premium 35.
- [x] Build [Jack in the Box](fold-effects/README.md) at Premium 45 and exercise the shared budget.
- [x] [Mint Condition](fold-effects/README.md#mint-condition) shares Free Stage 49 with 500 Paper. Jack in the Box stays on Premium 45.
- [x] Build [Looks](looks/README.md) with rarity dividers and live previews in ThreeMaps.
- [x] Prototype the [signature folds](../../docs/decisions/2026-12-18-looks.md) and upload the approved [Looks prints](looks/README.md#card-art).
- [x] [Automatic signature folds](../../docs/playtests/2026-12-19-signature-folds.md) for old and new owners. Checked the reward sheet and Looks on desktop and simulated phone.
- [x] Retest idle lick, awakening, damage and repair. Check the silhouettes in both the pass and Looks and exercise 72 mixed builds.

- [x] Apply the [podium roles and balancing swaps](../../docs/decisions/2026-12-18-toybox-podium-and-previews.md). [Test earning and equipping all five emotes](../../docs/playtests/2026-12-19-toybox-grants.md), TV previews, normal podium selection and Mint Condition.
- [x] [Framed reward previews and Secret teaser](../../docs/playtests/2026-12-19-pass-preview.md) in FlightTest. Only cosmetics open hover previews.
- [x] Replace the five repeated emote smileys with [drawn prop icons](README.md#emote-prints) in FlightTest.
- [x] Register the [five approved emote prints](emote-prints/Props.png) and verify the uploaded sheet in a fresh client.
- [ ] Check physical phone performance, controller focus and longer sessions. Review the remaining prize art. Keep desk and hangar decorations and launch effects in Update 2.

### 05 | Test Update 1 as a whole

- [x] [Isolate rendering costs](../../docs/playtests/2026-12-19-shredder.md#object-isolation) in fixed views. Combine moving rock panels and avoid redrawing hidden ash and graphite.

- [x] [ThreeMaps test](../../docs/playtests/2026-12-19-update-one-integration.md) with one client and eleven bots. Check the full timer, a repeat map vote and the switch from Classroom City to Science Lab. Compare awards across the vote.
- [x] Verify seven simulated reconnects, settlement retries, both tracks, retained cosmetics and [boost rollover](../../docs/decisions/2026-12-19-pass-boosts.md) on copied records.
- [ ] Repeat the [integration checklist](INTEGRATION.md) with real server handoff and a shared calendar. Check late arrivals, reconnects, settlement retries and season rollover with real server storage before release.
- [x] Stage [room transfers and pilot replacement](../../docs/playtests/2026-12-19-update-one-integration.md#full-transfer-retest) in ThreeMaps. Check both team modes during travel.
- [ ] Recheck the remaining hitch leaving the lab in foreground Play, then with multiple clients, phone controls and release streaming settings.

### 06 | Revisit the desk vote and countdown design

Start from the illustrated clothesline ballot in ThreeMaps-FlightTest. Use Maps > Test vote for a quick look, then watch one full round ending to judge the timing.

- [x] Redesign the clothesline, map and mode labels, vote receipt, Ready and Cancel, winning banner and countdown. Checked the full ending in ThreeMaps.
- [x] Hide, reopen, change a vote and return from Customize and Loadouts. Checked the selected portrait, totals and launch choice on desktop and simulated phone.
- [ ] Alan's side-by-side design review. See Vault/Desk-vote.html and the science-lab worktree's 2026-12-19-desk-vote playtest.
- [ ] Physical phone and multiple human voters. The 12-plane test had eleven bots, which cannot vote.

### 07 | Flight performance, deferred

Alan paused optimization on December 20 to bring the pre-beta changes into FlightTest first. Resume from the player camera with all twelve planes and compare calm flight with the eruption.

- [ ] Keep 60 FPS in [crowded Mythical fights](../../docs/playtests/2026-12-19-shredder.md#full-mythical-eruption). [Distant trail comparison](../../docs/playtests/2026-12-19-shredder.md#distant-trail-comparison) reached 32.6 FPS in a full Mythical eruption. [Fresh-process paired runs](../../docs/playtests/2026-12-19-shredder.md#fresh-studio-and-matched-eruptions) averaged 51.4 FPS calm and 36.6 erupting. [Projectile retest](../../docs/playtests/2026-12-19-shredder.md#projectile-retest) reached 53.1 FPS calm and 41.7 erupting. [Eruption CPU check](../../docs/playtests/2026-12-19-shredder.md#eruption-cpu-check) reached 74.7 FPS calm and 50.8 erupting. [Mythical retest](../../docs/playtests/2026-12-19-shredder.md#mythical-trail-and-combat-retest) reached 58.9 FPS during a fixed eruption and only 30.8 FPS on short launches. [Player camera pass](../../docs/playtests/2026-12-20-chase.md) averaged 57.9 FPS calm and 41.1 erupting in 12-second flights. [Room scheduling and worker checks](../../docs/playtests/2026-12-20-room-timing.md) gave mixed live results. Trace render preparation and waits with matched combat, then check standalone when an isolated Player build exists. Address streamed map transfer hitches and repeated Play texture warnings. Keep the weather and scenery intact.

### 08 | Mobile loading audit before release

- [ ] Compare the current pre-beta build and Update 1 on the same phones and network, including a lower-memory phone. Repeat first joins and cached rejoins. Use desktop as a control. Record device, graphics settings, connection, build and map. Compare Classroom City first, then measure Snow Day and Flight Lab separately.
- [ ] Time the first legible menu, responsive Play button, ready hangar and first controllable flight. Track download volume, concurrent requests, peak memory, missing textures and frame stalls. Separate loading screen time from background work.
- [ ] Trace what actually loads before Play. Check the equipped mini profile, other pilots' banners, stamp sheets, pass and achievement previews, skin warmup and parked maps. Measure first opens, repeated opens, map swaps and whether memory settles after closing.
- [ ] Test one change at a time. Prioritize equipped and visible items, defer unused art, share sheets where it saves downloads and release idle previews. Check for delays moved to the first flight or menu open.
- [ ] Keep changes only when repeated runs improve the measurements without reducing visual quality. Compare the same views at full size on the same device. Reject blur, late textures, missing details and pop-in. Report the before and after results and any regressions.

### 09 | Permanent Prestige unlocks

- [x] Adapt Part tokens to [Mint upgrades](PRESTIGE-PLAN.md#permanent-unlock-tokens) in the updated rehearsal.
- [ ] Recheck the [three public flight and aiming failures](../../docs/playtests/2026-12-31-public-refresh.md) before shipping.
- [x] Replace slot rewards in ThreeMaps with [permanent unlock tokens](PRESTIGE-PLAN.md#permanent-unlock-tokens). Keep the five beta slots.
- [x] Verify [purchase checks, saved planes and replay protection](../../docs/playtests/2026-12-22-prestige-tokens.md).
- [x] Move the Gear token to Prestige 5 and add [full token resets](PRESTIGE-PLAN.md#reset-tokens) for 10,000 Paper.
- [ ] Verify durable purchase history and cross-server spending before rollout.
- [x] Settle the [Prestige Vault proposal](../../docs/decisions/2026-12-21-prestige-tokens.md#prestige-vault-deferred).

### 10 | Direct Prestige rewards

- [ ] Review the [cosmetic ladder](PRESTIGE-PLAN.md#reward-ladder) for overlap with Robux items. Review the [four Flight Academy concepts](COSMETICS.md#flight-academy-concepts) and confirm the Prestige 10 bundle. Keep [hangar and launch work](../update-two/README.md#prestige-rewards) in Update 2.

- [ ] Design the [Hall of Fame card](../../docs/decisions/2026-12-23-hall-of-fame.md) for Prestige 9.
