# HANDOFF — 2026-12-15 — Chests are done with Alan; next, a button on his own live account that unlocks everything and puts his real profile back

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client/ChestOpening.luau, src/client/HangarChests.luau, src/client/ChanceBar.luau, src/client/ChestPapers.luau, src/client/ShopScreen.luau, src/client/MenuController.luau, src/shared/LooksRules.luau, src/server/ProfileService.luau, src/server/FlightService.luau, src/client/FlightController.luau, config/looks.json, docs
**Time:** 2026-12-15 16:33 -05:00

★ START HERE: Goal: on his own account in the real Roblox game, Alan presses a Dev button and has everything unlocked (or
Paper to buy with), and when he switches it off he has exactly the profile he had. Opening action: read how the Studio
button does it (`ProfileRuntime:devAccount`) and tell Alan in plain words how the live one will keep his real save safe.
Done when, in a test that stands in for the live save: on shows everything, off brings back the same Paper, level, parts,
skins and builds, and leaving or crashing while it is on also comes back to the real profile.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file. Then only what the step touches: [saving](../../docs/systems/saving.md),
> the dev menu on [menus and HUD](../../docs/systems/menus-and-hud.md), [one dev menu](../../docs/decisions/2026-12-04-one-dev-menu.md).
> Memories: dev-button-not-workspace-switch, plan-before-building-features, play-runs-to-check-are-authorized, mute-studio-tests, chest-repeats-are-the-risk.

