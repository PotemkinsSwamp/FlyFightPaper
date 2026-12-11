# HANDOFF — 2026-12-11 — Skins lane: three shot sounds re-picked, heavier guns play lower, hangar pictures for Shard Dust and Spirit Wake rebuilt (waiting on Alan's look)

**Labels:** kind=product+ui · lane=skins-lane · branch=main · issues=none · areas=src/client/Audio.luau, src/client/MythicalTrailEffects.luau, src/client/HangarTrailPreview.luau, src/client/DevTools.luau, docs/systems, docs/playtests, .planning/skins/trails
**Time:** 2026-12-11 12:54 -05:00

★ START HERE: Goal: the Mythical skins and their trails are finished to Alan's eye. Open by asking Alan for his look at the two rebuilt hangar trail pictures (Hangar, Customize, Trails: Shard Dust and Spirit Wake; comparison sheets in `.planning/skins/trails/hangar-pictures/`) and for his two pitch numbers. Done when he says each picture is right or names what to change, and the two Dev pitch rows are removed.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS; then only the page the step touches: [sound page](../../docs/systems/sound-and-effects.md), [planes and hangar](../../docs/systems/planes-and-hangar.md) (`HangarTrailPreview.luau` row), [his notes](../../docs/playtests/2026-12-11-mythical-shot-sounds-and-trail-pictures.md). Memories: studio-silent-lost-output, mute-studio-tests, alan-does-play-checks, visual-qa-before-showing, audio-picks-links-and-studio, trail-live-workshop.

## STATE (verify before acting — state drifts between sessions)
- HEAD `50bb16c02` (main) plus this handoff's commit; pushed after every commit by the hook. Confirm: `git rev-parse --short HEAD`. Other lanes commit to `main` in the same folder: commit by exact path.
- Tests: 932 pass, 0 fail (64 suites), run in Play on the Server after the first hangar-picture pass; not re-run after the second pass (client drawing only). Re-run in Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: First Fold place open in **Edit**, id was `89444281-9943-4274-8072-5a666c1a07f7` (it changes on every Studio restart: list studios first). The open place holds this session's four scripts (`Audio`, `DevTools`, `MythicalTrailEffects`, `HangarTrailPreview`) pushed with `push_edit.py`; **not saved to Roblox since version 1701** (1701 has only last night's five sounds). `DevMute` cleared. Rojo not running.
- Cost this session: two Sonnet subagents (sound search about 190,000 tokens; picture reviewer about 118,000 tokens for two sheets, far more than it was worth: next time one small sheet or a cheaper model); about ten Play starts, each a few minutes with the mouse grabbed; primary context about 45% at handoff.

