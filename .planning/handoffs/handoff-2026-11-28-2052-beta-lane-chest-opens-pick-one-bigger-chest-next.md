# HANDOFF — 2026-11-28 — Rewards strips, the chest's opening and "Pick one!" run in Studio; next Alan's bigger, wider chest with the prizes inside it

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client/PickOne.luau, src/client/PickOneLayout.luau, src/client/TreasureMap.luau, src/client/MenuBoard.luau, src/client/DeskHangar.luau, src/client/MissionsDropdown.luau, src/client/PaperUI.luau, src/client/MenuController.luau, src/client/DevTools.luau, src/first/UIAssets.luau, assets/ui/playtime, .planning/playtime, docs/decisions, docs/playtests, docs/plan/PLAYTIME-REWARDS-PLAN.md, docs/systems, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-28 20:52 -05:00

★ START HERE: Rework the chest on "Pick one!" to what Alan asked for after watching the video: a lot larger and wider, an opened wooden chest that looks 3D, mounds of coins at the sides with a dip in the middle, and the three prizes sitting inside it. His words are in `docs/decisions/2026-11-28-treasure-map-moves.md` ("His look at the first build"). Opening action: make ONE new picture of the whole screen with that chest and show it to him before cutting any piece (his concept-first rule). Done when he has OK'd the picture, the screen in Studio matches it, and he has tried it.

