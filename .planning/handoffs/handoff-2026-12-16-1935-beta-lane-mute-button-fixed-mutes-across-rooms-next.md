# HANDOFF — 2026-12-16 — The Mute button can't be missing any more; mutes that survive a change of room are next

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/server, tests, docs
**Time:** 2026-12-16 19:35 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: **a mute is forgotten when a player is moved to another room** (the server keeps it, and the new server starts empty). Alan: "fix the mute situation next session."
Done when a mute and Mute all made in one room still hold in the next room, shown by a test of the hand-over and by the buttons saying Unmute after a stand-in move in a Studio Play.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → [Voice](../../docs/systems/modes-and-scoring.md#voice). The scoreboard's own record: [the handoff before this one](handoff-2026-12-16-1614-beta-lane-scoreboard-built-mouse-slip-next.md).
> Memories: play-runs-to-check-are-authorized, mute-studio-tests, load-first-reuse-art.

## STATE (verify before acting: state drifts between sessions)
- main holds `5f8dd74e4` (the Mute fix) plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -5`.
- Tests: 1,020 passed, 0 failed, 67 files, in a Studio Play on the code of `5f8dd74e4`. Re-run in Play, server side: require every `*.spec` under `ServerStorage.FlyFightPaperTests` and call `run()`.
- **First Fold (place 132768925825316):** Edit, holds `5f8dd74e4`'s code, **not saved**, DevMute off. Rojo is stopped. The hidden PC version is still blocked by Windows.
- Roblox says voice chat is switched on for First Fold's game (read through Open Cloud 2026-12-16); in the open place `UseAudioApi` is on and `EnableDefaultVoice` off.
- Cost since the last handoff: no helpers, no money; one Play of a few minutes.

## NEXT ACTION + PLAN
1. **Mutes across rooms** (START HERE). Moves go through `Matchmaking` (`transferPlayer`) and `MatchmakingAdapter:send`, which already hands a small note to the next room. Today's promise to players is "until you leave the game": keeping mutes for good, in the save, would be new and needs Alan's yes.
2. **The mouse slipping out of the window** at a low frame rate: does the real Roblox player do it too, or only Studio? Its done-when is in [the handoff before](handoff-2026-12-16-1614-beta-lane-scoreboard-built-mouse-slip-next.md).
3. **Notes and doodles** ([plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md), piece 5), then **clap and paper balls** (piece 4).
4. **Hearing it for real:** two age-checked accounts with mics in the published game. Check there: free-for-all hears everyone, a team round only the team, 5 s after a fold, the break everyone, Mute, Mute all, and voice switched on mid-visit (does Roblox's answer turn to yes without rejoining?).

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan on the scoreboard:** "looks great", "I think it's good." He has asked for no changes to it.
- **Alan:** fix the missing Mute button and test it now; the rest of the mute work next session.
- **Mine, not told him in so many words before the wrap-up:** a player hears nobody until their Mute button can show. If Roblox ever answers "no voice" wrongly, that player gets silence instead of voices they can't mute. The game asks again every 30 s until it is a yes.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; the design-theory skill before any screen; new screens from papers we already have.

## CARRY NOTES / GOTCHAS
- In Studio the voice check always says yes, so the buttons can be seen. To test "no voice", set the player's `VoiceOn` to nil and `VoiceAskAt` to a later `os.clock()` on the server side.
- Roblox also decides who may voice chat with whom (age check, age groups, settings). Two players who can't hear each other may be that, not our code.
- Rojo: an old "couldn't connect" message needs Okay before Connect shows; both buttons can be pressed from here ([how](../../docs/workshop/testing.md#driving-studio-through-its-tools-2026-12-16)).
- **After publishing, restart the servers:** an old server refuses a save with the new bounty or voice fields.

## WHAT SHIPPED / OTHER QUEUED
- `5f8dd74e4` The Mute button can't be missing: voice is asked about again until yes, and nobody is heard before Mute shows.
- Checked in Play with real clicks: voice taken away and given back by the game itself with the scoreboard open (14 s, as set), Mute all and Unmute all, Mute and Unmute on one pilot with the MUTED tag.
- Queued: the plan above; his publish, the aim hook, page pictures, page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20; backlog B14.

## KNOWLEDGE UPDATED
- modes-and-scoring (Voice: asked again, the known gap), testing (count), STATE. No new lesson. Checker: docs OK.

## POINTERS
- Code: `VoiceService` (`hears`, `mute`, `check`, `ASK_AGAIN_SECONDS`), `RoundRuntime` (`stepVoice`, the "mute" action), `MatchmakingAdapter` (`send`), `Matchmaking` (`transferPlayer`), `Scoreboard`, `PilotCard`, `RoundEnd`.