## NEXT ACTION + PLAN
1. **Alan's look at the two hangar pictures** and his answers to the open points below. Check: his words. If a picture needs tuning, do it live (`hot_hangar.py`, numbers in DECISIONS) and show it beside the flight picture again.
2. **Pitch on heavier guns:** his two numbers from Dev, Sound ("Medium guns pitch", "Heavy guns pitch"; now 0.85 and 0.7) or "keep them"; write them into `Audio.deep`, remove the two rows and `deepRow` from `DevTools.luau`. Ask whether the Dragon should stay out of it (he said the Dragon "sounded fine" before the pitch change).
3. **His ear on the three new sounds in a real match** (picked from the Dev rows on a fast gun; not heard since they were written in as the defaults).
4. Still open from before, in order: the Crane flight; Rocket Smoke; the Phantom's cloth and Rocket Smoke in a full room (my plane would not launch from the desk on 2026-12-10, cause not found; `room.lua`).
5. **HOLDS (Alan's explicit go, each):** a place save (the open place is ahead of version 1701), any upload, any new Robux product, publishing, each design.

Stop rule for the pictures: one look by Alan decides. No further reviewer pass unless he asks for a change that alters the whole picture.

## DECISIONS & WHY (this session)
- **Red plane through the Phantom:** Alan: "No, it's clean". Closed, nothing changed, cause never reproduced.
- **Shot sounds re-picked ("2, 1, 2"):** Crane = soft swish, Crystal Jet = big ice crack, Phantom = APM "Passing Breath". His test for any shot sound is a fast gun (the Paper Pellet fires 10 a second). The swish and the breath fade in and out (`soft` in a sound's definition) so fast shots run together; without it a slice starts and stops hard and stacks into a hiss.
- **Lower pitch on heavier guns applies to all six Mythicals**, not only the Pixel Invader and UFO he named: one rule so weight reads the same on every skin. He asked "all or just the Pixel Invader"; this is Claude's pick, his to reverse. Lower pitch also plays the slice longer (`Audio.play`'s `speed`).
- **Phantom sound weak spot:** the licensed library has no ghost voice; all three candidates were moving air. If the breath fails in a match, the next idea is one continuous tone while fire is held: a new mechanic, so a how-it-works note for his OK first.
- **Hangar pictures:** the hangar window cannot draw billboards, particles, glow or lights, and squeezed these two wakes to a fifth of their length. Now: run of 1.8 plane lengths (the plane is about a quarter smaller on the page: accepted for the trail's sake), and a hangar-only drawing. Deliberately **bigger than flight** so they read at page size: souls 2.4 times as big and almost solid (`SOUL_SHOW`, `SOUL_SOLID`), glitter 4.5 times (`GLINT`), mist 4.5 times as opaque and 1.6 times as wide (`BODY`, `WIDE`), chips 2.6 times and lit (`CHIP`). If Alan finds the souls cartoonish, `SOUL_SHOW` is the one number.
- **Flight drawing untouched by construction** (every change sits behind `preview`); checked once in Play with stand-in shapes after the first pass (Shard Dust 983 billboards and 120 chips, Spirit Wake 38 parts, no errors), not after the second.
- **"The game has no sound" was Studio, not the game:** Studio had no Windows sound output open; restarting Studio fixed it (memory `studio-silent-lost-output`).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; memories: mute-studio-tests, studio-play-grabs-mouse, alan-does-play-checks, audio-picks-links-and-studio (licensed sounds only), plan-before-building-features, fix-the-annoyance-only, visual-qa-before-showing, look-before-explaining, work-from-first-fold-place.

## CARRY NOTES / GOTCHAS
- Not seen: the two pictures on the skins' own planes (Crystal Jet, Phantom), in a chest opening (`ChestOpening.luau` frames by the preview's length), on the Fold Cam, or at phone size; Shard Dust's hangar picture now moves about 390 small parts 30 times a second (not measured on a phone).
- Not proven in flight: the Crane, Dragon, Pixel Invader and Crystal Jet shot sounds playing (only the Phantom's was, 2026-12-10); the lower pitch on a real medium or heavy gun (checked through `Audio.play` only).
- Driving menus by script: clicks land only with `instance_path` plus mouse down, wait, up; the first Hangar click after closing the Gift Calendar is lost, click again; trail cards need the `Looks` scroller's `CanvasPosition` set first.
- `get_console_output` floods with sound-type warnings: avoid it.
- Untracked files from other lanes (`tools/art/hero.py.old`, many under `.planning/`) are not this lane's.

## WHAT SHIPPED / OTHER QUEUED
- `73dfc1fce` Mythical shot sounds: three licensed candidates each on the Dev menu
- `76c8332d6` Every Mythical has its own shot sound: Alan's five picks, the UFO's way
- `431b1513c` Mythical shots play lower on heavier guns; three new candidates each for the Crane, Crystal Jet and Phantom
- `16af9d41d` Crane, Crystal Jet and Phantom shot sounds: Alan's second picks; candidates and rows removed
- `6f3a1b195` Hangar pictures for Shard Dust and Spirit Wake rebuilt (first pass)
- `3c5911f02` Hangar pictures, second pass
- `50bb16c02` Trail workshop: `hot_hangar.py`
- Place saved once: version 1701 (Alan's "Yes, save it", last night's five sounds only).
- Queued, not started: the continuous-tone idea for fast guns (needs his OK); phone-size check of the hangar pictures.

## KNOWLEDGE UPDATED
- `docs/systems/sound-and-effects.md`: all six Mythical sounds, the re-picks, `soft`, `Audio.deep`.
- `docs/systems/planes-and-hangar.md`: `HangarTrailPreview.luau` row (longer run, hangar-only drawing, what is not yet seen).
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: both rounds of sound picks with links.
- `docs/playtests/2026-12-11-mythical-shot-sounds-and-trail-pictures.md` (new, in the README).
- `docs/workshop/lessons.md`: the hangar window draws less than a flight.
- `.planning/skins/trails/mythical-review/live/README.md`: `hot_hangar.py`.
- Checker: `python tools/check_docs.py` OK (383 pages).

## POINTERS
- Pictures: `.planning/skins/trails/hangar-pictures/shard-compare.jpg`, `spirit-compare.jpg` (before, now, in flight).
- Tools: `.planning/skins/trails/mythical-review/live/` (`push_edit.py`, `hot_hangar.py`, `hot.py`, `room.lua`, `solo.lua`, `route.lua`).
- Code: `Audio.shot` and `Audio.play` in `src/client/Audio.luau`; `crystal` (`auraCards`) and `spirit` (`halo`, souls) in `src/client/MythicalTrailEffects.luau`; `Preview.new` in `src/client/HangarTrailPreview.luau`.
