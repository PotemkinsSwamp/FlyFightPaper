# HANDOFF — 2026-12-11 — Noob Blade: ten guns, their shots and sounds are in the game; trail and the noob's break-apart are OK'd, not built

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client (FireShot, NoobGuns, Audio, CombatEffects, SkinShapes, DevTools, LaunchThrow, PlaneDeaths, DeskHangar), src/shared/SkinFit, src/server/CombatService, config/skin-shapes.json, config/looks.json, docs/plan/BETA-TESTER-REWARD-PLAN.md
**Time:** 2026-12-11 20:34 -05:00

★ START HERE: finish the beta testers' reward skin, the Noob Blade. First run the unit tests in a muted Play (the last two commits were never run: Alan was in Play). Then build two things Alan has already said yes to: the noob breaking apart when the skin is folded (four beats below) and the trail (look like the two concept pictures, his item rule below). Done when he has watched both in Studio and says they are right.

> Read on demand: AGENTS.md → this file → `docs/plan/BETA-TESTER-REWARD-PLAN.md` (every ruling, in his words; the "Where it stands" bullets from "Shots and sounds built" down are this session). Memories: effect-beats-before-building, trail-live-workshop, real-roblox-models-for-old-roblox, no-two-weapons-one-sound, creator-store-first, effects-are-3d-shown-in-3d, skin-animations-show-in-the-hangar, play-runs-to-check-are-authorized, mute-studio-tests, studio-play-is-shared.

## STATE (verify before acting)
- HEAD `1e35e3575` (main) plus this handoff's commit; local == GitHub (the commit hook pushes). Confirm: `git rev-parse --short HEAD`.
- Tests: 934 of 934 passed at `5f4ba87ec`. **Not re-run after `51885c545`, `ddbd81bf4`, `1e35e3575`** (Dev buttons were exercised in Play; the fold sounds and the `mystery` id were only re-read by eye). Re-run in Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (id `89444281-9943-4274-8072-5a666c1a07f7`): Alan was in Play when this was written (looking at free Tix models, trying the Dev sound buttons). `DevMute` is off. Nothing of Claude's is left in the place. Rojo was serving on 127.0.0.1:34872 from this session's shell; it dies with the session: start it again (`rojo serve serve.project.json --address 127.0.0.1 --port 34872`) and ask Alan for his one Connect click if the plugin dropped.
- No place save and no publish this session: the published game has none of this. One upload, on his go: picture `84179323601717` (drawing A), in Roblox's review when uploaded.
- Cost: no agents. One Codex picture job (42,596 Codex tokens, his ChatGPT plan). Studio screenshots, three short muted Play runs, one 30 s recording. Primary's context about 42% at handoff.

