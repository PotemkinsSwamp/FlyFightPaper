# HANDOFF — 2026-12-21 — Beta lane: the frame drops' biggest cause and the escaping mouse are fixed and live; a tester's ceiling and crash words wait for a publish

**Labels:** kind=product+infra · lane=beta-lane · branch=main · issues=none · areas=src/client/FlightController.luau, src/client/Hangar.luau, src/client/PlaneLooks.luau, src/client/ChalkLeaderboard.luau, src/client/CombatEffects.luau, src/shared/Lines.luau, src/shared/FlightRules.luau, tools/mouse_watch.ps1, docs/systems/performance.md
**Time:** 2026-12-21 02:16 -05:00

★ START HERE: the goal is a beta ready for strangers: never under 60 frames a second, steady, with room to spare for slower computers and phones. **Next: when the tester with the old Mac has played on version 2370 or newer, compare that pilot's matches before and after** (`python tools/read_matches.py`, then `match-records/*.json`, pilot `3ede70ff`, `fps` and `low`; leave out matches with no `FLYING` time). Done when we know whether the slowest second still falls under about 50, and if it does, what fills it.

> Read on demand: AGENTS.md → this file → [performance](../../docs/systems/performance.md) → [where a frame goes](../../docs/research/WHERE-A-FRAME-GOES-2026-12-21.md) → [the old Mac](../../docs/playtests/2026-12-21-a-tester-on-an-old-mac.md). Memories: no-measuring-chores-for-alan, busy-pc-breaks-play-tests, mute-studio-tests, studio-play-is-shared.

## STATE (verify before acting)
- Code HEAD `c301264d7` + this handoff's commit on main, pushed by the hook (the Steam lane commits here too). `git log --oneline -5`.
- Tests 1,104 passed, 0 failed (02:12, in a Studio Play). Re-run: Play, then on the Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` through `tools/studio_cli.py`.
- **Live: version 2370, Alan's publish, 02:03** (speed fixes, frame drops, mouse). `python tools/place_versions.py`. **Not live:** the ceiling strings and the crash words (`c301264d7`).
- Studio: First Fold open in Edit, my test settings cleared (`ClaudeRugPack` was there before). The other window, `ThreeMaps-FlightTest`, is Codex's.
- Cost: 2 small helpers (a page read 33k tokens, a Sonnet web search 136k); about 2 h 30 since the research; own context about 60%.

## NEXT ACTION + PLAN
1. Alan's publish of `c301264d7` (his go, his press).
2. The Mac's before and after, as above. Before: 53 to 58 frames a second in flight, slowest second 28 to 46.
3. If it still dips: with his yes, add processor time, graphics time, screen size and graphics setting to the match record (asked twice, not answered: he moved on to fixing the drops). It says which half of a slow computer is behind.
4. Left from the ranked list: tiny pieces' shadows (6), SLIM on a copy of the place (7, his go). The worst possible room's slowest 5% was 21.9 ms on his PC.
- **Holds, his explicit go each:** uploads, publish, place saves by hand, account settings or page changes, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **Boards never lose their writing** (Alan): far away a simpler version of the same words ([note](../../docs/decisions/2026-12-21-boards-sharpen-as-you-come-closer.md)).
- **The hidden skins stand still by a `Still` mark, not a copy:** a clone showed the plain plane under the skin and turned the Shark Jet into a box.
- **Not built, measured first:** cheaper joints (under 0.01 ms); parking spent shots far away (won a bench, showed nothing in a match).
- **The mouse is held from LAUNCH until one second after a fold** and taken again after Windows lets go; free at the desk and for the fold cam's cards ([note](../../docs/playtests/2026-12-21-the-mouse-leaves-the-game.md)).
- **A crash names a thing only when sure** (Alan: "a catch-all message"); patterns count only at the start of a word.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; never trade looks for frame rate; commit by exact path, push each; mute Studio tests; plain words to Alan, bad news first.

## CARRY NOTES / GOTCHAS
- **Look at what else the PC runs before believing a frame time:** other sessions' jobs (a nine-core Python, Codex) spoiled three runs tonight. Switch old and new inside one match when it can't be quiet.
- The seat-warmer: matches the tester sat out at the desk read lowest (43, slowest second 16). They say nothing about the game.
- Sixteen matches on the Mac dipped long after its hidden skins had loaded, so that fix alone does not explain them.
- The mouse: seen to hold for 53 s of Alan's own flying in Studio. In the live game, on two screens, only he can say.
- `tools/mouse_watch.ps1` reads pointer place, button down and the front program's name; nothing else.
- STATE.md is still far over its 60 lines; a rewrite is its own job.
- Older: a match with a second person live; the last of the 64 telemetry records and `PutBack`; the old skin-count rows (his go); a look at Pixel Burst from far away.

## WHAT SHIPPED / OTHER QUEUED
- `c782f6c5e` Where every ms of a frame goes, and seven ranked fixes
- `7869f69fc` Speed fixes: boards, unseen things rest, shots in one call, far Pixel Burst
- `274be4558` Live is 2360; the tester's old Mac before the fixes
- `acdf654c5` Alan's phone on 2360: 60, slowest second 57
- `a21badd07` Frame drops: hidden skins stand still, the kill feed draws only its new line
- `1364b32b0` The mouse stays in the game
- `c301264d7` A playtester's notes: cranes and planets hang from the ceiling; a crash line that names nothing
- Queued: the plan above; the rest of the [roadmap](../../docs/plan/BETA-ROADMAP.md).

## KNOWLEDGE UPDATED
- Systems: performance (where it stands), desks-and-service, planes-and-hangar, flight (Code rows). Decision: boards sharpen. Playtests: the old Mac and his phone, the mouse, the tester's ceiling and crash words; the 2026-12-16 mouse finding marked wrong. Lessons: letting unseen things rest, finding what makes the frame rate dip, `MouseBehavior` is a wish. Workshop tools: mouse_watch. Checker: OK (524 pages).

## POINTERS
- Dips: `.planning/engine-research/` (`seconds.lua` worst seconds, `halves.lua` + `fit.py`, `mpcompare.lua`, `hidden-skins.lua`). Trails: `.planning/trail-bench/` (`mk4.py`, `mklook4.py`). Pictures: `.planning/boards-before-now.jpg`, `.planning/ceiling-strings-before-now.jpg`.
