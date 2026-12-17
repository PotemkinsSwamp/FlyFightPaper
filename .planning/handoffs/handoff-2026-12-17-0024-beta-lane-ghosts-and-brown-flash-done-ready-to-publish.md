# HANDOFF (checkpoint) — 2026-12-17 — Ghosts and the brown flash are gone; First Fold is ready for Alan to save and publish

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, tools, docs, state
**Time:** 2026-12-17 00:24 -05:00

★ START HERE: Goal: the beta game live without ghosts or flashes. Opening action: ask Alan whether he has saved First Fold, published and restarted the servers, and what he saw. Done when the published game is this code and his live checks below have an answer each.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file. The how: [lessons](../../docs/workshop/lessons.md), "Ghost pictures on the screen" and the two entries under it.
> Memories: context-hook-means-hand-off, mute-studio-tests, playtest-notes-before-handoff.

## STATE (verify before acting: state drifts between sessions)
- main at `317ffc881` plus this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -4`.
- Tests: 1,026 passed, 0 failed, 67 suites, in a muted Play on this exact code. How: [testing](../../docs/workshop/testing.md).
- **First Fold (place 132768925825316):** Edit, PC size, its scripts match the repo exactly (counted and fingerprinted, all five folders), **not saved**. DevMute off, no test objects left. Rojo is stopped; start it before changing code.
- **The published game is still the reactions version:** ghosts, outlines and the brown flash are in it until he publishes.
- Crowd picture 127839112872931: approved by Roblox.
- Cost this session: no money, no Codex, no helper agents, six short muted Plays; context about 400,000 tokens at the hook.

## NEXT ACTION + PLAN
1. **His:** save First Fold, publish, restart the servers.
2. Then live, his: a reaction and a paper ball between two real players; a mute through a real room move; voice with two age-checked accounts; on a real phone, are the pictures sharp at once, and is the loading screen's start and end clean (it was changed today, seen only in Studio on a PC).
3. Then the queue below.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan: "fix the brown flash"**, before publishing. The loading screen now stays until the main menu's board has drawn, 5 s at most, half a second when no menu shows (`Loading.run`). It must not go the moment loading ends: the menu starts after that and waits for its pictures out of sight.
- **Mine:** the loading screen itself skips that wait when its own art is in (`Ready` in `PaperUI.screen`); it had the same 0.2 s of brown at its start.
- **Mine:** edge lines of a faded building are dropped in `TownLines`, not in the winners' scene, so any scene that hides a building is covered.
- The flash was there before the ghost fix: 0.21 s with the old 0.99, 0.23 s with 0.9999. The ghost number stays 0.9999.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; the design-theory skill before any screen.

## CARRY NOTES / GOTCHAS
- Told to him 2026-12-17, no answer yet, not urgent: on a phone nobody can mute during the winners' scene and the report card (about 27 s); "Tap for standings" comes back with the vote. On a PC, Tab works from the report card on.
- Not tried after the loading change: a room move while the loading screen is up, and a brand-new player's first lesson. Both have their own time limit in the code.
- Roblox's output warns that the report card's "Double this match!" paper has a stretch area outside its picture. It looks right on screen; not looked into.
- The sounds of reactions, claps and paper balls are not yet heard by him.

## WHAT SHIPPED / OTHER QUEUED
- `2b8e598b5` Two more ghosts gone (chest opening, outlines in the winners' scene); a chest's papers come in with their words
- `317ffc881` No more plain brown flash
- Queued: the aim hook, page pictures, page videos, [roadmap 1b](../../docs/plan/BETA-ROADMAP.md) 19 and 20; backlog B14.

## KNOWLEDGE UPDATED
- lessons (how to find ghosts, pictures only downloaded, the brown flash), performance (TownLines), testing (count), STATE. `tools/check_docs.py` now also reads `.995` without its 0. Checker: docs OK.

## POINTERS
- Code: `src/client/Loading.luau` (`run`, `show`), `PaperUI.screen`, `TownLines`, `ChestOpening`, `ChestArtwork`, `src/first/Unseen.luau`.
