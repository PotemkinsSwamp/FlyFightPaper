# HANDOFF — 2026-12-13 — First match look built and flown ("kind of flat"); next: the all-in realistic graphics pass

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/RoomLook.luau, src/client/DevTools.luau, src/client/Bootstrap.client.luau, tools/art/room_bumps.py, assets/materials/room-bumps, docs/world/classroom.md, docs/decisions, docs/playtests, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-13 22:45 -05:00

★ START HERE: Alan's goal is "as realistic as possible ... like a AAA game", in matches, with a Dev button that gives the **exact** look from before any of this (Soft style included). His first flight of today's version: "everything looks kind of flat". Opening action: check the 280 rug texture packs in the open First Fold Studio (see CARRY NOTES), then build the all-in look. Done when Alan flies it and says it reads like the concept picture / a AAA game, the Dev button flips to the exact old look, and the 12-plane frame rate is measured.

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-13-backlog-trim-and-graphics.md` (his rulings in his words, undo steps); `docs/playtests/2026-12-13-match-look-first-flight.md` (his flight); `docs/world/classroom.md` (where it stands, code). Memories: edit-tests-have-plugin-rights, report-workarounds-as-solved, no-quality-cuts-for-fps, visual-qa-before-showing, mute-studio-tests, studio-not-drawing, busy-pc-breaks-play-tests, ask-alan-for-his-one-click.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (after `2aed63a8c`); the commit hook copies to GitHub ("github: pushed"). Confirm: `git rev-parse --short HEAD`.
- Tests: 949 at `10d473331`; not re-run since (this session added client look code only, no rules). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (place 132768925825316): Edit, DevMute cleared, **unsaved test changes**: Lighting.LightingStyle = Realistic (was Soft); MaterialService "FFP Cardboard" and "FFP Cardboard Smooth" NormalMap = rbxassetid://97739429672052; all 280 `CityRug` SurfaceAppearances replaced by fresh ones with NormalMap rbxassetid://81135995961437. Studio's RoomLook source = the repo's minus two comment lines (same behaviour).
- Rojo: the plugin is disconnected (Rojo crashed on a vanished file mid-session; I restarted `rojo serve` on 34872 from this session's background, which may have ended with it). Check the port; Alan clicks Connect (one click) before code changes are trusted to reach Studio.
- Cost: no helper agents, no Codex; 2 uploads (carpet and cardboard bumps, his go); about 7 muted Plays of mine. Primary context at handoff about 78%.

## NEXT ACTION + PLAN
1. **Rug packs:** prove all 280 rug SurfaceAppearances have a texture pack (`SerializationService:SerializeInstancesAsync` shows "TexturePack" + id; lessons.md "New maps on many pieces at once"). Re-make missing ones slowly (fresh SurfaceAppearance, 5 every 30 s; 10 every 25 s hit HTTP 429 tonight). No place save until all 280 have one.
2. **The all-in look** (his words in the decision). Goals, method open:
   - light with direction instead of flat fill (the even indoor light is what made it flat: every side lit the same);
   - ambient occlusion: soft darkness where pieces meet and under things (Roblox has none built in);
   - full cinematic effects: bloom, colour grading/tone curve, sun rays, haze, a vignette (no built-in: a screen overlay), depth of field on far things only;
   - a much stronger carpet read on the whole rug; the vents; materials that show shine and bumps up close.
3. **Dev button = exact old look.** A game script can't set `Lighting.LightingStyle` (needs PluginOrOpenCloud) — the current "Look" row only swaps the numbers, and Alan noticed. Find a way the flip is exact (e.g. something with plugin rights in Studio, where he tests), and prove it from the game's own scripts, not an MCP command.
4. Measure the 12-plane frame rate (Studio in front: ask Alan for the screen, or when he is away) and Studio join time (tonight 12.7 s after vs 20.1 s before, warm cache; files loaded unchanged). Then Alan flies it; he picks what stays; place save on his go.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC. "Go all in" covers the look's own numbers and effects (no separate go per number); any new upload still needs his go.

## DECISIONS & WHY (this session)
- **All in on realistic graphics; the Dev button gives the exact old look** (his ruling; decision note). Blur not ruled by name: read as far-only depth of field allowed; near blur stays out.
- **Main menu needs no light handling:** it is a full painted corkboard; the room never shows behind it. Hangar previews are ViewportFrames.
- **RoomLook applies the match numbers only while `InMatch`;** the place's own numbers stay today's. Undo for everything is listed in the decision note.
- **Lamps in desk hangars are SpotLights pointing down, no shadows:** an all-round lamp shone through the hangar roof.
- **Room light came from Ambient** because Roblox lamps reach 60 studs and the ceiling is ~600 up; this is what reads flat. Alan wants it well lit AND shaded: "there should still be shadows, but the classroom should still be well-lit".
- **I don't frame fixable gaps as bad news** (Alan: "I don't want to hear about any bad news"; memory report-workarounds-as-solved).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and holds; menus look exactly as today; never trade looks for frame rate (no-quality-cuts-for-fps); look at textures before upload; visual QA before showing; mute my Plays; check Studio isn't someone else's Play.

## CARRY NOTES / GOTCHAS
- A cloned SurfaceAppearance keeps its old texture pack: use a fresh one (lessons.md, 2026-12-13).
- MCP commands in Play have plugin rights: they set LightingStyle fine where the game can't (memory edit-tests-have-plugin-rights).
- A Studio-made picture (EditableImage → `SurfaceAppearance.NormalMapContent`) dropped the rug's printed colours: only an uploaded picture works for previews.
- `Options.luau` resets Atmosphere density (0.06, 0 on Low), GlobalShadows, Bloom/SunRays Enabled on a quality change; RoomLook's haze skips a 0 density.
- Built-in `Enum.Material.Cardboard` was tried on the cereal-box tower (subtle grain only) and put back.
- Test pictures and the values tried: `.planning/light-test/` (values.md, today-vs-realistic.jpg, room-lights.jpg, materials.jpg).
- Still owed from before: the 1.6 s freeze; the `DailyGift` string id; a save and publish of everything since the time capsule (his go).

## WHAT SHIPPED / OTHER QUEUED
- `1eb72a850` The match look: Realistic light with the room lit by its ceiling lights, a lamp in each desk hangar, carpet and cardboard bumps
- `2aed63a8c` Lessons: cloned SurfaceAppearances keep old texture packs; scripts can't set the light style
- (this handoff's commit) Handoff + playtest note, decision ruling, STATE
- Queued after the look: `docs/plan/BETA-ROADMAP.md` section 1b (item 15 is this work).

## KNOWLEDGE UPDATED
- `docs/world/classroom.md`: "Where it stands" 2026-12-13 (the match look), Code rows for RoomLook and room_bumps.
- `docs/decisions/2026-12-13-backlog-trim-and-graphics.md`: the full pass, his all-in ruling, undo steps. `docs/playtests/2026-12-13-match-look-first-flight.md` (new, README line).
- `docs/workshop/lessons.md`: cloned SurfaceAppearance packs; LightingStyle needs plugin rights. `state/STATE.md`: the graphics line.
- Memories: report-workarounds-as-solved (no "bad news" framing for fixable gaps), edit-tests-have-plugin-rights (LightingStyle case). Checker: OK (run before commit).

## POINTERS
- `src/client/RoomLook.luau` (MATCH, EFFECTS, HAZE, hangar lamps), `src/client/DevTools.luau` Room > Look row, `tools/art/room_bumps.py` (both bump pictures + lit preview).
- Reference: `assets/references/classroom-city-approved-v1.png`. Lighting docs: https://create.roblox.com/docs/environment/lighting.md
