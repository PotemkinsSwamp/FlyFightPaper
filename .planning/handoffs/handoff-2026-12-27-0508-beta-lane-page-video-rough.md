# HANDOFF: 2026-12-27: the page video's first rough is with Alan

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client, src/server, docs
**Time:** 2026-12-27 05:08 -05:00

★ START HERE: Alan has the whole rough (36.5 s on Hardstyle). Done = his yes to it, or his changes made; then game sounds under the song, a polish, a file under 100 MB, and his go for the upload.

> Read on demand: AGENTS.md; `docs/plan/CLIP-SCRIPTS.md` section on the page video (script, and what the rough changed); `docs/systems/director.md` Rules (filming switches, the camera that looked fast).

## STATE
- Public game live on **2515**. FFP Test's Studio (`510d1509-c05a-4828-a5ea-124a3d8f55ea`) in Edit, every filming switch cleared; the pushed scripts there are not published.
- HEAD `3c4205799` or later on main. Tests: 1,270 passed, 1 known failure (Shapecast). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Takes, scripts and full-quality roughs (with and without place names): `D:/FlyFightPaper-footage/takes/page-video`, 951 MB. `cut.py` wants its takes in the folder it runs in. The song: `D:/FlyFightPaper-footage/music/hardstyle-new`, from Roblox (asset 1839246774), Defender clean.
- Cost since the last checkpoint: no agents.

## NEXT ACTION + PLAN
1. His notes on the rough. 2. Fixes, game sounds low under the song, one independent look, export under 100 MB and 1080p. 3. His go for the upload (2 tries left until 2027-01-21). 4. Read 2515's records (errors, frame rates, the pay-back note); take the 20 old plane-part items off sale; `ms.ours` on his iPhone 12.
- Alan's go, each: publishing either game, any upload, bot matches beyond this video's filming, a Play while he is at the PC. For this video he gave the go to run and record FFP Test's Studio window.
- Open: does Hardstyle have any singing or talking? Roblox refuses music with words; Catch My Drift is the spare. Offer him once to film the report card again (it shows all zeros); he stopped that retake.

## DECISIONS & WHY
- Alan, 2026-12-27: "you have the freedom to do the rest of the video now"; the planes on the first replay were "way too slow". So: film bots boost, the camera sits 20 studs behind, the replay runs 1.3 to 1.6 times faster.
- Alan: Hardstyle (I broke his tie); emotes are Book Kicker, Camera Flick and the A+ report card.
- Mine: real matches only, so the rough leaves out what no bot did (12 planes in one view, under a desk, a chalkboard takedown) instead of staging it.
- Older decisions: [the last checkpoint](handoff-2026-12-27-0354-beta-lane-page-video-script.md), same heading; all still stand.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; skill clip-craft; memories edit-pass-rulings, clips-show-the-real-weapons, video-music-exciting-not-rock.

## CARRY NOTES / GOTCHAS
- A Director take can't be saved from an online place: film everything before Play stops.
- `DevBotBuilds` needs `DevBotTier` set, and every plane must have as many gun slots as its body (a wrong one stops the match).
- The Quick build test in FFP Test counted for the "Time capsule" secret (1 of 8) on Alan's test save; the loadout was undone four times, not checked after.
- The chalkboard shows player names: empty workspace `TopPilots` on your own side while filming. Behind the winners the name is painted out in `cut.py`.
- Everything older: the last checkpoint's CARRY NOTES. Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `3c4205799` fast film bots with the script's guns, plain characters while filming, a match's ending kept out of a replay. Queued: as in the last checkpoint.

## KNOWLEDGE UPDATED
- Bots, Director and clip scripts pages; docs check OK.

## POINTERS
- `FILM`, `filmStep`, `filmChase` in `src/server/BotService.luau`; `plain` in `src/server/AvatarService.luau`; `framing`, `frame` in `src/client/Director.luau`.
