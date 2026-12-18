# HANDOFF — 2026-12-18 — Beta lane: the pit stop desk is built and checked in Play; next, the hangar you can look around

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/first, assets/ui/deskmenu, docs/decisions, docs/systems, docs/workshop, state
**Time:** 2026-12-18 02:55 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: build Alan's hangar plan
([decision](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md)): the left-wall **cork board** of today's goals
(tap opens the Missions pop-up), the right-wall **pegboard** "Your plane" (Health, Lift, Boost bars), Rewards and the fused
Invite/friends-tag button along the bottom, the Customize wiggle on Pit stop, and the "Repair leaves N max health" line in the
Pit stop sheet. First step: a desk-camera picture with the two boards placed in the hangar, shown to Alan beside his picked
concepts (`.planning/hangar-look/concept-1.png` cork, `concept-2.png` pegboard). Done when he OKs that picture.

> Read on demand: AGENTS.md → this file → [the hangar decision](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md).
> Code: `src/client/DeskHangar.luau` (row, Pit stop layers, sheet), `src/client/TornPaper.luau` (papers, `paleBlue` new),
> `src/client/FriendsTag.luau`, `src/client/MissionsScreen.luau`, `src/client/FlightHUD.luau` (crayon bar cells).
> Memories: design-theory skill, load-first-reuse-art, layered-parts-are-real-layers, camera-work-on-fable,
> plan-before-building-features, assembled-preview-before-upload, text-fits-its-box.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `f19c910e0`; pushed by the hook. Confirm: `git log --oneline -3`.
- Tests: **1,031 passed, 0 failed, 67 suites** (Studio Play, server side, this session, before the Pit stop restyles, which
  touched only client UI). Re-run: Play, then on the server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio First Fold: Edit, all this session's code synced (unsaved); Rojo stopped; DevMute off; device simulator off. Nothing
  saved or published. The wrench is uploaded: `rbxassetid://71820830658282` (moderation was "Reviewing"; it may show blank
  until it clears). The other Studio (ThreeMaps-FlightTest, Play) is not ours.
- Cost this session: 1 Sonnet reviewer (one picture, ~123k tokens: too much for one image); 5 Codex picture jobs on Alan's
  ChatGPT plan (~47k, 49k, 37k, 74k Codex tokens); ~8 Play starts in Studio (his go). Primary context ~80% at handoff.

## NEXT ACTION + PLAN
1. Place the cork board (goals) and the pegboard (your plane) on the hangar's side walls, plus a few classroom props we already
   have, out of the plane's way; picture from the desk camera beside his concepts; his OK. (Props in the place file need his save go.)
2. Bottom row: Rewards (Treasure Map, red "!" when a prize waits) and the Invite button that fuses with the friends tag at the
   desk (smiley + bonus %); out flying the tag stays faded as today. Customize wiggle → Pit stop until opened once. Repair's
   max-health line → the Pit stop sheet (it is NOT there now; Alan thinks it is: just add it).
3. Live boards: goals from the daily missions (tap → Missions pop-up), bars from the plane (hatched red = what Repair restores).
4. The look-around camera (mouse steers ±40°/±15°, phone drag + 1.5 s drift back, right stick): a camera moment → Fable (Alan
   switches the model).
5. His look; then the earlier plan: live checks with RBXHitman17 after his publish; the 12-plane frame rate last.
- **Stop rule:** one design-checklist pass on a Play screenshot per screen (PC + iPhone 16); fix house-rule breaks only.

