# HANDOFF — 2026-12-03 — First-visit arrows OK'd, last two rulings answered, throw fault fixed; next: pieces 4-5

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=docs/decisions, docs/plan/FIRST-MINUTES-PLAN.md, state/STATE.md, src/client/LaunchThrow.luau
**Time:** 2026-12-03 02:53 -05:00

★ START HERE: Goal: Roblox's charts, starting with a new player's first three minutes. Pieces 1-3 are built and OK'd by Alan, and the launch throw is fixed and OK'd. Next: pieces 4-5 of the [first minutes plan](../../docs/plan/FIRST-MINUTES-PLAN.md), the in-flight hints you can ignore and the one goal on screen, built from existing art and shown to Alan as Play pictures for his OK. Done = his OK.

> Read on demand: CLAUDE.md → AGENTS.md → state/STATE.md → this file. The previous handoff, [first visit arrows and rooms](handoff-2026-12-03-beta-lane-first-visit-arrows-and-rooms.md), has the full record of the session (decisions, every commit). Memories: help-notes-dont-move-the-screen, white-lettering-on-paper, load-first-reuse-art, plan-before-building-features, mute-studio-tests, alan-does-play-checks.

## STATE (verify before acting)
- HEAD `eb6e59ef9` plus this handoff's commit on main, pushed. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: the full suite has **not been run in Play** since the throw and first-visit changes. Run it in Play (Alan's go): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` from the Server VM. In Edit: Matchmaking 17, MatchmakingAdapter 7, ProfileSchema 42 pass.
- Studio in Edit, Rojo serving, DevMute cleared. Place not saved this session (his go).
- Cost of this last stretch: the throw-fix side session ran on its own (cost not reported). Primary context about 55% at handoff.

## NEXT ACTION + PLAN
1. **Pieces 4-5** (approved 2026-12-02 with the numbers: a hint goes after 8 s or once done; the enemy hint comes after 10 s with no enemy seen):
   - the crayon arrow at the thing, or at the screen edge pointing the way when it's off screen: the nearest enemy, the nearest fan ("Fly through the fan for Lift"), or your desk ("Land at your desk to refill and repair");
   - each hint shows until the player has done the thing once;
   - one goal note in the first match: "Fold a plane", then "Finish the match", each ticked.

   Reuse the lessons' and Match Tips' art (`src/client/MatchTips.luau` already has a note with an arrow). Show Alan Play pictures before calling it done.
2. **Piece 6b, the fold cam:** the camera swings to the plane that folded you (a flourish, its name and rank badge, about 2 s, inside today's 4 s wait). Show a short video first.
3. **Piece 6c, the first fold:** a bigger burst of paper shreds, 0.5 s of slow motion, a "FIRST FOLD!" stamp, the points flying to the score, and **a 100 Paper gift** (answered 2026-12-03). Later folds get a smaller burst.
4. **Piece 7:** report card → Gift Calendar (already wired: `CardRead`) → "What next?" card with **Keep playing / Learn more / Main menu** (answered 2026-12-03). Ignoring it, it goes when the next round starts.
5. When Alan publishes: check one beginner join, one regular join (one longer loading screen) and one friend follow.
- **Holds (Alan's explicit go, each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he's working; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (this stretch)
- First fold pays 100 Paper: half the day-1 gift, a third of the Point Popper (300). Research says an unexpected gift that comes before any ask is the one that works (player-psychology P4). Alan: "we can do a paper gift".
- "What next?" = Keep playing / Learn more / Main menu; free flying is Keep playing (Alan).
- Throw fault, fixed by a side session (`eb6e59ef9`, Alan: "its good"): the guns' moving pieces and the trail are drawn apart from the plane, so they now hide on the plane's `InHand`.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above. Notes never move the screen; white letters with a dark edge on paper; reuse loaded art.

## CARRY NOTES / GOTCHAS
- Studio Edit caches `require` across MCP calls: test fresh code by cloning (docs/workshop/lessons.md).
- Not checked yet: the arrows at phone size; the gift after the first card in a real first match.
- `state/STATE.md` is over 60 lines; trim the old "Waiting on Alan" items as they're answered.

## WHAT SHIPPED / OTHER QUEUED
- `eb6e59ef9` Launch throw: the real plane's moving gun pieces and trail hide with it (side session).
- This handoff's commit: Alan's two rulings recorded (decision note, plan, STATE).
- Queued after the first visit, in Alan's order: plane mastery; weekly and surprise events; come-back reminders. Backlog: H8 room liveliness, I4 bots around the players' average skill.

## KNOWLEDGE UPDATED
- docs/decisions/2026-12-02-first-visit-guided.md: both answers. docs/plan/FIRST-MINUTES-PLAN.md: status and "Your calls" answered. state/STATE.md: next steps. Checker: OK (316 pages).

## POINTERS
- Plan: docs/plan/FIRST-MINUTES-PLAN.md. Code: src/client/FirstVisit.luau, src/client/MatchTips.luau, src/client/MenuController.luau (`CardRead`), src/client/RoundEnd.luau.
