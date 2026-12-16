# HANDOFF — 2026-12-16 — Bonuses, Most Wanted and rivals are in and played; the bounty's Paper sits unchecked on a branch, its screens have never run

**Labels:** kind=product+ui · lane=beta-lane · branch=main, bounty-server · issues=none · areas=src/server, src/client, config/economy.json, docs/plan/PLAYER-INTERACTION-PLAN.md
**Time:** 2026-12-16 02:25 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: review the branch `bounty-server` (`git diff main bounty-server`, 505 lines) against its
[order](../interactions/bounty-brief.txt), fix its one failing test, and bring it into main. Done when all rule tests pass on main and no path can lose, double or invent Paper. Then run the screens in Studio.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → the [plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md) (every rule, what is built, the challenge's server contract under "Order"). Alan's rulings:
> [decision](../../docs/decisions/2026-12-15-players-interact-and-the-break.md). Memories: context-hook-means-hand-off, dev-button-not-workspace-switch, play-runs-to-check-are-authorized, mute-studio-tests.

## STATE (verify before acting: state drifts between sessions)
- main at `f56e0b6f9` plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -3`. Other lanes commit to main in the same folder.
- Tests on main: 993 passed, 0 failed (2026-12-16 02:22). Re-run in `D:\FlyFightSteam`: `python tools/quiet.py 270 C:/Users/gutie/AppData/Local/Programs/Python/Python310/python.exe tools/run_tests.py`
  (the program's full path, or it won't start).
- **`bounty-server` (`9339f4fcd`, this PC only):** Codex's server side of bounties, stopped part way, **not reviewed**, no report. Last run 1000 pass, 1 fails: "bounty escrow is one atomic debit and refunds only a
  matching open note", `ProfileService.spec:58`. Its full log: `C:\Users\gutie\AppData\Local\Temp\claude\s\421185188575\scratchpad\bounty-log.txt`.
- **First Fold (place 132768925825316):** its Edit copy holds `49ebb2800`, the version Alan played ("it was good"). He said he saves it himself; not known whether he has. Whether he published the version called safe on
  2026-12-15 is not known either: he never answered.
- **Another session has the Studio window** (Alan, about 02:00). My Rojo serve is off on purpose, so unrun code can't reach it. To test: ask for the window, start Rojo
  (`"C:/Users/gutie/AppData/Local/Rojo/bin/rojo.exe" serve serve.project.json --address 127.0.0.1 --port 34872`), Alan clicks Connect. No Dev settings left in Edit.
- Cost: 4 web-fetch agents (28k to 33k tokens each), two Codex code jobs and six pictures on his ChatGPT plan, no money. This chat ended past 60% of its window, after two ignored hook warnings.

## NEXT ACTION + PLAN
1. **Bounty Paper** (START HERE).
2. **Run the screens written blind** (`MatchNotices`, `PilotCard`, `MatchBoard`, the fold cam's Bounty and Challenge buttons, names tappable on the report card): they compile, nothing more. Add Dev > Marks and bonuses rows for
   them (`devMark` "bounty" and "bountyMe" come with the branch). Screenshot checks by design-theory, long names and a phone size too.
3. **Challenge rules on the server:** the contract is in the plan. The Challenge buttons stay hidden until the server sets `ChallengeOk`.
4. **Voice and mute** (who hears whom: plan piece 1; needs two accounts with mics for the real test), **notes and doodles** (piece 5), **clap and paper balls** (piece 4).
5. Then the earlier plan: his publish and playtest notes, making the aim hook let go, final page pictures, two page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- All his rulings are in the decision note. The ones easy to "fix" by mistake: Most Wanted is 8 folds and pays Paper, not points; a bot's fold or a crash leaves a bounty live; no cut; the rival's score shows **only** in the fold cam;
  nothing waits for after the beta; bots are never marked as bots.
- A folded pilot's shots now fly on (BEYOND THE BIN needs it) and a ram is a fold. He was told both; no objection.
- My calls, told to him: CLEAN FOLD needs full health and all the damage yours; the pilot card shows the mini profile at once, no "See profile" button; on a PC names can't be clicked in flight (the mouse is the aim).
- Bounties and Roblox's rules: `IsPaidItemTradingAllowed` gates setting and claiming. Why: plan B.3.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules. Bonuses never multiply fold points ([combo ruling](../../docs/decisions/2026-12-08-combo-chain-6s-doubling.md)). Anything he'd have to earn to see gets a dev button.

## CARRY NOTES / GOTCHAS
- Not seen for real: a natural 8-fold streak, a natural ram fold, the 100 Paper landing in a save (tests and dev buttons only). Team modes not played with any of it.
- `Economy.bounty` exists only on the branch: PilotCard reads it, but only once the server says `BountyOk`.
- The target mark (image 81235411628480) was "Reviewing" at Roblox at upload; check that it shows.
- The test match ran at 17 to 36 frames a second with Studio behind other windows: not a measurement, but roadmap item 20 is still open.
- With one bot, the fold cam button does nothing until that bot is back in the air. The FIRST FOLD! stamp covers the first fold's list in each Play.
- A Python write to a file in src can fail with Errno 22 for a moment: check the file afterwards and retry.
- He dictates: lines from a TV land in his messages. Ignore them.

## WHAT SHIPPED / OTHER QUEUED
- `2747c774a` `460529f31` `b710ba7cd` `12ed8ec0f` `29fdae001` `4acefdff6` the plan, talked through. `c67edbc8b` ten bonuses, TEACHER'S PET, Most Wanted and rivals on the server. `01b6e1a9c` `ae5ed5bc3` outlines, words, feed news.
- `32d368920` Dev: bots in the match. `49ebb2800` the rival board in the fold cam, Dev: Marks and bonuses. `c13d680db` bounty notice, challenge messages, pilot card (never run). `f4d14a26e` playtest note. `f56e0b6f9` the target mark.
- Branch `bounty-server`: `9339f4fcd`. Queued: the plan above.

## KNOWLEDGE UPDATED
- Systems: modes-and-scoring, damage-and-deaths, bots, menus-and-hud, tutorial (fold cam). Decision 2026-12-15-players-interact-and-the-break. Playtest 2026-12-16-rival-board-and-marks. Lessons: a label outside a billboard's
  box isn't drawn. Roadmap 22, STATE. Memory: context-hook-means-hand-off. Checker: docs OK.

## POINTERS
- Pictures: `.planning/interactions/` (`bounty/picked-target-1.png` is his pick; `rival-fold-cam.jpg` the board he liked). Code: `MatchService:consumeCombat`, `RoundRuntime:devMark`, `FlightHUD` `MARKS`.
