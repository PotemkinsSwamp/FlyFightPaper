# HANDOFF: 2026-12-27: the page video with the weapons is with Alan

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=docs, .planning
**Time:** 2026-12-27 15:40 -05:00

★ START HERE: get Alan's notes on `page-video-rough-4.mp4` (59 s, the weapons added) and make his changes. Done = he says yes, and has decided when it replaces the video Roblox is reviewing.

> Read on demand: AGENTS.md; `docs/plan/CLIP-SCRIPTS.md` section 6.

## STATE
- The 53 s video (asset 77948216714462) was last seen "under review" at 06:32 on 2026-12-27; the verdict has not been read since. **1 of 3 tries left until 2027-01-21.** A video can't be edited on Roblox, only removed and uploaded again.
- Rough 4: `.planning/clips-out/page-video-rough-4.mp4` (28 MB, sent to him); upload quality, not uploaded: `.planning/clips-out/fly-fight-paper-page-video-2.mp4` (96 MB, 1080p, 60 frames, 59.0 s; limits 100 MB and 60 s).
- FFP Test's Studio (`510d1509-c05a-4828-a5ea-124a3d8f55ea`) in Edit, unmuted, filming switches cleared. Public game live on **2515**.
- Tests not re-run (no game code changed since 1,270 passed, 1 known failure): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Cost since the last checkpoint: no agents.

## NEXT ACTION + PLAN
1. His notes on rough 4. 2. The verdict: refused = tell him first, and rough 4 becomes the last try with the objections fixed; approved = he picks when to swap. 3. Then empty `takes/page-video` (1.6 GB). 4. As in the last checkpoint: 2515's records, the 20 old plane-part items off sale, `ms.ours` on his iPhone 12.
- Alan's go, each: the last upload try, removing the video in review, publishing either game, any other upload, bot matches, a Play or a recording while he is at the PC.

## DECISIONS & WHY
- Alan, 2026-12-27: the video must show the weapons and their customization. His "sounds good" covered the recording only, no upload.
- The four hits come after the throw, not before it as I first told him: the throw is what takes us from the Hangar into the air.
- Crayon instead of pencil in the air: the pencil leaves its launcher long before it hits, so the shot showed an empty launcher.
- Older decisions: [the last checkpoint](handoff-2026-12-27-0636-beta-lane-page-video-in-review.md); all still stand.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; skill clip-craft; memories videos-show-features-moving, edit-pass-rulings.

## CARRY NOTES / GOTCHAS
- The uploaded video has a small flaw: the first skin, Hot Rod, is missing for about 0.4 s (only its trail shows). Fixed in rough 4.
- Close shots of a gun in a replay: `shots_w.sh` in the takes folder; dress the shooter `{Skin="",Trail=""}`; staple, rubber band and eraser hang on the right wing, pencil and crayon on the left.
- The recorded match behind the weapon shots was only in Studio's memory and is gone; a new weapon shot needs a new bots' match.
- Older carry notes: the last checkpoint. Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- This checkpoint's commit only. Queued: as in the last checkpoint.

## KNOWLEDGE UPDATED
- Clip scripts page; one memory extended; docs check run by the commit.

## POINTERS
- `cut4.py`, `flash.py`, `shots_w.sh` in `D:/FlyFightPaper-footage/takes/page-video`.
