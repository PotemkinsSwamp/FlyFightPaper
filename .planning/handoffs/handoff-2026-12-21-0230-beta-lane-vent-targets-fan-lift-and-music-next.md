# HANDOFF — 2026-12-21 — Beta lane: two hidden targets into the vents, fans there give Lift, then the Steam game's 8-bit music; the ceiling's fishing wire waits for a publish

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=config/gameplay.json, src/client/PaperTargets.luau, src/server/FlightService.luau, src/shared/DuctRules.luau, src/client/Audio.luau, assets/models/classroom-decor.rbxmx
**Time:** 2026-12-21 02:30 -05:00

★ START HERE: **move two of the town's hidden paper targets into the ceiling vents, in spots a pilot doesn't notice at once.** Done when both are seen, shot and paid for in a Studio Play, still ten in all, and Alan has seen where they are. Then the vents' fans give Lift, then the music.

> Read on demand: AGENTS.md → this file → [his words and what is there today](../../docs/decisions/2026-12-21-targets-in-the-vents-fans-give-lift-and-new-music.md) → [escapes](../../docs/systems/escapes.md) (the vents). Memories: plan-before-building-features, audio-picks-links-and-studio, dev-button-not-workspace-switch, stand-in-pictures-need-upload, mute-studio-tests.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (code: `2b365b181`), pushed by the hook; the Steam lane commits here too. `git log --oneline -5`.
- Tests 1,104 passed, 0 failed (02:12, in Play); only art files, tools and notes changed since. Re-run: Play, then on the Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` through `tools/studio_cli.py`.
- **Live: 2370 (Alan's publish, 02:03).** Not live: crash words (`c301264d7`), the ceiling's strings and fishing wire (`2b365b181`). `python tools/place_versions.py`.
- Studio: First Fold open in Edit, my test settings cleared. The window `ThreeMaps-FlightTest` is Codex's.
- Cost since the 02:16 checkpoint: no helpers, about 15 minutes. Own context about 65%.

## NEXT ACTION + PLAN
1. **Targets:** all ten are in the town today, none in the vents; "two of them in the vents" = two rows of `world.paper_targets` move up. The ducts run from about 628 to 768 high. A target must be reachable and shootable from flight, not in a fan's way.
2. **Vent fans give Lift:** the room's upward fans give 15 s of Lift a second (`flight.fan_lift_per_second`); same rule in the vents' moving air is the natural start. The blades still cut. Tell him the number you used.
3. **Music:** the Steam game's eight stand-ins are `D:/FlyFightSteam/sounds/<our playlist's id>.ogg`, all CC0. He already likes them there. Upload them (**his go**), swap the playlist in `Audio.luau`, check loudness against the guns, keep the winners' and menu music in mind (`SOURCES.md` lists those too).
4. The old Mac's matches before and after on 2370 or newer (`python tools/read_matches.py`; pilot `3ede70ff`, only matches with `FLYING` time; before: 53 to 58, slowest second 28 to 46).
- Later, not now: an achievement for finding all ten in one match.
- **Holds, his explicit go each:** uploads, publish, place saves by hand, account settings or page changes, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session, since 02:16)
- **Strings are thin white fishing wire** (Alan: "hardly noticeable"): 0.55 thick, nearly solid; 0.3 and see-through vanished in Play and things looked loose again. Planes fly through all of them: a wire you can't see must not kill.
- The rest of tonight's decisions: [the 02:16 checkpoint](handoff-2026-12-21-0216-beta-lane-frame-drops-and-mouse-fixed-publish-next.md).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plain words, bad news first; commit by exact path and push each; mute Studio tests; look at the picture before he does.

## CARRY NOTES / GOTCHAS
- A frame time means nothing while other sessions' jobs run: look at the processor first.
- Thin parts in Fabric draw black; use SmoothPlastic.
- Asked twice, not answered: adding processor and graphics time to the match record. Bring it up only if the Mac still dips.
- STATE.md is far over its 60 lines; a rewrite is its own job.
- Older items: the 02:16 checkpoint's list.

## WHAT SHIPPED / OTHER QUEUED
- `1c5b1811c` The 02:16 checkpoint
- `2b365b181` The ceiling's strings are fishing wire; loose hooks gone
- Before it tonight: `c782f6c5e`, `7869f69fc`, `274be4558`, `acdf654c5`, `a21badd07`, `1364b32b0`, `c301264d7` (one line each in the checkpoint).
- Queued: the plan above; the [roadmap](../../docs/plan/BETA-ROADMAP.md).

## KNOWLEDGE UPDATED
- New decision note (vent targets, fan Lift, music) and its line in the index; the tester's playtest note (fishing wire); lesson on Fabric; STATE. Checker: OK.

## POINTERS
- Targets: `src/client/PaperTargets.luau`, `CombatRules.paperTargetPose`, `CombatService`. Vents: `tools/ducts.py`, `src/shared/DuctRules.luau`, `src/client/FanWind.luau`. Music: `src/client/Audio.luau` (playlist near line 407), `D:/FlyFightSteam/sounds/SOURCES.md` (207 to 248).
