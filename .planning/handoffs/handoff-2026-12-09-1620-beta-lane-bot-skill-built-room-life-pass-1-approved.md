# HANDOFF — 2026-12-09 — Bots follow the players' skill (built, OK'd); room life pass 1 "looks good"; pass 2 next

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/shared/PilotRating.luau, src/shared/BotRosterRules.luau, src/shared/ProfileSchema.luau, src/server/BotService.luau, src/server/MatchService.luau, src/server/RoundRuntime.luau, src/server/ProfileService.luau, src/server/Telemetry.luau, src/client/RoomLife.luau, src/client/ArmBend.luau, src/client/WinnersCutscene.luau, src/client/LaunchThrow.luau, src/client/DevTools.luau, config/gameplay.json, docs/decisions
**Time:** 2026-12-09 16:20 -05:00

★ START HERE: Goal: a public beta that can reach the charts and go well. Two things were built and seen by Alan this session: bots at the players' skill ("we can move on") and room life pass 1 ("looks good"). Next: **room life pass 2** (doodling on the desk, drawing on a blank sheet with a pencil in the hand, a fist pump / slump when their plane folds or is folded). It needs Alan's go to build (he approved the two-pass plan and said go on pass 1 only). Done when he has looked at it in his own Play with the Dev > Room buttons.

> Read on demand: CLAUDE.md → this file; [room life decision](../../docs/decisions/2026-12-08-room-liveliness.md), [bot skill decision](../../docs/decisions/2026-12-08-bots-at-players-skill.md), [playtest](../../docs/playtests/2026-12-09-bot-skill-and-room-life.md), [backlog H8, I4-I6](../../docs/plan/RELEASE-BACKLOG.md), `src/client/RoomLife.luau`. Memories: honest-time-estimates, plan-before-building-features, emotes-show-feeling-in-movement, emotes-on-odd-avatar-bodies (a held prop touches the hand), effect-beats-before-building, alan-does-play-checks, mute-studio-tests, camera-work-on-fable.

