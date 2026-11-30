# HANDOFF — 2026-11-29 — Phone loading improved but still ~45 s; next: pilot rebuilding one complex building from Roblox parts

**Labels:** kind=product+infra · lane=beta · branch=main · issues=none · areas=src/client/Loading.luau, src/server/FlightService.luau, src/server/LoadLog.luau, config/town-colours.json, src/generated/TownColours.luau, docs/research, docs/plan/RELEASE-BACKLOG.md, docs/decisions, docs/systems/performance.md, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-29 23:18 -05:00

★ START HERE: Alan wants near-instant phone joins like Wings Fight without losing the town's look. Propose one **complex** building (his words: "pilot a complex building first") and, on his OK, rebuild it from Roblox parts with a small set of our own shared paper/cardboard/crayon materials (MaterialVariants) and shared stickers. Done when Alan sees old and new side by side in Studio (same camera, close-up and far), with the file count before/after, and says go or no-go on rebuilding the town.

> Read on demand: AGENTS.md → this file; then [beta direction](../../docs/decisions/2026-11-29-beta-release-direction.md), [performance](../../docs/systems/performance.md), [lessons: Phone loading](../../docs/workshop/lessons.md). Memories: hand-made-not-generic-roblox, creator-store-first, look-at-textures-before-upload, concept-to-blender skill, studio-play-is-shared, mute-studio-tests, big-workflows-cost.

## STATE (verify before acting)
- HEAD `dbe71bc79` (main) + this handoff's commit, pushed (push hook copies to GitHub). Confirm: `git rev-parse --short HEAD`. `docs/research/PRICING-RESEARCH-2026-10-18.md` was already modified before this session (not ours; leave it).
- Tests: NOT re-run this session (server changes: FlightService paints town colours at start; LoadLog takes 2 reports a player). Re-run in Play, server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (DevMute on first, off after); last known 810/810. Docs: `python tools/check_docs.py` OK (283 pages).
- Studio in Edit, Rojo serving `serve.project.json` (started this session from `C:\Users\gutie\AppData\Local\Rojo\bin\rojo.exe`; not on PATH in bash). The auto-mode classifier sometimes refuses `start_stop_play` even with Alan's go: ask him to allow it or press Play himself.
- Published: v1174 has today's first loading build; the last two commits (recorder at "town shapes", loading screen until Play is ready, 98% shapes rule) are NOT published yet: Alan publishes, then Restart servers.
- Phone numbers (LoadLog, read in Edit: `GetDataStore("LoadTimes"):GetAsync("recent")`): v1170 fresh 2 min 10 s (menu 97 s); v1174 (partly cached) menu 2.4 s, town arrived 6.6, town line ~3,800 files drained in ~45 s, 3 of 747 shapes never came back (Play held 45 s).
- Cost this session: Wings Fight teardown workflow 41 agents, ~19.1M tokens, 3.6 h (Opus); weekly use went 21% → 39%. Primary context at handoff ~55%.

