# HANDOFF — 2026-12-13 — Fold cam buy moment built (pick B, with its slam); next: two buttons on the skin and trail cards

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/FoldCam.luau, src/client/DevTools.luau, docs/systems/tutorial.md, docs/decisions, docs/workshop/lessons.md, .planning/fold-buy
**Time:** 2026-12-13 17:30 -05:00

★ START HERE: The goal is a finished beta. First, look at the fold cam's crisp Buy now in a muted Play (Dev > Match > "Fold cam, paid gun (Buy now)"); it was changed to the strip's own 4:1 shape while Alan's Play was running, so it is not yet seen. Then build his ruling: on the fold cam, each skin and trail card that isn't yours gets two buttons, **Find in Hangar** (today's Hangar trip) and **Buy now** (Robux: Roblox's own purchase box over the fold cam), with counts (seen, each tapped, bought) in the same change. Done when he says it looks right in Play.

> Read on demand: AGENTS.md → this file; then only what the step touches: `src/client/FoldCam.luau` (`buy()`, `fill`, `moment`), `src/client/HangarCustomize.luau` lines ~285-315 (how a look is bought: `"look_" .. id`, `Prices.robux`, mock vs live, bundled trails, `pendingSkin`, secret tier), `src/client/Report.luau`, `src/server/Telemetry.luau` (~line 179, the offer allow-list). Memories: count-everything-in-beta, offer-pieces-catch-the-eye, mute-studio-tests, studio-play-is-shared, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD `7a802f185` plus this handoff's commit, on main; pushed (the hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: 949 of 949 at `ce584be42`; not re-run (this session changed client screens and docs only). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (place 132768925825316): **in Play when this was written, Alan's own** (don't stop it). DevMute cleared after my last Play. Rojo connected. Nothing saved, uploaded or published.
- Cost: 3 Codex picture jobs (~49k Codex tokens, Alan's plan); no Claude helper agents; about 12 short muted Plays and one recording. Primary's context at handoff: about 45%.

## NEXT ACTION + PLAN
1. Muted Play check of the 4:1 Buy now (crisp, clear of the name line, phone layout too); fix if not.
2. Skin and trail cards: Find in Hangar + Buy now (his words: "you can click cancel on any one of those and then go to the other one"). Settle on a screenshot: both buttons fit each card's corner without covering its plates; what shows for a trail that only comes with a skin, a "Soon" skin, and a beta capsule look (today: Buy → Hangar explains). Buy now asks Roblox's box only; Studio uses the mock purchase like the Hangar. Telemetry: seen / tapped (each button) / bought, client `Report` + server allow-list.
3. Then the next item on `docs/plan/BETA-ROADMAP.md` section 1b (check each against git log first).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC (my own muted Play checks are authorized; never stop his Play).

## DECISIONS & WHY (this session)
- **Fold cam buy moment = Codex look B** (of three on a real screenshot: `.planning/fold-buy/three-looks.jpg`). Built from layers: the chest badge's two uploaded sticker layers (flattened to one line), no new upload.
- **Built with fixes to Codex's picture:** the sticker's "!" (Codex dropped it); the card sits higher so Buy now clears the name line.
- **His look in Play:** "looks good", plus three fixes, all done: a real entrance (his beats: plain card, swell, slam with the FIRST FOLD! knock, neighbours jolt, sticker slams on, Buy now pops in last and breathes); grow evenly over both neighbours (I had copied the concept's leftward shift); Buy now not stretched (now 4:1).
- **Skin/trail two buttons** and **count everything in the beta**: his rulings, recorded in the fold cam and telemetry decision notes.
- Buy now on the weapon counts as the fold offer (`Report.offer` "fold card" seen/tapped): the same offer in its new place, no server change.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and the holds above. design-theory checklist on full-size crops before Alan sees a screen; player-psychology for offers; memories offer-pieces-catch-the-eye (movement in the first build), count-everything-in-beta.

## CARRY NOTES / GOTCHAS
- `Report.offer` names must be on the server's allow-list (`Telemetry.luau`), or the count is dropped silently.
- The skin and trail cards' corners also hold "Yours" / "Soon" plates (`buy()` with `say`); two buttons need room on the 350-wide printed cards.
- A full-width Buy now needs a wider strip picture (Codex + upload: his go); not asked.
- Still owed from earlier handoffs: the 2026-12-13 0101 handoff's carry list; the one 1.6 s freeze.

## WHAT SHIPPED / OTHER QUEUED
- `d382b04f7` Fold cam buy moment: three concept looks from Codex on a real fold cam screenshot
- `e1505d379` Fold cam: folded by a paid gun you don't own, its card becomes the buy moment (Alan's pick B)
- `9f9fa77ac` Dev > Match > Fold cam, paid gun (Buy now): shows the fold cam's buy moment
- `3f1583aeb` Fold cam buy moment: the card swells and slams in with a knock, the sticker slams on, Buy now pops in last; grows evenly
- `d89ae9bd0` Fold cam Buy now keeps its paper's own shape (the wide one was stretched and blurry)
- `7a802f185` Alan's rulings: skin and trail cards on the fold cam get Find in Hangar and Buy now; count everything in the beta
- Queued with his go: the two buttons (step 2).

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md`: look B, his notes, the two-button ruling.
- `docs/decisions/2026-12-05-telemetry-plan.md`: "Since": count everything in the beta.
- `docs/systems/tutorial.md`: the fold cam's buy moment and its dev row.
- `docs/workshop/lessons.md` ("Shop pieces, dev buttons and uploads"): Global layering of `Instance.new` ScreenGuis; strips keep 4:1; Studio-link timing.
- Memories: count-everything-in-beta (new), offer-pieces-catch-the-eye (entrance in the first build; no stretched strips). Checker: OK (389 pages).

## POINTERS
- `src/client/FoldCam.luau`: constants block (GROW, TURN, SELL_H, RISE, STICKER), `place`, `fill`, `moment`.
- Pictures and clip: `.planning/fold-buy/` (`look-b.png`, `b-concept-vs-built.jpg`, `buy-moment.mp4`).
