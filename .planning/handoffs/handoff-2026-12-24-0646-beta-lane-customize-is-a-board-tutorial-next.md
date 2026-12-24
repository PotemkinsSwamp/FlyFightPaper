# HANDOFF: 2026-12-24: Customize is rebuilt as a board in the showroom; next, the two-minute tutorial on it

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/shared,tests,docs,.planning/hangar-rebuild
**Time:** 2026-12-24 06:46 -05:00

★ START HERE: build the two-minute tutorial ("Crash Course", working name) by [the plan](../../docs/plan/FLIGHT-SCHOOL-AND-COMFORT-PLAN.md), its hangar walk on the new Customize board. Done = a new player is offered it after the first match, plays all seven steps on PC and phone sizes, and each step is counted.

> Read on demand: AGENTS.md; the plan above; [tutorial](../../docs/systems/tutorial.md); [planes and hangar](../../docs/systems/planes-and-hangar.md) (how the new board works).

## STATE
- main: the commit of this file. Tests: 1,230 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**, FFP Test **111**. Both lack the new board and the white-plane fix.
- Built, not published: the new Customize board, on by default; the white-plane fix; the Calm camera setting. Both Studio windows' edit copies hold it all, the two new files included. No place was saved.
- Cost since the last handoff: one Astra run (the board's look); no uploads, no Studio Play.

## NEXT ACTION + PLAN
1. The tutorial, then the Hangar Tour's steps on the new board (it still opens the old binder).
2. Alan compares the board with the binder (Dev > Account > "Customize"); on his word delete `HangarCustomize`, `HangarWidgets` and the photo code in `Hangar`.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- An owned part goes on with one tap and is saved by itself; the painting's "Wear" button became "Take off", because wearing needs no button any more.
- Cards stay in the catalog's order, so a part never moves about.
- Fly picks the plane on the page first: before that, a preset picked earlier flew instead.
- A preset's build is never saved: its slot number is a loadout's, so a save would write over that loadout.
- Hung wings, noses and tails are cut from a plane with the standard body: the wide gunship body held the wings apart.
- On phones the bodies, wings, noses and tails hang beside their names: under two-line names they were too small to see.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories click-check-like-a-player, text-fits-its-box, no-more-uploads-roblox-parts, weapons-need-no-explaining, first-sixty-seconds.
- Alan asked for faster work (2026-12-24): several fixes per restart of the hidden copy, sizes checked at once, shown sooner.

## CARRY NOTES / GOTCHAS
- Not proven: the board in a real Studio Play, on a real phone, or its frame rate there (468 parts in the room with the board open, hidden copy).
- `tools/studio_push.py` can't make a new script: create the empty ModuleScript first (execute_luau), then push.
- The hidden copy keeps a stale `ViewportSize`: set it by hand before looking at marks laid over the 3D.
- Robux buttons were never pressed; buying was tested with Paper (Swept Wings, 700).
- With Dev's "everything unlocked" on, a level 1 test account sees every part as owned, and the server refuses the save in its own words. Players never see that.
- After the next publish watch `PutBack` "outside" and "stuck", and `SettingChanged` "calmCamera".
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `ceb44410a` white planes and Calm camera; this commit: the new Customize board. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Planes and hangar, the rebuild plan, lessons, STATE. Checker OK.

## POINTERS
- `HangarParts` (what is shown, what taps do), `HangarPartsBoard` (Astra's look), `HangarStage` (plane, marks, taps, camera), `Hangar` (saving, Fly); `.planning/hangar-rebuild/build/NOTES.md` and `look.py`; pictures `.planning/hangar-rebuild/built-2026-12-24.jpg`.