## STATE (verify before acting)
- HEAD: this handoff's commit on main (the hook pushes to GitHub); the last code commit of this lane is `78c187cd6`. Skins and trails lanes commit on main in between. Confirm: `git log --oneline -5`.
- Tests 926/926 in Play (2026-12-08, after the bot skill work). Room life added no tests (client motion only). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper(First Fold); the id changes when Studio restarts: `list_roblox_studios`): room life pass 1 and the bot skill code are pushed in (`tools/studio_push.py`, byte for byte). Not saved, not published. Alan plays there: check `get_studio_state` before any push; a push needs Edit.
- A second Studio window, `FlightTest.rbxlx`, belongs to the skins/trails lane (`DevNoBots`, `DevMute` set). I used it once and put its attributes back; it also carries room life pass 1's six client files.
- Cost this session: no agents. About 10 muted Play runs of mine (two test-suite runs, the rest short checks), one in the test copy. Primary context ~45% at handoff (Opus, then Fable from the room life work on: Alan's switch).

## NEXT ACTION + PLAN
1. **Room life pass 2** (Alan's go first): doodling (the hand reaches the desk, small scribble 2-3 s), drawing (a blank sheet on the desk, a crayon/marker/pencil fixed to the hand, a longer scribble; nothing needs to appear on the paper), reactions (fist pump on their plane's fold, slump when it is folded). Try it in code first (`ArmBend.bendArm` puts a hand on a point on any body); a clip only if code does not look good enough (his OK on the movement, upload on his go). Check: his own Play, Dev > Room > Room life on/off and Show a move (add the new moves to that row).
2. Still unmeasured from pass 1: the frame-rate cost (expected tiny; measure in a quiet Studio with Room life on/off), and a winners' moment after the `ArmBend` move (the code only moved file; Alan did not report a problem).
3. Then the store page (note first). Before the beta: balance look (backlog I6), a second try at the shelved aim-cheat recording.
- HOLDS (Alan's go each): pass 2's build; any new mechanic or number; uploads (preview first); place saves; switching sales live / renaming products; publish (Alan); going public; taking the screen while he is at the PC. Play runs to check own changes need no go (muted; never stop a Play that isn't mine).
- Stop rule: one check of my own per pass (numbers + one recording), then it goes to Alan's Play.

## DECISIONS & WHY (this session; full text in the two decision notes)
- **Pilot rating, not lifetime folds per death.** Alan: folds per death is "too simple ... We need a more accurate portrayal of their skill level." So every fold and finishing place is a duel scored against the other plane's rating (Elo); new players move fast, settled ones slowly. He confirmed "this is the kind of math I had in mind".
- **The server watches the room's average and bots spawn slightly worse** (his words). Each bot draws its tier at its seat and again after every fold (`BotService:redeal`), so the room follows players coming and going. Aces in real rooms; the fixed mixes and the one-veteran cap are gone; a room with a beginner gets no veterans or aces.
- **Tier ratings (1000/1200/1400/1600) and the weights are first guesses.** I asked twice for a go on ~20 min of background bot matches to measure them; he did not answer, so it is not asked again here: it sits under I6's balance look.
- **Room life is two layers that never stop** (his correction to "a move every 4-10 s": "then it still looks lifeless"). Always-on breathing, posture shifts, head drift; moves ease in and out of that, never to a frozen pose.
- **All in code, on each player's screen, on top of the server's frozen sitting pose.** No clips, no uploads, any R15 body. The crash shapes stay at the sitting pose (accepted).
- **Hand tap is on the leg**, not the desk: the sitting pose hangs the hands at the sides.
- **Two passes, not five stages** (his push-back on my padded estimate; memory honest-time-estimates).
- His new idea, **bot lobbies** (private rooms, friends, visible bot level, waves, leaderboards, a Training mode, little or no Paper): backlog I5, a future update, note first.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `player-psychology` for reward or come-back notes; `design-theory` only for screens (room life has none); the memories above.

## CARRY NOTES / GOTCHAS
- `RoomLife` reads the sitting pose as "whatever the animation wrote since my last write" (`FuzzyEq` against its own last value). `LaunchThrow` takes the plain pose through `RoomLife.resting(joint)`: keep that when adding joints.
- Hidden kids (launch throw, winners' desks) are skipped by `Head.LocalTransparencyModifier >= 1`.
- Dev > Bots > Your bot level sets `DevPilotLevel` through the server (a client-set attribute would not reach it) and re-deals the bots; its row shows the room's mix.
- Regular bots have no badge range of their own (they use the rookies' 1-14); I offered 8-24, no answer. Not asked again; raise it with I6.
- My test match moved Alan's own Studio rating to 978; normal play moves it.
- A bash heredoc with CRLF files: normalise to LF, edit, write back (several repo files are CRLF).
- `execute_luau` on a Play that just started: `workspace.Arena` streams in a few seconds late.

## WHAT SHIPPED / OTHER QUEUED
- 9882474fa Bots follow the players' skill: a pilot rating from every fight, bots a little below the room
- 9be3a8143 A bot that changes skill after a fold wears that skill's badge
- a8b676188 Backlog: look at balance again before the beta (bots at level 4 felt easy)
- 9c3655d64 Note: room liveliness approved (kids never still), not built yet
- 78c187cd6 Room life, pass 1: the kids at the desks breathe, shift, fidget, look around and watch their own plane
- (this commit) Handoff, playtest note, lesson, STATE.
- Queued, Alan's go: pass 2; the two Studio-only picture uploads; a trail chest print; the `DailyGift` string id; place save; publish; the live Free chest test; keep or replace the money-counter sound (a member's upload, source unknown).

## KNOWLEDGE UPDATED
- decisions: new bots-at-players-skill and room-liveliness (+ README lines). bots page: "Skill follows the players", code row. desks-and-service: RoomLife and ArmBend rows. economy-and-shop: PilotLevel telemetry. RELEASE-BACKLOG: I4 built, I5 bot lobbies, I6 balance, H8 status. playtests: 2026-12-09 bot skill and room life. lessons: the test copy is shared. STATE beta line. Memory: honest-time-estimates. Checker: OK (367 pages).

## POINTERS
- `src/shared/PilotRating.luau` (+ spec), `config/gameplay.json` `bots.rating`, `src/server/BotService.luau` (`room`, `redeal`, `showMix`), `src/server/RoundRuntime.luau` (`pilotRating`, the stats reward's `rating`), `src/client/RoomLife.luau`, `src/client/ArmBend.luau`.
