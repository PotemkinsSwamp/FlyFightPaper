# HANDOFF: 2026-12-23: all 6 builds of the first 60 seconds are built and tested in Studio; Alan's publish is next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs
**Time:** 2026-12-23 06:36 -05:00

★ START HERE: Alan publishes FFP Test and flies it on a phone as a new player; fix what he finds; then he publishes the real game. Done = the real game's version carries the six builds and `python tools/read_matches.py` shows new players' first matches on it.

> Read on demand: AGENTS.md, then this; [the decision](../../docs/decisions/2026-12-23-the-first-sixty-seconds.md); earlier checkpoints of the same day for each build.

## STATE
- main, on GitHub: `7704a5012` first minute, `125cd497f` quick launch, `987309779` easier aim, `6c0e408e7` early chest, `54013f374` staying upright, and the preset guns in the commit before this file's.
- Tests: 1,187 passed, 1 known failure (Shapecast, the test engine's): `rm -f D:/FlyFightSteam/build/tests.log; FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Both Studio windows, FFP Test (209a9a18...) and First Fold (35312c13...), hold all 39 changed files, byte for byte, in Edit. Neither is published. Live is 2433.
- Played by script: every build at phone (iPhone 16 simulator) and PC size in FFP Test; a new player's start and takeoff in First Fold. No script errors.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Alan: publish FFP Test, try it (Dev > Account > "Brand-new player (test)"; Dev > Match > "Beginner bots" for the aim help), then First Fold.
- After the publish: the first-minutes funnel and `read_matches.py` (flying within 15 s, a takedown within 60 s, who quits after going down).
- Beside it: light mode (about 20 slow players on 2433, then `COIN` in `LightMode.luau` to false); the ad's count 2026-12-25.
- Alan's go: publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY (Claude's, for Alan to reverse)
- First minute: a friend already in a room still gets the friend question first; the tally help waits for match 2, the Gift Calendar for the next day.
- Quick launch: Launch yellow, Hangar blue; Bounty, Challenge and React at the sides, hidden in a first match.
- Easier aim: the PC version is light and gone by 50 takedowns; the plane-hook on phones is on for everybody.
- Chest: it opens over the desk, so that one time they fly from the desk; Wear goes straight on in a first match; nobody who never launches gets it early.
- Upright: 0.5 s, then a roll of 200 degrees a second; one pull is a loop for 3.5 s at most.
- Presets: bots keep the old guns; the words sit in place of the Weight row, and on the Pit stop in place of "Free at your desk", shortened to what fits.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, wins-must-feel-earned, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- Not tried: a real phone, a real mouse hand on the light PC aim, a real new account's chest (Studio's save owns every skin, so it says "Duplicate"), the match ending while the chest is up.
- On a phone the Hangar clipboard's how-to-fly words are small; the Pit stop sheet has the short version at full size.
- On the Marksman and the Striker a phone's big FIRE button is the Pellet; the Paperclips and the Popper are on the small "2" button (the game's own order, not changed).
- cmd.exe eats a `^` in a git range: pass git arguments as a list from Python.
- The merged worktree `C:/Users/gutie/AppData/Local/Temp/ffp-light` can go (check it for links into the repo first).
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- Shipped to main: the six commits above and their checkpoints. Queued (roadmap 36): the presets pop-up, the presets' paint, hits you can feel (he picks the sounds), paper bites (uploads).

## KNOWLEDGE UPDATED
- docs/systems planes-and-hangar.md and bots.md, the hits plan, the roadmap, the first-60-seconds decision, STATE.md. Checker: OK.

## POINTERS
- config/catalog.json `classes`, src/shared/BotBuilds.luau `GUNS`, src/client/HangarShowroom.luau (Note), src/client/DeskHangar.luau `inShort`.
