# HANDOFF — 2026-11-30 — Frame rate 60 everywhere, phone loading fast in first-impression order; skins load-ahead is next

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client/Loading.luau, src/server/FlightService.luau, src/first/MenuArt.luau, tools/ui_sheets.py, docs/plan/LOAD-PLAN.md, docs/systems/performance.md, docs/decisions, docs/playtests, state/STATE.md
**Time:** 2026-11-30 17:01 -05:00

★ START HERE: Goal: a skin in the hangar shows at once instead of after ~30 s (Alan: origami crane, then dragon took ~30 s). First check whether every skin's texture packs ("bundles": one per skin colour map + plane-part bump pairing, ~1,770 for 157 source files) exist ahead of time, and make any missing ones without changing any look. Then build the slow background trickle Alan asked for. Done when Alan clicks crane then dragon in the hangar on his phone and each shows within a few seconds, with no frame-rate change he can feel in a match.

> Read on demand: AGENTS.md → this file; then [decision](../../docs/decisions/2026-11-30-skins-load-ahead.md), `src/client/Loading.luau` (skins excluded at join: `collect` skips `Assets.SkinLooks`), `src/client/PlaneLooks.luau` / `Hangar.luau` (preview preload), lessons.md "New models need texture packs" + "New maps on many pieces at once" + "Load lists come from what each screen draws". Memories: alan-does-play-checks, studio-play-is-shared, studio-play-grabs-mouse, mute-studio-tests.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main`, pushed via the hook (`github: pushed`). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 810 passed, 0 failed, 54 suites (2026-11-30, in Alan's Play, before the loading changes; none touch rules code). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: Edit, Rojo live-sync working again (scripts in Studio matched the repo byte for byte). Alan published the loading changes up to v1235; the last fix (31a6ffa1d, Play's stats/bars pieces first) he published and reported "loads really fast now, everything's good".
- Phone load log: read in Edit with `DataStoreService:GetDataStore("LoadTimes"):GetAsync("recent")` (LoadLog).
- Cost this session: no subagents, no Codex, nothing paid; ~2.5 h wall clock; primary context ~50% at handoff.

## NEXT ACTION + PLAN
1. **Bundles (texture packs) made ahead.** Find out whether the 1,771 `SkinLooks` SurfaceAppearances carry ready packs in the saved place (the town's packs were harvested with `tools/town_toys.py packs`; the skins' never checked). Missing ones: re-make slowly (lessons: 10 every 25 s, or Roblox throttles with 429). Proof: a cold click on the dragon in Studio Play fetches no new pack, and Alan's phone shows it fast.
2. **Slow trickle** (Alan's rule): after a join's load is done, skins download in the background one at a time, the big whole-shape skins first (dragon, crane, other Legendaries/Mythicals), then the hangar's order; it keeps going in matches, slow enough that frame rate is untouched. Check: Alan's live frame rate stays 60 in a match while it runs (read-only recorder, see lessons "Live reading while Alan plays").
3. Then **friends** (release picks: invite button, friend bonus, group with join reward): how-it-works note for Alan's OK before code.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves (pack harvest needs Ctrl+S / Save to File); publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control.

## DECISIONS & WHY (this session)
- Loading order = first impression (Alan): main menu fully sharp when the loading screen goes; what the next likely tap shows (Play's desk + flying display, then Training) ~2 s later; then hangar/settings/unlock/range; shop, emote shop, playtime map load when opened. Why: a blurry first screen is a bad first impression; extra seconds on rarely-opened screens are fine.
- Training board pieces drawn as ordinary pictures (3D-drawn title stayed soft forever on the phone). Main menu stays 3D-drawn: Alan declined ordinary pictures there (estimated +2-4 s).
- Smaller Play picture sheets: not needed (Alan: "optimization is done").
- Skins: bundles first, then trickle without pausing in matches; one shared bump sheet (fewer bundles): not now. [decision](../../docs/decisions/2026-11-30-skins-load-ahead.md)
- Frame rate: 60 in hangar, town and 12-plane match; the single 0.35 s freeze in 2 min is left alone unless Alan feels it again.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories: plan-before-building-features, alan-does-play-checks, no-quality-cuts-for-fps, texture-packs-after-new-models, look-at-textures-before-upload.

## CARRY NOTES / GOTCHAS
- Alan will not reinstall the app for cold tests; his phone joins are warm. Compare `LoadLog` step times; for a cold timing use `tools/cold_cache.py` on the PC (needs Studio closed: his go).
- Alan prefers no Studio checks for loading questions; he did say "check first" once before a publish (a 1-minute muted Play by me): ask each time.
- `Asset type does not match requested type` and `Asset is not approved for the requester` spam in the console predate this session.
- Older carries of the 1425 handoff stand (Team Create bursts, Norton certificate).

## WHAT SHIPPED / OTHER QUEUED
- `b509ff2fe` Alan's live frame rate: 60 in the hangar, over the town and in a 12-plane match
- `5e97b702e` Tests: 810 passing in Alan's Play after the town rebuild
- `f1e76f3e3` Phone join v1232: under 10 s; menus blurry after, training board never sharp
- `0336527c3` Faster phone loading: no idle wait, town sooner, shapes first, in-game pictures kept, fewer files behind the menu
- `79931747e` First-impression loading order: menu, then Play and Training pictures before the rest; Training board drawn sharp
- `31a6ffa1d` Play's desk and flying pictures load first, including the stats sheet and bars
- This handoff's commit: decision note, STATE, performance page, one lesson, handoff + LATEST.
- Queued: skins bundles + trickle; friends; ranks; reminders; the older look-checks in STATE "Waiting on Alan".

## KNOWLEDGE UPDATED
- docs/decisions/2026-11-30-skins-load-ahead.md (new) + README line.
- docs/playtests: live frame rate note; phone join v1232 note (+ index lines).
- docs/plan/LOAD-PLAN.md: three log entries (v1232 → first-impression order → Play's borrowed pieces).
- docs/systems/performance.md: Where it stands (frame rate, phone loading order); docs/workshop/testing.md test count.
- docs/workshop/lessons.md: live frame-rate recorder recipe; load lists come from what each screen draws.
- state/STATE.md: frame rate, tests, loading done, skins next. Checker: OK.

## POINTERS
- Previous: `handoff-2026-11-30-1432-beta-lane-next-is-live-frame-rate.md`.
- `docs/plan/LOAD-PLAN.md` (bottom), `docs/systems/performance.md`, `docs/systems/planes-and-hangar.md`, `tools/art/skin_looks.py`.
