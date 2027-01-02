# HANDOFF — 2027-01-02 — The new main menu (Launch Desk) is built in the FFP Test Studio window

**Labels:** kind=ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,tests,docs
**Time:** 2027-01-02 06:30 -05:00

★ START HERE: on Alan's go, save the FFP Test place (publishing is a separate go), then he plays the new menu. Done when he says the menu is right. Then the blimp's-win scene, once he says yes to its five beats.

> Read on demand: CLAUDE.md, this, [the menu's decision](../../docs/decisions/2027-01-02-launch-desk.md), [menus and HUD](../../docs/systems/menus-and-hud.md).

## STATE
- HEAD 3517dc017 plus this file's commit, main, pushed. FFP Test Studio window: code synced ("333 files, 0 differ"), in Edit, not saved. Last save 425 (before the tower refit and the menu). FFP Test online: 389. Public game 2520, untouched.
- Tests: 1470 passed, 1 failed (Shapecast, known). Run before the last edit, which only widened two Settings strips. `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Cost: no agents.

## NEXT ACTION + PLAN
1. Save on his go. 2. His look at the menu and a match's end on the tower. 3. The blimp's win after his yes. 4. Publish to FFP Test on his go, so he can play duels and Paper Grab by Wednesday January 6. January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- A pilot at the menu has a desk kept on the server, so the plane on the screen is where they launch from; it is given back first when the room fills.
- The throw copies the menu's finished plane, not the one just spawned (that one isn't drawn yet, and blinked out).
- `HangarBreak` now also follows `InMatch` (RoundEnd): joining in the middle of a break used to fly into a round that was over.
- `Match:_earned` takes `why` and `shown`: the record is frozen once written. Writing them after it raised an error each time, so Ink Spill and Paper Grab stopped counting points partway.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: click-check-like-a-player, built-work-goes-in-his-game.

## CARRY NOTES / GOTCHAS
- Not seen: the menu in a real Studio Play, on a real phone, or in a room full of real people. The hidden copy draws the starter plane blocky and leaves out the Boosts bolt and Today's picture; both pictures were seen loading in the real Studio.
- After a duel started from the menu, "Back to match" goes into a class match, as before.
- The Steam lane's `make_pack.py` edits to MenuBoard no longer fit the new file.
- Everything else carried: [the handoff before](handoff-2027-01-02-0436-beta-lane-tower-winners-refit.md).

## WHAT SHIPPED / OTHER QUEUED
- 3517dc017 The main menu is the Launch Desk; points fix; the winners' black bars no longer stay over the menu.

## KNOWLEDGE UPDATED
- New decision note, menus and HUD page, NEW-MENU plan, STATE. Checker OK.

## POINTERS
- `src/client/MenuBoard.luau`, `MenuDesk.luau`, `MenuLife.luau`; pictures `.planning/launch-desk-pc.jpg`, `launch-desk-phone.jpg`.
