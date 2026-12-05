# HANDOFF — 2026-12-04 — Profile card in the menu, prestige out, Mission Planner pieces cut

**Labels:** kind=ui · lane=beta-lane · branch=main · issues= · areas=src/client/ProfileCard.luau, src/client/MenuBoard.luau, src/client/FlightHUD.luau, src/server/HangarService.luau, src/shared/Ranks.luau, .planning/missions/planner, docs/decisions
**Time:** 2026-12-04 19:56 -05:00

★ START HERE: build the Missions overlay as Alan's approved "~~Homework~~ Mission Planner" (`.planning/missions/planner/planner-1-swaps.png`, two pages, a Swap tab per weekly mission). First lay the cut pieces (`.planning/missions/planner/pieces/`) together at the concept's places as an offline preview beside the concept, fix what doesn't match, one reviewer pass, then show Alan; upload only on his go. Done when Alan has seen the overlay built in Studio on PC and phone.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/decisions/2026-12-04-missions-redo-and-overlays.md`. Memories: match-the-approved-concept, concept-pieces-from-codex-sheets, visual-qa-before-showing, paper-fits-its-content, look-at-textures-before-upload, no-flat-paper-edges.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, pushed through the hook mirror ("github: pushed"). `git rev-parse --short HEAD`.
- Tests: 852 passed, 0 failed (59 suites) in Studio Play on the server, after all code below. Re-run (needs Alan's go for Play): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in the Server VM.
- Studio (id `952c9d46-d7fb-41de-af3a-5ee58ac92374`): all code pushed in with `tools/studio_push.py` (no Rojo link); place SAVED by Alan's go (Roblox version 1433). Studio in Edit, DevMute off.
- Cost this session: 1 Sonnet reviewer (~117k tokens); 5 Codex picture jobs (43k, 34k, 34k, 38k, ~6k reported; ChatGPT plan); Studio Play ~25 min total; primary context ~42% at handoff.

## NEXT ACTION + PLAN
1. Mission Planner preview: pieces at the concept's places (measure `planner-1-swaps.png`; words live in Kalam, sizes x1.594 in game), the profile card's bar pieces (`UIAssets.profile` pieces2) stretched long with ends kept; our chests, Paper icon, gold star, red X (`mainmenu.boxRed`), pins. Fix first: green label reads olive (205,206,116; lean it toward the concept's fresher green), a small loop/nub above "Mission" on the title piece, "Earn 4,000 Paper" got a chest it shouldn't (reward is Paper), weekly rows tighter than daily (shrink the days row). Show Alan the preview beside the concept; then the pieces' upload (his go).
2. Build: `MissionsScreen` becomes the planner overlay over the main menu (board dimmed); Treasure Map an overlay too (it repeats the menu's background now). Same content as today (daily 3 with free/paid swap, weekly 4, the fixed "Finish 15 daily missions" has no swap, timers, Claim).
3. Then (from the morning list): Alan's phone taps on the Menu scrap and Missions X; untaped Missions sheet upload may be moot after the redo (ask); first fold gift + end-of-first-match screen (his yes given); Paper + Robux buttons in the Hangar (options first).
- HOLDS (his explicit go each): uploads (preview first), place saves, publish (his), any new mechanic or number, any change to an approved look, Studio Play while he works, no screen control, going public.
- Stop rule: one reviewer pass on the preview; show Alan when it finds nothing he named or that breaks words-fit/paper-fit.

## DECISIONS & WHY (this session; decision notes hold them)
- Profile card: 15% bigger, grown down-right from (1460, 215); plane back in its spot (growing up-left moved the plane: rejected). Head shot 16% low. No "My profile" strip. Classroom photo off on PC too. `docs/decisions/2026-12-04-quick-profile-card.md`, menus-and-hud page.
- Prestige out until Update 1 (with the profile page, maybe a season pass): menu button + confirm sheet, server action, "Prestige ready!", hangar warning and bot stars removed; save rules and badge stars kept. `docs/decisions/2026-12-04-prestige-in-update-1.md`.
- Empty space under the plane: too narrow for a word note; backlog: group gift + notifications gift there.
- Missions redo = two-page planner, Swap per weekly row; Missions + Treasure Map as overlays; paper plane easter egg (wiggle on pin, enough taps → loop and re-pin) on the backlog. `docs/decisions/2026-12-04-missions-redo-and-overlays.md`.
- Match timer: the pencil never shrinks while only digits change (Kalam digits differ in width: it pulsed on phones).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories: paper-fits-its-content (board pieces grow toward empty space), fix-the-annoyance-only, codex-code-jobs-broken-new-pc (pictures only, collect from `%USERPROFILE%\.codex\generated_images\<session>`).

## CARRY NOTES / GOTCHAS
- Name cut-outs are smooth-edged (stacked stroked copies + rounded band); Alan didn't object; torn edge would need an upload.
- Codex picture jobs: say the token cost; briefs forbid every tool but image generation.
- `src/first/UIAssets.luau` must be pushed when new picture ids appear (Studio's copy was stale).
- Lag spikes Alan felt in Studio: still not looked into.

## WHAT SHIPPED / OTHER QUEUED
- Shipped: 01cf357ff card replaces stats note · 55ab3f0ea 20% bigger (rejected) · b366c42ae 15% down-right, plane back · c55490e45 no My profile strip, timer pulse fix · aef341aaa prestige out, card in two crops · 6323c31fb decision: missions redo/overlays/easter egg · 9d301d92d planner concepts · 138d8e63c concept with weekly swaps · 506f90d6f piece sheets cut · this handoff.
- Queued: plane easter egg; gifts under the strips; prestige + profile page (Update 1).

## KNOWLEDGE UPDATED
- docs/decisions: prestige-in-update-1, missions-redo-and-overlays (new); quick-profile-card status. docs/systems: menus-and-hud (card, board, timer, Missions redo), economy-and-shop (prestige out). lessons.md: Kalam x1.594, crops not 9-slice, grow toward empty space, new module push. STATE.md top. Memory paper-fits-its-content extended. Checker: OK (324 pages).

## POINTERS
- `.planning/missions/planner/` (concept, crops, `sheet-*.png`, `pieces/`, `check-*.jpg`, prompts); `src/client/MissionsScreen.luau`, `src/client/TreasureMap.luau`, `src/client/ProfileCard.luau` (piece/crop pattern to copy); `.planning/profile-sheet/preview.py` (preview method).
