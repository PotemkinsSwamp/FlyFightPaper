# HANDOFF: 2026-12-24: white planes on phones fixed, Calm camera is a setting; next, Customize is rebuilt inside the showroom like his three pictures

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/shared,docs,.planning/hangar-rebuild
**Time:** 2026-12-24 05:43 -05:00

★ START HERE: build the new Customize screen like the three pictures (guns, wings, skins): the plane floats left in the showroom, the pegboard with real parts is the menu on the right. Done = all eight kinds work beside the old binder (a Dev button switches), every button pressed at PC and phone size, and Alan can compare the two.

> Read on demand: AGENTS.md; [the plan](../../docs/plan/HANGAR-REBUILD-PLAN.md) and its [guns](../hangar-rebuild/customize-guns.png), [wings](../hangar-rebuild/customize-wings.png), [skins](../hangar-rebuild/customize-skins.png); [his yes](../../docs/decisions/2026-12-24-customize-in-the-showroom.md); [the showroom](../../docs/systems/planes-and-hangar.md); [the handoff before](handoff-2026-12-24-0515-beta-lane-cameras-ready-customize-in-the-showroom-next.md). Skills: design-theory; memory astra-makes-the-models.

## STATE
- main: the commit of this file. Tests: 1,229 passed; 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478** (has the white-plane fault); FFP Test **111** (his publish, 05:17: the trial cameras and right-half aiming, also the fault).
- Built, not published: the white-plane fix, the Calm camera setting; for the public game also planes staying in the room and right-half aiming. Both Studio windows' edit copies hold all of it (267 code files compared, none different). No place was saved.
- Cost since the last handoff: no helper agents, no pictures, no uploads.

## NEXT ACTION + PLAN
1. The Customize screen. Astra builds the look (board, pegs, tags, the closer view), Claude the workings: `BuilderModel` keeps the rules (`findPlace` already moves guns round), `Hangar` keeps saving and buying.
2. Then the tutorial (Crash Course), its hangar walk on the new screen; the Hangar Tour's steps are redone on it too. Its Calm camera note flips the setting `calmCamera`.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- Camera: Alan picked "calm C" (level horizon, further back). Off by default; the trial's Dev button is gone.
- The white part of a torn plain plane is drawn from the inside only; a big skin's rim stays two-sided because it holds no copy of the paper.
- The setting is saved only when on, so a server of the version before can still read the save of anyone who leaves it off (`MenuController`).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories restyle-keeps-content (the plan lists what must carry over), match-the-approved-concept, click-check-like-a-player, no-more-uploads-roblox-parts, dev-button-not-workspace-switch, text-fits-its-box.

## CARRY NOTES / GOTCHAS
- Not proven: the white-plane fix on a phone (proved in the editor by forcing it); the one-second stuck rescue in a running game.
- `Options.apply` runs again on every profile update: a setting tried in the hidden copy must be sent through `RoundAction` "settings", or it is undone.
- A page can be photographed in Edit: `SettingsScreen.new(game.StarterGui, ...)` from a fresh clone of the scripts, then delete it (CoreGui does not show in captures).
- The pictures' words "Hit" and "Weight" are too small for a phone; the plan says what phones show instead. The skins picture lacks the Paper count and "Find in chests"; both must be there. Hang our real skins' pictures.
- Starter plane: pellets on spots 1 (heavy) and 2 (medium), spots 3 and 4 (light) empty; two pellets weigh 4 of 6, so a Point Popper (3) is too heavy.
- After the next publish watch `PutBack` "outside" and "stuck", and `SettingChanged` "calmCamera".
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `b53631b52` trial cameras and right-half aiming; this commit: the white-plane fix and the Calm camera setting. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Damage and deaths, flight, menus and HUD, the tutorial plan, the camera decision, lessons, STATE. Checker OK.

## POINTERS
- `HangarCustomize` (688 lines, the binder), `Hangar`, `HangarStage`, `HangarShowroom` (Astra's room: `build` returns setters, tap spots, camera), `BuilderModel`, `HangarTrailPreview`, `.planning/hangar-scene/build/` (how Astra built the showroom), `.planning/hangar-rebuild/order-*.txt`.
