# HANDOFF — 2026-12-17 — The repair and refuel animations are written but not working; everything else Alan asked for is in

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, src/shared, config, tests, docs, state
**Time:** 2026-12-17 01:48 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: make the repair and refuel animations in `src/client/DeskCare.luau` work, with the beats Alan approved, and show him a video. Done when a repair and a refuel at the desk play as the beats say on a PC and a phone, the tests pass, and he has said yes to the video.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file; the beats: [roadmap 1b, item 23](../../docs/plan/BETA-ROADMAP.md). The model to copy from: `src/client/RefoldShow.luau`.
> Memories: context-hook-means-hand-off, mute-studio-tests, send-videos-not-gifs, small-details-real-pieces-clean-paint, no-flat-paper-edges.

## STATE (verify before acting: state drifts between sessions)
- main at this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -5`.
- Tests: 1,029 passed, 0 failed, in a muted Play on `3c73480f7`; since then only `DeskCare.luau` was added and nothing starts it. How: [testing](../../docs/workshop/testing.md).
- **First Fold (place 132768925825316):** Edit, PC size, DevMute off, **not saved by me**. Holds all of it through Rojo, with DeskCare there and not hooked in. Rojo is stopped; start it before changing code.
- **Published:** he published on 2026-12-17 (he tried the aim guide on his phone). He has not said whether that build has the testers' code. Surely not in it: the backpack button, Mute all, the beads.
- **Live settings:** key `testers`, version 1: RBXHitman17 (he confirmed the person). Game still private.
- Cost since the last handoff: no money, no Codex, one small web-reading helper (about 41,000 tokens), about ten short muted Plays; this chat reached 803,000 tokens.

## NEXT ACTION + PLAN
1. **DeskCare.** Where it stands: hooked in for one Play, a "repair" then a "refill" sent through `FlightAction` at the desk; a second after the repair there were **no strips on the plane**. Not looked into: whether the server took the words "repair" and "refill" from `FlightAction`, whether it errors (it warns "DeskCare: ..." in the output), or the film of that Play. To hook it in: one line in `Bootstrap.client.luau` after RefoldShow's, `require(script.Parent.DeskCare).start(function() return plane end, require(script.Parent.Audio).play)`. Then take "not hooked in" off its row on [desks](../../docs/systems/desks-and-service.md).
   Also to judge by eye: the tape picture (`ingame.tapeLabel`, never seen in 3D), the strips lying on the wings, the wind's look; sounds are stand-ins we already have (`foldFlap`, `testFlightWhoosh`).
2. **His:** save, publish, restart the servers; Collaborate > Play for RBXHitman17; a match together (voice, reactions, paper, mutes through a room move, the tester still level 50 after Play); Dev > Rewards > Backpack to unzip on his phone.
3. **At the very end:** frame rate with 12 planes, his word ("once we're done with a lot of our to-do stuff"); needs Studio in front, ask first.
4. **His:** Roblox's rating questionnaire ([answers](../../docs/plan/CONTENT-RATING-ANSWERS.md)), then making the game public; Street Race goes up as the page's video after that.

**Holds, his explicit go each:** uploads, place saves, publish, every change to the live testers' list, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan: "yeah build both with those beats"** (repair 3 s: tape left wing, right wing, body, the plane dips at each, a shake, the tape stays until LAUNCH; refuel 2 s: crayon wind from under the wings, the plane floats up, wobbles, settles, nothing stays).
- **Alan: the aim guide "is good now. It works."** Don't touch it; the hook that stays on one plane is dropped.
- **Alan: the page pictures are done.** Don't list them as open again.
- **Alan: test accounts for people he names,** with the emotes and the Secret skin, "airtight" ([how, and how it was tried](../../docs/decisions/2026-12-15-live-test-account.md)). Look the number up, have him confirm the person, then publish the list.
- **Mine:** Mute all in the winners' scene for everybody who hears voices, not only phones: Tab doesn't open over that scene either.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; the design-theory skill before any screen.

## CARRY NOTES / GOTCHAS
- On the simulated iPhone a tap needs 59 added to x, nothing to y, and "You have a chest waiting!" must be closed first or it takes every tap.
- In Studio everybody has Dev rights: to act as an ordinary player, clear `Dev` on the server in the first seconds of Play.
- Not tried live: the test account staying on through a real room move; a room move while the loading screen is up; a new player's first lesson since the loading screen change.

## WHAT SHIPPED / OTHER QUEUED
- `ffbcd2dde` Test accounts for named testers: how it could work · `d4032b855` built · `d3832603d` the first tester is on the live list
- `325d4774e` Alan: the aim guide is good now
- `3c73480f7` Mute all in the winners' scene, standings beside the report card, the Dev menu's backpack, no boxes round the abacus beads
- This handoff's commit: `DeskCare.luau`, unfinished and not started by anything.
- Queued after the beta: Update 1 and 2 on the [roadmap](../../docs/plan/BETA-ROADMAP.md).

## KNOWLEDGE UPDATED
- live-test-account decision, aim guide decision, saving, modes-and-scoring, desks, testing, roadmap (19 done, 20 at the end, 22 done, 23 open), STATE. Checker: docs OK.

## POINTERS
- Code: `DeskCare`, `RefoldShow`, `LaunchThrow` (`planeCopy`, `show`), `DeskService:perform`, `FanWind` (the swirl), `Testers`, `ProfileRuntime:testAccount`.
