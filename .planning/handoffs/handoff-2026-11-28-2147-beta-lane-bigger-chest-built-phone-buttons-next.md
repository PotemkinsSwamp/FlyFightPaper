# HANDOFF — 2026-11-28 — Alan's bigger chest is built and fine by him; Collect all fixed; next the phone's too-small buttons

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client/PickOne.luau, src/client/PickOneLayout.luau, src/client/TreasureMap.luau, src/client/MenuController.luau, src/client/DevTools.luau, src/server/HangarService.luau, src/first/UIAssets.luau, assets/ui/playtime, .planning/playtime, docs/decisions, docs/playtests, docs/plan/PLAYTIME-REWARDS-PLAN.md, docs/systems/economy-and-shop.md, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-28 21:47 -05:00

★ START HERE: Make the main menu's four small strips (Shop, Missions, Emotes, Rewards) tappable on a phone, where they are about 73 x 19 points today (a finger needs about 44). Opening action: ONE picture of the main menu at phone size with bigger strips, for Alan's OK, before building. The PC layout stays as it is. Done when he has OK'd the picture, the phone size in Studio's emulator matches it and he has seen it. His pick of this over leaving phones for later: `docs/decisions/2026-11-28-treasure-map-moves.md` ("After trying it").

> Read on demand: AGENTS.md → this file → `docs/playtests/2026-11-28-treasure-map-in-studio.md` (the sizes table) → the decision above. Skill: `design-theory` (rule 2.4, touch sizes). Memories: match-the-approved-concept, paper-fits-its-content, text-fits-its-box, load-first-reuse-art, assembled-preview-before-upload, visual-qa-before-showing, no-surprise-desktop-control, studio-play-is-shared, mute-studio-tests, scripts-through-the-write-tool.

