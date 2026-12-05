# HANDOFF — 2026-12-05 — First three minutes all built: first fold stamp and "What next?" in; next the phone check

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues= · areas=src/client/FirstFold.luau, src/client/WhatNext.luau, src/client/TallyHelp.luau, src/client/RoundEnd.luau, src/client/MenuController.luau, src/client/FirstVisit.luau, src/client/PlaneDeaths.luau, src/client/ChaseCamera.luau, src/client/DevTools.luau, src/server/ProfileService.luau, src/server/RoundRuntime.luau, config/economy.json, .planning/first-fold, .planning/what-next
**Time:** 2026-12-05 01:05 -05:00

★ START HERE: every piece of the first three minutes is built and played on PC. Next (Alan's pick): **the whole first visit on a phone**. Alan runs it in Studio's phone view (Dev > Account > First visit → arrows → LAUNCH → fold → End match now → Got it! → "What next?"), plus the Menu scrap and Missions X taps; fix what he names (words fit, tap sizes, overlaps). Done when he has run it at phone size and says it's good.

> Read on demand: CLAUDE.md → AGENTS.md → this file → `docs/decisions/2026-12-05-first-fold-and-what-next.md`. Memories: alan-does-play-checks, studio-play-is-shared, text-fits-its-box, paper-fits-its-content, overlays-catch-taps, mute-studio-tests.

## STATE (verify before acting)
- HEAD after this handoff's commit (main), pushed by the commit hook ("github: pushed"). `git rev-parse --short HEAD`.
- Tests: 854/854 in Play on the Server (2026-12-04 run of this session, after the server changes); later changes were client-only. Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` on the Server in Play (Alan's go).
- Studio `952c9d46-d7fb-41de-af3a-5ee58ac92374` has every file (pushed with `tools/studio_push.py`), Edit mode, DevMute off. Place NOT saved since v1433 (his go).
- Upload: `rbxassetid://133572849911226` FIRST FOLD! stamp (Studio MCP `upload_image`, 2026-12-04); not yet seen loading from Roblox (my clip used a local copy). Check on screen in the next Play.
- Cost: 3 Sonnet reviewers (~115k, ~114k, ~114k); ~6 Play runs of mine (Alan's go each); no Codex. Primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. Alan's phone check above. Fix only what he names or what breaks the words/paper-fit rules on his screenshots.
2. Then (his options, not started): B. Paper + Robux buttons in the Hangar (2-3 layout options first); C. publish and test beginners' rooms (publish is his).
3. **Offered, needs his go: smarter testing** (Alan asked 2026-12-05): (a) a dev switch that hands the player's plane to the bots' own chase-and-shoot brain, for real folds without live reaction; (b) a one-call scenario runner (first visit → LAUNCH → fold → end match → Got it) that logs each step. Dev tools only.
- HOLDS (his go each): uploads (preview first); place saves; publish (his); new mechanics/numbers; changes to approved looks; each Studio Play run of mine; no screen control; going public.

## DECISIONS & WHY (all in the decision note)
- First fold look A; "slow only the fold" (shared match: only shreds + camera slow). 100 Paper once (`firstFoldGift`, lesson `firstFold`). Stamp "lacklustre" → punchier version in, improvement = backlog A9 ("ok for now").
- "What next?": after the report card goes away; full dim, no taps behind, mouse free; Learn more = main menu + Training. First match marked at the first visit's LAUNCH (`FirstVisit.firstMatch`) or a held gift.
- Tally help: 15 s auto-close; mouse free while up. Putting it away sets `CardRead` (the card outlives RESULTS; the held gift and "What next?" never came before).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above. Pushes to Studio fail during Play ("Edit datamodel is not available"): push after Play stops and re-check.

## CARRY NOTES / GOTCHAS
- Studio uploads: localhost `http.server` + MCP `upload_image` (lessons.md); never hand Alan an upload command.
- MCP video stops at 30 s; `PreloadAsync` says Failure for every asset in Studio (lessons.md).
- "What next?" strips' clicks: Alan tried them ("it's good"); my runs saw only the auto-close at the next round.
- STATE.md 59 lines.

## WHAT SHIPPED / OTHER QUEUED
- 41be0eef5 Next day under Missions · 5a59229c5 first fold + gift · 394d4d43b Fold a bot dev button, popups hide, test takeKept · 52d9dc446 punchier stamp · 8dfa5c870 backlog A9 · 91c27a5a0 What next? preview · ed7181357 What next? card · 54a251c17 follows the first match · b733142bd waits for the card to go · b87ee489c dim + mouse free + routes · 41c5427e6 marked at LAUNCH · 2711af2c1 CardRead on help put away, 30 s · 5bcdbb790 15 s · 41159af54 help frees the mouse · this handoff.
- Queued: B and C above; smarter testing (offered); stamp A9; earlier queue (day-change already a dev button; bottom-timer move in the planner; plane easter egg; gifts under the strips; prestige + profile page, Update 1).

## KNOWLEDGE UPDATED
- docs/decisions/2026-12-05-first-fold-and-what-next.md (+ README line); docs/playtests/2026-12-05-first-fold-and-what-next.md (+ README line); docs/systems/tutorial.md (Where it stands 2026-12-05, Code: FirstFold, WhatNext); docs/systems/menus-and-hud.md (tally help 15 s, mouse, CardRead); docs/workshop/lessons.md (Studio upload route; first match's end lessons); docs/plan/RELEASE-BACKLOG.md A9; state/STATE.md. Checker: OK.

## POINTERS
- `.planning/first-fold/` (preview.py, play-first-fold.mp4); `.planning/what-next/` (preview.py, preview.jpg); `src/client/FirstFold.luau`; `src/client/WhatNext.luau`; `MenuController` CardRead handler and `Menu.whatNext`.
