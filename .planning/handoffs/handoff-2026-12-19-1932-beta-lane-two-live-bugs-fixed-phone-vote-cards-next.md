# HANDOFF — 2026-12-19 — Beta lane: both live bugs fixed and First Fold is whole; next, the phone's vote cards, then the real game

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/DeskHangar.luau, src/client/RoundEnd.luau, src/client/MenuController.luau, src/client/HangarStage.luau, src/client/Tutorial.luau, state, docs
**Time:** 2026-12-19 19:32 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: on a phone, the three vote cards' words ("1 Free-for-all / 0 votes") are taller than the paper strip
under them. Done when, on a phone-size Play in the vote, every word sits inside its paper with even room (bigger paper, not smaller words: Alan's rule), the cards clear "Tap for standings" and each
other, and the PC's cards look as before.

> Read on demand: AGENTS.md → this file. Memories: text-fits-its-box, paper-fits-its-content, mute-studio-tests, alan-test-room-no-tutorial.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `2870153ea`; the hook pushes. `git log --oneline -3`.
- Tests: **1,062 passed, 0 failed** (outside Studio, on the fixed code, 2026-12-19 about 19:15). [How](../../docs/workshop/testing.md).
- **Live is still version 2248 (18:03), the half-built one, without these fixes**, at 19:32. `python tools/place_versions.py`. **First Fold is whole; I told Alan he can publish** and then restart the servers.
- **Never roll the live game back:** saves opened on 2248 carry number 25, which older code refuses.
- First Fold is open in Edit, Rojo connected; `DevMute` and the device simulator are off.
- Cost: no helpers, no Codex; about an hour and a half, six short Plays. Context passed 40% before the last checks.

## NEXT ACTION + PLAN
1. **The phone's vote cards** (START HERE). `RoundEnd.luau`, "Vote card": on a phone the strips are 570 x 170 and the words go up to 46 with line height 0.72; the strip's picture keeps its shape,
   so its paper is thinner than the box. Tell Alan when First Fold is being changed, and again when it is whole.
2. **If Alan finds anything else half built, fix that next** (his words, 2026-12-19). My check found nothing else: see DECISIONS.
3. Once he has published: both bugs tried in the real game: the Bomber (the ready-made Toilet Roll plane), Play, click it to fly; the Hangar open from the Menu as a match ends, then vote. Ask about the flicker.
4. **The seven deal products on sale** (his go for exactly that): `python tools/make_products.py --sync --live --only deal_`, then `enabled` for each `deal_...` in `config/commerce.json`, `python tools/generate_config.py`.
5. Roadmap 27: the new-player run and his four looks. 28: the two empty preview folders out (`ServerStorage.ClaudePreview`, `ClaudeShowroomPreview`), his publish, the live test. The 12-plane frame rate: another day.

**Holds, his explicit go each:** products on sale, uploads, publish, place saves by hand, the live testers' list, shop prices and any new product, taking the screen beyond check Plays, new mechanics or
numbers he hasn't asked for. **Never press a Robux button, practice buys included.** Codex only for pictures and big visual work unless he asks.

## DECISIONS & WHY
- **A match's end puts every open menu away** (my call, told to him; `MenuController.away`, called by `RoundEnd` before the winners' scene). Hiding the vote until he closed the menu would have hidden the winners, maybe
  himself. A build left unsaved is kept; a part only tried on is not.
- **The Hangar opened during the break ends the winners' scene on that screen** (Root's `Showroom`): both set the camera every frame.
- **The launch area is measured from the plane's pieces, and stops short of the mechanic and the chest**: the whole plane's box would have covered both, and a click there would have flown the plane.
- **"What else is half built?" (Alan, concerned): nothing found.** Checked: no uncommitted game code; no picture that only this PC has; no unfinished emote clip in the place; 173 of 180 shop products on sale,
  the seven weekly deals off until his go. Not checked: the boosters page still lists small extras "not done" (wind streaks, a sound, a new name); it may be out of date, the boosters themselves work.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commits by exact path (the Steam lane commits here too).

## CARRY NOTES / GOTCHAS
- **Rojo puts every edit in First Fold at once.** Say "don't publish" at the first edit and "you can publish" at the end.
- **The flicker Alan saw was never reproduced**; its likely cause is gone. Say so if he asks.
- **Try a big plane on a FRESH join.** After a small plane the launch area is still where that one left it, and the fault hides.
- Roblox's "Turn on Notifications" box opens after a few test matches, takes every click and isn't in screenshots: `CoreGui.NotificationModals`, press Cancel.
- `make_products.py --check` prints nothing for an item that is off sale, and takes minutes in one go: run it by type (`--only look_`, `gift_`...), four at a time.
- An unsteered plane drifted to height 2,690 over three skipped breaks (nothing folds then) and folded as play began. Left alone.
- Not tested: Missions open at a match's end (same code as the rest; my click missed the board), a real phone, the real game.

## WHAT SHIPPED / OTHER QUEUED
- `2870153ea` Big planes can be launched again (the Toilet Roll had nothing to click), and open menus step aside when a match ends so the winners and the vote can be seen and used
- this handoff's commit: the half-built check on STATE, LATEST. Queued: the plan above.

## KNOWLEDGE UPDATED
- Playtest: the live game (both causes, both fixes). Systems: menus and HUD (RoundEnd). Lessons: "on the screen" is not "in front of the camera"; Roblox's hidden box. STATE. Checker: docs OK.

## POINTERS
- [The playtest note](../../docs/playtests/2026-12-19-live-game-first-look-after-the-shop.md). Code: `RoundEnd.luau` (`vote`, `update`, `Showroom`), `DeskHangar.luau` (`place`), `MenuController.luau` (`Menu.away`).

## AAR
- Planned: see both bugs, name the causes, fix, play through on PC and phone. Actual: that, all in one session; the flicker alone was not seen.
- Went wrong: a product check ran past its time limit twice before I split it and read its silence correctly.
- Cost check: fair; most of the time went on ending matches with each screen open.
