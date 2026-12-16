# HANDOFF — 2026-12-16 — Alan tried bounties and Most Wanted; his notes come first: the Paper note, a scoreboard of its own, gloat buttons

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/server, src/client, docs/playtests, docs/decisions, docs/plan/PLAYER-INTERACTION-PLAN.md
**Time:** 2026-12-16 03:58 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: the **Paper note**. When you fold the Most Wanted pilot or claim a bounty, the little Paper note slides down, the Paper lands in it and it
counts up to your new total, as on the first fold. Done when both show it in Studio and the number on the note is the number in the save at that moment. Then the gloat buttons, then pictures of the new scoreboard for his pick.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → [his notes, with what the code says](../../docs/playtests/2026-12-16-bounties-and-the-scoreboard.md) → [the scoreboard decision](../../docs/decisions/2026-12-16-scoreboard-of-its-own.md).
> [Driving Studio through its tools](../../docs/workshop/testing.md#driving-studio-through-its-tools-2026-12-16). Memories: match-the-approved-concept, familiar-roblox-layouts, text-fits-its-box, mute-studio-tests, dev-button-not-workspace-switch.

## STATE (verify before acting: state drifts between sessions)
- main at `86572ebf7` plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -3`. No game code changed since `25ecb6032` in this lane.
- **Other chats have uncommitted files in this folder** (`SkinShapes.luau`, `lessons.md`, `CLIP-SCRIPTS.md`, `STATE.md`). Commit by exact file, never all.
- Tests: 1014 passed, 0 failed at `25ecb6032` (about 03:41). Re-run in `D:\FlyFightSteam`: `python tools/quiet.py 270 C:/Users/gutie/AppData/Local/Programs/Python/Python310/python.exe tools/run_tests.py` (reads the last commit).
- **First Fold (place 132768925825316):** Edit, **not saved by this lane**, holds `25ecb6032` (the Race Car shadow fix `b0dfb7869` included; Alan was told, has not answered) and the two voice settings. Rojo is stopped. The marketing chat may ask for the window again.
- Cost: no helper agents, no Codex jobs, no money; about 55 minutes in all. This chat passed 40% of its window before the notes.

## NEXT ACTION + PLAN
1. **Paper note** (START HERE). The counting note exists only for the first fold (`FirstFold`); reuse it. Most Wanted's 100 is paid only with the end-of-match Paper (`MatchService` `wantedPaper`), so it has to be paid at once,
   exactly once, and not again at the end or by "Double this match". A player's bounty can land a moment later through the save.
2. **Buttons to see a gloat and a good game done to him,** "as naturally as possible": a bot that beat him, the round's end, the result, then the bot does it, through the real steps, not a made-up event. Dev > Marks and bonuses.
3. **A scoreboard of its own** for the match (the report card stays for the end): large, names easy to read, only what is useful, PC first, phone too. Two or three pictures for his pick before building. Opening it frees the mouse on a PC; clicking a
   pilot opens their card, which also has to be findable for a new player ("I can't see where to do the cards"). Done when he can challenge and set a bounty from the air.
4. **The mouse slipping out of the window at a low frame rate.** Find out whether the real Roblox player does it too before changing anything.
5. Then **notes and doodles** (plan, piece 5), **clap and paper balls** (piece 4), hearing voice with two accounts, and the earlier plan: his publish, the aim hook, page pictures, two page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan:** the scoreboard is no longer the report card, and opening it frees the mouse ([note](../../docs/decisions/2026-12-16-scoreboard-of-its-own.md)).
- **Alan:** he won't test every bonus by hand; the Dev pop-up plus code tests is enough. All twelve have such a test, found by reading them tonight. For most, the test hands the rule its facts (health left, who hit first) instead of running the real combat code.
- **Mine, not asked yet:** with the scoreboard open in flight the plane flies straight on and can still be hit. Say so when the pictures go to him.
- Voice, mine, in STATE under "Decisions to review". Mute shows on bots too, or the card would show who is a bot.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules. Anything he would have to earn to see gets a dev button.

## CARRY NOTES / GOTCHAS
- **After publishing, restart the servers:** an old server refuses a save with the new bounty or voice fields.
- He did not say whether he saw a challenge, the pilot cards or the voice question. He could not reach the cards in flight.
- Not heard or proven: any real voice; one player claiming another player's bounty; a challenge between two players. All need two accounts.
- A gloating avatar in black clothes is hard to read on the charcoal board. Not changed.
- Phone: a name's row on the standings is 14 points high, hard for a finger; the mood smiley lies on the right page. The new scoreboard should end both.
- The bonus and bounty lines ("+100 PAPER, MOST WANTED") stay as they are; he only asked for the note beside them.
- The old branch `bounty-server` (`9339f4fcd`) is in main in a corrected form. Don't merge it.
- He dictates: lines from a TV land in his messages. Ignore them.

## WHAT SHIPPED / OTHER QUEUED
- `4b500a2ce` voice chat: who hears whom, Mute, Mute all, the question about enemies, the Settings switch.
- `25ecb6032` found in Studio and fixed: the missing gloating avatar, the late "came back" notice, boards and buttons too small on phones.
- `6be40bd5c` the handoff before this one. `65da42304` and `86572ebf7` his notes, the decision, the backlog row.
- Queued: the plan above; backlog B14, animations for the repair and the refuelling (the refold has one).

## KNOWLEDGE UPDATED
- Playtest and decision notes of 2026-12-16 with their index lines; backlog B14; the interaction plan; STATE. Earlier tonight: modes-and-scoring (Voice), menus-and-hud, testing. Checker: docs OK.

## POINTERS
- Code: `FirstFold` (the counting note), `ScorePopups`, `MatchService:_endWanted`, `RoundRuntime` (`claimBounty`, `devMark`, `endChallenges`, `sayChallenge`), `RoundEnd` (`fillLive`), `FlightController` (`lockMouse`), `PilotCard`, `MatchNotices`.
