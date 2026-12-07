# HANDOFF — 2026-12-07 — Skins: all four new Rares are in the game (Rare tier at 12); a Rare's underside does not move

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=tools/art/rare_sheets.py, tools/art/skin_motion.py, tools/art/skin_motion_spec.py, tools/art/product_icons.py, config/looks.json, config/commerce.json, config/skin-motion.json, assets/models/planes/skins, src/first/UIAssets.luau, docs/decisions, docs/playtests
**Time:** 2026-12-07 00:35 -05:00

★ START HERE: Make every Rare's moving layers show on the plane's underside too. Alan in Play: "for chrome the bottom
has no animation only the top so it ruins the chrome effect, all skins suffer from that actually". Only Holographic has
the second, down-facing set today (`src/client/PlaneLooks.luau`, `layersOn` and `place`). Done = in Play, Chrome and
the other Rares move underneath as on top, tests pass, the cost in a match is measured, and Alan has seen it.

> Read on demand: AGENTS.md → this file; `docs/playtests/2026-12-07-four-new-rares-first-play.md` (his two notes);
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (his words on every Rare, newest at the bottom of the
> list); `docs/workshop/lessons.md` "Printed-sheet skins" and "Moving skin layers". Memories:
> effect-beats-before-building, look-at-textures-before-upload, send-videos-not-gifs, fix-the-annoyance-only.

## STATE (verify before acting)
- HEAD `55e84f93f` + this handoff's commit (main), pushed by the hook. Confirm: `git rev-parse --short HEAD`. The beta
  lane (boosters) commits to main too and edits `commerce.json`, `pieces.rbxmx`, `upload_paper.py`: commit only your own
  files, by name.
