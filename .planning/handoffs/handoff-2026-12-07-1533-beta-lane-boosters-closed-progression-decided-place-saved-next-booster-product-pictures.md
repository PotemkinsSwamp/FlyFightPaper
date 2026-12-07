# HANDOFF — 2026-12-07 — Boosters closed out, fair progression decided, place saved at version 1553; next the rebuilt boosters' product pictures

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/client/DevTools.luau, src/client/Audio.luau, config/skin-pieces.json, assets/models/planes/skin-sheet, assets/models/planes/skin-looks.rbxmx, tools/art/skin_sheet.py, docs, state
**Time:** 2026-12-07 15:33 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; Alan (2026-12-07): "focus on everything we need
before the beta". The boosters are closed out and the place is saved (version 1553, not published). Next: **new
product pictures for the three rebuilt boosters** (the shop's Robux products still show the old models), shown to Alan
as a preview first; done when he has OK'd them, they are uploaded on his go and the three products carry them. The
rest of what is left before the beta is one line in `state/STATE.md` ("Next: everything the beta needs").

> Read on demand: CLAUDE.md → AGENTS.md → this file; then [shop live plan](../../docs/plan/SHOP-LIVE-PLAN.md) step 1
> for how the other product pictures were made, and the [beta roadmap](../../docs/plan/BETA-ROADMAP.md) bars.
> Memories: assembled-preview-before-upload, look-at-textures-before-upload, skin-trail-cards-from-the-game,
> studio-not-drawing (new note on the permission guard), mute-studio-tests, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD = this handoff's commit on top of `63a44fdd5`, main, pushed by the commit hook. The skins lane commits to main too and had two uncommitted Bumblebee files at handoff (not mine). Confirm: `git log --oneline -6`, `git status --short`.
- Tests 915/915 in a muted Play after the last code change (`05c888da9`). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper; ids change, `list_roblox_studios`; "Chum-a-Chum" is Alan's other project, never touch): in Edit, DevMute clear, Rojo not running, no test rig left. **Saved to Roblox at version 1553 (Alan's go, not published).** Its by-hand scripts match HEAD (LF byte counts): DevTools 28658, Audio 29433, SkinPieces 12938, SkinShapes 7206, BotBuilds 4558, BoosterSpin 12564, BoosterMotion 17919, ChaseCamera 7189, Airstream 4345, Catalog 26483, CombatEffects 30476, BoosterSpin.spec 12437, Airstream.spec 4192; `Assets.SkinLooks` holds 2,797 looks, as the repo file. Compare before a Play check: another lane may have put its own scripts in.
- The working file on disk (`FlyFightPaper-WORKING.rbxlx`) was not saved: it still has the old looks and scripts until a File > Save to File (Alan's go).
- Cost this session: no agents, no Codex, no uploads. 3 muted Play runs (one 2-minute rig dry run, the slider check with the full tests, the cleared-looks check with the full tests), 1 screenshot, 1 place save. Primary context at handoff: about 42%.

## NEXT ACTION + PLAN
1. **The three rebuilt boosters' product pictures.** The shop live plan says the boosters' pictures "go up as they are and are replaced after their redo". Check: a preview of the three new pictures beside their neighbours for Alan; after his OK and his go, uploaded and set on the three products.
2. Then, mine, in this order unless Alan says otherwise: Roblox's rule on a second copy of a game and its data-deletion steps (look-ups, backlog J1 and the roadmap's telemetry section); a cheater plan as a how-it-works note for his OK (backlog I2); the store page last (his rule).
3. Alan's own list (in STATE.md): his open Play checks, publishing, the word "live" for the shop and one real test buy, Roblox's maturity questionnaire, the analytics key, whether the content is enough.
- HOLDS (Alan's go each): any new mechanic or number; uploads (preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan does it); going public; taking the screen while he is at the PC. Play runs to check own changes need no go (muted; never stop a Play that is not mine).
- Stop rule: no reviewer agents on in-game effects; Alan judges in his own Play.

## DECISIONS & WHY (this session)
- **Frame rate with all 12 boosting: not measured, closed on Alan's word** ("ok its good, i think we can move on"). The rig worked in a background Play (counts only: about 310 soda balls out held, up to 672 in bursts; draw calls about 480 / 810 / 1,100). The real run needs Studio in front; the app's permission guard refused my mouse nudge and bringing the window forward.
- **Alan's answers, asked once:** the two looping sounds "Both fine"; the propeller's streaks and sound "Both right"; caps under skins "Fine"; loudness slightly high, and he asked for a dev slider.
- **Loudness set by his ear with that slider: "balloon 15, prop 20, bottle 15"** = 0.15 / 0.2 / 0.15 (were 0.4 / 0.45 / 0.4), in `Audio.luau`. The slider stays (Dev > Sound > Booster loudness; `[` and `]` while flying, since the mouse steers the plane).
- **Old boosters' 15 skin copies cleared at their source** (upload record, builder's list, 30 files), not just the config: `upload_paper.py sheet meshes` rewrites the config from the record, and `sheet` would upload them again. `skin_sheet.py` keeps its 98-piece stop on purpose (a comment says why): laying out 83 pieces again would move every piece on the shared sheet.
- **Fair progression: leave today's numbers, measure in the beta** (Alan; [decision](../../docs/decisions/2026-12-07-fair-progression-measure-in-beta.md) with the pacing table). Offered and not taken: stretching the top levels, lowering the Pencil's level.
- **Place saved with four Creator Store models left in Workspace** (HorseDragoon, meme toy, ungroup pibble, Model) on Alan's word ("Save with them in"). Not mine; the one live script (the toy's) was read and is harmless. Whose they are is not known.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plan-before-building-features; assembled-preview-before-upload; look-at-textures-before-upload; prices-need-other-games-first; alan-does-play-checks; mute-studio-tests; no-surprise-desktop-control; dev-button-not-workspace-switch.

