# HANDOFF — 2026-12-19 — Steam: shop corrections done; Alan found the lessons won't launch and the plane's nose trails the cursor

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools/make_pack.py, D:/FlyFightSteam/steam, D:/FlyFightSteam/tests/play, docs/plan, docs/decisions
**Time:** 2026-12-19 02:20 -05:00

★ START HERE: two faults Alan found playing his copy, both to be fixed. (1) "The tutorials do not work. If you try to launch, they won't let you launch." Done when all
three lessons can be started from the menu's Training board, launched with a real click and with Enter, and flown to the end. (2) "In the hangar range the nose is lagging
a little bit too far behind the cursor ... it's sliding a lot. It's not very responsive." Done when the cause is known, the plane's turning is measured against the Roblox
game's, and he says it feels right. The goal behind it: an exact working copy of the game in Unity, minus the Roblox-only things.

> Read on demand: [what doesn't come over from Roblox](../../docs/plan/STEAM-PLAN.md#what-still-doesnt-come-over-from-roblox), [the shop plan](../../docs/plan/STEAM-SHOP-PLAN.md),
> `D:/FlyFightSteam/README.md`, `D:/FlyFightSteam/docs/CHECKED.md`. Memories: alan-opens-the-steam-game-himself, test-windows-stay-hidden, new-amounts-go-on-the-card-as-it-is.

## STATE (verify before acting)
- FlyFightSteam `main` at `70e4b75`, this PC only (no GitHub), clean: `git -C D:/FlyFightSteam status -sb`. `build/next` needs no new build.
- Rule tests 1042 passed (`$env:EXE='next'; python tools\run_tests.py`). Starts 3 of 3. Shop runs fine (`powershell -File tests\play\shop.ps1`).
- Neither fault was reproduced or diagnosed when this was written.
- Alan's button copy (`D:/FlyFightSteam/play`) has everything up to `70e4b75`. It runs in the testers' mode (`studio=yes`): money, level and jar start over at every start. He
  does not want that changed; he tests with the dev buttons.
- Cost since the last Steam handoff: no helper agents, no Codex, no money. One compaction; the session's context was about 41% full.

## NEXT ACTION + PLAN
1. The lessons. They were last flown from start to finish on 2026-12-16 (CHECKED.md), before the straight-into-the-room opening, Escape, Back to menu, Repair and the quit
   question changed the desk and the menu. So compare with that. The Steam edits for a lesson's room are in `tools/make_pack.py`, under "A lesson has a room of its own".
   Leave a test behind that starts each lesson and launches, so this can't break unseen again.
2. The nose. On 2026-12-15 the plane itself turned as on Roblox (within half a degree), but that was with recorded moves, not by hand with a mouse. Look at what sits between
   his mouse and the plane (cursor, camera, frame timing, mouse sensitivity), and at the range on its own, which may differ from a match.
3. Then, open to his call: the word pass (about ten notes say "Tap" or "rejoin"), the achievements list, his ears on the sounds.

**Not now, his words 2026-12-19:** "I don't want to do anything with the controller or anything yet." And no newer beta work into Steam "until the beta version is set, and
then the update 1 version is updated".

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- Steam sells looks, boosts and Paper only; weapons and parts come from levels and Paper ([decision](../../docs/decisions/2026-12-19-steam-sells-looks-boosts-and-paper-only.md)).
- First buy of a Paper pack: the card stays exactly as it is, the usual amount is crossed out and the double one sits beside it, tilted. No bigger plate, no smear.
- The starter pack has no Swept Wings and holds 300 Stamps. Everything at 550 Stamps costs 500 ("yes to 1 and 3").
- The Paper jar is in the Steam shop at $2.49 (my price, his to change). Belgium and Brazil: hidden.
- The first-buy rule sits under `UPDATE1` in `make_pack.py`, because Steam's base game is older than the Roblox change. It goes once `update1/game.txt` has it.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; pictures before building new looks; hidden test windows; safe downloads (CLAUDE.md); play-test as a player after every change.

## CARRY NOTES / GOTCHAS
- Dev > Rewards > "Paper jar" goes half full, full, empty. `tests/play/jar.luau` uses the same action.
- Waiting on Alan: the studio's name ("STUDIO NAME" stands in the opening); whether the Repair press lost right after a landing gets fixed in the Roblox game; the hangar
  overhaul; a squad idea.
- Later: release build check with the upscalers, DLSS speed on the RTX 5080, a whole match on each map, the gloat in a match, standing blinks, a skin instead of the starter
  pack's chest in Belgium and Brazil, real payments (his Steamworks account and $100).
- The other session works in both repos too. It said it will not touch `make_pack.py` again.
- Pictures used up to 9038. Next script number in `build/h`: 367. The Bash tool refuses here; PowerShell works.
- AAR: the shop got a test per page, the lessons got none after 2026-12-16, and they broke without anyone noticing. Every player-facing road needs one quick run before his
  copy is refreshed.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `ead688b` shop notes, `c9a9496` parts for Paper only and the crossed-out card, `f3800f2` starter pack and 500 Stamps, `bcdb112` the Paper jar,
  `70e4b75` the jar's dev button. (`6043343` is the other session's.)
- FlyFightPaper: `f99d458c4` `b83f753cd` `bcf1e54c1` `52270b7d6` `b9ef3a98c`, and this handoff's commit.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (what still doesn't come over from Roblox), `docs/plan/STEAM-SHOP-PLAN.md`, `docs/plan/STEAM-CONTROLLER.md` (not yet),
  `docs/decisions/2026-12-19-steam-sells-looks-boosts-and-paper-only.md`. Docs checker: run with this commit.

## POINTERS
- Pictures sent: `.planning/steam-first-buy.jpg`, `.planning/steam-starter-and-jar.jpg` (not committed).
- [Handoff before this](handoff-2026-12-18-2330-steam-lane-shop-with-stamps-built.md).