## NEXT ACTION + PLAN
1. **Pilot one complex building** (pick candidates by piece count and detail, e.g. monorail-station-south 36 pieces, pencil-case-bridge 16, porthole-book-tower; bell-tower and sweet-shop carry a moderation caution). Show Alan the pick and the plan first (materials list, what detail becomes stickers vs is dropped). Check: side-by-side screenshots in Studio + file count (today's building's unique meshes + pictures vs new).
2. If go: plan the town rebuild building by building (the game keeps working throughout); a rule that every new art piece reports its file cost.
3. Alan's phone join on the newest code (publish + Restart servers + cleared storage) for a true "before" number.
4. Then the [release backlog](../../docs/plan/RELEASE-BACKLOG.md) walk-through with Alan, group by group (A first), adding the unchecked pile from STATE; then how-it-works notes for ranks, bring friends, reminders, the combo chain, the bigger fold card, the stand's "check it out" link, tutorial-after-round-one.
- HOLDS (Alan's explicit go, each): any upload (textures: contact sheet first, swastika-like UV risk), Codex picture jobs are fine but say the cost, place saves incl. a fresh local copy, publish (he does it), any new mechanic or number, any change to an approved look, Studio Play while he's working, no desktop control while he's at the PC.

## DECISIONS & WHY (this session)
- Alan named **Wings Fight** the rival; picks: build ranks you can see, bring friends, come-back reminders; boss (maybe), Most Wanted, power-up mode → backlog ([release picks](../../docs/decisions/2026-11-29-release-picks.md)).
- Beta ASAP with ads; store page last; tutorial offered after round one; main menu stays; combo chain yes, named-hit payouts no; season pass after beta; bigger fold card (folder's weapon, skin-styled card, trail) and a "check it out" emote link on the stand ([beta direction](../../docs/decisions/2026-11-29-beta-release-direction.md)). Why he bought in Wings Fight: kept dying to strong planes.
- Loading: one loading screen until Play is ready (Alan: no menu before the load finishes); town pieces painted their average colour server-side so they're never grey (finished look unchanged: 0.17/255); skin looks not preloaded at join; my calls in STATE "Decisions to review".

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and model router; memories hand-made-not-generic-roblox (our materials, never Roblox stock look), match-the-approved-concept, plan-before-building-features, big-workflows-cost (state cost and get a go before any big workflow).

## CARRY NOTES / GOTCHAS
- Many "Asset type does not match requested type" warnings at load (ids like 9113xxxxxx, 1169806635): pre-existing, not from today's code; find their source when the loader is touched again.
- KeepDrawn now lives until the whole load ends (other screens drawn at 1% behind the menu); destroyed in `Loading.run`'s spawned task.
- Release analysis's first bullet was wrong ("ahead on rewards"); corrected to "about level".
- The rug shows plain colour patches (roads missing) until its pictures land.

## WHAT SHIPPED / OTHER QUEUED
- `51a8dbf65` Release analysis: us beside Wings Fight and Tiny Skies, gaps ranked
- `64a705401` Alan's release picks: ranks, friends, reminders; boss, Most Wanted, power-up mode to the backlog
- `3ef0b09cc` Wings Fight teardown from Alan's recording; release analysis corrected
- `c24ee7cc9` Alan's beta direction, and the release backlog with every Wings Fight idea and a lean
- `50372161a` Menu stays, tutorial after round one; fold card and stand ideas
- `20680f5fc` Phones: main menu first, town never ahead, no skin pictures at join, Play waits for town shapes, real colours before pictures
- `5e9ce9183` Loading: town shapes one by one; other screens keep loading behind the menu (two bugs found in Play)
- `6d8c133e5` Load recorder: send the times once the town's shapes are in, and again at the end
- `0de7e7f36` Loading screen stays until Play is ready (Alan); 3 stuck shapes no longer hold Play 45 s
- `dbe71bc79` Alan: pilot the parts rebuild on a complex building first
- Queued: everything in the release backlog; season pass after beta; store page last.

## KNOWLEDGE UPDATED
- New: `docs/research/WINGS-FIGHT-TEARDOWN-2026-11-29.md`, `docs/plan/RELEASE-BACKLOG.md`, `docs/decisions/2026-11-29-beta-release-direction.md` (+ README line), `config/town-colours.json`.
- Updated: release analysis (correction + teardown link), HOME (research + backlog), performance "Where it stands" + Code table, lessons "Phone loading" (6 lessons), STATE. Memory: big-workflows-cost. Checker: OK (283 pages).

## POINTERS
- Teardown "How it was made" (Wings Fight builds with Studs parts + Terrain + Roblox lighting) and "What we can take" #18.
- `docs/plan/LOAD-PLAN.md` (October history: repack to 2048 sheets used 8x phone memory, reverted).
- Town source: `default.project.json` → `assets/models/<building>/`; `tools/save_place.py` (keeps baked collision), `tools/town_toys.py`.
- Scratch (may be cleared): wf frames and colour TSVs under the session scratchpad.
