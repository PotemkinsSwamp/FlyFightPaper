# HANDOFF — 2026-12-21 — the beta opens tomorrow; tonight a loading note, a weapon balance check, a time limit on room moves

**Labels:** kind=product+infra · lane=beta-lane · branch=main · issues=none · areas=src/server, src/client, src/first, config, docs
**Time:** 2026-12-21 23:06 -05:00

★ START HERE: Alan opens the game to strangers on 2026-12-22, early afternoon. Tonight, in this order: the loading note, the balance check (measured numbers and a proposal for his yes), the time limit on room moves. Done when all three are in First Fold, tests pass, and he has published. This is a checkpoint: the same session carries on.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS; then only what the step touches. Memories: bots-are-the-balance-test, plan-before-building-features, mute-studio-tests, context-hook-means-hand-off.

## STATE (verify before acting — state drifts between sessions)
- HEAD `a83b83085` before this commit (main), pushed. Confirm: `git rev-parse --short HEAD`.
- Live: version 2393, published 2026-12-21 22:50: `python tools/place_versions.py`. It holds everything committed so far.
- Tests: 1,109 passed, 0 failed (Studio Play, `require(ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`).
- Studio First Fold open, in Edit, id `35312c13-cfa7-4cbf-8647-61919b15c02b`. Rojo not serving: scripts go in with `tools/studio_push.py`, one at a time. `ThreeMaps-FlightTest` is Codex's.
- Cost: no agents; one session on Opus 5.6, about 42% of its context.

## NEXT ACTION + PLAN
1. **Loading note** after about 5 s (`Loading.luau`, `FIRST_NOTE`/`skipNote`). Done when seen on a phone-sized and a PC screen, words inside their card.
2. **Balance:** Pellet and Paperclip first. Numbers by weight and by whole plane, then bot matches. Done when Alan has measured results and one proposal; no number changes without his yes.
3. **Time limit on a room move** (`Matchmaking.luau`, `transferPlayer`: after a send that brought no error, nothing watches). Put to Alan, not yet answered. Done when a test shows a hung move ends in the menu.
4. His morning: publish, restart, join once. Early afternoon: public (his click), Street Race video, clips, about $100 of ads on "Roblox Kids and Select". Evening: read the live records.

## DECISIONS & WHY (this session)
- [The beta opens 2026-12-22](../../docs/decisions/2026-12-21-the-beta-opens-on-2026-12-22.md): the 100-player count starts only once public.
- The microphones are Roblox's own, never made by the game: with `EnableDefaultVoice` off the mic button was dead ([note](../../docs/playtests/2026-12-21-two-phones-and-no-voice.md)).
- The loading screen of a move is taken out of Roblox's layer on arrival (`first/LoadingFirst`). Back-up if buttons vanish again: drop `SetTeleportGui`.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md. His explicit go, each: recordings on his PC, uploads, publish, place saves by hand, account settings or page changes, deleting old skin-count rows, the testers' list, prices and Robux products, new mechanics or numbers, making the game public. Never press a Robux button. Codex only for pictures.

## CARRY NOTES / GOTCHAS
- Asked, not answered: who joined on a phone at 16:16 on 2026-12-21 (750x402 screen, an account with one counted match), and did it hang or did they quit.
- Never give players a Character: Roblox's own fading voice would play on top of ours.
- `read_telemetry.py` showed no RoomMove at all in 7 days though moves happened: look at why, or read `LoadTimes` (the diary) instead.
- Not seen live: Mute, Mute all, team voice; a tester paid after switching back; the freeze's `PutBack` record. STATE.md is far over 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `f79445e05` A tester back from the test account is paid for matches again
- `0675254b1` The microphones are Roblox's own again
- `a83b83085` On arriving in another room the loading screen comes out of Roblox's own layer
- Queued: [roadmap](../../docs/plan/BETA-ROADMAP.md) items 27, 28; Update 1 after the beta.

## KNOWLEDGE UPDATED
- Voice, saving, performance pages, two playtest notes, the launch decision, STATE. Checker: run with this commit.

## POINTERS
- Weapons: `docs/systems/weapons.md`, `config/catalog.json`, `tools/run_bot_matches.py`, `tools/read_matches.py`. Moves: `src/server/Matchmaking.luau`, `MatchmakingAdapter.luau`. Loading: `src/client/Loading.luau`.