> Read on demand: AGENTS.md → this file → the decision above → `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look"). Skills: `design-theory`, `player-psychology`. Memories: match-the-approved-concept, concept-pieces-from-codex-sheets, assembled-preview-before-upload, look-at-textures-before-upload, no-surprise-desktop-control, alan-does-play-checks, mute-studio-tests, send-videos-not-gifs, visual-qa-before-showing.

## STATE (verify before acting)
- HEAD `fed90b51f` on `main` before this handoff's commit; pushed (the commit hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: NOT re-run (810/810 two sessions ago; this session changed client screens only, plus `PaperUI`). Re-run in Play, server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`; DevMute on first, off after. Docs: `python tools/check_docs.py` OK (275 pages).
- Studio: "FlyFightPaper(First Fold)" open in Edit, MCP linked, Rojo serving and synced (`rojo serve serve.project.json --address 127.0.0.1 --port 34872`). DevMute is off. Studio's profile is a mock: dev playtime is forgotten when Play stops (**Dev: fill the treasure map** refills it; `player:SetAttribute("Dev", true)` first in my own runs).
- Ten "Pick one!" pictures uploaded (ids in `UIAssets.playtime.pick`; `assets/ui/playtime/uploads/pick-*.json`), in Roblox's review when uploaded; all drew in Play.
- Cost this session: 5 Codex picture jobs (about 280,000 Codex tokens on Alan's ChatGPT plan: four at about 65,000 each, stopped by hand once drawn; one clean at 33,837); 1 Opus reviewer pass (120,012 tokens, 36 s); uploads free; 6 Play runs of mine, 2 recordings. Primary context about 55% at handoff.

## NEXT ACTION + PLAN
1. **The bigger chest** (above). What it needs is mine to work out; what is fixed: the wooden chest (his pick), his words, the concept's other pieces and places, the wheel's true slice sizes. A new chest picture changes `pack_pick.py`'s chest numbers and three uploads, not the code's shape: `PickOne.luau` reads every place from `PickOneLayout.luau`. For the prizes to look "inside", something must draw in front of their lower edges (today nothing does).
2. **See the pencil fix in Play** (done by the numbers only): spin a few times and look at where the tip rests; and try **Open now** on a won chest (never run).
3. Then: the in-match "prize ready" note, a Play check of counting in a real match, tests, phone size and a 16:9 window for the map, the strips and "Pick one!".
- HOLDS (his explicit go, each): place saves (including a fresh local copy), publish (he does it), generator calls other than Codex pictures (price first), any new mechanic or number, any change to an approved concept look. **Uploads for this screen: yes** after my account-safety look at each picture. Studio Play while he works: menus and tests only, never desktop control.
- Stop rule for reviews: one reviewer pass per new screen picture; fix its must-fix items, then show Alan with what is left listed first.

## DECISIONS & WHY (this session)
- Alan's calls are in the decision note: one chest, the wooden one; not squished, bottom quarter off the screen; tap a note, then Take; the pencil's tip is the truth; the wheel's small chest pictures stay; the chest bigger and wider with the prizes inside (not built).
- My calls, for him to reverse: main menu strips are 180 x 46 (four at 200 wide touched the plane's pin); Rewards is the red strip there and green at the desk; the missions list at the desk is drawn at 82% so all of it shows (the PC has no scroll bar); the "!" hops; the wheel rests with its first slice starting 20 degrees left of the top so words clear the pencil; the 2% slice wears its chest on the plate's rim; slices under 60 degrees carry less (no words under 30); the prize shows on a plain yellow sheet, not the chests' ruled paper (it doubled the notebook's margin line); the notebook paper is drawn 7% wider and 3% taller than the concept's to hide the blue map behind it; the light rays are script-drawn; a coin spill sits right of the chest.
- The wheel's face is baked by `wheel_face.py` from `config/economy.json`; `PickOne.luau` warns in the output if the config's weights no longer match the picture.
- The spin aims the drawn pencil tip (4.8 degrees right of the plate's top) at the won slice, its middle half; a slice under 12 degrees gets its dead middle.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (router; commit and push small). Memories listed at the top. Nothing visual to Alan before a reviewer or my own same-scale comparison has seen it.

## CARRY NOTES / GOTCHAS
- **Codex tried its screen-control tool** when it could not save a picture (the calls failed). Every picture brief now forbids other tools (`.planning/playtime/codex-chest-open.txt` is the pattern; lessons). Its pictures land in `%USERPROFILE%\.codex\generated_images\<session id>\`; stop a flailing job by its `D:\npm-global` `codex.exe` only.
- `pack_pick.py` re-packs the upload sheet: a changed piece WIDTH moves spots and means uploading `pick-1.png` again; a changed x or y does not.
- Reviewer items left: wheel words small on a small window (44 and 37 sheet pixels); "?" sits alone lower left; no chest picture on the prize sheet; "Later" is dark on red; the slices disagree on words above or below the picture.
- Not checked: sound (all runs muted), phone size, a 16:9 window (his Studio view is 2177 x 841), Alan's own look at the Rewards strips, the hop of the "!" (seen only as code).
- My commit `2f5573d1c` swept in two finished pages another session had left uncommitted (`docs/decisions/2026-11-28-one-set-of-rules-for-every-player.md`, `docs/research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md`); `.claude/skills/player-psychology/` is still uncommitted.
- `state/STATE.md` is 62 lines (limit 60). Old carries still open: the low-hole bot fix re-measure (`python tools/run_bot_matches.py 3`, background); monorail pylons most-hit; a fresh local place save (hold); Codex code jobs cannot run on this PC.

## WHAT SHIPPED / OTHER QUEUED
- `2f5573d1c` Rewards strips open the Treasure Map (main menu two by two, the desk, the hopping "!") · `fe80f40a0` the treasure chest opens and "Pick one!" comes out of it · `fed90b51f` the wheel stops with the pencil's tip inside the prize given; Alan's notes · plus this handoff's commit.
- Queued: steps 1-3 above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-11-28-treasure-map-moves.md` (the chest and "Pick one!" calls; his look at the first build). `docs/playtests/2026-11-28-treasure-map-in-studio.md` (the evening's look). `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look": strips and "Pick one!" built, what was run, what is left). `docs/systems/economy-and-shop.md` (rows for `PickOne.luau`, `PickOneLayout.luau`; the map's row). `docs/systems/menus-and-hud.md` (the missions list's row). `docs/workshop/lessons.md` (Codex briefs forbid other tools; Kalam is narrow). `state/STATE.md` (top bullet, the waiting line). Checker: OK.

## POINTERS
- Concept: `.planning/playtime/chest-open.png`. Proof: `.planning/playtime/pick-one-in-studio.mp4` (before the last fixes), `pick-one-preview.jpg`. Screen: `src/client/PickOne.luau`; places: `src/client/PickOneLayout.luau` (generated). Tools, in order: `.planning/playtime/wheel_face.py`, `cut_pick.py`, `pack_pick.py`; briefs `.planning/playtime/codex-*.txt`; Codex's sheets `assets/ui/playtime/sheets/`; upload `tools/upload_texture.py` (creator 52064999). Server: `HangarService.luau` (`takePlaytime`, `devPlaytime`), `shared/PlaytimeRules.luau`.
