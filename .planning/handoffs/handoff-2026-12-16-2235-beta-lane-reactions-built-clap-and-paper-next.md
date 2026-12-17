# HANDOFF — 2026-12-16 — Reactions are in and checked on phones; clap and paper balls are next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests, tools/art, assets/ui/reactions, docs
**Time:** 2026-12-16 22:35 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: **clap and paper balls** for the nine kids who watch the winners ([plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md), piece 4). Alan said yes to the idea; how it plays, step by step, goes to him first.
Done when he has OK'd the steps and, in a Studio Play at PC and phone size, a watcher can clap and throw paper with bots joining in.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → [the plan](../../docs/plan/PLAYER-INTERACTION-PLAN.md). How reactions work: [modes and scoring](../../docs/systems/modes-and-scoring.md#reactions).
> Memories: plan-before-building-features, effect-beats-before-building, play-runs-to-check-are-authorized, mute-studio-tests, load-first-reuse-art.

## STATE (verify before acting: state drifts between sessions)
- main holds `68e8f3421` (reactions finished) plus this handoff's commit; the commit hook pushes. Confirm: `git log --oneline -5`.
- Tests: 1,024 passed, 0 failed, 67 files, in a Studio Play on that code. How to run: [testing](../../docs/workshop/testing.md).
- **First Fold (place 132768925825316):** Edit, PC size, holds this code through Rojo, **not saved, not published**, DevMute off. Rojo `serve` is running (started by this session) and connected. The hidden PC version is still blocked by Windows.
- The three reaction pictures are uploaded and Roblox says Approved.
- Cost since the last handoff: no money; three Codex picture jobs on his ChatGPT plan (about 38,000 tokens for the one read); one page-reading helper (~32,000 tokens); about ten short muted Plays.

## NEXT ACTION + PLAN
1. **Clap and paper balls** (START HERE).
2. **His, any time:** save First Fold, publish, then restart the servers. After that see once, live: a real room move keeps the mutes; a reaction between two real players; voice with two age-checked accounts.
3. The mouse slipping out of the window: measured, our game never lets go of it. Open question is only whether the real Roblox player slips; it needs his screen.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan: ready-made reactions instead of typed notes and doodles**, after hearing Roblox's rules: typed text may only show in Roblox's own chat from May 2027, and any player drawing keeps the whole game at 16 and over. Little paper planes with faces, not plain faces.
- **Alan: the one who folds may send one too;** it opens when the folded player is back at their hangar.
- **Alan: upload the three pictures, then a mobile check.** Both done.
- **Mine, told him:** one each a fold, 6 s in flight, bots send after 1 fold in 4 and answer half; a muted pilot's reaction goes nowhere and they aren't told (Mute all blocks them too).
- **Mine:** on a phone the kill messages wait while the six are up, and a match tip waits at the desk. There is no other free spot on a small iPhone.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; the design-theory skill before any screen; new screens from papers we already have.

## CARRY NOTES / GOTCHAS
- **To try reactions:** Dev > Marks and bonuses > Bots always react; then Dev > Match > Fold a bot, or Fold cam.
- The folding is worked out by `tools/art/reactions.py` from the sheets; a new reaction is one more sheet plus a run of it and an upload.
- Open: a gamepad can't pick one in flight. The rustle and whoosh (`reactFold`, `reactFly`) are not yet heard by him.
- In the phone view a tap can land about 12 to 59 points left of where the tool aims, on phones with a notch; read the touch's own position back before blaming the button.
- `tools/art/hero.py.old` went into `68e8f3421` by mistake and is untracked again here; the file is not this lane's and was left on disk. Add files by name, never a whole folder.
- **After publishing, restart the servers:** an old server refuses a save with the new bounty or voice fields.

## WHAT SHIPPED / OTHER QUEUED
- `3656ed3e5` Mutes and Mute all come along when a player is moved to another room
- `9f1429d3c` The mouse slip is not our game: the lock never lets go, even at 8 frames a second
- `4f42367cc` Notes and doodles: how it would work, and Roblox's May 2027 rule on typed text
- `766979233` Drawing your own doodle: Roblox's 16 and over rule, and the nearest thing to it
- `5585fbea3` Reactions instead of notes and doodles: how they work, and two looks to pick from
- `187b62577` Reactions: send the other pilot a crayon drawing as a paper airplane after a fold
- `68e8f3421` Reactions: pictures uploaded, checked on three phones and an iPad; also the friends tag on iPads, and two counts that were never kept (pilot card, bounty note)
- Queued: the plan above; the aim hook, page pictures, page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20; backlog B14.

## KNOWLEDGE UPDATED
- modes-and-scoring (Reactions, Voice), menus-and-hud (friends tag on iPads), tutorial, testing (1,024), the player interaction plan, the 2026-12-15 decision note, STATE. Two new lessons: look under a picture's see-through parts; a plane is gone for a moment between a fold and the desk. Checker: docs OK.

## POINTERS
- Code: `Reactions` (client), `RoundRuntime` (`openReactions`, `react`, `botReaction`), `config/gameplay.json` `rounds.reactions`, `FoldCam` (the React strip). Pictures of it: `.planning/reactions/built-*.jpg`.
- For the next step: `WinnersCutscene`, [winners' circle plan](../../docs/plan/WINNERS-CIRCLE-PLAN.md).