## NEXT ACTION + PLAN
1. **Tests**, then look at the hangar's Noob Blade sheet in Play: the "?" should now be drawing A (if Roblox's review is still running it may be blank; say so).
2. **Noob breaks apart on a fold** (beats OK'd, "yes on the noob"): (1) the oof; (2) the sword crumples into the paper ball as every plane does; (3) at the same moment the noob comes apart into his six pieces, popping a little apart and tumbling; (4) the pieces fall with the ball at its speed in a loose cluster and vanish when it does. Check: watched by Alan in Studio (a Dev button that folds you is in the Dev menu's Match page).
3. **Trail** (concept OK'd: "that concept image looks fine ... make it look like that"): pink Roblox sparkles thick at the pommel; mainly Tix tickets, fluttering; old Roblox items floating in it, "a collection ... randomly rotating through", never two of the same in sight, "2 to 3 at a time in the trail before they fade out and another one comes out". Tix: Alan found free Creator Store models (ids in the plan); insert "TIX" `777737698`, read it, look at its picture, show it to him, use it if clean. Items' real mesh and picture ids are in the plan. Check: he watches it live and tunes amounts with you; its hangar picture is built in the same change (the hangar window draws no particles).
4. Then, from the plan's Open list: his ear on the sound levels (Dev > Sound buttons), his look at the nine guns not yet fired in a real flight, the line's wording, goals, capsule arrival, the badge.
- **HOLDS, his explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **Guns are kits of real old Roblox tools, one per weapon**, not Blender models (his ruling). Each fires that tool's own shot, read from the tools' scripts; sounds are each tool's own, not one click for all (his yes).
- **The Crayon's ball is 1.0 stud**: it is the shot, so it is the hit ball's size.
- **Oof plays when the Noob Blade IS folded; the sword slash when its pilot folds someone.** This replaced "oof when you fold someone" (his ruling, same day).
- **Two weapons on one recording always differ in pitch** (his rule): Staple 1.4 against Paperclip 0.7, three clicks, two whooshes.
- **The server's hit event now carries the weapon id** so the right hit effect is drawn. No damage, speed or hit shape changed.
- **Bots cannot wear a Secret**: they draw only from the four tiers in `bot_tiers`; a test refuses "secret" there.
- **Drawing A** (same angle, the noob a lump on the handle) is the hidden skin's picture: his pick over B and over a new Codex picture.
- A paintball's splat only marks the spot for a second; the game's own spitball splatter does the sticking. Told to him, not objected to.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits (never buy, never publish publicly, never show keys). Global CLAUDE.md (plain words, bad news first, handoff last).
- Old Roblox things are the real Roblox thing or built on it, never redrawn (real-roblox-models-for-old-roblox); free Creator Store models first, scripts read before use (creator-store-first).
- Effects: beats written back and a yes before building; shown in 3D, in Studio, with a Dev button (watch-in-studio-not-films, dev-button-not-workspace-switch).

## CARRY NOTES / GOTCHAS
- Sound levels are Claude's numbers except his three notes (Staple and Paperclip halved, Thumbtack 10% quieter); none re-heard by him after the change.
- Muzzle and centre points of the ten kits in `config/skin-shapes.json` are estimates, never checked with markers.
- Only the Crayon was fired in a real flight; the other nine shots were staged in Play (`.planning/secret-skins/guns/shots-in-game.jpg`).
- The autopilot test flight crashes within seconds; no usable film exists. `FlightAction` "loadout" with a weapon name (e.g. "crayon") sets a test loadout at the desk; `RoundAction` "devSkin" "noob_blade" dresses the plane.
- Codex's concept pictures draw the craft and noob wrong (stand-ins); only the trail in them is approved.
- `tools/art/hero.py.old` and `.claude/skills/player-psychology/` are untracked and not this lane's.

## WHAT SHIPPED / OTHER QUEUED
- `9db021286` Crayon ball half-size picture · `ace3865a9` plan: half size · `fc6715698` three sizes shown · `7e73d4e52` Crayon 1.0 stud, Alan's pick
- `543e1f74b` Noob Blade guns in the game: ten kits of the real old Roblox tools
- `7b5aa9eb9` Hidden Secret's crayon drawing: two tries with the noob
- `8f2413bb2` Shots and sounds: each weapon fires its old tool's shot and sound; shot piece leaves the gun
- `5f4ba87ec` Head stays round in throw, fold and desk photo; laser sounds halved and pitched apart; no-Secret-bots test
- `1af5b05a1` Trail: the real Roblox items found · `51885c545` Dev menu sound buttons; trail concept pictures
- `ddbd81bf4` Oof when folded, sword slash when folding; trail concept OK'd · `1e35e3575` Drawing A uploaded and set; break-apart beats OK'd; free Tix models noted
- Queued (not started): the break-apart, the trail, the plan's Open list. A place save (his go) is needed before any of it reaches the published game.

## KNOWLEDGE UPDATED
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: every ruling and build of this session, with asset ids.
- `docs/systems/planes-and-hangar.md`: `NoobGuns.luau` and `FireShot.luau` rows (per-weapon guns, old shots, shot piece). `docs/systems/sound-and-effects.md`: the Dev menu's Noob gun buttons and `Audio.hold`.
- `docs/workshop/lessons.md`: four lessons (plane copies keep meshes; old Roblox sounds and items load; search community 3D models before saying none exists; checking drawn shots and Dev rows from the Studio tool).
- No new decision note: the rulings live in the plan and its decision page (one place each). Checker: `docs OK: 383 pages reachable`.
- Memory: new `no-two-weapons-one-sound`; `creator-store-first` gained the Tix lesson.

## POINTERS
- Plan and rulings: `docs/plan/BETA-TESTER-REWARD-PLAN.md`. Decision: `docs/decisions/2026-12-10-beta-tester-reward-noob-blade.md`.
- Pictures: `.planning/secret-skins/trail/` (two concepts, `real-items.jpg`, `prompt-trail.txt`), `guns/shots-in-game.jpg`, `guns/guns-in-game.jpg`, `mystery/noob-blade-mystery-a.png`.
- Code: `src/client/FireShot.luau` (`OLD`), `NoobGuns.luau`, `NoobRider.luau` (the six pieces to break apart), `PlaneDeaths.luau` (the fold's paper ball), `Audio.luau` (`old_` rows, `Audio.hold`), `config/trails.json` and the trail code for the trail.
