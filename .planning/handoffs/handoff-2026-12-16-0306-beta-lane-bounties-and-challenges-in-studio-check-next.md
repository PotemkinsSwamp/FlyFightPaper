# HANDOFF — 2026-12-16 — Bounties and challenges are in main and work in the PC version; Studio, phone size and Alan's own try are next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/server, src/client, config/gameplay.json, config/economy.json, docs/plan/PLAYER-INTERACTION-PLAN.md
**Time:** 2026-12-16 03:06 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: run the bounty and challenge screens in Roblox Studio (First Fold), at PC and phone size, with the Dev > Marks and
bonuses buttons. Done when each notice, the pilot card and the fold cam's two buttons look right there, the target picture and GLOAT's point and laugh included, and Alan has a short what-to-try list. Then voice and mute.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → the [plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md) (every rule, what is built, what is left). [Testing without Studio](../../docs/workshop/testing.md#screens-without-studio-2026-12-16).
> Memories: mute-studio-tests, play-runs-to-check-are-authorized, studio-play-is-shared, one-studio-per-cloud-place, text-fits-its-box, context-hook-means-hand-off.

## STATE (verify before acting: state drifts between sessions)
- main at `b4caa85fa` plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -3`. Other lanes commit to main in the same folder.
- Tests: 1009 passed, 0 failed (2026-12-16, about 03:00). Re-run in `D:\FlyFightSteam`: `python tools/quiet.py 270 C:/Users/gutie/AppData/Local/Programs/Python/Python310/python.exe tools/run_tests.py` (reads the last commit).
- **Studio:** its tools never loaded in this chat ("listing their tools failed"), so nothing here has run in Studio. The marketing chat ("Pre-beta game marketing research") had First Fold in its Play for filming until about 03:00
  and asked that nobody stop it or sync code into it. It said it will message when the window is free; by 03:06 it had not. Ask it, or Alan, before touching the window.
- Rojo is off on purpose. When the window is free: `"C:/Users/gutie/AppData/Local/Rojo/bin/rojo.exe" serve serve.project.json --address 127.0.0.1 --port 34872`, Alan clicks Connect.
- **First Fold (place 132768925825316)** still holds `49ebb2800` in Edit, older than everything below. Not known: whether Alan saved it, or published the version called safe on 2026-12-15.
- Cost: no helper agents, no Codex jobs, no money. About a dozen short hidden runs of the PC version. This chat was at 40% of its window when the hook fired, then finished the challenge rules.

## NEXT ACTION + PLAN
1. **Studio check** (START HERE). Also see there: the notices with long names, and the stats sheet, report card and vote cards staying clear at phone size.
2. **Alan tries it:** set a bounty, claim one, let one go unclaimed, take a bot's challenge and win or lose it. His notes go in `docs/playtests/`.
3. **Voice and mute** (plan piece 1; the real test needs two accounts with mics), **notes and doodles** (piece 5), **clap and paper balls** (piece 4).
4. Then the earlier plan: his publish and playtest notes, making the aim hook let go, final page pictures, two page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan, in chat:** "make sure bounty is returned to the player if it goes unclaimed during the match". It is, and the setter is now told beside the report card; before, the message was hidden by the winners' scene.
- The winner of a player's bounty is paid by a message in their save, as gifts are, and only after the setter's save says it is owed. Codex's version paid directly and kept the setter's note until the winner's save confirmed it: a
  winner who went home would have locked the setter out of bounties, and its list of payers grew for ever. So the Paper can land a moment after the fold; the screen says it at once.
- Mine, in the plan, reported to him in the closing message: a no or no answer to a challenge means no asking that pilot again this round; one bot asks one player a round, 1 to 4 minutes in; a challenge pays nothing.
- Boards beside the report card go when the vote opens. `CardUp` (RoundEnd) says there is room; `WinnersMoment` stays true for the whole results time, so waiting for it alone put them on the vote cards.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules. Bonuses never multiply fold points ([combo ruling](../../docs/decisions/2026-12-08-combo-chain-6s-doubling.md)). Anything he would have to earn to see gets a dev button.

## CARRY NOTES / GOTCHAS
- **After publishing, restart the servers:** an old server refuses a save that has the new bounty fields.
- Only in rule tests so far: one player claiming another player's bounty, two players in a challenge, a server stopping halfway through a payout, a bot's own timed bounty and challenge. The first two need two accounts.
- In the PC version `BountyOk` was set by hand. On Roblox each player's own policy answer decides; in Studio a failed answer counts as yes.
- The target mark (image 81235411628480) has not been seen in the game yet.
- The old branch `bounty-server` (`9339f4fcd`) is fully in main in a corrected form. Don't merge it; it can go when Alan says so.
- Still unseen from before: a natural 8-fold streak and a natural ram fold. Team modes not played with any of this.
- He dictates: lines from a TV land in his messages. Ignore them.

## WHAT SHIPPED / OTHER QUEUED
- `4b14e9329` bounty Paper on the server: set, claimed, given back and paid once.
- `ece50d7e5` the came-back notice, "have put", notices clear of other papers, the fold cam's button goes once used, no bounty offered after the round, two Dev buttons.
- `b4caa85fa` challenges with bots: ask, yes or no, the count, the result, GLOAT or GOOD GAME; Dev "A bot challenges you".
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Systems: saving (Bounty Paper), modes-and-scoring (bounties and challenges), menus-and-hud (MatchNotices, PilotCard). Plan: what is built. Workshop: testing (screens without Studio). STATE. Memory: screens-without-studio. Checker: docs OK.

## POINTERS
- Code: `RoundRuntime` (`placeBounty`, `claimBounty`, `returnBounties`, `challenge` to `botChallenge`), `ProfileRuntime:deliverBounty`, `ProfileService:_effect`, `MatchNotices`, `PilotCard`. Tests: `RoundRuntime.spec`, `ProfileRuntime.spec`.
- Pictures of the hidden runs, while they last: `D:\FlyFightSteam\build\t-challenge.jpg`, `t-challenge2.jpg`, `t-bounty-su.jpg`, `t\bounty-i.jpg`.
