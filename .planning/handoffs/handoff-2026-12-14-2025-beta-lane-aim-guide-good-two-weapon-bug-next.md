# HANDOFF — 2026-12-14 — Phone aim guide "good enough now"; next: bugs first (two weapon types break the guide)

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/client/FlightController.luau, src/shared/AimHelp.luau, src/client/FlightHUD.luau, src/client/Loading.luau, src/server/RoundRuntime.luau, tests/unit/AimHelp.spec.luau, config/gameplay.json, docs
**Time:** 2026-12-14 20:25 -05:00

★ START HERE: Goal: fix what Alan's phone test found, in his order ([decision](../../docs/decisions/2026-12-14-phone-gaps-order-standings-paper.md)).
Opening action: find why the phone aim guide "stops working altogether" with two weapon types (his phone: thumbtack
shooter + pellets). Done when a scripted Play run with that loadout (`FlightAction` "loadout","thumbtack") shows the
guide holding a real-thumb pilot on the orange circle as well as with one weapon type, then Alan's phone says so.

> Read on demand: AGENTS.md → this file; the [playtest](../../docs/playtests/2026-12-14-phone-aim-guide-good-and-mobile-gaps.md);
> the guide's rules on [menus and HUD](../../docs/systems/menus-and-hud.md) ("Phone aim guide"); test kit in
> `docs/workshop/lessons.md` (last three entries). Memories: studio-play-is-shared, mute-studio-tests, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (after `2a6ffa7de`); the commit hook pushes to GitHub. `git log --oneline -3`.
- Tests 956 pass (Play, Server): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Alan **published version 1958 from Studio** (it carried the first nose guide). Since then the main place's Edit copy
  holds my later files (Loading, Bootstrap, RoundRuntime, FlightHUD, AimHelp, FlightController, Generated.Gameplay,
  AimHelp.spec; same text as the repo) and the marketing lane's (RoomLife, DirectorStage, Audio, CombatEffects). **Not
  saved.** He tested the strong guide on his phone, so some publish after `0809d72f3` happened: check which.
- Rojo plugin disconnected: copy files with `python tools/studio_push.py STUDIO_ID FILE "luau path"`. First Fold Studio
  id `94de2c4e-cb1c-4ef6-bc59-059c2320ff65`.
- **The marketing lane shares the main place and films there.** Message it (`local_1da7f235-…`, "Pre-beta game
  marketing research") before ANY Play start/stop/restart or file load, and wait for its "place is free". I broke its
  filming setup once this session by restarting Play unannounced.
- Cost: no agents; ~10 Play runs (scripted pilots, 3-10 min each); local Python sims; primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. Two weapon types break the guide (top). My scripted checks WITH thumbtack+pellet gained (orange and blue), so the
   cause is in what a real phone does: suspects to test, not conclusions: the FIRE2 button or the touch layout with two
   weapons, marker flip-flop (`AimHelp.marker`, 2-degree rule), the follow resetting when the marker key changes,
   `leadPoint2` timing. A hard-push thumb (stick to the edge) is the realistic pilot.
2. Plane stuck midair at a round's end, then crushed at the next round's start (his phone).
3. The guide jumping between planes in a group: the HUD's target pick (`FlightHUD` ~line 498, STICKY 3 degrees) moves
   the marker; it should hold the plane you're on unless you steer clearly to another.
4. Phones: a small "Standings" button opening Tab's report card (placement shown to him first); hangar Paper count:
   **2-3 designs for him to pick first**. 5. A check of what phones (and the game) lack vs PC.
- Then from the last handoff: confirm his skill score reads 1000 (read-only GetAsync of `Player_52064999` in
  `PPD_ProfileStore_DEV_v1` from a Server `execute_luau`); STATE's owed items (12-plane frame rate, files at join, the
  1.6 s freeze; backlog H11).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC,
  any new mechanic or numbers (how-it-works note first).

## DECISIONS & WHY (this session)
- Guide history in one line each ([decision](../../docs/decisions/2026-12-14-phone-aim-guide-approved.md)): close zone
  (stop 3-6 degrees short) left the nose on the plane's body → all the way onto the marker, orange by default, blue
  diamond when steered to → "still doesn't do enough" → follows the marker's own moves, pull 16x/100, reach 25, only a
  held (0.25 s) hard push away breaks off → "good enough now".
- Alan accepted that a good phone pilot now beats a mouse (no cap); the scripted "mouse" is not a fair ceiling anyway
  (nose lag limits every pilot more than hand speed).
- Loading flicker = a room move every join for his experienced account (every public room is a beginners' room); it
  waited for the client's `mapReady`. Now decided as the save loads; `Loading.run` waits for `RoomSettled`/`Routing` (max 15 s).
- Gun copies cost (his idea): parked.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; mute my Plays (DevMute); never stop Alan's Play; the marketing lane's place rule above.

## CARRY NOTES / GOTCHAS
- A scripted pilot run longer than one match (~8 min) loses the plane at the winners' moment: restart Play (tell marketing).
- Measure "on the marker" as the nose dot within 3 degrees on screen; red/yellow also needs weapon range.
- Room-move fix is untested live (Studio can't move rooms): his phone joins show it.

## WHAT SHIPPED / OTHER QUEUED
- `018f4290e` Phone aim guide pulls the nose toward the lead ring, stopping where shots start landing (Alan's numbers)
- `f3daa6cba` Room move decided as the save loads, behind the first loading screen (no menu flash on join)
- `5e657ba51` Phone aim guide pulls the nose all the way onto the marker: orange ring, or the blue diamond (Alan)
- `0809d72f3` Phone aim guide flies the nose with the marker: follows, pulls twice as hard, reach 25, held push away breaks off (Alan)
- `f40effff6` Playtest: phone aim guide good enough; two weapons break it; phone standings, hangar Paper, stuck plane
- `2a6ffa7de` Decision: phone gaps order (bugs first), a Standings button, hangar Paper designs first, gun copies parked
- (Marketing lane, same day: `36f4ad1c3`, `c2a4ff91a`, `135a9113f`, `498ae89f9`, `3a9cb54c5`, `3afc29add`.)

## KNOWLEDGE UPDATED
- menus-and-hud (guide rules + Play numbers), tutorial (room-move fix), decisions (aim guide note extended; new phone-gaps
  note), playtest (phone test), lessons (scripted pilots rounds 3-4), STATE top line. Checker OK (418).

## POINTERS
- `src/client/FlightController.luau` (guide block after the stick code), `src/shared/AimHelp.luau`,
  `src/client/FlightHUD.luau` (`leadPoint`, `leadPoint2`, target pick), `tests/unit/AimHelp.spec.luau` (chase sim).
