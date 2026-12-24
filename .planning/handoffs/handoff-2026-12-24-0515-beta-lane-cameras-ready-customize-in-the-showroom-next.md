# HANDOFF: 2026-12-24: four cameras are ready for Alan to fly; next, Customize is rebuilt inside the showroom like his three pictures

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/shared,config,docs,.planning/hangar-rebuild
**Time:** 2026-12-24 05:15 -05:00

★ START HERE: build the new Customize screen like the three pictures (guns, wings, skins): the plane floats left in the showroom, the pegboard with real parts is the menu on the right. Done = all eight kinds work beside the old binder (a Dev button switches), every button pressed at PC and phone size, and Alan can compare the two.

> Read on demand: AGENTS.md; [the plan](../../docs/plan/HANGAR-REBUILD-PLAN.md) and its [guns](../hangar-rebuild/customize-guns.png), [wings](../hangar-rebuild/customize-wings.png), [skins](../hangar-rebuild/customize-skins.png); [his yes](../../docs/decisions/2026-12-24-customize-in-the-showroom.md); [the showroom](../../docs/systems/planes-and-hangar.md). Skills: design-theory; memory astra-makes-the-models.

## STATE
- main: the commit of this file. Tests: 1,229 passed; 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478**; FFP Test 79 at last look.
- Built, not published: planes stay in the room (`8cb80a652`), the camera trial, dragging on the right half aims on phones. Both Studio windows' edit copies hold all of it (267 code files compared, none different). No place was saved.
- Cost: five Astra pictures, about 265,000 of its tokens; no Claude helper agents.

## NEXT ACTION + PLAN
1. The Customize screen. Astra builds the look (board, pegs, tags, the closer view), Claude the workings: `BuilderModel` keeps the rules (`findPlace` already moves guns round), `Hangar` keeps saving and buying.
2. Whenever Alan has flown the cameras: his pick becomes the switch "Calm camera" in Settings > Screen (off by default), and the trial's Dev button goes.
3. Then the tutorial (Crash Course), its hangar walk on the new screen; the Hangar Tour's steps are redone on it too.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- All kinds of parts move at once, not guns alone (Alan). The gun rules stay, so no balance change; they are shown before a tap instead of refused after it.
- A gun that doesn't fit the tapped spot is not hidden: it says "Bigger spot" and tapping it puts it where it fits (his old rule: no "no" when a fix exists).
- Level horizon needs the aim held 70 degrees from flat: straight up has no level. Loops are lost while it is on; Alan said yes.
- Dragging on the right is the same stick under that finger, so there is one way of aiming to tune.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories restyle-keeps-content (the plan lists what must carry over), match-the-approved-concept, click-check-like-a-player, no-more-uploads-roblox-parts, dev-button-not-workspace-switch, text-fits-its-box.

## CARRY NOTES / GOTCHAS
- Not proven: the cameras by a person; the right-half drag by a finger (the hidden copy has no touch); the one-second stuck rescue in a running game.
- The pictures' words "Hit" and "Weight" are too small for a phone; the plan says what phones show instead.
- The skins picture lacks the Paper count and "Find in chests"; both must be there. Its little planes are not our real skins' pictures: hang the real ones.
- Starter plane: pellets on spots 1 (heavy) and 2 (medium), spots 3 and 4 (light) empty; two pellets weigh 4 of 6, so a Point Popper (3) is too heavy.
- Cameras in the hidden copy: `DevStick` steers, `CalmCamera` 0 to 3 on `ReplicatedStorage.FlyFightPaper`.
- After the next publish watch `PutBack` "outside" and "stuck".
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `8cb80a652` planes stay in the room; `adc3c7de3` the tutorial plan with his changes; the hangar plan and pictures; this commit: cameras and right-half aiming. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Flight, menus and HUD, both plans, two decision notes, HOME, STATE. Checker OK.

## POINTERS
- `HangarCustomize` (688 lines, the binder), `Hangar`, `HangarStage`, `HangarShowroom` (Astra's room: `build` returns setters, tap spots, camera), `BuilderModel`, `HangarTrailPreview`, `.planning/hangar-scene/build/` (how Astra built the showroom), `.planning/hangar-rebuild/order-*.txt`.
