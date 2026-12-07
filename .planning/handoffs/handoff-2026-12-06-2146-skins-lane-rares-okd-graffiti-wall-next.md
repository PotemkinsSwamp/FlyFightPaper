# HANDOFF — 2026-12-06 — Skins: all four new Rares OK'd in look (Graffiti's wall still to show); none in the game yet

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=tools/art/graffiti_fit.py, tools/art/rare_sheets.py, tools/art/skin_motion.py, src/shared/SkinMotion.luau, src/client/PlaneLooks.luau, config/graffiti-fit.json, config/skin-motion.json, assets/models/planes/skins, docs/decisions
**Time:** 2026-12-06 21:46 -05:00

★ START HERE: Build Graffiti's new wall into the skin and film it. Codex's painting is already in
`assets/models/planes/skins/source/graffiti-surface.png` and the builder already uses it; nothing is rebuilt yet. Run
`python tools/art/rare_sheets.py graffiti`, then the two videos, check the words still read over the wall on the small
planes, and send Alan the videos. Done = his OK on the wall. Then put the OK'd Rares in the game (plan below).

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (his words on every
> Rare, newest at the bottom of the list); `docs/workshop/lessons.md` "Printed-sheet skins" (the list of places a skin
> change touches; the fold, wing-shift and real-metal lessons). Memories: look-at-textures-before-upload,
> send-videos-not-gifs, visual-qa-before-showing, fix-the-annoyance-only, prices-need-other-games-first.

## STATE (verify before acting)
- HEAD `9aa633498` + this handoff's commit (main), pushed by the hook. Confirm: `git rev-parse --short HEAD`. Another
  lane (beta, the propeller booster) commits to main too; `assets/models/planes/pieces.rbxmx` is its uncommitted file.
- Tests: 881 passed / 0 failed / 61 suites in muted Play, 2026-12-06 ~21:35, with the final fit. Re-run in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (docs/workshop/testing.md).
- Studio (FlyFightPaper First Fold): **not saved**; Rojo not running. Pushed by hand with `tools/studio_push.py`:
  `Shared.SkinMotion`, `Generated.SkinMotion`, `PlaneLooks`, `SkinMotion.spec`, and a new `Generated.GraffitiFit` module I
  made in Edit. `rojo serve serve.project.json` brings all of it from the repo. DevMute cleared; test models removed.
- Roblox: Treasure Map and Cherry Blossom pictures uploaded (8), all 62 recorded pictures Approved
  (`python tools/art/upload_skins.py check`). No Rare products made. Nothing for Chrome or Graffiti uploaded.
