# HANDOFF — 2026-12-16 — The Paper note and the gloat buttons are in; Alan picked the two-column scoreboard, building it is next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, docs/decisions, docs/plan/PLAYER-INTERACTION-PLAN.md, .planning/scoreboard
**Time:** 2026-12-16 04:50 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: build the **scoreboard Alan picked** ([picture](../scoreboard/c.png), [his words](../../docs/decisions/2026-12-16-scoreboard-of-its-own.md)).
Done when, in Studio, he can open it in the air, the mouse is free, a click on a pilot opens Challenge, Bounty and Mute under them and each one works, closing it gives the aim back, the plane flew on and could be hit meanwhile, a team round shows a team per column, and it is checked at phone size.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → [the decision](../../docs/decisions/2026-12-16-scoreboard-of-its-own.md). [Driving Studio](../../docs/workshop/testing.md#driving-studio-through-its-tools-2026-12-16), [screens without Studio](../../docs/workshop/testing.md#screens-without-studio-2026-12-16).
> Memories: match-the-approved-concept, concept-pieces-from-codex-sheets, no-flat-paper-edges, text-fits-its-box, overlays-catch-taps, transition-sounds-on-every-ui, mute-studio-tests.

## STATE (verify before acting: state drifts between sessions)
- main holds everything below plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -12`. Last game code of this lane: `b4ea8e5d7`.
- Tests: 1015 passed, 0 failed on the code of `b4ea8e5d7`. Re-run in `D:\FlyFightSteam`: `python tools/quiet.py 270 C:/Users/gutie/AppData/Local/Programs/Python/Python310/python.exe tools/run_tests.py` (reads the last commit).
- **First Fold (place 132768925825316):** Edit, holds `b4ea8e5d7`'s code, **not saved by this lane**, DevMute off. Rojo is stopped. The marketing chat used the window and wants it once more for its final version: it messages first; tell it when you need the window.
- Cost: one reviewer agent (Opus, 130,000 tokens), six Codex pictures (179,000 tokens on his ChatGPT plan), no money, about 50 minutes. This chat passed 40% of its window just before the Studio check.

## NEXT ACTION + PLAN
1. **The scoreboard** (START HERE). The picture shows a free-for-all; a team round puts red left and blue right, with each team's score. Anything that differs from the picture is asked first.
2. **The mouse slipping out of the window at a low frame rate.** Find out whether the real Roblox player does it too before changing anything. It touches the same code as freeing the mouse.
3. Then **notes and doodles** (plan, piece 5), **clap and paper balls** (piece 4), hearing voice with two accounts, and the earlier plan: his publish, the aim hook, page pictures, two page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20.

**Holds, his explicit go each:** uploads (new scoreboard pieces need one), place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan, the scoreboard: C, two columns.** "C is the cleanest and allows for you to split that up between teamed matches and free-for-all matches." Of B's side card: "it's just taking unnecessary space". I and the reviewer had suggested B; don't bring it back.
- **Alan:** with the board open the plane "should keep flying. And it should be hittable."
- **Mine:** Most Wanted's 100 is paid through the reward queue the moment it is claimed (`RoundRuntime:earnings`), at 1x. The match's end only lists it. The bonus lines beside the aim stay as they were.
- **Mine:** the note's number is the save's own (the player's `Paper` attribute), so a fold's ordinary Paper that lands in the same second is in it too: 100,181 to 100,481 for a 300 bounty.
- **Mine:** the note waits up to 20 seconds for the fold cam or a menu to go, then gives up; the Paper is in the save either way.
- **Fixed on sight, told him:** "Double this match" offered the Most Wanted 100 as well but never paid it, and the report card could say "(2x)" without a boost. The offer and its price now come from what is paid (`matchTotals.doublePaper`).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules. The design-theory skill and one outside reviewer before he sees a screen. Anything he would have to earn to see gets a dev button.

## CARRY NOTES / GOTCHAS
- **What the picture leaves open:** a long name plus a tag nearly touches the Folds number (rows 1 and 5); the sheet under a pilot pushes the rows below it down; its buttons must be big enough for a finger; what your own row and a teammate's open (only Mute fits a teammate); how a muted pilot looks.
- Tab only switches today's standings (`StandingsOpen`, set in `MenuController` and `FlightHUD`, drawn by `RoundEnd` `fillLive`). `FlightController` takes the mouse lock back every frame.
- Two marks on one pilot work: +300, then +100, one after the other, ending on the save's number. Seen in the PC version.
- **Not seen yet:** the note's lower spot beside the friends tag on an ordinary window in Studio; the note on a real phone; the corrected Double offer in Studio (seen in the PC version: card +216, offer +116, paid 116).
- The PC version runs Update 1's own copies of our scripts. For today's game set `FFP_PACK=build/pack-today`, or a new change looks broken. It cost this session about ten minutes.
- "Fold a bot" from the desk takes about 4 seconds, and a second press within 16 seconds of a crash does nothing.
- **After publishing, restart the servers:** an old server refuses a save with the new bounty or voice fields.
- Not proven, all need two accounts: any real voice, one player claiming another player's bounty, a challenge between two players.
- He dictates: lines from a TV land in his messages. Ignore them.

## WHAT SHIPPED / OTHER QUEUED
- `f9a97dea1` Most Wanted pays at once; the counting Paper note for it and for bounties (`PaperNote`, shared with the first fold); Dev buttons to lose a challenge; "Fold a bot" takes a marked one first.
- `b969e3603` bigger lettering on the note. `774f015a5` the note goes lower where Menu is in the way.
- `b4ea8e5d7` Double this match promises what it pays; no false 2x; the note keeps off the friends tag.
- `89100c92c` the three scoreboard pictures. In `D:\FlyFightSteam`: `f86fcf3` `live.py` can play today's game.
- Queued: the plan above; backlog B14, animations for the repair and the refuelling.

## KNOWLEDGE UPDATED
- Decision note (his pick and why), playtest note (what was done), the interaction plan, modes-and-scoring, menus-and-hud, tutorial, testing (the PC version's pack), STATE. Checker: docs OK, 454 pages.

## POINTERS
- Code: `PaperNote`, `FirstFold`, `RoundEnd` (`fillLive`), `PilotCard` (`canChallenge`, `challenge`, `canBounty`, `bounty`), `FlightController` (`lockMouse`), `MatchNotices` (`busy`), `ScreenFit`, `RoundRuntime` (`earnings`, `devLose`, `matchTotals`).
- Pictures: `.planning/scoreboard/` (`c.png` is the pick; `make.py` and `fix.py` hold the orders to Codex; `ref-*.jpg` are today's screens).
