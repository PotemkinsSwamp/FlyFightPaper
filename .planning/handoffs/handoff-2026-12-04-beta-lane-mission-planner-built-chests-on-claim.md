# HANDOFF — 2026-12-04 — Mission Planner built as an overlay; mission chests to open on Claim

**Labels:** kind=ui · lane=beta-lane · branch=main · issues= · areas=src/client/MissionsScreen.luau, src/client/TreasureMap.luau, src/client/MenuController.luau, src/client/DeskHangar.luau, src/client/HangarChests.luau, src/client/HangarCustomize.luau, src/shared/Missions.luau, src/server/ProfileService.luau, src/server/HangarService.luau, src/client/DevTools.luau, assets/ui/planner, .planning/missions/planner
**Time:** 2026-12-04 21:23 -05:00

★ START HERE: first put commit 0a262e056's four client files into Studio (Alan was in Play, so they never went in) and delete the old `MissionsDropdown` script there; then build Alan's chest choice: **Claim! on a chest mission asks "Skin chest or Trail chest?" (+ "Later") and opens it right there over the planner**. Done when Alan has claimed a mission chest in Play on PC and phone and seen it open.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/decisions/2026-12-04-missions-redo-and-overlays.md` (all of today's Missions rulings). Memories: plan-before-building-features, player-psychology skill, alan-does-play-checks, studio-play-is-shared, no-flat-paper-edges, text-fits-its-box.

## STATE (verify before acting)
- HEAD `e67aba14c` (main), pushed ("github: pushed"). `git rev-parse --short HEAD`.
- Tests: Missions spec 20/20 passed (run in Edit on a cloned `ReplicatedStorage.FlyFightPaper`, `docs/workshop/lessons.md` "Building a menu from cut pieces"). Full suite (852 at last handoff) NOT re-run since `Missions.luau`/`ProfileService` changed: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server in Play (needs Alan's go while he works).
- Studio `952c9d46-d7fb-41de-af3a-5ee58ac92374`: has everything up to f45a5f14a (pushed with `tools/studio_push.py`). **Missing: 0a262e056** — `DeskHangar`, `MissionsScreen`, `HangarChests`, `HangarCustomize` (paths `game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.<Name>`); and the Studio copy still has `MissionsDropdown` (delete it; nothing requires it once DeskHangar is in). Place NOT saved since v1433 (needs his go).
- Cost this session: 2 Sonnet reviewers (~118k, ~117k tokens); 5 image uploads; no Codex; no Play runs of mine (Edit renders only); primary context ~42% at handoff.

## NEXT ACTION + PLAN
1. Push the four files + delete `MissionsDropdown` in Studio (Edit only; check Alan isn't in Play — `get_studio_state`). Then an Edit render of the planner (lessons.md recipe) to see nothing broke.
2. Chest on Claim: how-it-works note for Alan first (his rule for new mechanics; the ruling itself is given). Today the chest goes to `p.chests.stock` (`payMissionReward`), shared by the Skin and Trail pages; opening = `openChest` with `source="earned"` (`HangarChests.open`). The choice note must be a real overlay piece (design-theory skill; words fit, paper fit) and work on a phone.
3. Alan's Play check of the planner (Swap, Claim!, X, taps blocked behind, desk strip on PC opens the planner, red "!" on the strip, Treasure Map overlay — never seen on screen by me yet).
4. Then the morning list: phone taps on the Menu scrap and Missions X; first fold gift + end-of-first-match screens; Paper + Robux buttons in the Hangar (options first).
- HOLDS (his explicit go each): uploads (preview first); place saves; publish (his); any new mechanic or number; any change to an approved look; Studio Play while he works; no screen control; going public.
- Stop rule: one reviewer pass per new picture before showing him; fix only what breaks words-fit/paper-fit or what he named.

## DECISIONS & WHY (all in the decision note above)
- Planner built from the approved concept; Alan's preview notes: shadows on every paper, words centred on their paper, hand-drawn pieces keep their shape (shorter = middle band cut out), "Earn Paper" shows the Paper picture, pages inside their red margin lines (left strips reach the spiral; right strips shorter), weekly strips 119 tall (room is used up; moving the bottom timer beside "This week" would free ~13 px each — offered, his call).
- Green label: concept measures the same olive as the cut piece; leaned slightly greener as asked.
- Calendar star = 2 of the day's 3 dailies (was 1); dev "Finish one daily" finishes the next open daily as a real finish.
- Missions + Treasure Map are overlays over the dimmed main menu (`MenuController` keeps `paper.home` under them; blockers catch taps); map always uses its no-cork pictures (my call, on Decisions to review).
- No "You found" sheet after a chest opens (it showed through behind the opening); PC desk Missions strip opens the planner (drop-down deleted).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; studio-play-is-shared (pushes fail in Play: "Edit datamodel is not available").

## CARRY NOTES / GOTCHAS
- Alan's dictation picked up a podcast (Tucker Carlson/Israel talk) mixed with his notes: ignore such parts, say so once.
- Missions `float(false)` dims at 0.45; timers use UTC days (today circles Sat on Friday evening EST) — matches the server.
- `MissionsScreen.ready` now feeds the desk strip's "!"; `MissionsScreen.bar` and the dropdown are deleted.
- `.planning/missions/planner/preview.py` numbers are older than the game's (margins moved in code only).
- Lag spikes Alan felt in Studio: still not looked into.

## WHAT SHIPPED / OTHER QUEUED
- Shipped: 02d241c3a preview · 40e2edce5 preview round 2 · 014f82b3b pieces uploaded · 3744c8c52 planner + map overlays · 875252391 margins · 104d0bfdd buttons off edge, taller weekly · f45a5f14a star at 2 of 3 + dev button · 0a262e056 desk strip opens planner, no You found · e67aba14c decision: chests on Claim · this handoff.
- Queued: chests on Claim (ruled); bottom-timer move (offered); plane easter egg; gifts under the strips; prestige + profile page (Update 1).

## KNOWLEDGE UPDATED
- docs/decisions/2026-12-04-missions-redo-and-overlays.md: star rule, chests on Claim, no You found, PC strip. docs/systems/menus-and-hud.md: planner built, overlays, desk strip, Code table (dropdown removed). docs/systems/saving.md: dev "Finish one daily". docs/workshop/lessons.md: new section "Building a menu from cut pieces". Checker: OK.

## POINTERS
- `src/client/MissionsScreen.luau` (piece/words/bar helpers, layout in concept pixels x K); `assets/ui/planner/ready/PlannerLayout.txt`; `.planning/missions/planner/` (concept, preview.py, pack.py, studio-planner-edit.jpg); `src/client/HangarChests.luau` (`open`, earned chests); `src/server/ProfileService.luau` (`payMissionReward`).