## CARRY NOTES / GOTCHAS
- AAR: the frame-rate step was planned as one run and took a dry run, a question and two refused actions before Alan closed it. Cause: answering a question puts the Claude app in front of Studio, and the guard refuses the nudge and the window call. Next time: he runs `tools/keep_screen_awake.ps1`, sends "go", then clicks Studio (lessons.md and the studio-not-drawing memory). The rest went as planned and cheaply.
- My reply to Alan mid-session counted "three muted Plays" when two had run; the count in STATE above (3 at the end) is the right one.
- Roblox still has the old booster models' uploads and the old 15 copies' uploads; the old models' source files stay in `assets/models/planes/set/` and `paper-set/` (not in the game).
- The Roblox products for the three boosters are not renamed yet (with the sale, Alan's go).
- Not checked this session: the Propeller Booster under a skin after the clearing (no Propeller plane was in the check match; its four copies were not touched). Still open from before: shape skins (Hot Rod) with the new boosters; the airstream at 16:9 and phone size.
- Windows' virus guard refused one new PowerShell script (window queries through `Add-Type`); the older `win.ps1` with the same calls runs.
- Throwaway helpers, if the temp folders survive: `C:\Users\gutie\AppData\Local\Temp\claude\s\579189411597\scratchpad` (`push.py` puts repo scripts into Studio's Edit copy, the boost rig `patch_bots.luau` / `join.luau` / `boost_client.luau` / `boost_server.luau` / `read.luau`) and `...\s\127067913582\scratchpad` (`win.ps1`, `tests.luau`). `push.py` / `sync.py` have now been rebuilt or reused in six sessions: if it has to be written again, make it a tool with a `tools.md` row.
- The Codex second look at the receipt code never happened (Codex's file readers are broken on the new PC; shop live plan step 4).

## WHAT SHIPPED / OTHER QUEUED
- d9b48383c Boosters: Alan's answers in; a Dev menu slider to set each booster's loudness by ear; frame rate with 12 boosting not measured on his word
- cc0e1a2da Booster sounds turned down to Alan's ear: balloon 0.15, propeller 0.2, bottles 0.15
- 05c888da9 Old boosters' 15 skin copies cleared (450 stored looks fewer); skins still dress the new boosters (tests 915)
- 57b354101 Fair progression: pacing test run on today's numbers and put to Alan
- 91b30547e Fair progression decided (Alan): leave today's numbers and measure in the beta; what is left before the beta listed in STATE
- 63a44fdd5 Place saved to Roblox at version 1553 (Alan's go, not published)
- (this handoff's commit: the handoff and LATEST.)
- Queued, needs Alan's go: the booster pictures' upload, renaming the three products, File > Save to File, publishing.

## KNOWLEDGE UPDATED
- [Booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md): his answers, his loudness numbers, the frame rate not measured with the rig's counts, the cleared copies, the save. New decision note: fair progression (listed in the decisions README).
- `sound-and-effects.md` (loudness and the slider), `menus-and-hud.md` (dev menu's Sound row), `planes-and-hangar.md` and `performance.md` (where the boosters stand), `tools.md` (`skin_sheet.py`), `BETA-ROADMAP.md` (fair progression done; everything-working row), `skin-sheet/README.md`.
- `lessons.md`: the 12-planes-boosting rig; the permission guard and the front window; taking a skin copy out at its source.
- STATE.md rewritten lines: boosters, what is left before the beta (59 lines). Memory: studio-not-drawing updated. Checker: OK (351 pages).

## POINTERS
- `src/client/DevTools.luau` (`loudness`, the Sound category), `src/client/Audio.luau` (`Audio.audition`, `Audio.level`, the `boost*` rows).
- `docs/plan/SHOP-LIVE-PLAN.md` (step 1: product pictures; `tools/art/product_icons.py`, `tools/make_products.py`, `.planning/products/`), `config/commerce.json`.
- `tools/pacing.py`; `docs/plan/RELEASE-BACKLOG.md` (I2, J1 to J3, E4).