- Cost: 11 Codex pictures (~241k Codex tokens, Alan's ChatGPT plan); 1 reviewer subagent (~132k tokens); Blender local.
  One 40-minute render was waste (fixed: the video tool now blends only each letter's patch). Primary context ~65%.

## NEXT ACTION + PLAN
1. **Graffiti's wall** (above). Check: the three words read clearly over the wall on the starter and the thin swept
   wing; one independent look at most; then Alan. If the wall fights the words, darken or calm the wall, never the words
   (he OK'd the words).
2. **Treasure Map and Cherry Blossom into the game.** His go for their products is given ("Yes, make them": 199 R$, off
   sale, like the other Rares). Follow the lessons list (looks.json, commerce.json with the product numbers from
   `tools/make_products.py --only look_<id>`, product pictures, fold-cam card sheets, `skin_looks.py`, generated config,
   the Rare count in `tools/art/skin_motion_spec.py` and the Looks and Commerce specs). Done = tests pass in Play and
   both show and move on a plane through Dev: skin.
3. **Chrome** (OK'd as the first, code-drawn Chrome): safety contact sheet of its four pictures, upload, install.
4. **Graffiti** after the wall's OK: safety sheet, upload, install; then the first look at the fitted words on real
   planes in Play (several builds). They are proven only in the preview videos and by the unit test's numbers.
5. Later, only when Alan says: Legendaries, Mythicals.
- **HOLDS (Alan's go):** place saves; Robux products for Chrome and for Graffiti; any Legendary or Mythical build.
- **Stop rule:** one reviewer pass per new picture; a trade-off goes to Alan, not into another redo.

## DECISIONS & WHY (this session; his words are in the decision note)
- Graffiti's words never cross the body: a ring drawn on real planes showed the game leaves every body's raised middle
  fold bare. Words sit whole on one wing (leaning along a swept one) or on a fat body's flat top. Thin swept wings get
  the five-letter words at about 40% size; he saw that and said the writing looks good.
- Words are placed per wings + body pair because wings sit shifted (`body_heavy_mk2`) or resized (`body_heavy`) on some
  bodies; one sheet spot landed twice ("Palpper").
- Real metal for Chrome was tried in the town and dropped: flat sky-blue or grey panels. The first Chrome came back
  because he said it beat both retries; he then OK'd it.
- Products not made this session although the go came: they need the skins in the game's lists first, and the session
  was at its length limit. Roblox products cannot be deleted, so they are made once, with the install.

## CONSTRAINTS / PRINCIPLES
- Safety look before any upload; videos, not stills; one writer per file (the beta lane edits commerce.json and adds
  booster skin copies: commit only your own hunks); Codex does pictures only (lessons "Codex cannot run commands").

## CARRY NOTES / GOTCHAS
- `rare_sheets.py graffiti` redoes the whole word fit every run (about 5 to 7 minutes), even for a wall-only change.
- `src/generated/GraffitiFit.luau` is about 170 KB. Fine for now; pack it smaller if loading ever matters.
- Far planes show Graffiti with no words (layers stand still at time 0 beyond 200 studs).
- The preview paints steep faces from the sheet's SIDE view; the game leaves them bare. Trust the Studio test for folds.
- The wall painting has two overlapping orange discs: look at them once more on the safety sheet before upload.
- A stand-in picture on real planes with no upload: an EditableImage on a Decal in Edit (lessons, "Moving skin layers").
- Uploads need the Norton bundle again (certifi + `C:\ProgramData\Norton\Antivirus\wscert.pem` → `REQUESTS_CA_BUNDLE`).
- Codex pictures land in `~/.codex/generated_images/<session id>/` (session id at the top of each log).
- `.planning/skins/rares/*.mp4` are untracked; each render overwrites the last.

## WHAT SHIPPED / OTHER QUEUED
- d5ef93838 Rares third try: Codex repaints Chrome and Cherry Blossom with a few big shapes (not uploaded)
- d57885a0c Rares third try: Codex repaints Treasure Map with three big islands (not uploaded)
- d09018602 Rares third try: Codex paints Graffiti's letters and plain wall, Chrome as a plain mirror (not uploaded)
- 618c8ed82 Rares third try: Cherry Blossom repainted with blossoms spread evenly (not uploaded)
- fccf64905 Graffiti letters repainted as street graffiti, not balloons (not uploaded)
- 436696ed7 Chrome repainted as a high-contrast neutral mirror (not uploaded)
- 16a9a916a Graffiti sprays Fly, Fight, Paper letter by letter; Chrome a plain mirror with a sweeping glint; simpler Treasure Map and Cherry Blossom (not uploaded)
- d57b751dc Graffiti words keep off the body's ridge (letters there read twice on tall bodies)
- 73f8cb155 Lessons: layers on tall bodies, cutting slanted letters, graffiti not balloons, chrome contrast
- e494d9b61 Rares after review: bluer map sea, grey chrome blacks, spray haze on Graffiti letters, plainer wall (not uploaded)
- 6c5a10241 Graffiti words fitted to every plane (whole words, a new place each time); Treasure Map and Cherry Blossom pictures uploaded
- 6e6ffc748 Skins decisions: Treasure Map and Cherry Blossom OK'd; first Chrome back in the tools; Graffiti fit rules recorded
- 1db661a42 Graffiti words sit whole on paintable paper: one wing or a fat body's top, never across the body's fold
- 9aa633498 Skins: Graffiti words and the first Chrome OK'd; go for Treasure Map and Cherry Blossom products; Codex paints the graffiti wall (not built in yet)
- (+ this handoff's commit). Other commits in the span belong to the beta lane (propeller booster).
- Queued: steps 2 to 5 above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the third try, both Graffiti rules, Chrome's story, his OKs
  and the product go.
- `docs/workshop/lessons.md`: wings shifted or resized on some bodies; a Top Decal leaves steep faces bare; real metal
  cannot mirror here; graffiti letters brief; chrome contrast; cutting slanted letters; fast per-plane preview sheets;
  the EditableImage stand-in test.
- `docs/plan/SKINS-PLAN.md` (the four Rare rows), `docs/systems/planes-and-hangar.md` (SkinMotion row),
  `docs/workshop/tools.md` (`graffiti_fit.py`), `state/STATE.md` (skins line). Checker: docs OK.

## POINTERS
- Code: `tools/art/graffiti_fit.py` (measure + fit), `tools/art/rare_sheets.py` (`graffiti`, `chrome`, `cut`),
  `tools/art/skin_motion.py` (per-build sheets; `ONLY=slim,swept,heavy` for the other three builds),
  `src/shared/SkinMotion.luau` (`fit`, the `spray` kind), `src/client/PlaneLooks.luau` (`fitOf`).
- Pictures: `.planning/skins/rares-redo/review/graffiti-fitted.jpg` (six builds), `decal-on-ridge-test.png`,
  `chrome-real-metal-test.jpg`; safety sheet `.planning/skins/safety/rares-third-2026-12-06.jpg`.
- Briefs: `.planning/skins/rares-redo/make_briefs.py` (every Codex brief so far, the wall's last).
