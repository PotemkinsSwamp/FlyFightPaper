# HANDOFF — 2026-12-18 — Beta lane: Alan picked the picture for the hangar boards; build it with the player's real data

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarWalls.luau, config/gameplay.json, docs/decisions, docs/systems, docs/workshop, state
**Time:** 2026-12-18 16:14 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: build the hangar's two wall boards to look like
the picture Alan picked, [boards-concept-on-screenshot.png](../hangar-look/boards-concept-on-screenshot.png) ("that looks
better build it like that"), with **the loadout or preset's name where it says "Your plane"**, **Health and Lift cells
that show that plane's own stats**, and **his actual missions** as the goals. Done when he OKs an in-game desk picture
beside that one.

> Read on demand: AGENTS.md → this file → [the hangar decision](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md)
> ("The picture to build"). Code: `src/client/HangarWalls.luau`, `src/client/DeskHangar.luau`. Skills: design-theory.
> Memories: concept-on-the-real-screenshot (new), world-boards-are-3d-objects, creator-store-first, match-the-approved-concept.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `dbb399928`; the commit hook copies and pushes to GitHub. Confirm: `git log --oneline -3`.
- Tests: **not run this session**, though `hangar_back_studs` changed; last 1,031 passed. Run in Play on the server:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio First Fold: Edit, my code synced (all but a header comment), nothing saved, uploaded or published; my test
  models removed; DevMute off; Rojo stopped. The FlightTest window is Codex's and was in Play: leave it.
- Cost: no subagents; two Astra 6.3 runs on Alan's ChatGPT plan (about 39k and 37k tokens); 5 Play starts, each go asked.
  The first took about 12 minutes, not the 5 I said. Primary context about 45%.

## NEXT ACTION + PLAN
1. **The two boards, like the picked picture.** Left: golden cork, honey wood frame, a "Today's goals" slip with a red
   crayon line, three wide cream slips (goal left, progress right), chunky round pins. Right: tan pegboard, no dark
   frame, blue corner caps, a big clipboard with a ruled notebook page, two crayons on hooks. His three data changes:
   - **Title:** `deskName()` in `DeskHangar.luau:381` gives the flying loadout's or preset's name; pass it to `HangarWalls`.
     Check the longest name fits.
   - **Health and Lift:** the Pit stop sheet already scales them: `boxes(stats.health, 60, 340)` and `boxes(stats.lift, 45,
     120)` from `Catalog:deriveStats(loadout)` (`DeskHangar.luau:598-611`). Reuse it so both screens agree. My rough shows
     current / own maximum, so every unhurt plane reads five full cells: that is the fault he named. Keep damage visible.
   - **Goals:** the rough already draws `profile.missions.daily` through `MissionsScreen.describe` and `counts`. Prove it by
     comparing the board with the Missions screen in Play, also after a mission moves and after a swap.
   - The picture has tally marks for 7 (it drew 6, a slip); the rough switches to "0 / 7" above 5.
2. **Judge it at 16:9.** The picked picture is the wide Studio window (1920 x 716). On a 16:9 screen more than half of each
   board is cut off where it hangs now (middle 5 studs toward the mouth from the hangar's centre). By my sums the side wall
   comes into a 16:9 view from about 2 studs mouth-side of the centre to the mouth at 35, so a board about 30 wide near the
   mouth could show nearly whole. Not tried. Alan was not told this cut plainly: say it with the next picture. The picture also
   turns the boards to the camera more than flat on the wall gives; he was told that, and that they can be turned a little.
3. **Landing with the plane 15 back is NOT checked.** Launch and the throw are (video frames). See the gotcha below.
4. Then as planned: Rewards and the fused Invite/friends button along the bottom; the Pit stop wiggle; the repair line in the
   Pit stop sheet; the look-around camera (on Fable, Alan switches); his look; live checks with RBXHitman17; 12-plane frame rate.
- **Stop rule:** one design-theory checklist pass on enlarged crops (PC 16:9 and a phone), fix what it finds, then show him.

**Holds, his explicit go each:** uploads (new models count), place saves, publish, the live testers' list, the shop and prices,
taking the screen while he is at the PC (a Play counts; every go so far was for that one run), new mechanics or numbers he
hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **The picked picture replaces concepts 1 to 3.** Alan: the concept was "very, very poorly done ... not realistic to how it
  could be done in the game". So it was redrawn over the real screenshot. He picked that one at once.
- **Ignore the written advice** in `.planning/hangar-look/astra-advice-boards.md`: it aimed at the old concepts ("it
  misunderstood the prompt").
- **Back wall hidden while parked:** 15 studs back puts the desk camera about 4 studs behind the hangar, so on your own
  screen the hangar is swapped for the throw's cut shell without its back. The handoff before this said the camera ended
  inside the wall; measured, it does not.
- **The plane now sits in the hangar's shade** (sun reaches only the front half): darker floor, no shadow under the plane. He
  called the first darker picture and the rough both "atrocious", then said it was "more so" the text layout. The picked
  picture keeps the dark floor. No light was added; offer one if he raises it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; design-theory before anything visual is shown; boards fixed to the side walls as 3D pieces (his ruling);
  hand-made, not generic Roblox; words fit their paper.

## CARRY NOTES / GOTCHAS
- **Models:** Cork 6798421007, Pegboard 17236013245, Clipboard 9329135728: no scripts inside. To get them back: `insert_asset` each
  into `ServerStorage.ClaudeScratch` (named Cork8, Peg14, Clip22), then run `.planning/hangar-look/prep-boards.lua` in Edit. Without
  `Assets.HangarBoards` the code shows no boards. The cork is plain parts (Rojo can carry it); the pegboard is a union, which
  Rojo's live sync can't, so shipping it needs his place-save go or a board built another way. Two others (124633148706136,
  103159475089072) carry generator scripts: skipped.
- **Landing test:** moving the plane by script ended in "DESTROYED" every time (server moves: "Your plane came unfolded"); one try
  was cut by a match ending. Fly it in by hand, or ask Alan to land once.
- **Roblox_Studio tools** didn't load at the start and were listed by the end. `python tools/studio_cli.py TOOL '{json}'` works either
  way (`screen_capture` needs a `capture_id`). Studio's id changes when it reconnects: list again before a Play.
- **Rojo drops out** when Studio reconnects: press Connect, then **Accept** in its widget, and check the script's length in Studio
  before a Play (one restart this session probably ran old code). `rojo.exe serve serve.project.json --address 127.0.0.1 --port 34872`.
- Facing you, a wall board's own +X is your left. The clipboard paper's writing sits on its Top face, turned a quarter.
- Alan sees Studio while I test, so a rough in Play is already "shown" to him.

## WHAT SHIPPED / OTHER QUEUED
- `f6a870c1e` Plane parks 15 studs further back; your own hangar drops its back wall on your screen; refused boards removed
- `dbb399928` Rough 3D boards on the side walls (dormant without their models), the picked picture, docs
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Decision: "The picture to build" and his three changes. Desks and service: the `HangarWalls` row. Lessons: draw the concept over a
  real screenshot; Kalam's letter width. STATE: the pit stop line. Memory: new `concept-on-the-real-screenshot`. Checker: docs OK (465).

## POINTERS
- `.planning/hangar-look/`: `boards-concept-on-screenshot.png` (build this), `boards2.png` (the rough it was drawn over), `prep-boards.lua`;
  local only: `boards3.png` (last rough, bigger words), `plane-15-back.jpg`.
- Hangar, measured in Studio: box 110 wide, 50 tall, 70 long; plane now 15 behind its centre; desk camera 24 behind the plane, 8 up, FOV 72.

## AAR
- Planned: the desk view, then boards he OKs. Actual: the plane moved, a rough he called atrocious, then a picture he picked. Why: I built from
  concepts that cheat the camera, and laid out words without measuring the font. The fix is now a lesson and a memory.
- Cost: the five Play starts bought less than the one 37k-token picture over a real screenshot. Picture first, next time.
