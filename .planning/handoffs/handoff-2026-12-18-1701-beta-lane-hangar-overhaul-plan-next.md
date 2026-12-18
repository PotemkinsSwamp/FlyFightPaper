# HANDOFF — 2026-12-18 — Beta lane: the hangar boards are built and Alan played them; he wants a hangar overhaul plan before more building

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarWalls.luau, src/client/LaunchThrow.luau, src/client/DeskHangar.luau, config/gameplay.json, docs/decisions, docs/playtests, docs/systems, docs/workshop, state
**Time:** 2026-12-18 17:01 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: write Alan **a hangar overhaul plan in plain
words** (no building first; he asked for the plan) that covers his six notes from playing the boards
([notes](../../docs/playtests/2026-12-18-hangar-boards-first-play.md)). Done when he OKs the plan; then build it in the
order he agrees.

> Read on demand: AGENTS.md → this file → the playtest notes above → [the hangar decision](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md)
> (last bullets). Code: `src/client/HangarWalls.luau`, `src/client/LaunchThrow.luau` (`HANGAR_PIECES`, `hangarAt`, `stage`),
> `src/client/ChaseCamera.luau`. Skills: design-theory; roblox-game-anatomy / spatial-coherence may help the plan.
> Memories: hangar-things-are-real-parts (new), plan-before-building-features, explain-plans-in-text,
> world-boards-are-3d-objects, concept-on-the-real-screenshot, camera-work-on-fable, creator-store-first.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `be06d40ac`; the commit hook copies and pushes to GitHub. Confirm: `git log --oneline -4`.
- Tests: **1,031 passed, 0 failed** after the plane move, run without Studio: `FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`
  (about 15 s). Not re-run after the `hangarAt` change (client code, no unit test covers it).
- Studio First Fold: **Alan was in his own Play when this was written**; my code is synced (Rojo connected by me through
  the plugin's window, then **stopped**). Nothing saved, uploaded or published by me. In the place, unsaved:
  `ReplicatedStorage.FlyFightPaper.Assets.HangarBoards` (the three free models) and **`ServerStorage.ClaudePreview`
  (my preview script: I could not remove it during his Play; remove it before any save)**. DevMute untouched.
- Cost: one helper review on Sonnet (about 136k tokens); **no Play started by me** (about 15 looks in Edit instead); Codex
  not used. Primary context about 45-50%.

## NEXT ACTION + PLAN
1. **The hangar overhaul plan, for his OK.** It has to answer, in his words:
   - Boards "a few studs forward ... barely behind the line of those red and white squares" at the hangar's edge. (Free
     now: with the plane 25 back a 16:9 screen shows the side walls from about 17.5 studs ahead of the plane to the
     mouth at 60; the boards span 16.5 to 45.5, `AHEAD = 31`.)
   - Hide "the bottom back of the hangar" (the floor's cardboard edge: the desk camera is 14 studs behind the back wall)
     and, flying back in, "the crotch of the character model ... because they're sitting down". Conceal, or rebuild how the
     hangar is made ("we might need to overhaul the hangar in the way it's built, instead of just concealing it").
   - The boards must be "actual parts of the hangar itself that show up in the animation and show up when you're outside
     of the hangar": today they are built on the owner's screen only while parked, and the launch throw's cut hangar has
     none. Update 2 adds "benches and stuff on the walls and posters and decorations": plan for that.
   - "My mouse should be moving, and the camera should be slightly turning left and right": the look-around camera
     (agreed numbers are in the decision: about 40° left and right, 15° up and down; phone drag; controller stick). A
     camera moment: built on Fable (this session was Fable 5.2).
   - Open choices the plan should put to him: what other players see on someone else's boards (their goals and plane, or
     blank); whether the hangar model is rebuilt (longer, with a real back) or dressed; how the pieces ship (a place save).
2. After his OK: build in his order; check from **four places** (parked, the launch animation, flying back in, from outside).
3. Still owed from before: launch, the throw and landing with the plane 25 back are **not checked by me** (he flew and
   landed; his only report was the lap). The Pit stop wiggle and the repair line are half-done (carry note). Then Rewards
   and the fused Invite/friends button along the bottom, his look, live checks with RBXHitman17, the 12-plane frame rate.
- **Stop rule:** the plan is one text note with at most one picture drawn over a real 16:9 screenshot; no review rounds.

**Holds, his explicit go each:** uploads (new models count), place saves, publish, the live testers' list, the shop and
prices, taking the screen while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for. Never press a
Robux button.

## DECISIONS & WHY (this session)
- **Boards flat on the walls.** I had swung each board's mouth end 10° toward the camera to read better; he saw them
  "hanging off of the hangar way too much". Removed.
