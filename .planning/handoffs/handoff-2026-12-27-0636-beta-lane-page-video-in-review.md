# HANDOFF: 2026-12-27: the page video is with Roblox for review

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=docs, .planning
**Time:** 2026-12-27 06:36 -05:00

★ START HERE: look at the public game's Videos page (Game details, the video tile) for Roblox's verdict. Done = approved and seen on the game's page, or refused and Alan told why, with a proposal before the last try is used.

> Read on demand: AGENTS.md; `docs/plan/CLIP-SCRIPTS.md` section 6; `docs/research/ROBLOX-ADS-2026-12-22.md` (why Street Race was refused).

## STATE
- Page video uploaded 2026-12-27 about 06:32 on Alan's go: asset 77948216714462, "under review, up to 48 hours", reviews slow at the moment. **1 of 3 tries left until 2027-01-21.** Alan deleted the refused Street Race video himself.
- Public game live on **2515**. FFP Test's Studio (`510d1509-c05a-4828-a5ea-124a3d8f55ea`) in Edit, filming switches cleared; its pushed scripts are not published.
- Tests not re-run (no game code changed since 1,270 passed, 1 known failure): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Final file: `D:/FlyFightPaper-footage/clips/keep/page-video-FINAL-wide-approved-2026-12-27.mp4` (85 MB). Takes and scripts: `takes/page-video` there, about 1.2 GB.
- Cost since the last checkpoint: no agents.

## NEXT ACTION + PLAN
1. The verdict. 2. If approved: empty `takes/page-video` (only the final stays). If refused: tell Alan first; staff want a plain gameplay preview, so the likely cuts are the three-way emote picture and the words. 3. Read 2515's records (errors, frame rates, the pay-back note). 4. Take the 20 old plane-part items off sale; `ms.ours` on his iPhone 12.
- Alan's go, each: the last upload try, publishing either game, any other upload, bot matches, a Play or a recording while he is at the PC.

## DECISIONS & WHY
- Alan, 2026-12-27: no place names; show the train moving; build AND upgrade; trails too; an ending with a lead-in; no game sounds; the opening, the logo and the plain white paper stay; no new footage; the emotes "a little too long" (cut from 16 beats to 12).
- Hardstyle: he raised no voice in it after I asked; still unproven that Roblox hears none.
- Older decisions: [the last checkpoint](handoff-2026-12-27-0508-beta-lane-page-video-rough.md); all still stand.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; skill clip-craft; memories videos-show-features-moving, edit-pass-rulings, video-music-exciting-not-rock.

## CARRY NOTES / GOTCHAS
- The beat: measure it in the song file (`n x 60/151 - 0.015 s` here). The first rough was 0.14 s late and he heard it.
- `flash.py` finds a menu picture left in a cut; run it on every edit (Alan caught six frames of menu I had missed).
- Recording: `guard.ps1` stops and deletes a recording when another window comes forward. In a Director plan, a shot's `at` counts from the replay's start.
- A file over 10 MB goes through the browser in pieces, joined in the page and checked by fingerprint.
- Alan's FFP Test save: 600 Paper spent, Classic Wings one step up (Creased).
- Older carry notes: the last checkpoint. Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `8eb6f5767` rough 2 noted; `8780af5cc` final cut noted. Queued: as in the last checkpoint.

## KNOWLEDGE UPDATED
- Clip scripts page, ads research link; one new memory; docs check OK.

## POINTERS
- `cut3.py`, `flash.py`, `train.sh`, `tr9.sh`, `E2.plan.luau` in `D:/FlyFightPaper-footage/takes/page-video`.
