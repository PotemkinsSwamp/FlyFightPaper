# HANDOFF — 2026-12-06 — Skins: 8 new Commons in the game; painted Rares turned down as too busy, third try next

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=config/looks.json, config/commerce.json, config/skin-motion.json, tools/art/rare_sheets.py, .planning/first-minutes/fold-cards, src/first/UIAssets.luau, assets/models/planes/skins, docs/decisions
**Time:** 2026-12-06 13:20 -05:00

★ START HERE: Third try at the four Rares. Treasure Map, Chrome and Cherry Blossom keep their idea and movement but get
simpler paintings (a few big shapes, readable from the chase camera). Graffiti becomes the words "Fly", "Fight", "Paper"
sprayed on letter by letter (Alan's pick). Done = a video of each sent to Alan and his OK; then safety look, upload, install.

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (his words on both
> turn-downs and the letter-by-letter rule); `docs/workshop/lessons.md` "Printed-sheet skins" (the list of places a skin
> change touches; painted-Rare method; too busy at plane size). Memories: plan-before-building-features,
> visual-qa-before-showing, send-videos-not-gifs, look-at-textures-before-upload, ask-what-his-problem-is.

## STATE (verify before acting)
- HEAD `7907c5e21` + this handoff's commit (main), pushed by the hook. Confirm: `git rev-parse --short HEAD`.
- Tests: 879 passed / 0 failed / 61 suites, muted Play, 2026-12-06 ~03:30, after the Commons install. Re-run in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (docs/workshop/testing.md).
- Studio (FlyFightPaper First Fold): Rojo was NOT running; I pushed changed scripts with `tools/studio_push.py` and made
  the 8 Commons' SkinLooks folders in Edit (clones of jungle_camo with the new ColorMap). **Not saved** (Alan's go; he
  did not answer the save question). `rojo serve serve.project.json` puts them back from `skin-looks.rbxmx` anyway.
  DevMute cleared. Studio's `Shared/UIAssets` had an old full copy (synced to the repo's 3-line stub).
- Roblox: 8 `look_<id>` products made off sale at 49 R$ (ids in config/commerce.json); 4 fold-cam card sheets uploaded
  and Approved (ids in src/first/UIAssets.luau). Nothing Rare uploaded.
- Cost: 1 reviewer subagent (Opus, ~142k tokens, then resumed ~165k for the re-check); 13 Codex picture jobs (9k-33k
  Codex tokens each, ~220k total, Alan's ChatGPT plan); Blender renders local. Primary context at handoff ~50%.

## NEXT ACTION + PLAN
1. **Graffiti letters plan first** (memory plan-before-building-features): a how-it-works note to Alan before code. His
   pick: each letter puffs in with spray mist ~0.3 s after the last, the word holds ~2 s, fades, next word elsewhere.
   Check the game's layer kinds (`flash`/`snap`/`slam` in config/skin-motion.json, src/shared/SkinMotion.luau) can stage
   ~13 letter layers, and their cost on 12 planes, before promising it. Letters painted by Codex alone on a see-through
   sheet (words are now allowed for Graffiti; still no symbol-like shapes).
2. **Treasure Map, Chrome, Cherry Blossom repainted simpler** (`.planning/skins/rares-redo/make_briefs.py` holds every
   brief so far; add new ones there). Rebuild with `python tools/art/rare_sheets.py <id>`, video with
   `python tools/art/skin_motion.py <id>` (Chrome stacked over Holographic). One reviewer pass, then Alan.
3. After his OK: safety contact sheet (old one: `.planning/skins/safety/rares-redo-2026-12-06.jpg`), upload
   (`tools/art/upload_skins.py <id>`, his standing go after the safety look), install like the Commons (see lessons list).
4. Later, only when Alan says: Legendaries, Mythicals.
- **HOLDS (Alan's go):** place saves; any Roblox products for the Rares (`tools/make_products.py --only look_<id>`);
  Legendary or Mythical builds. **Stop rule:** one reviewer pass per new picture; if what's left is a trade-off, show Alan.

## DECISIONS & WHY (this session; his words in the decision note)
- Products for the 8 Commons made now (Alan's yes): the Looks test requires every skin to have a real product.
- Real metal shine for Chrome dropped: Lighting keeps Roblox's default Sky, so metal would mirror blue sky and clouds,
  which he turned down. The mirror is painted.
- Graffiti's outlined stars were removed (reviewer: close to a pentagram). Mirror-tiled Chrome layers removed (zebra
  look, paired hooks: moderation risk).
- Painted redo turned down: "now there is too much detail" (Treasure Map, Chrome, Cherry Blossom).

## CONSTRAINTS / PRINCIPLES
- Safety look before any upload (two bans); videos not stills; one writer per file (the beta lane edits commerce.json:
  commit only your own hunks); Codex: picture jobs only (lessons "Codex cannot run commands").

## CARRY NOTES / GOTCHAS
- Codex pictures land in `~/.codex/generated_images/<session id>/` (use `~`, not `$USERPROFILE`, in Git Bash).
- Uploads/Open Cloud need the Norton bundle: certifi + `C:\ProgramData\Norton\Antivirus\wscert.pem` → `REQUESTS_CA_BUNDLE`.
- `cut()` needs `join` ~14 for spray specks; pick pieces by shape, not order (the needle is the smallest by area).
- A new skin moves every fold-cam card after it: `cards.py pack`, upload, update `foldCards` (lessons list).
- The sheets' unused top/left margin shows stretched pixels; no plane samples there.
- `.planning/skins/rares/*.mp4` are untracked; the first-try videos were overwritten.

## WHAT SHIPPED / OTHER QUEUED
- a1fa33176 Eight new Common skins in the game: Skins tab, Skin chests, products off sale, fold-cam cards redone
- 5a6d419a4 Four Rares repainted by Codex (Treasure Map, Chrome, Cherry Blossom, Graffiti); not uploaded
- 49fe0d281 Rares second pass after review: Chrome gets warped colour and no mirrored tiling, Graffiti sprayed only, Cherry branches and bigger petals
- 7a996a4fc Rares third pass: Graffiti without stars, softer Chrome glints, smaller deeper-pink petals, stronger X pulse
- ccb47f560 Skins decision: Alan turns down the painted Rares as too busy; Graffiti sprays Fly, Fight, Paper letter by letter
- 7907c5e21 STATE: Rares turned down as too busy; Graffiti words next
- (+ this handoff's commit). Other commits in the span belong to the beta lane and a boosters lane.
- Queued: Rares third try (above); Legendaries/Mythicals (Alan's call, not yet).

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: status, both turn-downs, letter-by-letter rule.
- `docs/workshop/lessons.md`: the full list of places a skin change touches; painted-Rare method (cut/stamp/scatter);
  real metal reflects the default sky; painted Rares too busy at plane size.
- `docs/plan/SKINS-PLAN.md` (16 Commons; Rare rows), `RELEASE-BACKLOG.md` H10, `BETA-ROADMAP.md`,
  `docs/systems/planes-and-hangar.md` (16 Commons), `state/STATE.md` (skins bullet). Checker: docs OK.

## POINTERS
- Code: `tools/art/rare_sheets.py` (`cut`, `stamp`, `alone`, `scatter`, four Rares), `tools/art/skin_motion.py`,
  `.planning/first-minutes/fold-cards/cards.py` (`SKIN_PRINTS`, `pack`), `tools/art/product_icons.py`.
- Turned-down paintings: `assets/models/planes/skins/source/{treasure_map,chrome,cherry_blossom,graffiti}-*.png`.
- Reviewer frames: `.planning/skins/rares-redo/review/`.