## STATE (verify before acting)
- HEAD `4525a2f5e` on `main` before this handoff's commit; pushed (the commit hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: 810 of 810 pass, run this session in Play BEFORE the Collect all change (which touched `HangarService`'s action handler, `TreasureMap`, `MenuController`, `DevTools`: no rules file). Re-run in Play, server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`; DevMute on first, off after. Docs: `python tools/check_docs.py` OK (275 pages).
- Studio: "FlyFightPaper(First Fold)" in Edit, MCP linked, Rojo serving and synced (port 34872). DevMute off. The device emulator is off ("default"; it said `iphone_XR` before my check, with the full window showing).
- Six "Pick one!" pictures uploaded this session (ids in `UIAssets.playtime.pick`; `assets/ui/playtime/uploads/pick-1.json`, `pick-2.json`, `pick-chest-*.json`), in Roblox's review when uploaded; all drew in Play.
- Cost this session: 3 Codex picture jobs (35,378 + 34,417 + 41,630 = about 111,000 Codex tokens on Alan's ChatGPT plan, about 5 minutes each); 1 reviewer pass (143,027 Claude tokens, 3 minutes); uploads free; 4 Play runs of mine (tests, the built screen, the Collect all proof, the sizes). Primary context about 45% at handoff.

## NEXT ACTION + PLAN
1. **Phone button sizes** (above). Also too small or borderline on a phone, same pass: the "?" on "Pick one!" (23 points), the map's X (43 x 40), Collect all (144 x 39). How is mine to work out; what is fixed: the PC layout, the approved art, his rule that paper grows rather than words shrinking.
2. **His looks still open** (he does Play checks): Collect all's stamps landing one after another (fixed, proven by numbers only); the pencil's tip resting inside the prize given; **Open now** on a won chest (never run).
3. Then: sound on these screens (every run of mine was muted), the desk's Rewards strip at phone size, tests after any rules change.
- HOLDS (his explicit go, each): place saves (including a fresh local copy), publish (he does it), generator calls other than Codex pictures (price first), any new mechanic or number, any change to an approved concept look. **Uploads for this screen: yes** after my account-safety look at each picture. Studio Play while he works: ask first; menus and tests only; never desktop control.
- Stop rule for reviews: one reviewer pass per new screen picture; fix its must-fix items, then show Alan with what is left listed first.

## DECISIONS & WHY (this session)
- Alan's calls (all in the decision note): "yes" to the wide chest's picture; "bigger chest is fine" after trying it; **no in-match "prize ready" note** (his "no prize ready noted" was asked back; he chose "Don't build it"); phone buttons next.
- My calls in the chest, for him to reverse: the notes sit 40 lower than the concept and only their bottom corners go behind coins (their words are near their foot; deeper needs taller notes); a dark shadow baked under each note; about 71% of the chest shows; the rays lie on the open lid at 60%; the coin spill beside the old chest is gone; the half-open pose shows coin tops.
- Method: Codex drew the chest alone; `pack_pick.py` puts it in the real screen, so its check picture IS what Studio shows (no second concept-then-pieces job). The first drawing came out mostly yellow and flat; one redraw with the faults in words fixed it.
- Collect all is one server action (`takePlaytimeAll`): the server's click budget (six quick `RoundAction`s, then one per 0.25 s) silently dropped takes sent one per stop (13 of 15 measured; 15 of 15 after).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (router; commit and push small). Memories listed at the top. Nothing visual to Alan before a reviewer or my own same-scale comparison has seen it.

## CARRY NOTES / GOTCHAS
- **Bash heredocs with an apostrophe fail here** (it bit once more): write patch scripts with the Write tool, then run them.
- **Sizes in one Play run:** `StudioDeviceSimulatorService:SetDeviceAsync` works from the Client datamodel during Play; with Fit to window the viewport is smaller than the device (750 for the 874-wide iPhone), so multiply measured sizes by device width / viewport width. Stop with `StopSimulationAsync()` in Edit.
- **Looking at a menu screen from a script:** the running menu hides any cover I show; build my own instance in the Client datamodel (`require(PlayerScripts.FlyFightPaper.PickOne).new(playerGui, api).open()`, `TreasureMap.new(...)` then `.frame.Visible = true` and `.update(player)`).
- `pack_pick.py` re-packs both upload sheets when a piece's width changes (upload `pick-1.png`/`pick-2.png` again); `.planning/playtime/pick/` is its untracked working folder (run `cut_pick.py` first).
- The notebook paper peeks about 20 pixels beside the chest's lid on both sides (it is drawn 7% wider than the concept's); Alan saw the screen and did not mention it.
- Reviewer items left from before: wheel words small on a small window; "Later" is dark on red; the slices disagree on words above or below the picture.
- `state/STATE.md` is 62 lines (limit 60). Old carries still open: the low-hole bot fix re-measure (`python tools/run_bot_matches.py 3`, background); monorail pylons most-hit; a fresh local place save (hold); Codex code jobs cannot run on this PC; `.claude/skills/player-psychology/` is still uncommitted (another session's).

## WHAT SHIPPED / OTHER QUEUED
- `9e20af603` Codex's drawing of the wide open chest, its brief and layout guide · `ebf382fe9` the picture for Alan · `fa8a39ae3` the closed and half-open poses · `6d7b381a3` "Pick one!" has the bigger, wider chest · `f768608a1` Collect all takes every prize · `4525a2f5e` sizes checked; Alan's calls · plus this handoff's commit.
- Queued: steps 1-3 above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-11-28-treasure-map-moves.md` (his yes to the picture; "After trying it": chest fine, no in-match note, Collect all, phone buttons next). `docs/playtests/2026-11-28-treasure-map-in-studio.md` (the Collect all fault and measure; the sizes table). `docs/plan/PLAYTIME-REWARDS-PLAN.md` ("The look": the wide chest, the note not to be built, sizes). `docs/systems/economy-and-shop.md` (rows for `PickOne.luau`, `TreasureMap.luau`). `docs/workshop/lessons.md` (things "inside" a drawn container; never loop a menu action from the client; sizes in one Play run). `state/STATE.md` (top bullet, the waiting line). Checker: OK.

## POINTERS
- Pictures: `.planning/playtime/pick-one-wide-chest.jpg` (approved), `pick-one-wide-chest-in-studio.jpg`, `sizes-*.jpg`. Screen: `src/client/PickOne.luau`; places: `src/client/PickOneLayout.luau` (generated). The main menu's strips: `src/client/MenuBoard.luau`. Tools, in order: `.planning/playtime/wheel_face.py`, `cut_pick.py`, `pack_pick.py`; briefs `.planning/playtime/codex-chest-wide*.txt`; Codex's sheets `assets/ui/playtime/sheets/`; upload `tools/upload_texture.py` (creator 52064999). Server: `HangarService.luau` (`takePlaytime`, `takePlaytimeAll`, `devPlaytime`), the click budget in `RoundRuntime.luau`.
