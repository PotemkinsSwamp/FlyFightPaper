# HANDOFF: 2026-12-27: the page video is down to 45 s, creators' unlock is built

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server, src/client, tests, config, docs
**Time:** 2026-12-27 16:33 -05:00

★ START HERE: get Alan's word on `page-video-rough-6.mp4` (45 s) and check in Play that a creator's gift arriving at the open menu shows no "Unlocked" papers. Done = his yes on the cut, and a clean menu in FFP Test.

> Read on demand: AGENTS.md; `docs/plan/CLIP-SCRIPTS.md` section 6; `docs/decisions/2026-12-27-creators-get-everything-unlocked.md`.

## STATE
- Rough 6: `.planning/clips-out/page-video-rough-6.mp4` (sent); upload quality, not uploaded: `fly-fight-paper-page-video-2.mp4` there.
- The 53 s video (asset 77948216714462) was last seen "under review" at 06:32; the verdict has not been read since. **1 of 3 tries left until 2027-01-21.** It shows the Dragon for about half a second and slowed, stuttering hits.
- Creators' unlock: in `main`, tests 1,273 passed, 1 known failure (`cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`). In FFP Test's Studio: the server files are pushed, `MenuController.luau` is **not** pushed yet. Published nowhere.
- FFP Test's Studio (`510d1509-c05a-4828-a5ea-124a3d8f55ea`) in Edit, unmuted, its real Bootstrap back. Public game live on **2515**.
- Cost since the last checkpoint: no agents.

## NEXT ACTION + PLAN
1. His word on rough 6. 2. The Play check, only when he is away or says yes: push `src/client/MenuController.luau`, a Bootstrap copy with `profiles.isCreator=function() return workspace:GetAttribute("TryCreator")==true end`, set that attribute on the server while the menu is open; then look at the Hangar (Noob Blade "???"), the shop and a phone size; put the real Bootstrap back. 3. Ask him for the next public version and for the names in the live setting `creators` (numbers in `private/creators/roblox-accounts.md`); a creator's preview is due about 2026-12-30. 4. The video's verdict. 5. As in the last checkpoint: 2515's records, the 20 old plane-part items off sale, `ms.ours` on his iPhone 12.
- Alan's go, each: the last upload try, removing the video in review, publishing either game, the live settings, any other upload, bot matches, a Play or a recording while he is at the PC.

## DECISIONS & WHY
- Alan, 2026-12-27: the 59 s cut is "a little long", its first 20 seconds "repetitive and dragging".
- Emotes are in the creators' gift because he said "unlock everything"; told him, he can take it back.
- The note on a creator's save is `extensions.creator`: a field the live version already allows, so its servers can still read such a save.
- The two 2x passes are given before the gift's note, so a visit that breaks off in between simply starts over.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; skill clip-craft; memories videos-show-features-moving, edit-pass-rulings. No creator names or numbers on GitHub.

## CARRY NOTES / GOTCHAS
- A 60-frame take slowed to hold a hit shows only a few new pictures a second: it stutters. Let hits run at full speed.
- A second start of Play was refused by the permission check on 2026-12-27, just after he had written: wait until he is away.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `c3f0c0a17` creators' unlock; this checkpoint's commit (75 unlock papers, rough 6). Queued: as in the last checkpoint.

## KNOWLEDGE UPDATED
- Decision page, economy and saving pages, roadmap row 40, clip scripts; one memory extended; docs check run by the commit.

## POINTERS
- `cut5.py`, `flash.py` in `D:/FlyFightPaper-footage/takes/page-video`; [the last checkpoint](handoff-2026-12-27-1540-beta-lane-page-video-weapons-rough.md).
