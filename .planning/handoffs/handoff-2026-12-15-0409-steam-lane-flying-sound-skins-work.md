# HANDOFF — 2026-12-15 — Steam: you can fly a match in Unity with sound, skins and trails; the people and the other screens are next

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=docs/plan, docs/workshop, D:/FlyFightSteam
**Time:** 2026-12-15 04:09 -05:00

★ START HERE: an exact copy of the game in Unity, minus the Roblox-only things (Alan: "keep working. Don't stop"). Next: the student (avatar, sitting, emotes, launch throw, winners' scene); done when a whole match plays to the end and every scene shows people, not "Appearance unavailable".

> Read on demand: `D:\FlyFightSteam\README.md` (every command), [STEAM-PLAN "Where the port stands"](../../docs/plan/STEAM-PLAN.md#where-the-port-stands). Memories: one-studio-per-cloud-place, studio-play-is-shared, work-from-first-fold-place.

## STATE (verify before acting)
- FlyFightPaper `main`: this handoff's commit. FlyFightSteam (own git, this PC only) `c6a10e3`. Confirm: `git log --oneline -3` in each.
- Rule tests in the built game: 957 pass, 0 fail. Re-run: `python tools/run_tests.py` (14 s).
- Pictures of a flight: `sh build/fly.sh` → `build/f.jpg`; looks: `python build/pick.py Skin dragon mech` → `build/g.jpg` (throwaway scripts, not in git).
- Work per frame in a test run: 13 to 19 ms with 12 planes; drawing comes on top. Too slow for a steady 60; not looked at yet. Memory 3.6 GB.
- Studio: mine are SteamExport (PID 31892) and SteamLook (42068), both unsaved scratch windows. 50104 is First Fold with someone playing: leave it. Others' windows: leave.
- Cost: no helpers, no Codex. One long Opus session, compacted three times.

## NEXT ACTION + PLAN
1. People: our own student figure, sitting, the launch throw, emotes, the winners' scene; then a whole match to its end.
2. Every screen looked at next to the Roblox one (hangar, shop, missions, gift, settings, results, vote).
3. A real window with real mouse, keys and controller (only scripted input so far).
4. Take the live place again when First Fold is in Edit (`tools/take_place.py`): fourteen "FFP" materials and some town parts are missing.
5. Speed and memory. 6. The loading screen. 7. Own models for the grey boxes; then the realistic outside, a picture to Alan first.
- **Holds (his go):** money, accounts, the Roblox place or its saves, publishing, GitHub for the Steam folder, anything about Windows' protections.

## DECISIONS & WHY
- Every Roblox-library sound and song is a stand-in made by `tools/make_sounds.py`: that library is licensed for Roblox only. Real ones are still to be picked by Alan's ear.
- The old stand-in and its test program are deleted; tests run in the real build because Windows' Smart App Control blocks our unsigned tester. Don't go around that block.
- Test runs count time by frames, not by the clock, so a busy PC gives the same result.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; only read the Roblox project; commit by exact path; plain words for Alan; no purchases, accounts or publishing.

## CARRY NOTES / GOTCHAS
- `flyfight.exe` (screenless runner: `run.sh`, `play.sh`, `tests/layout.sh`, the model baker) may be blocked by Windows. The baker has to move into Unity before new models can be packed.
- A mesh's `subMeshCount = 0` must come before its index buffer is set, or it ends up empty.
- "host.commit: NullReference" once at the very end of a run is harmless.
- My plane flies into the town when a test steers it: that is the test, not a fault.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `d1548b1` screens, `0ae88d5` light, `50e738d` flying, `1fbed34` HUD, `90ab2ac` puffs and trails, `a03d205` sound, `89c2eda` signs and outlines, `fbba426` rule tests on the engine, `c6a10e3` bent shapes.
- Queued: PreloadAsync waiting for pictures; screen details against Studio (outlines under scaling, gradients).

## KNOWLEDGE UPDATED
- STEAM-PLAN (where the port stands), STEAM-CHANGE-ONCE, testing (the quick check's new command), lessons (Windows block, typeof). Checker: OK.

## POINTERS
- `.planning/steam-flying-first.jpg`, `.planning/steam-menu-first.jpg`, `.planning/steam-light-side-by-side.jpg`.
