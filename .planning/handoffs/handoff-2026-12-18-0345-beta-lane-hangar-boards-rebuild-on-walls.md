# HANDOFF — 2026-12-18 — Beta lane: first hangar boards refused; rebuild as 3D pieces on the walls, plane 15 studs back

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarWalls.luau, src/client/DeskHangar.luau, docs/decisions, docs/systems, state
**Time:** 2026-12-18 03:45 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: rebuild the hangar's goals board and plane
board as Alan ruled ([decision](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md), "After the first build"):
**real 3D pieces from Roblox assets (free Creator Store models first), fixed to the hangar's side walls**, with **the plane
15 studs further back in the hangar** to make room. First step: move the plane back 15 studs and show Alan the desk view
with the walls ahead clear; then the boards on the walls. Done when he OKs the desk-camera picture beside his concepts.

> Read on demand: AGENTS.md → this file → the hangar decision. Code: `src/client/HangarWalls.luau` (first build: live
> goals from `profile.missions.daily`, five crayon cells from plane attributes, tap → `MenuController.show("missions", true)`),
> `src/client/DeskHangar.luau` (`walls` hookup next to `showBox`), `src/client/ChaseCamera.luau` (desk camera: 24 behind,
> 2 + 6 up, FOV 72), `config/gameplay.json` `service.hangar_back_studs` (69). Memories: world-boards-are-3d-objects (new),
> creator-store-first, real-roblox-models-for-old-roblox, design-theory skill, camera-work-on-fable, load-first-reuse-art.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `079319494` (boards) and another lane's `4d3ad0a14`; pushed by the hook.
  Confirm: `git log --oneline -3`.
- Tests: not re-run this session (only client UI changed); last: 1,031 passed (previous session). Re-run: Play, then on
  the server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio First Fold: Edit, this session's code synced (unsaved; the refused boards show at the desk in Play); Rojo stopped;
  DevMute off; device simulator off. Nothing saved, uploaded or published.