- **Plane 10 more studs back** (his pick of 5 / 10 / 15 / leave): `hangar_back_studs` 94, plane 25 behind the middle. The
  camera follows, so the boards came in 10 and keep their size. Cost he was told: town through the mouth about 12% smaller.
- **Your hangar is found by its footprint** (`Throw.hangarAt`): the old "within 20 studs of its middle" test failed at 25
  back, which would have hidden the boards and skipped the launch throw.
- **Boards are 29 x 21 studs**, taller than the models, so words are readable from the desk; the clipboard is stretched
  wide for a landscape page. Words stand on the notebook picture's ruled lines (measured from the file).
- **My choices for him to review:** no Boost row (as in his picture); the middle pin purple (yellow vanished on golden
  cork); a very long goal ends "..."; faint cells = cells this plane does not have (a light plane has 2 of 5).
- **"Each player sees only their own boards" is withdrawn** by his notes (decision page, last bullets).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan before building; hand-made look; words fit their paper; hangar things are real parts everyone sees.

## CARRY NOTES / GOTCHAS
- **Half-done, set aside:** `.planning/hangar-look/pitstop-wiggle-repair.patch` (Pit stop wobbles until opened once a visit;
  the sheet's hint says "Repair leaves N max health" while hurt). It still needs `local pitOpened = false` declared beside
  `local sheet` in `DeskHangar.new`, a look on PC and phone, and his OK of the hint's new words.
- **Edit preview, no Play:** `.planning/hangar-look/edit-preview.lua` (how to use it is in its header and in lessons.md).
  Edit keeps old copies of modules it has run: only `HangarWalls` is run fresh; lend the old table any new function.
- **Models back in a fresh place:** `insert_asset` 6798421007, 17236013245, 9329135728 into `ServerStorage.ClaudeScratch`
  (Cork8, Peg14, Clip22), then `.planning/hangar-look/prep-boards.lua` in Edit. The pegboard is a union: shipping needs a
  place save (his go) or a board built another way.
- A turned picture frame is never cut (`ClipsDescendants`): keep cut frames upright (lessons.md).
- `screen_capture` failed while he was in Play; in Edit it works. Rojo's Connect can be pressed through the plugin's window.
- `state/STATE.md` is 76 lines, over its 60-line rule (it was before this session): trim it at the next rewrite.
- A 4:3 tablet shows about half of each board from the desk; the look-around camera is what fixes that.

## WHAT SHIPPED / OTHER QUEUED
- `af4d68c48` Hangar boards built like the picked picture (goals on cork, name + real Health and Lift on a clipboard page)
- `b4fc32c46` Boards flat on the walls, further inside the mouth
- `be06d40ac` Plane 10 studs further back; boards move in with it; your hangar found by its footprint
- This handoff's commit: his playtest notes, the decision's new bullets, STATE, the preview tool and the patch.
- Queued: the plan above, then its build.

## KNOWLEDGE UPDATED
- Playtest: `docs/playtests/2026-12-18-hangar-boards-first-play.md` (his six notes, what the code shows) + README line.
- Decision: hangar page: flat on the walls, plane 10 more back, how the build differs from the picture, and his ruling that
  the hangar's things are real parts. Desks and service: the `HangarWalls` row. Lessons: turned frames are never cut;
  world pieces previewed in Edit. STATE: the pit stop line. Memory: new `hangar-things-are-real-parts`. Checker: docs OK (466).

## POINTERS
- `.planning/hangar-look/`: `boards-concept-on-screenshot.png` (his picked look), `boards-build-preview.jpg`,
  `boards-flat-on-wall.jpg`, `boards-plane-10-back.jpg` (latest, 16:9), `edit-preview.lua`, `prep-boards.lua`,
  `pitstop-wiggle-repair.patch`.
- Hangar, measured: box 110 wide, 50 tall, 70 long; plane 25 behind its middle, 2.8 above the box's floor; desk camera 24
  behind the plane, 8 up, lens 72; nothing stands behind any of the 16 hangars for 45 studs.

## AAR
- Planned: build the boards like the picture, his OK of an in-game picture, landing, tests. Actual: built and tested, but he
  played them himself and found they vanish outside the parked view, the far-back camera shows the hangar's back edge, and
  the camera does not look around: a plan comes first. Why: I built to the earlier "owner only, while parked" note and
  checked from one place (the desk). Next time: check from the four places before showing.
- Cost: the Edit preview bought about 15 looks for no Play; the one Sonnet review (136k) found real faults (page too small,
  cells too small, pale pegboard). Worth it once; not a loop.
