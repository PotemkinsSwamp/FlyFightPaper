# HANDOFF — 2026-12-29 — the first-match plan is built, not published, not yet seen in Studio

**Labels:** kind=product · lane=beta · branch=main · issues= · areas=src/client,src/server,docs
**Time:** 2026-12-29 13:17 -05:00

★ START HERE: play it in Studio as a brand-new player (Dev > Account > "Brand-new player"), at PC and phone size; done when every step below was seen there and pressed. Then ask Alan for his go to publish steps 1 and 2 (`4effe370e`), the rest about a day later.

> Read on demand: `AGENTS.md`, [the plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), [tutorial page](../../docs/systems/tutorial.md).

## STATE
- Everything on `main`, pushed (`74a393738` and this file). Public game: version 2516, without any of this.
- Tests: 1,273 passed, 1 known failure (`FlightService.spec` in the PC engine). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Studio: only the three Ragdoll windows are open (54 GB together, never touch); about 7 GB of memory was left, too little for a Play.
- Cost: no helper agents.

## NEXT ACTION + PLAN
1. The Studio check. **Never seen anywhere yet:** the treasure chest, mechanic's sign and shop stall hidden until matches 2 and 3 (`HangarWalls` `tidy`; the hidden PC version has no hangar furniture), the new gun on the bench in the second break, every phone size, a finger swipe, a controller, pages in the gift, Boosts and backpack screens.
2. Step 5: pictures of the first 60 seconds at both sizes, a list of what is on the screen, a proposal to Alan before cutting anything.
3. His go, then publish in two versions so the numbers can be compared.
4. From 2026-12-30, with his yes: the Home tile. Creator preview about the same day.

## DECISIONS & WHY
- "Build your plane" is a Tutorial lesson that runs at the desk (`here`), not a new overlay: same light, note and hand as the Crash Course.
- The upgrade button is only lit when the player has the Paper: without it the same button is for sale for Robux.
- Skip shows only after 25 s on a step: Alan wants it done, but nobody may be stuck.
- The ready-made planes on the workbench now also wait for the second break.

## CONSTRAINTS / PRINCIPLES
- Alan's explicit go, each: publish, uploads, a Play while he is at the PC, place saves by hand, account or page changes, spending, messages. Checkpoints, no clearing: keep working.

## CARRY NOTES / GOTCHAS
- What stopped the wheel and swipe for Alan was never found; the old code only listened on the board. His own try decides.
- The page turns when the finger lifts; it does not follow the finger.
- Hidden rehearsal: copy `src config tests`, patch SettingsScreen and LightMode in the copy only, `live.py start fm --exe next`.
- Older open items: the [previous handoff](handoff-2026-12-29-0250-beta-lane-first-match-plan-nothing-built.md).

## WHAT SHIPPED
- `4effe370e` steps 1 and 2 · `dc9b1a431` pages by wheel, swipe, bumpers · `74a393738` steps 3 and 4.

## KNOWLEDGE UPDATED
- tutorial, economy, menus pages, plan, decision, roadmap, STATE; docs checker OK.

## POINTERS
- `src/client/BuildLesson.luau`, `src/client/PageTurn.luau`, `src/client/MenuController.luau` (the `HangarBreak` handler).
