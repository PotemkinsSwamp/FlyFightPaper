# HANDOFF — 2026-12-13 — All-in match look built ("it looks good"); ruling: one look, Realistic style; next: no window shafts, more shine and reflections

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/RoomLook.luau, src/client/Options.luau, tools/studio, docs/world/classroom.md, docs/decisions, docs/playtests, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-13 23:46 -05:00

★ START HERE: Alan's ruling: one match look for everyone, Realistic style ("yes go with the realistic style"), the gentle overhead light he flew and liked, **no window sun shafts**, **more shine and reflections** ("reflections are a big thing"), bigger real lamps (lights reach 120 studs now). Opening action: once Studio is out of Alan's Play, sync Studio's RoomLook to the repo (one comment line differs), then remove the shafts and build the shine. Done when Alan flies it and says it looks right, 12-plane FPS is re-measured, and the place is saved on his go.

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-13-backlog-trim-and-graphics.md` (all his rulings in his words, undo steps); `docs/workshop/lessons.md` ("What Soft gives up", "Realistic light has no ambient occlusion", "flat Beam's width", "weak table by an Instance", "120 studs"); `docs/world/classroom.md`. Memories: edit-tests-have-plugin-rights, report-workarounds-as-solved, no-quality-cuts-for-fps, mute-studio-tests, studio-play-is-shared, ask-alan-for-his-one-click, look-before-explaining.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (after `86810d685`); the commit hook copies to GitHub. Confirm: `git rev-parse --short HEAD`.
- Tests: 949 at `10d473331`, not re-run (client look code only). Re-run on the Server in Play: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (place 132768925825316): **in Play at handoff, Alan's** (don't stop it). Edit holds, **unsaved**: LightingStyle Realistic; MaterialService "FFP Cardboard"/"FFP Cardboard Smooth" with the new bump + "... Old" twins; 280 fresh `CityRug` SurfaceAppearances (new carpet bump) + 280 old twins in `ReplicatedStorage.RoomLookOld.Rug` — **all 560 checked with texture packs** (SerializationService). RoomLook/Options sources pushed by MCP `multi_edit` (Rojo plugin not connected): Options == repo; RoomLook == repo except the "120 studs" comment line (edit it once Studio is in Edit; checksum both sides).
- Alan's Studio plugin `%LOCALAPPDATA%\Roblox\Plugins\FFPLookStyle.lua` is installed (he approved the copy) and works live: menu Soft, match Realistic, Dev Look flips exactly. With the Realistic-only ruling the plugin only matters for the Look compare (the place itself will save as Realistic).
- Cost: 1 helper (Sonnet research, ~145k tokens), no Codex, no uploads; ~10 muted Plays. Primary context at handoff ~72%.

## NEXT ACTION + PLAN
1. Sync Studio's RoomLook comment line; confirm checksums equal.
2. Remove `sunShafts` (window beams) from `RoomLook`.
3. Shine and reflections: Realistic's indoor reflection probes reflect the room when EnvironmentSpecularScale is 1 (already 1 in MATCH). Make the things that are shiny in real life read shiny (LEGO plastic, pencils, metal, the plane's gloss): roughness/metalness on their MaterialVariants or SurfaceAppearances, client-side in a match only where a script may (MaterialVariant swaps by rename work; SurfaceAppearance map edits do not — new maps mean an upload: his go). Look at a reference shot of each before and after.
4. Bigger real lamps (120 studs): hangars, vents, maybe lamps hung lower in the room. Keep duct lamp shadows only if FPS holds; nearest-4 shadows was tested and also gave 60.
5. Re-measure 12 planes (fresh join, chase with ReplicationFocus on a flying bot; method in this session's transcript is optional). Then Alan flies; place save on his go.
- Later (his list, bigger job): darkness baked into building textures where pieces meet (no frame cost); needs Blender + uploads.
- **HOLDS, Alan's explicit go each:** uploads, place saves (asked twice tonight, not yet answered), publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- Light from above, not the windows (his second flight: "so dark everywhere ... there are literally lights above"): the sun stands near overhead (ClockTime 12.7, latitude 15) as the ceiling lights' light, soft shadows 0.55, bright fill; lamp panels glow (SurfaceGui, LightInfluence 0); ceiling glows faintly (it faces away from the sun).
- Two modes dropped: Roblox allows one light style for everyone and scripts can't switch it; everything he wants (shadows, texture, realistic lights, reflections) is Realistic-only (research). Ruling: Realistic for all.
- Fold cam: the match's far blur now turns off whenever another focus blur (fold cam's under the Camera, cutscenes') is enabled.
- Haze thickness lives only in `Options.haze` (quality Low = none); RoomLook sets Lighting's MatchHaze.
- His lag spikes: not reproduced on fresh joins (60, no frame over 50 ms); my one bad reading came while Studio was making the rug twins, which also ran during his flight. If he sees spikes again: MicroProfiler, not guesses.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and holds; menus unchanged; no-quality-cuts-for-fps; look at textures before upload; mute my Plays; never stop Alan's Play.

## CARRY NOTES / GOTCHAS
- A flat Beam's width runs along its attachments' Y axis; never key a weak table by an Instance (lessons.md).
- Foot-shadow beams and duct lamps are built at start for parts present then; buildings or ducts that stream in later get none (not seen as a problem yet).
- Rug twins clone per flip; strong table keeps the new SAs (fixed bug: 146 pieces went blank).
- MCP Play can't reach the Edit DataModel; Studio source edits only in Edit.
- Still owed from before: the 1.6 s freeze; the `DailyGift` string id; save + publish of everything since the time capsule.
- Workspace has odd items (Model, HorseDragoon, meme toy, ungroup pibble, Backpack): not mine, untouched.

## WHAT SHIPPED / OTHER QUEUED
- `9ebc23847` The all-in match look: warm sun and cool shade, haze, sun shafts, soft shadows at building feet, glowing ceiling, lamp pools in the ducts, far blur and vignette; the Look button swaps back to the exact old look
- `e944f75a9` Match look lit from above like the ceiling lights, lamp panels shine, brighter hangars; the match blur steps aside for the fold cam
- `86810d685` Lights reach 120 studs now; what the Soft style gives up; Alan's ruling: one look, no two modes
- (this handoff's commit) Ruling recorded, STATE, handoff
- Queued after the look: `docs/plan/BETA-ROADMAP.md` section 1b.

## KNOWLEDGE UPDATED
- `docs/world/classroom.md`: Where it stands (the look as built), Code rows (RoomLook + Options.haze, the Studio plugin).
- `docs/decisions/2026-12-13-backlog-trim-and-graphics.md`: built all in, second flight, two modes dropped, Realistic ruling, undo steps extended.
- `docs/playtests/2026-12-13-match-look-first-flight.md`: second flight section. `docs/workshop/lessons.md`: plugin route for the style, Soft vs Realistic research, no AO indoors, Beam width axis, weak Instance tables, 120-stud lights. `state/STATE.md`: graphics line. Checker: OK.

## POINTERS
- `src/client/RoomLook.luau` (MATCH, EFFECTS, HAZE, footShadows, sunShafts, vignette, lamps, ceilingAndDucts, rugPiece, apply), `src/client/Options.luau` (`haze`), `tools/studio/LookStyle.plugin.lua` + `install_look_style.ps1`.
- Comparison shots: `.planning/light-test/fancy-realistic-style.jpg`, `fancy-soft-style.jpg`. Reference: `assets/references/classroom-city-approved-v1.png`.
