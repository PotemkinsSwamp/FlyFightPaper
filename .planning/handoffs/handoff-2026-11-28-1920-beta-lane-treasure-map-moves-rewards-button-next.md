# HANDOFF — 2026-11-28 — Treasure Map runs and moves in Studio (Alan: "movement is good"); next its Rewards button and the chest's coin opening

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client/TreasureMap.luau, src/first/UIAssets.luau, assets/ui/playtime/uploads, .planning/playtime, docs/decisions, docs/playtests, docs/plan/PLAYTIME-REWARDS-PLAN.md, docs/systems/economy-and-shop.md, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-28 19:20 -05:00

★ START HERE: Give the Treasure Map its door: a **Rewards** strip with a notifier when a prize waits, in the hangar (between Switch to presets and Missions) and on the main menu (the fourth small strip, two by two under the stats card). Opening action: load `design-theory`, read `docs/decisions/2026-11-28-treasure-map-moves.md`, then look at both screens in a Play capture before moving anything (Alan's words are exact about the places). Done when both strips open the map, the notifier shows only while a prize waits, every word sits inside its paper on a screenshot, and Alan has tried it. Then the chest's opening.

> Read on demand: AGENTS.md → this file → the decision above → `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look"). Skills: `design-theory`, `player-psychology`. Memories: no-surprise-desktop-control (sharpened today), alan-does-play-checks, studio-play-is-shared, text-fits-its-box, paper-fits-its-content, load-first-reuse-art, concept-pieces-from-codex-sheets, look-at-textures-before-upload, send-videos-not-gifs, mute-studio-tests.

## STATE (verify before acting)
- HEAD `e879ad7c7` on `main` before this handoff's commit; pushed (the commit hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: NOT re-run this session (810/810 at the previous session's start; only `TreasureMap.luau` and the ids in `UIAssets.luau` changed, neither under test). Re-run in Play, server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` via `task.spawn` + a workspace attribute; DevMute on first, off after. Docs: `python tools/check_docs.py` OK (275 pages).
- Studio: "FlyFightPaper(First Fold)" open, MCP linked, Rojo add-on loaded and connected (`rojo serve serve.project.json --address 127.0.0.1 --port 34872` was running). Alan was in his own Play at 19:05: check `get_studio_state` before any Play of mine. DevMute is off. Studio's profile is a mock: dev playtime is forgotten when Play stops.
- The six map sheets are uploaded (ids in `UIAssets.playtime.map`; `assets/ui/playtime/uploads/*.json`), in Roblox's review when uploaded; they drew in Play.
- Cost this session: 1 Opus reviewer pass (117k tokens, 46 s); 1 web search; no Codex, no generators; uploads free. Free install: `requests` (Python). 8 Play runs of mine, 5 recordings. Primary context about 50% at handoff.

## NEXT ACTION + PLAN
1. **The Rewards strip** (Alan's places, his words in the decision note). Hangar (`DeskHangar.luau`, the left column): Switch to presets, then Rewards, then Missions moved down (may get smaller; its dropdown list still opens under it). Main menu (`MenuBoard.luau`, the three 200 x 54 strips at x 1555): Shop and Missions move left "just a little bit past the piece of paper, still under it, not touching the paper airplane", Emotes and Rewards beside them, the four "centered in line with the status paper above it". The notifier: his idea is that seeing it and using it once teaches what Rewards is; its look is mine to propose from loaded art (show him before/after). The map's X must return to the screen it was opened from (`api.back` goes home today). Check on screenshots, phone size included.
2. **The chest's opening** (his words): tap the hopping chest on the X; it leaves the X, drops out of the bottom while the map dims, comes back up big, rattles, the lid bursts with **coins thrown out, not sparkles**, **piles of coins inside**, and the three choices (3,000 Paper, the wheel, the boost pair) pop out. `chest=function()end` in `MenuController.luau` is the hook; `chest.ready` in `TreasureMap.luau` already hops it. Needs: the three chest poses (`assets/ui/playtime/concept/chest-*.png`, not uploaded) and new coin pictures from Codex cut-out sheets (about 65-75k Codex tokens a sheet, his plan). `ChestOpening.luau` is the other chests' opening: reuse what fits, the burst is new.
3. **The "Pick one!" screen** from `.planning/playtime/chest-open.png`, same recipe as the map (Codex sheets, concept positions; `pick-*.png` cut-outs already exist in `assets/ui/playtime/concept/`: check what is missing before any Codex job). Wheel slices by chance, no percentages, a "?" list.
4. Then: the in-match "prize ready" note, a Play check of counting in a real match, tests, a phone-size check of the map.
- HOLDS (his explicit go, each): place saves (including a fresh local copy), publish (he does it), generator calls other than Codex pictures (price first), any new mechanic or number, any change to the approved concept look. **Uploads for this screen (chest poses, coins, Pick one pieces): he said yes**, after my account-safety look at each sheet. Studio Play while he works: menus and tests only, never desktop control.
- Stop rule for reviews: one reviewer pass per new screen picture; fix its must-fix items, then show Alan with what is left listed first.

## DECISIONS & WHY (this session)
- All of Alan's calls today are in `docs/decisions/2026-11-28-treasure-map-moves.md` (movement, Collect all, the name Rewards + notifier, the two places, the coin opening, uploads yes) and his looks in `docs/playtests/2026-11-28-treasure-map-in-studio.md`.
- My calls he has not spoken to (he played with them in): the plane flies behind the stops' pictures; Collect all is the Missions' green strip at 1400, 938 on the map; the ding (star lands) and coin (prize taken) are sounds the game already had.
- The map's words are NOT the game's cream-edged crayon style: plain ink + one ink `UIStroke`, because the concept is plain ink. Sized from the concept's ink width x 1.08 (`WORD_WIDTH`: words.json measured 8% narrow); the layout's fifth number (a size cap) is unused on purpose.
- Ribbon pieces use `ResampleMode = Pixelated`: their see-through pixels are black on the sheet and smooth scaling drew a dark line at each join. The real cure (bleed colour in `path_map.py`) means two re-uploads; not done.
- I offered a button on the screen's left edge; he chose strips in with the existing buttons instead.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (router; commit and push small). Memories listed at the top. Nothing visual to Alan before a reviewer or my own same-scale comparison has seen it.

## CARRY NOTES / GOTCHAS
- **I used desktop control for the Studio restart after "you have my permission to do both yourself"; it hid his windows and he stopped it** ("dont take control of my computer while im on it"). While he is at the PC: command line and Studio's link only, no mouse nudge. In lessons and the memory.
- Rojo does not change a running Play: stop, wait about 2 s, check the script's `Source` in Edit for a new string, start again.
- First showing of a screen: pictures arrive late (engine drops undrawn ones); `PreloadAsync` there cost 3 s. The map waits on `IsLoaded` of always-drawn pictures (lessons).
- Not fixed, said to Alan: the ribbon leaves Start level, not in the concept's curve; the label words are slanted Kalam. Not checked: phone size; a 16:9 window (his Studio view is 2177 x 841).
- **Codex cannot save files or run commands on this PC**: pictures land in `%USERPROFILE%\.codex\generated_images\<session id>\`; copy them in by hand. Tell Alan before planning any Codex code job.
- `state/STATE.md` is 62 lines (limit 60). `assets/ui/playtime/raw/` and `.planning/playtime/compose.py` are unused leftovers.
- Old carries still open: re-measure the low-hole bot fix (`python tools/run_bot_matches.py 3`, background); monorail pylons most-hit; a fresh local place save (hold).

## WHAT SHIPPED / OTHER QUEUED
- `7e53c1b41` the six sheets uploaded, their ids in the asset list · `d9667ecfd` words the concept's size and plain dark crayon, no dark lines along the ribbon · `1f186b671` words as wide as the concept's, picture and notes · `f035676c5` the map moves (pop-in, ribbon growth, hop and shake, stamped tick, Collect all) · `04a0bca7e` status · `a19342bc5` Alan's calls on the button's places and the coin opening · `e879ad7c7` "movement is good", Rewards + notifier, uploads yes · plus this handoff's commit.
- Queued: steps 1-4 above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-11-28-treasure-map-moves.md` (new) + README. `docs/playtests/2026-11-28-treasure-map-in-studio.md` (new) + README. `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look": in Studio, how it moves, next to build). `docs/systems/economy-and-shop.md` (playtime line and the `TreasureMap.luau` row). `docs/workshop/lessons.md` (a concept screen's first Play; pictures gone by first showing; filming a scripted menu moment; `requests`; desktop control). `state/STATE.md` (top two bullets). Memory: no-surprise-desktop-control (description and index line). Checker: OK.

## POINTERS
- Concept: `.planning/playtime/map-c.png`, `chest-open.png`. Proof: `.planning/playtime/treasure-map-concept-vs-studio.jpg`, `treasure-map-moving.mp4`. Screen: `src/client/TreasureMap.luau`; layout: `src/client/TreasureMapLayout.luau` (generated; `.planning/playtime/pack_map.py`). Buttons to move: `src/client/MenuBoard.luau` (lines about 60-68), `src/client/DeskHangar.luau` (about 275-320). Server: `src/server/HangarService.luau` (`takePlaytime`, `devPlaytime`), `src/shared/PlaytimeRules.luau`. Codex briefs to copy the recipe from: `.planning/playtime/codex-sheet-*.txt`.
