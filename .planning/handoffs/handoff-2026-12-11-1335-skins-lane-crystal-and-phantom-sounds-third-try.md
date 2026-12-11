# HANDOFF — 2026-12-11 — Skins lane: Crystal Jet and Phantom shot sounds on the Dev menu again (third and second tries); backlog B12 added

**Labels:** kind=product · lane=skins-lane · branch=main · issues=B12 · areas=src/client/Audio.luau, src/client/DevTools.luau, docs/systems/sound-and-effects.md, docs/plan/RELEASE-BACKLOG.md, docs/plan/BETA-ROADMAP.md, docs/playtests
**Time:** 2026-12-11 13:35 -05:00

★ START HERE: Goal: the Mythical skins and their trails are finished to Alan's eye. Open by asking Alan to fly the Crystal Jet and the Phantom with the Paper Pellet and step their Dev rows (Dev, Sound: "Crystal Jet shot", "Phantom shot"), then give a number each (or "none"). Done when both are picked and written in as the defaults, and those rows plus the two pitch rows are gone.

> Read on demand: AGENTS.md → THIS → the earlier handoff the same day, [handoff-2026-12-11-1254](handoff-2026-12-11-1254-skins-lane-shot-sounds-repicked-hangar-pictures-rebuilt.md) (its DECISIONS, CARRY NOTES and plan still hold); [sound page](../../docs/systems/sound-and-effects.md). Memories: audio-picks-links-and-studio, mute-studio-tests, alan-does-play-checks, plan-before-building-features.

## STATE (verify before acting)
- HEAD `e34a02121` (main) plus this handoff's commit; pushed. Confirm: `git rev-parse --short HEAD`. Other lanes commit to `main`: commit by exact path.
- Tests 932 pass, 0 fail, after this change (Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`).
- Studio: First Fold in Edit (id was `89444281-9943-4274-8072-5a666c1a07f7`; list studios first). The open place has every script of today pushed; **not saved since version 1701**. `DevMute` cleared.
- Cost of this part: no agents; three short muted Play runs; a few Creator Store searches.

## NEXT ACTION + PLAN
1. **His picks on the two Dev rows** (links for him are in the closing message of this session and on the sound page's sources in `Audio.luau`):
   - Crystal Jet (a ting with a break played under it): 1 ringing tink + ice crack, 2 clink + glass break, 3 cup ting + glass debris.
   - Phantom: 1 the breath played higher with a slower start, 2 musical saw, 3 the saw over the higher breath.
   Write the picks into `shard` and `wisp` (keep `also` for a mix; `Audio.shot` already plays it), delete the others and the rows. If none of the Phantom's work, the continuous held-fire tone needs a how-it-works note for his OK first.
2. Then the earlier plan: his look at the two hangar trail pictures, his two pitch numbers, the three sounds in a real match, the Crane flight, Rocket Smoke, the full-room check.
3. **HOLDS (his explicit go, each):** a place save, any upload, any new Robux product, publishing, each design.

## DECISIONS & WHY
- **Crystal = two recordings at once** (`also` in a sound's definition, same weight and pitch as the ting): he asked for "the combination of that glass tinging and ice shattering or glass shattering"; no single licensed recording is both. The break sits at about half the ting's loudness so the ting leads.
- **Phantom: higher, not just quieter.** "Too deep" and "jarring on the first shot" both come from the bass; playing it 1.35 times faster lifts it out of the bass, and a 0.12 s fade-in softens the first shot. The musical saw is the classic ghost-film sound and has no bass at all.
- **B12 (backlog):** after a Hangar change mid-match, show the plane itself going through the change so you can see when LAUNCH will work; today only a small line above the button says so. Not built; on the roadmap's what's-next list as item 11.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; licensed sounds only (Pro Sound Effects, APM, Roblox built-ins); mute my Play runs; no Play runs while he is at the PC unless he OKs.

## CARRY NOTES / GOTCHAS
- `push_edit.py` needs Edit mode: stop Play first.
- A mix uses two of the 24 sound players a shot: at the pellet's 10 a second that is about 6 busy at once, fine.
- Not heard by anyone yet: the six new candidates. Measured by numbers only (right recording, start point, fade, loudness against the pellet).

## WHAT SHIPPED / OTHER QUEUED
- `5d05832ff` Handoff: skins lane, three shot sounds re-picked, hangar pictures rebuilt (the earlier handoff today)
- `e34a02121` Crystal Jet and Phantom shot sounds: three new candidates each on the Dev menu; backlog B12
- Queued: B12 (needs a how-it-works note and his OK before building).

## KNOWLEDGE UPDATED
- `docs/systems/sound-and-effects.md`: the two open sounds and their candidates, `also`.
- `docs/playtests/2026-12-11-mythical-shot-sounds-and-trail-pictures.md`: "Later the same day" section.
- `docs/plan/RELEASE-BACKLOG.md` B12; `docs/plan/BETA-ROADMAP.md` item 11.
- Checker: `python tools/check_docs.py` OK (383 pages).

## POINTERS
- `Audio.shot` (plays `also`) and the `shard1`-`shard3`, `wisp1`-`wisp3` lines in `src/client/Audio.luau`; `shotSound` and `deepRow` in `src/client/DevTools.luau`.
