# HANDOFF — 2026-12-23 — light mode and the lighter trails are live; the new first minute is agreed and gets built next

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/client/LightMode.luau, src/client/FinishedShape.luau, src/client/JoinedPieces.luau, src/client/Report.luau, src/server/MatchRecord.luau, tools/read_matches.py, docs/decisions
**Time:** 2026-12-23 05:15 -05:00

★ START HERE: build **the new first minute** ([what he agreed](../../docs/decisions/2026-12-23-the-first-sixty-seconds.md)): a first visit goes from loading straight to the desk in a running match, one line "Tap your plane to fly!", no beta welcome and no main menu before the first match. Done when a first visit has been played through as a new player on a phone-sized and a PC-sized screen, nothing else asks to be read before flying, tests pass, and it is in FFP Test for him to try.

> Read on demand: AGENTS.md → THIS → the decision page above; then the plan page of the step at hand. Skills: design-theory, player-psychology, roblox-game-anatomy. Memories: click-check-like-a-player, overlays-catch-taps, text-fits-its-box, not-just-for-kids, wins-must-feel-earned, built-work-goes-in-his-game.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit on main, pushed by the hook. Branch `light-mode` is merged (`add194b2f`).
- **Live: version 2433** (his publish, 04:59; `python tools/place_versions.py`). All 259 scripts in First Fold's window matched main at 04:58:50. No live record from 2433 read yet.
- FFP Test's window holds the same code; its published version (49) is a little older, without the half-and-half test.
- Tests on main: 1,177 passed, 1 failed (Shapecast, the Steam engine's, known). `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`, about 15 s.
- Studio: both windows in Edit, sound on, level 12.
- Cost: no helper agents, two Studio Plays of about 4 minutes, no uploads, about 70 minutes; context a bit over 40%.

## NEXT ACTION + PLAN
The order he agreed ("yes, go ahead with the new first minute in that order"); estimates are Claude's:
1. **The new first minute** (about 45 min). Where it sits today: `FirstVisit.luau` (arrows, the mechanic's call, the goal note), `BetaWelcome.show` called in `MenuController.luau` (about line 381), `MatchTips.luau`, `DeskHangar.luau`. Studio: Dev > "First visit".
2. **Quick launch after going down** (about 50 min): [plan, 3](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md). Two buttons, every room.
3. **Easier aim** (an hour or more, then his feel on a phone): [plan](../../docs/plan/EASY-AIM-PLAN.md).
4. **Welcome chest at the first takedown** (about 40 min): [plan](../../docs/plan/BEGINNER-WINS-PLAN.md).
5. **Planes that right themselves** (about 30 min, then his feel): [plan, 2](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md).
6. **New preset guns and how-to-fly lines** (about 35 min): [roadmap 36a](../../docs/plan/BETA-ROADMAP.md).

If time runs out before the ads, 1 to 4 are published. Then rows 8 to 18 of [the open list](../../docs/plan/BETA-ROADMAP.md#the-open-list-least-effort-first-agreed-2026-12-23).
**Beside it:** after about 20 slow players on 2433, `python tools/read_matches.py`, the "light mode" lines: does the half with it run faster? Then `COIN` in `LightMode.luau` goes to false. The ad's count on 2026-12-25 (30 or more let it run; 10 to 29 let it run, expect over $100; under 10 pause and fix the first minutes). His footage is due 2026-12-23.

**Holds, his explicit go for each:** a Play while he is at the PC, any recording on his PC, taking his screen or mouse, further uploads, publish (say which game; he presses it himself), place saves by hand, account or page changes, spending or an ad, gun or part numbers beyond the decision pages, more bot matches, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics he hasn't asked for. Never press a Robux button. Never a Play while he plays. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- **His: trails are not why beginners leave,** so the ash clouds were dropped, and light mode's own switch came first.
- **His: all of FFP Test goes live.** With it, offered by Claude: half of the slow players go without light mode at first (by account number, none in FFP Test), because before-and-after on one phone is no fair test.
- **His: the new first minute,** and its order.
- **Mine: finished shapes are handed to Roblox as ordinary art** (`FinishedShape.luau`). The new trails had filled the client's small memory for shapes made in code, which moving skins need too. Proven in the second Play.
- **Mine: light mode, once on, stays on for the visit,** and judges by the middle frame of two 3-second looks at the player's own flying, so a stutter while loading does not count.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, play-test as a player), the memories above.

## CARRY NOTES / GOTCHAS
- **After the first match, don't pile it all up:** the report card, "What next?", the held daily gift, the chest, the beta welcome and the mechanic's tour would all come there. Spread them, or the wall of text only moves.
- A first-timer with a friend in the room gets the friend message (`BeginnerMatch.luau`) before the menu: decide what happens to it when there is no menu, and tell him.
- The first takedown must stay naturally easy, never a plane handed over.
- **Light mode has not been shown to make a phone faster.** His iPhone 12 Pro Max: 57 frames before, 51 after (3% battery, full graphics). No Android has run it. Not built: the switch for phones where Roblox draws too near at 60 frames, and a choice in our Settings.
- **Phones ran worse on 2428 than on 2414** (35 of 61 under 30 frames, against 12 of 49). The code between them was read, nothing heavy found. Compare 2433.
- Studio froze 4.6 and 5.3 s once in each Play; no such freeze on his two phones.
- He was asked to play one quick match in the live game after the publish; he has not said how it went.
- The merged worktree at `C:/Users/gutie/AppData/Local/Temp/ffp-light` can go, but look first: some of its `.planning` folders may be links into this repo, so never delete through them.
- `docs/plan/MARKETING-PLAN.md`, `tools/art/hero.py.old` and `tools/face_rig.py` are other sessions' work. Commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- On `light-mode`, now in main: `0e25f8cad` the memory fix; `65fafb8a6` the automatic switch and its numbers in the Dev menu and match record; `e92a29b9d` the half-and-half test.
- On main: `a36489df3` the close-fight test reordered; `a3803ebec` the close fight measured (23.4 to 12.6 ms for the nine trails); `8898cec46` live records read by version; `add194b2f` the merge; this handoff's commit.
- Queued: the ash clouds, dropped for now; the rest of the open list.

## KNOWLEDGE UPDATED
- Decision pages: weak devices (both Plays, the phones, who is slow), the first sixty seconds (new), README. Performance, lessons (three new), STATE, roadmap. `python tools/check_docs.py`: OK.

## POINTERS
- [The nine trails on his own plane](../own-plane-trails-play.jpg); [today's first visit in pictures](../first-visit/first-visit-steps.jpg) (partly older than the code).
- FFP Test's match records can be read with `ROBLOX_API` (game 10793011117, store `MatchRecords`; the join log is `LoadTimes`, key `recent`).
