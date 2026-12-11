# HANDOFF — 2026-12-11 — Skins lane: every Mythical shot sound picked (Crystal Jet and Phantom last); hangar pictures and pitch numbers wait for Alan

**Labels:** kind=product · lane=skins-lane · branch=main · issues=B12 · areas=src/client/Audio.luau, src/client/DevTools.luau, docs/systems/sound-and-effects.md, docs/decisions, docs/playtests
**Time:** 2026-12-11 14:05 -05:00

★ START HERE: Goal: the Mythical skins and their trails are finished to Alan's eye. Open by asking Alan for his look at the two rebuilt hangar trail pictures (Hangar, Customize, Trails: Shard Dust and Spirit Wake) and his two pitch numbers (Dev, Sound: "Medium guns pitch", "Heavy guns pitch"; now 0.85 and 0.7). Done when he says each picture is right or names the change, and the pitch numbers are written into `Audio.deep` and their two rows removed.

> Read on demand: AGENTS.md → THIS → [handoff-2026-12-11-1254](handoff-2026-12-11-1254-skins-lane-shot-sounds-repicked-hangar-pictures-rebuilt.md) for the hangar-picture decisions, numbers and carry notes (all still hold); [sound page](../../docs/systems/sound-and-effects.md). Memories: alan-does-play-checks, mute-studio-tests, audio-picks-links-and-studio, visual-qa-before-showing.

## STATE (verify before acting)
- HEAD `ca0d9f089` (main) plus this handoff's commit; pushed. Confirm: `git rev-parse --short HEAD`. Other lanes commit to `main`: commit by exact path.
- Tests 932 pass, 0 fail, after the picks (Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`).
- Studio: First Fold in Edit (id was `89444281-9943-4274-8072-5a666c1a07f7`; list studios first). The open place holds every script of today; **not saved since version 1701**. `DevMute` cleared.
- Cost of this part: no agents; four short muted Play runs.

## NEXT ACTION + PLAN
1. His look at the two hangar pictures; his two pitch numbers, and whether the Dragon stays out of the lower pitch.
2. His ear on all six Mythical shot sounds in a real match (none of today's picks heard in flight yet).
3. Then: the Crane flight; Rocket Smoke; the Phantom's cloth and Rocket Smoke in a full room (launch failed 2026-12-10, cause not found).
4. Backlog B12 (show the plane changing after a Hangar change mid-match so LAUNCH reads as ready): how-it-works note for his OK before any code.
5. **HOLDS (his explicit go, each):** a place save (the open place is ahead of 1701), any upload, any new Robux product, publishing, each design.

## DECISIONS & WHY
- **Final picks ("Crystal 2, Phantom 1"):** the Crystal Jet plays a glass clink with a glass break under it at about half (`shard` + `shardbreak` through `also`); the Phantom plays the passing breath 1.35 times faster with a 0.12 s fade-in (no bass, no jarring first shot). Heard by him as full held Paper Pellet bursts.
- **The held-burst Dev buttons and `Audio.hold` were removed after the pick** (no other use). They are in commit `73fb9459a`; bring them back from git for the next sound pick rather than rewriting.
- Earlier decisions today (lower pitch on heavier guns for all six; hangar pictures drawn bigger than flight) are in the 1254 handoff.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; licensed sounds only; mute my Play runs; no Play runs while he is at the PC unless he OKs.

## CARRY NOTES / GOTCHAS
- `push_edit.py` needs Edit mode: stop Play first.
- Scanning `game:GetDescendants()` in a loop times out the Studio tool: scan `SoundService` only (the sound pool lives there).

## WHAT SHIPPED / OTHER QUEUED
- `89c2e8eb6` Handoff: Crystal Jet and Phantom candidates; backlog B12
- `73fb9459a` Dev menu: hear each candidate as a full held Paper Pellet burst
- `ca0d9f089` Crystal Jet and Phantom shot sounds: Alan's picks; candidates and Dev buttons removed
- Queued: B12 (note first); the continuous held-fire tone idea is no longer needed.

## KNOWLEDGE UPDATED
- `docs/systems/sound-and-effects.md`, `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, `docs/playtests/2026-12-11-mythical-shot-sounds-and-trail-pictures.md`: the final picks. Checker OK (383 pages).

## POINTERS
- `Audio.shot` and `ownShot` in `src/client/Audio.luau`; `deepRow` in `src/client/DevTools.luau`; comparison sheets in `.planning/skins/trails/hangar-pictures/`.