**Holds, his explicit go each:** uploads (any new board art), place saves, publish, the live testers' list, the shop and prices,
taking the screen while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **The plane is the launch:** an invisible button over the plane and its plate; a press moving up 24 points is a flick (flies at
  once, chalk swoosh drawn on the layer so it survives the desk hiding on the throw's first frame). Space/Enter/A moved from
  FlightHUD (Enter only) into DeskHangar, guarded by the desk being up and no sheet open.
- **Plate words by device:** "Tap or flick" (touch), "Click or flick" (PC: my call, PC players click), "Press A" (controller).
- **Pit stop and Repair pinned to the true screen corners** (the row is as wide as the screen), not a centred 1920 stage.
- **Phone words drawn at 21** so a notched iPhone (0.86 squeeze) shows ~18 points ([lessons](../../docs/workshop/lessons.md)).
- **Pit stop = Alan's sketch, layered:** taller blue paper, grey crayon wrench (his pick) with "Pit stop" on its handle and its
  own soft shadow, the name on a **pale blue** label under it with even gaps (13/14 px measured). Pale blue = the blue's own
  family a step lighter (design-theory rule 1.4, C2); cream read as off-palette to him.
- **Pit stop when hurt before the first launch swaps at once with full health** (server rule, intended): the real hurt-landing
  pit stop was not seen in Play (no scripted landing); the unit test covers it. Ask Alan to try it.
- **The empty desk:** his answer folds goals and plane state into the hangar itself; see the decision page for every call.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; global rules; design-theory before any screen (checklist on a Play screenshot, PC and phone); load-first-reuse-art;
  words fit their paper; torn edges never stretched (`TornPaper.dress`); layered parts are real layers with shadows.

## CARRY NOTES / GOTCHAS
- Every Play start reopens the Gift Calendar and a "chest waiting" note: close them (`DailyGiftScreen...Close`, `RewardNotice...OK`)
  then `MenuBoard...Buttons.Play`. A "React to" card can cover the plane after a fold: `Reactions.Pick.Visible = false` for a capture.
- Phone checks: click at PC size first, then `StudioDeviceSimulatorService:SetDeviceAsync("iphone_16")` + landscape + ActualResolution
  from the Client; tool clicks don't land in the simulator. `StopSimulationAsync` after.
- Rojo syncs Edit only: each code change needs a Play restart to see.
- `.planning/pit-wrench/` and `.planning/hangar-look/` (concepts, Codex logs) are not committed (planning folder).
- The PC sheet's stat notebook grew to 440 x 488; its rows were scaled by 1.1 from the old ruled-line numbers (looked right in Play).

## WHAT SHIPPED / OTHER QUEUED
- `0518f3167` The plane is the launch: tap or flick it (or Space, Enter, A); Pit stop and Repair in the corners; bigger words
- `02cdf3d14` Desk after its Play check: true corners, swoosh over the throw, phone words 18 points, the hint wraps by hand
- `71cf16e13` Pit stop becomes Alan's layered wrench (stand-in picture until upload)
- `5c64a107e` Pit stop properly layered: taller paper, the wrench with its own shadow, the name label under it
- `be3483c1c` Pit stop's name label: pale blue, close under the wrench with even room
- `93ff9d96a` Pit stop's wrench uploaded (Alan's go); the hangar plan recorded
- `1dfceae71` Hangar plan: cork board, pegboard, Rewards and Invite back; what the old desk had
- `f19c910e0` Hangar plan: wiggle on Pit stop, repair line in the sheet, Invite fuses with the friends tag
- (`e7a755830` Steam faces is another lane's.) This handoff's commit (handoff, LATEST, STATE, lessons, decision status).

## KNOWLEDGE UPDATED
- Decisions: new [hangar you can look around](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md) (+ README line);
  pit stop decision status. Systems: menus-and-hud (the desk now), desks-and-service (code table), tutorial (first visit).
  Lessons: Codex glow ramp, the phone notch squeeze, PIL previews overstate lettering. STATE: pit stop line. Checker: docs OK (464).

## POINTERS
- Concepts he picked from: `.planning/hangar-look/concept-1.png` (cork goals), `concept-2.png` (pegboard plane). In-game Pit stop:
  `.planning/pit-wrench/pit-stop-pale-label.jpg`. Old desk for the inventory: `git show 12136547c~1:src/client/DeskHangar.luau`.

## AAR
- Planned: rebuild the desk, one Play check, wrench options, his look. Done, plus three Pit stop restyles from his notes and the
  hangar plan. Why more: each look surfaced a real fault (flat layers, overlap, off-palette label, empty screen).
- Lesson routed to memory proposal (not applied): [[visual-qa-before-showing]] calls for an independent reviewer on every
  preview; one Sonnet look at one picture cost ~123k tokens. Proposal for Alan: for a single small picture, my own checklist on
  enlarged crops suffices; the reviewer stays for whole screens.
