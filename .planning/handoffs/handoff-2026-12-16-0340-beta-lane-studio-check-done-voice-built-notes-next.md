# HANDOFF — 2026-12-16 — Bounties and challenges pass in Studio on PC and phone, voice and mute are written; Alan's try, then notes and doodles

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/server, src/client, docs/plan/PLAYER-INTERACTION-PLAN.md, docs/workshop/testing.md
**Time:** 2026-12-16 03:40 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: build **notes and doodles** (plan, piece 5). Done when, after a fold, either pilot can send the other one typed note or one doodle,
a bot sends doodles too, and both arrive as Alan described, seen in Studio at PC and phone size. If he has tried bounties and challenges by then, his notes come first. Then clap and paper balls (piece 4).

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → the [plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md) pieces 4 and 5. [Driving Studio through its tools](../../docs/workshop/testing.md#driving-studio-through-its-tools-2026-12-16).
> Memories: mute-studio-tests, play-runs-to-check-are-authorized, one-studio-per-cloud-place, text-fits-its-box, screens-without-studio, ask-alan-for-his-one-click.

## STATE (verify before acting: state drifts between sessions)
- main at `25ecb6032` plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -3`. Other chats commit to main in the same folder, so commit by exact file.
- Tests: 1014 passed, 0 failed, run on the final code except the last one-line move of the phone boards (about 03:37). Re-run in `D:\FlyFightSteam`: `python tools/quiet.py 270 C:/Users/gutie/AppData/Local/Programs/Python/Python310/python.exe tools/run_tests.py` (reads the last commit).
- **First Fold (place 132768925825316):** open in Edit with all of main's code and the two voice settings, **not saved**. Not muted, PC size. Rojo is stopped; start it and press Connect through the tools (testing page).
- Cost: no helper agents, no Codex jobs, no money. About 30 minutes. This chat was at 40% of its window when the hook fired.

## NEXT ACTION + PLAN
1. **Notes and doodles** (START HERE). A typed note must go through Roblox's own chat filter; where typing isn't allowed only doodles show. Four doodles need drawing: pictures by Codex, uploads on his go.
2. **Alan's try** of bounties and challenges: the list is in STATE under "Waiting on Alan". His notes go in `docs/playtests/`.
3. **Clap and paper balls** for the nine in the winners' circle (piece 4).
4. **Hearing voice:** two accounts with mics in a published game, with voice chat switched on in the game's Communication settings. His to arrange.
5. Then the earlier plan: his publish and playtest notes, making the aim hook let go, final page pictures, two page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- Voice, mine, in STATE under "Decisions to review": asked from the second match on, because the first match's desk shows match tips in the same place; no answer counts as no; after a fold each is heard only if that one said yes; mutes last until you leave.
- Mute shows on bots' cards: without it, the card would show who is a bot.
- The server leaves a muted player off the list of who may hear a microphone, so their voice is never sent to you. Roblox's default voice is off because it fades with distance and the desks are far apart.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules. Anything he would have to earn to see gets a dev button.

## CARRY NOTES / GOTCHAS
- **After publishing, restart the servers:** an old server refuses a save with the new bounty or voice fields.
- Not heard or proven: any real voice; one player claiming another player's bounty; a challenge between two players. All need two accounts.
- The bounty and challenge events were real in Studio (set, charged, given back, accepted). The won result, the gloat and the 20-letter names were made-up events sent to the real screens.
- Pressing GLOAT itself was last done in the PC version, not in Studio.
- A gloating avatar in black clothes is hard to read on the charcoal board. Not changed.
- Phone: a name's row on the live standings is 14 points high, hard for a finger. The mood smiley lies on the right standings page (older, not from this work).
- The voice question itself was seen only in the PC version.
- The old branch `bounty-server` (`9339f4fcd`) is in main in a corrected form. Don't merge it.
- He dictates: lines from a TV land in his messages. Ignore them.

## WHAT SHIPPED / OTHER QUEUED
- `4b500a2ce` voice chat: who hears whom, Mute on a pilot's card, Mute all on the report card, the question about enemies, the Settings switch.
- `25ecb6032` found in Studio and fixed: the gloating avatar was missing; the "came back" notice landed on the "Next round" banner; boards and the fold cam's two buttons were too small on phones.
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Systems: modes-and-scoring (Voice), menus-and-hud (MatchNotices, PilotCard, VoiceOut). Plan: what is built. Workshop: testing (driving Studio through its tools). STATE. Memory: ask-alan-for-his-one-click. Checker: docs OK.

## POINTERS
- Code: `VoiceService`, `VoiceOut`, `RoundRuntime:stepVoice`, `MatchNotices`, `PilotCard`, `RoundEnd` (Mute all), `FoldCam`. Tests: `VoiceService.spec`.