- Cost this session: no subagents, no Codex. ~9 Play starts in Studio (Alan's go "Yes, go now"). Primary context ~45%.

## NEXT ACTION + PLAN
1. **Plane 15 studs back** (Alan's pick of 8 / 12 / 15). Measured from Play pictures: the plane sits ~30 studs behind the
   hangar's mouth and ~41 in front of its back wall; the desk camera (24 behind) ends ~2 studs inside the back wall. The
   desk spot is `hangar_back_studs` (69 → 84 if that moves only the parked spot; check what else reads it: takeoff roll
   `Rules.takeoff`, landing taxi, `LaunchThrow` desk lookup `math.abs(at.Z + hangar_back_studs) < 6`, the kid's reach into
   the open back, the time capsule box, `FlightService` lines 275/365/514/637). Measure the real numbers in Play first.
   Check: desk view not blocked by the back wall at 16:9 and phone; launch, land and the launch throw still work.
2. **Boards on the walls:** search the Creator Store (cork board, pegboard, clipboard, crayon box, tape roll); read any
   scripts; mount on the side walls ahead of the plane; live words via SurfaceGui (reuse `HangarWalls`' goal/bar logic).
   At the normal view only their edges show; you read them by looking around. Then his look (picture beside
   `.planning/hangar-look/concept-1.png` and `concept-2.png`).
3. Then as planned: Rewards + fused Invite/friends button along the bottom; Pit stop wiggle; repair line in the Pit stop
   sheet; look-around camera (Fable, Alan switches); his look; live checks with RBXHitman17; 12-plane frame rate.
- **Stop rule:** one design-checklist pass on enlarged Play crops per screen (PC + iPhone 16); fix house-rule breaks only.

**Holds, his explicit go each:** uploads (new models count), place saves, publish, the live testers' list, the shop and
prices, taking the screen while he is at the PC (a Play counts; this session's go was for this picture only), new mechanics
or numbers he hasn't asked for (the 15 studs is asked). Never press a Robux button.

## DECISIONS & WHY (this session)
- **Refused by Alan:** two free-standing boards turned to face the camera, with SurfaceGui pictures (cork strip tiles,
  torn slips, pins, notebook page + clipboard clip, five crayon cells). "Very bad ... horrible in low resolution"; boards
  belong on the walls as 3D objects. Memory `world-boards-are-3d-objects`.
- **Kept and worth reusing from the first build:** live goals (describe/counts from `MissionsScreen`), tallies up to 5, a
  box for one-offs, a gold star when done; bars as five cells (concept 2), worn cells faded, Repair's share hatched red,
  Boost row hidden without a booster; tap → Missions works (needs `CanQuery = true` on the tapped face: a SurfaceGui is
  clicked through its part's raycast); SurfaceGuis live in PlayerGui with `Adornee` so the loader draws packed pictures.
- **Time capsule box vs right-side board:** the first pegboard hid a third of the capsule box (right 24, ahead 17,
  ~15 studs wide at scale 2.26). Alan did not answer (he rejected the build instead); re-check once the plane moves.
- **Phone:** world-board words read small on a phone; a tap opens the full Missions page. Say this again with the rebuild.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory checklist on enlarged Play crops; creator-store-first; prove-with-the-real-thing; words on ruled
  lines right of the red margin (stats-wide page has TWO red lines, ~x 103 and ~210, lines slant ~2°).

## CARRY NOTES / GOTCHAS
- Studio's viewport is 1920 x 716: a 16:9 screen sees its middle 1273 px (same height). HUD pieces pinned to true corners
  look cut in such a crop; say so when showing it.
- MCP mouse `moveTo` x,y land 58 px lower than the capture (top-bar inset); click desk buttons by `instance_path`
  (`LocalPlayer.PlayerGui.DeskHangar.Cover.Row.Launch`). Play start: close `DailyGiftScreen.Cover.Sheet.Close`,
  `RewardNotice.Cover.Sheet.Note.OK`, then `MenuBoard.Cover.Sheet.Buttons.Play`.
- Kalam draws letters at about TextSize / 1.6: size words from that, not from the number.
- Rojo: `& "$env:LOCALAPPDATA\Rojo\bin\rojo.exe" serve serve.project.json --address 127.0.0.1 --port 34872`, then Connect
  in the widget (`edit_user_Rojo.rbxm_Rojo 7.7.1`; an old "Okay" first). Syncs Edit only: restart Play to see changes.
- `.planning/hangar-look/` (concepts, `boards-vs-concepts.jpg`, phone shot) is not committed (planning folder).

## WHAT SHIPPED / OTHER QUEUED
- `079319494` Hangar boards: today's goals on a cork board (tap opens Missions) and your plane's bars on a pegboard (refused)
- This handoff's commit: the decision's rulings, STATE line, handoff, LATEST.
- (`4d3ad0a14` is the Steam lane's.)

## KNOWLEDGE UPDATED
- Decisions: hangar decision gained "After the first build" (3D pieces on walls, plane 15 back) and its status.
- Systems: desks-and-service Code table gained `HangarWalls.luau`. STATE: the pit stop line's next step.
- Memory: new `world-boards-are-3d-objects` (+ MEMORY.md line). Checker: docs OK (465).

## POINTERS
- Picked concepts: `.planning/hangar-look/concept-1.png` (cork goals), `concept-2.png` (pegboard plane); refused build:
  `.planning/hangar-look/boards-vs-concepts.jpg`. Hangar mesh profile: inner half-width 53.5 studs to 13 up, arch to 47;
  `assets/models/toys/desk-hangar/doors/mesh-faces.txt`. Mesh CanQuery is off (raycasts pass through it).

## AAR
- Planned: a desk-camera picture of the two boards placed, his OK. Actual: built and tuned live boards in six Play rounds,
  passed my checklist, and he refused the whole approach. Why: I took the concepts' painted look literally (boards facing
  the camera, flat pictures) instead of asking where real boards would hang; the concepts themselves cheat perspective.
- Next time: for anything placed in the world, ask "where would the real thing be and what is it made of" first; a cheap
  rough (grey blocks on the walls, one Play) before dressing it. Routed to memory `world-boards-are-3d-objects`.
- Cost check: ~9 Play starts and an hour of tuning went into a look he rejected; a one-round rough would have found it.
