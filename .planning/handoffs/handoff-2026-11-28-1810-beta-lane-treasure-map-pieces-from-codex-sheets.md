# HANDOFF — 2026-11-28 — New PC proven whole; Treasure Map pieces rebuilt from Codex's cut-out sheets (Alan: "looks pretty good"); not uploaded, not yet in Studio

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client/TreasureMap.luau, src/client/TreasureMapLayout.luau, src/client/MenuController.luau, src/client/DevTools.luau, src/first/UIAssets.luau, assets/ui/playtime, .planning/playtime, docs/plan/PLAYTIME-REWARDS-PLAN.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-28 18:10 -05:00

★ START HERE: Get the Treasure Map on screen in Studio and matching the concept. Opening action: check whether Alan has (a) run the upload of the six sheets (`assets/ui/playtime/uploads/*.json` exist?) and (b) restarted Studio (Rojo add-on loaded?); if not, ask him for both (command below). Then put the six ids into `src/first/UIAssets.luau` (`playtime.map`), start Rojo, open **Dev: treasure map** and compare screenshots with `.planning/playtime/map-c.png`. Done when the Studio screen matches the concept side by side and Alan has seen it.

> Read on demand: AGENTS.md → this file → `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look") → `docs/decisions/2026-11-25-concept-to-screen.md`. Skills: `design-theory` (before showing any screen), `player-psychology`. Memories: concept-pieces-from-codex-sheets (new), match-the-approved-concept, visual-qa-before-showing, text-fits-its-box, alan-does-play-checks, powershell-commands-for-alan.

## STATE (verify before acting)
- HEAD `37bc4a933` on `main` before this handoff's commit; pushed (the commit hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: 810/810 passed on the new PC at session start (Play, server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` via `task.spawn` + a workspace attribute; DevMute on first, off after). The Treasure Map client code added since has NOT run anywhere (no Rojo link yet; nothing in it is covered by tests). Docs: `python tools/check_docs.py` OK.
- Studio: published place "FlyFightPaper(First Fold)" open in Edit, MCP connected. Rojo add-on downloaded to `%LOCALAPPDATA%\Roblox\Plugins\Rojo.rbxm` (official 7.7.1); **Studio must be restarted once** to load it. Start Rojo: `& "$env:LOCALAPPDATA\Rojo\bin\rojo.exe" serve serve.project.json --address 127.0.0.1 --port 34872`, then Connect in the add-on. The place's scripts matched git exactly at session start, so the first sync only adds this session's files.
- Upload (Alan runs it; my permission guard refuses uploads): 
  `cd D:\FlyFightPaper; mkdir -Force assets\ui\playtime\uploads | Out-Null; foreach ($f in 'map-1','map-2','map-tile-1','map-tile-2','map-tile-3','map-tile-4') { python tools\upload_texture.py "assets\ui\playtime\ready\$f.png" --creator 52064999 --name "FFP treasure $f" --output "assets\ui\playtime\uploads\$f.json" }`
  The sheets passed my by-eye account-safety look and the reviewer's (nothing symbol-like). If any piece is rebuilt before he uploads, re-look at the sheets first.
- Cost this session: 1 Opus reviewer pass (~140k tokens); 4 Codex picture jobs on Alan's plan (64k, 66k, 73k Codex tokens; the plates job not tallied); no paid generators. Free installs: opencv-python-headless, rectpack (Python). Primary context ~50% at handoff.

## NEXT ACTION + PLAN
1. Uploads + Studio restart (Alan), ids into `UIAssets.playtime.map` (`sheets` = map-1, map-2; `tiles` = map-tile-1..4), Rojo sync, open the map with **Dev: treasure map**, add time with **Dev: +7.5 min playtime**. Check on screenshots (1280×720 or larger): every word inside its label, centred (Kalam Bold is wider than my stand-in font: `Layout.words` carries a width and a biggest size per line); layering (sheet 0, trail 1, stops 2, words 3, chest 4, star/tick/plane 5); star and tick spots on the landmarks (my offsets in `MARKS` are guesses for stops 8, 12, 16; only stop 4 is from the concept).
2. Movement, which Alan wants to see (his words: "we'd have to see animations after ... the popping and how it looks as the trail's developing across"): the pop-in when the map opens, the ribbon growing and the plane moving, a star arriving, a tick on take. Design with `design-theory`; a new mechanic or a look change beyond the concept is a hold.
3. The chest's "Pick one!" screen from `.planning/playtime/chest-open.png`, same recipe (Codex sheets → concept positions). Wheel slices by chance, no percentages, "?" list; the chest opens with `ChestOpening.luau`'s animation (three poses exist: `assets/ui/playtime/concept/chest-*.png`). `chest=function()end` in `MenuController.luau` is the hook.
4. Then: the Playtime menu strip and the in-match "Sticker earned" note (need a concept from Alan), Play check of counting in a real match, tests, docs.
- HOLDS (his explicit go, each): every upload, place saves (including a fresh local copy), publish (he does it), generator calls other than Codex pictures (price first), any new mechanic or number, any change to the approved concept look. Studio Play while he works: menus and tests only.
- Stop rule for reviews: one reviewer pass on the Studio screenshot; after its must-fix items are fixed, show Alan with what is left listed first (no second pass on the same picture).