- Tests: 902 passed / 0 failed / 62 suites in muted Play, 2026-12-07 ~00:15, with all four Rares in. Re-run in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (docs/workshop/testing.md).
- Studio (FlyFightPaper First Fold): **saved to Roblox as version 1526** (Alan's go, 2026-12-07; not published). Rojo not
  running; scripts were copied in with `tools/studio_push.py`, the four skins' SkinLooks folders built in Edit to match
  `assets/models/planes/skin-looks.rbxmx`. DevMute cleared; no test models left.
- Roblox: all 93 skin pictures Approved (`python tools/art/upload_skins.py check`). Products made off sale at 199 R$:
  Treasure Map 3740992273, Cherry Blossom 3740992304, Chrome 3741025359, Graffiti 3741025368. Fold-cam card sheets
  re-uploaded twice (the "53 looks" set is live in `UIAssets.foldCards`; its three new sheets were "Reviewing" when
  last read, not re-checked).
- Cost: 4 Codex pictures (~95k Codex tokens, Alan's ChatGPT plan); 2 Sonnet reviewer passes (~120k and ~115k tokens);
  Blender renders local, about 10 film rounds of 7 to 10 minutes. Primary context at handoff about 80%.

## NEXT ACTION + PLAN
1. **Undersides move** (above). Before building, write the beats back to Alan and get his yes
   (effect-beats-before-building). My default, his to reverse: flowing layers go on every Rare's underside; pictures
   with words (Graffiti's words and puffs, Comic Book's POW, ZAP, SLAM) stay on top only, since they would read
   backwards from below. A down-facing Decal needs its picture and glow made ahead (`tools/art/skin_looks.py`).
2. **The slow load.** His join's loading screen closed at 29.5 s against about 13 s; all the extra time was the "town
   shapes" step. Join again, read `LoadLog.recent()` (Server, or the `LoadTimes` DataStore key `recent` in Edit). Normal
   again = note it and move on; still slow = find the cause.
3. **Graffiti in Play on other builds.** One frame on the starter plane showed a patch of cloud on the left wing's outer
   strip, apart from the rest. Check a few wings + body pairs through Dev: skin; measure a match with several Graffiti
   planes (26 layers a plane, 312 Decals on the starter plane).
4. Look at the four new cards in the Skins tab (not opened this session) and Cherry Blossom's glow on the desk.
5. Later, only when Alan says: Legendaries, Mythicals.
- **HOLDS (Alan's go):** any Legendary or Mythical build; any new Robux product; a further place save; publishing.
- **Stop rule:** one independent look per new picture; a trade-off goes to Alan, not into another redo.

## DECISIONS & WHY (this session; his words are in the decision note)
- Graffiti's first new wall (dark concrete) was turned down: "more like a concrete skin". He picked bright wall A
  (outlined shapes) over B (soft colour bands). The letters got a dark sprayed shadow so they read on bright paint.
- The spray took four tries. What he wanted: a cloud that hides the word, **stays put**, and disappears from left to
  right. Built as one puff a letter cut from one word-shaped cloud; no sliding or sweeping code is left.
- The three words now take 15 s a round (was 12), so each finished word still shows for a moment.
- Two safety repaints before upload: two round orange blobs beside an arrow into a ring (first wall), and one of two
  matching teal zigzags (wall A). Both were flagged by my look and an independent one.
- Card and product pictures for Graffiti show the wall with "Fly" on it; Treasure Map's show the path, compass and X.

## CONSTRAINTS / PRINCIPLES
- Safety look on the flat sheet before any upload; videos, not stills; one writer per file; Codex does pictures only
  (lessons "Codex cannot run commands"); products cannot be deleted, make them once with the install.

## CARRY NOTES / GOTCHAS
- A picture-only change to Graffiti: `FIT=saved python tools/art/rare_sheets.py graffiti` (seconds; the full fit is 7
  minutes). Two films at once: `TAG=<name>` on `skin_motion.py` gives each its own file name.
- Studio's screen capture lands 3 to 5 seconds after the call returns: time a moving skin's frame with that in mind.
- A new skin's SkinLooks folder with Rojo off: write a Luau builder from `skin-looks.rbxmx`, push it to a temp
  ModuleScript with `studio_push.py`, `require` it in Edit, destroy it (cloning an old Rare's folder keeps the creases).
- Each new skin moves every fold-cam card after it: `cards.py pack`, upload sheets 2 to 4, ids in `UIAssets.foldCards`.
- Uploads need the Norton bundle (certifi + `C:\ProgramData\Norton\Antivirus\wscert.pem` → `REQUESTS_CA_BUNDLE`).
- `tools/art/product_icons.py` now reads its config files as UTF-8 (it failed on this PC without it).
- Far planes show Graffiti with no words (layers stand still at time 0 beyond 200 studs).
- The working file `FlyFightPaper-WORKING.rbxlx` is behind Studio; it only changes with File > Save to File.

## WHAT SHIPPED / OTHER QUEUED
- c66cf64f6 Treasure Map and Cherry Blossom skins in the game: Skins tab, Skin chests, 199 R$ products off sale, fold-cam cards redone
- 5a3fdd58f Chrome's four pictures passed the safety look and are uploaded
- 870ca424b Graffiti's new wall is built into the skin
- 217cfa0f7 Graffiti wall repainted by Codex for safety: one orange swoosh, no arrow at the ring
- c93148db3 Graffiti skin wears the safety-repainted wall; lessons on judging a painted sheet flat
- 6583815a5 Graffiti wall turned down as too much concrete; Codex paints two bright walls to pick from
- dd7743fa6 Graffiti letters get a dark sprayed shadow; two bright walls filmed for Alan's pick
- 173fbf4a2 Skins notes: Graffiti's concrete wall turned down, two bright walls waiting for Alan's pick
- a76fdc53a Wall A picked for Graffiti; Codex straightens one of its two teal zigzags for safety
- efea1ef2b Graffiti: wall A on the skin; a paint cloud sweeps along each word (first try)
- 8a9276ab0 Skins notes: wall A picked, smoother spray filmed
- b55100748 Graffiti words come on as a sprayed tag: a paint cloud hides the word, then thins away (second try)
- 13ffcd55d Graffiti cloud reveal: review stills
- 8842c1e72 Graffiti's paint cloud travels left to right across the word (third try)
- 3866e7f67 Graffiti travelling cloud: review still
- a44c7de51 Graffiti's paint cloud stays put and disappears left to right, one puff a letter (OK'd)
- e0f95b536 Graffiti dissolving cloud: review still
- ed6ede6b4 Graffiti OK'd by Alan; its 27 pictures passed the safety look and are uploaded
- 8fef72d4f Chrome and Graffiti skins in the game; the Rare tier is at 12
- 7c939cfd1 Place saved to Roblox with the four new Rares' looks (Alan's go; not published)
- 55e84f93f Playtest note: a Rare's underside does not move; one slow load measured
- (+ this handoff's commit). Other commits in the span belong to the beta lane (boosters).
- Queued: steps 1 to 5 above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: every round on Graffiti's wall and spray in his words, his
  OK, the two product gos, what was installed.
- `docs/playtests/2026-12-07-four-new-rares-first-play.md` (new) and its line in the playtests README.
- `docs/workshop/lessons.md`: judge a painted sheet flat as Roblox's reviewers see it; "calmer and darker" gave a
  concrete skin; picture-only Graffiti changes need no word fit.
- `docs/workshop/tools.md`: `FIT=saved` and `TAG` on the two skin tools.
- `docs/plan/SKINS-PLAN.md` (status line, the four Rare rows), `docs/systems/planes-and-hangar.md` and
  `docs/plan/BETA-ROADMAP.md` (12 Rares), `state/STATE.md` (skins line, his playtest). Checker: docs OK.
- Memory added: effect-beats-before-building.

## POINTERS
- Code: `tools/art/rare_sheets.py` (`graffiti()`: wall, letters, puffs, timings), `tools/art/skin_motion.py` (films),
  `src/shared/SkinMotion.luau` (the `spray` kind, unchanged from the session's start), `src/client/PlaneLooks.luau`
  (`layersOn`, `place`: the underside copy Holographic has).
- Pictures: `.planning/skins/rares/graffiti.mp4` and `graffiti-slim-swept-heavy.mp4` (the OK'd films),
  `.planning/skins/rares-redo/review/graffiti-cloud-reveal.jpg`, safety sheets `.planning/skins/safety/chrome-2026-12-06.jpg`
  and `graffiti-2026-12-07.jpg`.
- Briefs: `.planning/skins/rares-redo/make_briefs.py` (every Codex brief; the bright walls and both safety repaints last).
