# HANDOFF — 2026-12-16 — The scoreboard is built from papers we already had; the mouse slipping out of the window is next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/shared, src/first, tests, docs, .planning/scoreboard
**Time:** 2026-12-16 16:14 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: find out why **the mouse sometimes slips out of the window while flying at a low frame rate**, and first whether the real Roblox player does it too or only Studio.
Done when the cause is named with a measurement; if it is ours, it no longer happens at a forced low frame rate in Studio and the scoreboard still frees and takes back the mouse; if it is only Studio, Alan is told so and nothing is changed.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → [the playtest, point 6](../../docs/playtests/2026-12-16-bounties-and-the-scoreboard.md). [Driving Studio](../../docs/workshop/testing.md#driving-studio-through-its-tools-2026-12-16).
> Memories: load-first-reuse-art, studio-not-drawing, play-runs-to-check-are-authorized, mute-studio-tests, ask-what-his-problem-is.

## STATE (verify before acting: state drifts between sessions)
- main holds everything below plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -8`. Last game code of this lane: `9891ab15c`.
- Tests: 1,019 passed, 0 failed, 67 files, in a Studio Play on the code of `9891ab15c`. Re-run in Play, server side: require every `*.spec` under `ServerStorage.FlyFightPaperTests` and call `run()`.
- **The hidden PC version does not start any more:** Windows' Smart App Control is on and refuses its unsigned `luau.dll`. `tools/run_tests.py` in `D:\FlyFightSteam` needs it too. Not worked around; whether to change anything is Alan's decision, when Steam work goes on.
- **First Fold (place 132768925825316):** Edit, holds `9891ab15c`'s code, **not saved**, DevMute off. Rojo is stopped. The marketing chat said it isn't using the window and won't save or publish.
- Cost: three Codex drawings (113,000 tokens on his ChatGPT plan, thrown away), one Sonnet reviewer (134,000), no money. This chat ended past 60% of its window.

## NEXT ACTION + PLAN
1. **The mouse slip** (START HERE). `FlightController` `lockMouse` asks for the lock again every frame; it is let go for a menu, the scoreboard, a text box, a lost window focus, a held plane and at the desk.
2. **Notes and doodles** ([plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md), piece 5), then **clap and paper balls** (piece 4).
3. Hearing voice with two accounts, and the earlier plan: his publish, the aim hook, page pictures, two page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20.
- Alan has seen the scoreboard in pictures only. His playtest notes on it come before anything else if he gives them.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan: build it from what we have.** "We pretty much have all of those assets, they just need to be recolored and rearranged." I had asked for an upload without saying the pictures were new. All of it is out of the game; four unused pictures stay on his account (numbers in [the decision](../../docs/decisions/2026-12-16-scoreboard-of-its-own.md)).
- **Alan: too many pins.** None on the buttons under a name, not on every strip. Only the title keeps its two.
- **Alan:** "make sure to do a mobile check after finished." Done at iPhone 16 size with real taps, before the repaint; after it only the phone layout was looked at.
- **Mine, told him:** a long name's tag goes under it; a button that can't be used is grey and says why; every pilot has a place of their own, and the match strip follows the same order (it gave everybody with 0 points "1st").
- **Mine, not told him in so many words:** a teammate opens with Mute only, your own strip doesn't open, a muted pilot wears a grey MUTED tag, a menu or the end of the round closes the board.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules. The design-theory skill and one outside reviewer before he sees a screen. New screens from loaded papers first; an upload question says "new" or "existing".

## CARRY NOTES / GOTCHAS
- **Cut a menu picture from its packed sheet** (`first/UISheets`), or `first/LoadingFirst` undoes the cut and squeezes the whole picture in. `Scoreboard.dress` does it.
- **Screen asleep:** `screen_capture` and mouse clicks time out and Play crawls. With him away, `tools/keep_screen_awake.ps1` in the background (8 minutes, stops itself) was allowed again.
- **Phone simulator:** a tap lands 59 points left; give x and y yourself. The app's Play commands run in another script world: test through attributes.
- `git add` with one path that no longer exists adds nothing at all. I hid its message and pushed a commit with only the deletions (`a60d11395`); the next one, `9891ab15c`, has the code. Don't check out the first on its own.
- The loading fault fixed in `PaperUI.fetch` (a picture changed while loading left the whole screen hidden) was in the shared code, so it could have hit any menu on a slow phone.
- Not proven: the board on a real phone; its sound (tests ran muted); anything between two real accounts.
- **After publishing, restart the servers:** an old server refuses a save with the new bounty or voice fields.

## WHAT SHIPPED / OTHER QUEUED
- `5d41ee1a0` The scoreboard: two columns, free mouse, Challenge, Bounty and Mute under a clicked name; the standings left the report card; voice tests run in real Studio too.
- `a60d11395` and `9891ab15c` The same board from our own papers, pins only on the title; a place each; the loading fix.
- Queued: the plan above; backlog B14, animations for the repair and the refuelling.

## KNOWLEDGE UPDATED
- Decision note (built, from our papers, the pins), menus-and-hud (how the scoreboard works, code table), modes-and-scoring, interaction plan, playtest note, testing (PC version blocked, simulator, tests in Play), lessons (packed sheets, contact sheet first), STATE. Memory: load-first-reuse-art. Checker: docs OK, 455 pages.

## POINTERS
- Code: `Scoreboard` (`PC`, `PHONE`, `PAPERS`, `dress`, `render`), `ScoreRows`, `FlightController` (`lockMouse`), `CombatController` (`menu`, `letGo`), `FlightHUD` (`StandingsOpen`), `PaperUI` (`fetch`).
- Pictures: `.planning/scoreboard/` (`c.png` his pick, `built-beside-the-pick.jpg` the result).
