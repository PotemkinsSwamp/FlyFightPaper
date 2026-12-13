# HANDOFF — 2026-12-13 — Buy notes done, chest badge built and uploaded; next: the fold cam's gun card as the buy moment

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/PartBuyNote.luau, src/client/HangarCustomize.luau, src/client/ShopScreen.luau, src/client/HangarChests.luau, src/client/DevTools.luau, src/client/FoldCam.luau, src/server/RoundRuntime.luau, src/shared/LooksRules.luau, src/first/UIAssets.luau, assets/ui/shop, docs
**Time:** 2026-12-13 16:36 -05:00

★ START HERE: The goal is a finished beta. Alan picked A for the fold cam: when the gun that folded you is a paid part you don't own, its card in the fold cam box becomes the buy moment (grows, a loud layered "Folded by this!" sticker in the chest badge's style, a little wobble, its Buy strip becomes **Buy now** opening `PartBuyNote` directly). Open by having Codex draw 2-3 looks of it on a real fold cam screenshot (Claude runs Codex itself, never Alan), show Alan, then build his pick from its layers. Done when he says the built one looks right in Play.

> Read on demand: AGENTS.md → this file; then only what the step touches (`src/client/FoldCam.luau` `buy()` and the gun card, `docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md` last entry). Memories: offer-pieces-catch-the-eye, codex-prompts-alan-runs (I run Codex), concept-pieces-from-codex-sheets, visual-qa-before-showing, mute-studio-tests, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD `cd5f7d1ff` plus this handoff's commit, on main; the hook pushes the GitHub copy. Confirm: `git rev-parse --short HEAD`.
- Tests: 949 of 949 in Play at `ce584be42` (new: each chest's pitch line). Later commits are client screens and one dev path. Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (place 132768925825316): Edit, Rojo connected (reconnected this session through the Rojo widget's Connect, no mouse), DevMute off, no device simulation, nothing of mine in the place. Workspace PhysicsSteppingMethod = Fixed, confirmed by Alan in Properties.
- Not saved to the place, not published since Alan's own save. Uploaded on his go: chest badge layers `102576750433871` (white back) and `119504448217936` (red).
- Cost: no Claude helpers; three Codex picture jobs (about 34k Codex tokens each, Alan's plan); about 15 short muted Plays. Primary's context at handoff: about 85%.

## NEXT ACTION + PLAN
1. Fold cam gun card as the buy moment (his pick A): Codex looks first (2-3, on a real fold cam capture; `Dev > Match > Fold cam` folds you for one), his pick, then build from layers; check PC and phone in Play.
2. Then the next item on `docs/plan/BETA-ROADMAP.md` section 1b (check each against git log first).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC (my own muted Play checks are authorized).

## DECISIONS & WHY (this session)
- **Shark's fin through walls: left as it is** (Alan: "it's fine if it goes through walls"); his 2026-11-18 fairness rule.
- **"Not enough Paper" on the buy note's paper** (he hates the sticky note: "I really hate it", layers with no depth). `PartBuyNote.short`. His look: "looks good".
- **Chests show their best prize** (his pick A of three on chest value): "1 in 5 RARE!" / "Worth 160 R$" (punchy: "too robotic" as a sentence), at Roblox's price for that player; most valuable prize with at least a 1-in-5 chance, chance rounded down. Badge = Codex concept A (red die-cut sticker, white wavy rim), built from its two paper layers ("it's a layered picture"), on each card's top-right corner, tilted, wobbling; names moved down. His look: good. Decision: `docs/decisions/2026-12-13-chests-show-their-best-prize.md`.
- **The Blue Ribbon skin chest is no deal on average** (292 R$ prize for 295): told him; a price change is his call, not asked again.
- **Codex is mine to run** (Alan, sharply: "Stop asking me"): pictures via `codex exec` from a scratch folder; never hand him a prompt to paste unless he asks for one.
- **Dev > Match > Fold card** folds you with the lowest-level paid gun you don't own and skips the fold cam so the desk card shows (fixed after a crash: see lessons).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and the holds above. design-theory checklist on full-size crops before Alan sees a screen; player-psychology for offers. Offer pieces: their own look and movement, on their card's paper, our own star art only (`assets/ui/shop/ready/tab-star.png`, `assets/ui/results/ready/gold-star.png`), no smear stickers, no sticky notes.

## CARRY NOTES / GOTCHAS
- The fold card (FoldOffer) shows only when there is no fold cam; with one, FoldCam's gun card Buy strip opens the Hangar. That is what pick A changes.
- Picture jobs: `codex exec --skip-git-repo-check -s read-only -C <scratch> -i <refs> - < prompt.txt`, then the newest file in `~/.codex/generated_images/`. Codex code jobs from my shell still fail (memory codex-code-jobs-broken-new-pc).
- Studio stand-in pictures: `%LOCALAPPDATA%\Roblox\Versions\version-1c723b482cbb4ba4\content\textures\<folder>\` → `rbxasset://textures/<folder>/<file>.png`; delete after (done for the badge).
- The shop on a 736x414 phone is small everywhere (cards' own words included): not mine to fix unasked; mention if he raises it.
- Still owed from earlier handoffs: see the 2026-12-13 0101 handoff's carry list (unchanged); the one 1.6 s freeze is still open.

## WHAT SHIPPED / OTHER QUEUED
- `5b6f60d58` Not enough Paper note on the buy note's layered paper; Dev > Match > Fold card; Shark fin left as it is
- `ce584be42` Chests show their best prize and what it is worth: a value sticker on each shop chest card and a slip over Buy with Robux
- `5bc3616d1` Chest badge words short and punchy; three trial looks behind a Dev row; a Codex prompt for its concept pictures
- `e38d35784` Chest badge: three concept options from Codex (sticker, swinging tag, folded ribbon)
- `3b7308e3d` Chest badge A built: a red die-cut sticker on each chest card's corner (Studio stand-in)
- `751cf3b5f` Chest badge A built from its two paper layers, each with its own shadow; Studio stand-ins until uploaded
- `c06b4dd0e` Chest badge note: the two layers are the stand-ins to upload
- `bd823032c` Chest badge layers uploaded (Alan's go) and in the game
- `438e86a3e` Dev > Match > Fold card works: the paid gun is found by its own id
- `cd5f7d1ff` Alan's pick: the fold cam's gun card becomes the buy moment
- Queued, his go: nothing beyond pick A's build.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-13-chests-show-their-best-prize.md` (new, indexed): wording, badge A, his notes, the Blue Ribbon caveat.
- `docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md`: his pick A for the gun card.
- `docs/decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md`: his look at the buy note; "Not enough Paper" rebuilt.
- `docs/decisions/2026-11-14-shape-skin-model-sheets.md`: fin stays (his word again).
- `docs/systems/economy-and-shop.md`, `menus-and-hud.md`, `planes-and-hangar.md`: chest badge, fold card dev row, the note.
- `docs/plan/BETA-ROADMAP.md`: Shark fin struck; Fixed confirmed. `docs/workshop/lessons.md`: "Shop pieces, dev buttons and uploads".
- `state/STATE.md`: item 14 and the chests. Memories: codex-prompts-alan-runs (rewritten), codex-code-jobs-broken-new-pc, offer-pieces-catch-the-eye, concept-pieces-from-codex-sheets. Checker: OK (389 pages).

## POINTERS
- `src/client/FoldCam.luau` (`buy()`, the gun card), `src/client/PartBuyNote.luau` (`show`, `short`), `src/client/ShopScreen.luau` (chest badge `layer()`), `src/client/HangarChests.luau` (`Chests.pitch`).
- Pictures: `.planning/chest-pitch/` (concepts, `badge-a-layered-vs-concept.jpg`, `for-alan.jpg`).