## STATE (verify before acting: state drifts between sessions)
- Code HEAD `b38a44c54` on main (this handoff's commit follows). The commit hook pushes to GitHub ("github: pushed"). Confirm: `git rev-parse --short HEAD`.
- Tests: 959 passed, 0 failed, on the final files. Re-run in a Play, Server side: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- First Fold (place 132768925825316) is open in Studio, in Edit, with every file of this lane matching the repo. **Not saved, not
  published.** Its Studio id changes when Studio restarts: take it from `list_roblox_studios`. DevMute and DevAccountPaper are unset.
- Rojo: my `rojo serve` crashed (a file it watched went away) and Studio's plugin was not connected. Copy files in with
  `python tools/studio_push.py STUDIO_ID FILE "game.…path"` (Edit only; a new script needs its ModuleScript made first), or start Rojo and ask Alan for Connect.
- Other lanes: marketing (Claude session "Pre-beta game marketing research") says First Fold is free and needs no asking for now; Steam runs on its own.
- Cost: one small web-page reader (19k tokens) and four Codex pictures (his ChatGPT plan); the rest in this session, whose own context ran very full over two days.

## NEXT ACTION + PLAN
1. **The live unlock button.** His words: "I need a dev button on my profile account, like actual in Roblox, that gives me like a
   button I can press to give me paper. Because some of the things to test, I need to be able to buy them. Or I need an unlock
   everything button like I have in the studio. So for my profile, that unlocks everything, but then if I click it off, it resets
   back to my natural profile. So like what my actual profile actually has."
   What is already true:
   - The Dev button already shows in the live game, for the game's owner only (`ServiceRules.devAllowed`, set by the server). The row "Account: everything unlocked" is Studio only (`studio = true` in `DevTools`, and `devAll` in `HangarService` needs Studio and the practice save).
   - `devAccount` writes straight into `e.profile.Data`. On a live save that would be stored, and the way back (`e.devLevel`) is only in the server's memory: a crash, a leave or a server move while it is on would make it permanent. So the real save must stay untouched while it is on.
   - Things that would leak out of a test account: the "recorded owners" count on skins, telemetry, ranks and rating, missions, friend and invite rewards, and Robux purchases (a receipt must reach the real profile). Decide each; refusing Robux buys while it is on is the simple answer for the last.
   - Everything on gives nothing to buy, so "to test buying" he also needs the Paper half (Studio's level account does this: level 12, free gear, set Paper).
2. His notes from publishing: LAUNCH right after joining, aim switch, Swift Fold's 80 s of Lift, standings strip, Paper count, the Robux button under Buy another, the chance bar. Write them in `docs/playtests/`.
3. [What's-next list](../../docs/plan/BETA-ROADMAP.md) 18 to 20: the aim guide jumping between planes in a group (the design needs his OK), the abacus bead boxes, the 12-plane frame rate with the shine.

**HOLDS, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or
numbers he has not asked for. Never press a Robux button. His ask above is the go to build the button; show him how it keeps his save safe first.

## DECISIONS & WHY (this session)
- **Chests: repeats stay, the chance climbs, nothing is guaranteed** ([note](../../docs/decisions/2026-12-15-chest-chance-climbs.md)): the risk is why anyone buys the exact skin. A "sure by the 10th chest" version was built and replaced the same day.
- **Steps: +3% a miss on Paper and Sticker, +5% on Blue Ribbon and Golden Star.** Sticker past +3 would undercut Blue Ribbon. The bar keeps "Legendary+" (that rarity and better together): "keep as is i think its good".
- **After a prize** ([note](../../docs/decisions/2026-12-15-chest-prize-page.md)): back to the page you were on; Buy another, Paper over Robux; papers in each chest's own materials. Prizes & odds sits beside it on purpose (Roblox wants the odds in reach of every buy, and they move).
- **The server sends no words when a chest opens, on purpose:** the line gave the prize away on the page behind.
- **First launch:** the player's own device flies the takeoff ([note](../../docs/decisions/2026-12-15-aim-locks-last-weapon-smooth-first-launch.md)); bots stay server-flown.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and "How to check work"; the house rules on paper, words and sizes are in the `design-theory` skill's checklist; show speeds to Alan as "of 100 players" and in matches, never only an average.

## CARRY NOTES / GOTCHAS
- **After he publishes, the servers must restart:** the save gained `chests.misses`, and an old server refuses a save that has it.
- The four chest-paper pictures were still "Reviewing" at Roblox when uploaded; they showed fine in Studio. If a chest's papers are ever blank live, look there first (`assets/ui/chestpapers/uploads/`).
- The Robux button under Buy another, and the page after closing Roblox's window, are built but never pressed.
- After he publishes, read the server logs for "Launch rescue" and "Winners' hold … failed for".
- The daily gift reminder needs a publish and 100 visits before Roblox sends any.
- New traps of today are the last five lines of [lessons](../../docs/workshop/lessons.md).

## WHAT SHIPPED / OTHER QUEUED
- `97cf03c20` sticky plane pick taken out · `bfeb27564` held 2, thumb tip, launch rescue · `a49b02f26` STATE · `b9bb8f8ba` faster gun on FIRE · `8ca43f427` console backlog line
- `26a85364f` roadmap list · `dc8760de2` smooth first launch, aim switch · `4187cbedf` Lift by plane type · `54d95fbea` reminder words
- `ecb941e38` standings paper, Paper count, reminder id · `d613b770d` `ca9c6caea` `c68bee5c4` their looks to his notes
- `fedeb2b86` chest idea noted · `8698c68ae` `4fb575e2b` sure prize (replaced) · `ff8e78b29` the climbing chance and bar · `54bbd596b` slower steps · `daa6483a4` bar kept
- `dcf9b1cfe` Done, Buy another, chest papers · `b38a44c54` papers uploaded, bigger on phones
- Queued: the plan above.

## KNOWLEDGE UPDATED
- New: decisions `2026-12-15-aim-locks-last-weapon-smooth-first-launch`, `2026-12-15-chest-chance-climbs`, `2026-12-15-chest-prize-page`; playtests `2026-12-15-aim-switch-and-first-launch`, `2026-12-15-chests-designed-live`; five lessons.
- Rewritten: the chest parts of economy-and-shop, saving (`chests.misses`), STATE's beta line. Memories: chest-repeats-are-the-risk, no-notebook-slip-for-new-pieces.
- Checker: `python tools/check_docs.py` OK.

## POINTERS
- Live account: `src/server/ProfileRuntime.luau` (`devAccount`, `devSwitch`, `KEPT`), `src/server/ProfileService.luau`, `src/server/HangarService.luau` (`devAll`), `src/client/DevTools.luau` (Account rows), `src/shared/ServiceRules.luau` (`devAllowed`).
- Chests: `src/client/HangarChests.luau` (`Chests.another`), `ChestOpening`, `ChanceBar`, `ChestPapers`; art cutter `.planning/chest-sure/build/pack.py`; pictures `.planning/chest-sure/for-alan-*.jpg`.