## DECISIONS & WHY (this session)
- **Pieces come from Codex on see-through cut-out sheets, never from a script cutting the concept** (Alan, after "poorly cropped assets ... visual discrepencies"). Added to the concept-to-screen decision; recipe in lessons.
- Alan's answers at session start: upload after my by-eye check = yes; "Treasure Map", "Pick one!" (and I added "Start", "A new map every day.") stay drawn pictures, changing words in Kalam = yes; I download the Rojo add-on = yes.
- Alan on the rebuilt map: "it actually looks pretty good. I don't really see any problems with it"; his one fault, the landmarks' words poking out of their labels, is fixed (words centred in the label, two-line labels 12 px taller, a biggest letter size per label).
- My calls (in the plan page): one paper-stack circle and one star-clock circle reused for all twelve such stops; the blue sheet keeps the concept's own paper and dashes, Codex's blank only where items sat; the trail's bottom-row stretch is redrawn with clean dashes (the concept layer's were repainted roughly); the teal ribbon is the concept's own crayon ribbon laid along the trail in 143 short pieces, shown up to the plane; soft shadows baked into each piece.
- Known differences Alan accepted by eye, said to him plainly: bridge, island, lighthouse are redraws (close, not identical); the X's arms a little thinner; "2 h" label narrower.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (router; commit and push small). Memories listed at the top. Real prices only. Nothing visual to Alan before a reviewer has seen it (I broke this once this session).

## CARRY NOTES / GOTCHAS
- **Codex cannot save files or run commands on this PC** (`CryptUnprotectData failed: 2148073483`): pictures land in `%USERPROFILE%\.codex\generated_images\<session id>\`; copy them in by hand. Codex code jobs (Track C saving, tests, Blender) will fail until fixed; tell Alan before planning any.
- A Python write to a `src/` file failed once with "Invalid argument" while `rojo serve` was running; the Edit tool worked. Check a file after scripted edits.
- `cut_map.py` deletes every PNG in `.planning/playtime/pieces/` when it runs (check pictures included); run order: `cut_map.py` → `path_map.py` → `pack_map.py` → `preview_map.py`. `preview_map.py` is my check only (Kalam Regular stand-in), never the deliverable.
- `assets/ui/playtime/raw/` (rejected restyle) and `.planning/playtime/compose.py` (rejected assembly) are still there, unused; `state/STATE.md` is 62 lines (limit 60).
- Old carries still open: re-measure the low-hole bot fix (`python tools/run_bot_matches.py 3`, background); monorail pylons most-hit; a fresh local place save (hold).
- Alan's three models in the place (HorseDragoon, meme toy, ungroup pibble) are his; the server removes them at match start.

## WHAT SHIPPED / OTHER QUEUED
- `36a05aa2a` Treasure Map: the concept cut into its pieces and the screen that puts them back (script-cut pieces, since replaced) · `3f6cdb4a5` pieces from Codex's clean cut-out sheets, trail in short pieces · `6642a6cb7` after the reviewer: the concept's own crayon ribbon, clean dashes, footer and word sizes · `37bc4a933` words centred inside their labels · plus this handoff's commit.
- Queued: steps 2-4 above; the Pick one screen's Codex sheets (no go needed, say the cost).

## KNOWLEDGE UPDATED
- `state/STATE.md` (top two lines: new PC proven, map pieces ready). `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look": how the pieces are made, Alan's words). `docs/decisions/2026-11-25-concept-to-screen.md` (2026-11-28 addition). `docs/workshop/lessons.md` (pieces from Codex sheets; Codex cannot save on the new PC). `docs/systems/economy-and-shop.md` (Code table: `TreasureMap.luau`, `TreasureMapLayout.luau`). Memory: concept-pieces-from-codex-sheets (new). Checker: OK.

## POINTERS
- Concept: `.planning/playtime/map-c.png`, `chest-open.png`. Check picture: `.planning/playtime/treasure-map-concept-vs-rebuilt.jpg`, `landmark-labels.png`. Codex briefs: `.planning/playtime/codex-sheet-*.txt`, `codex-plates.txt`; sheets: `assets/ui/playtime/sheets/`; upload-ready: `assets/ui/playtime/ready/` (+ `map-layout.json`). Screen: `src/client/TreasureMap.luau`; layout: `src/client/TreasureMapLayout.luau` (generated). Server side: `src/server/HangarService.luau` (`takePlaytime`), `src/shared/PlaytimeRules.luau`.
