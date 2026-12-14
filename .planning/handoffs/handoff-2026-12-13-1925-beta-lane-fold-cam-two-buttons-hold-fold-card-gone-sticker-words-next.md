# HANDOFF — 2026-12-13 — Fold cam: two buttons, hold while interested, fold card removed; next: the sticker's rotating words

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/FoldCam.luau, src/client/FlightHUD.luau, src/client/DevTools.luau, src/client/PartBuyNote.luau, src/server/FlightService.luau, src/server/Telemetry.luau, config/gameplay.json, docs/systems, docs/decisions, docs/workshop/lessons.md
**Time:** 2026-12-13 19:25 -05:00

★ START HERE: The goal is a finished beta. First build Alan's sticker ruling: the red sticker on the fold cam's weapon card stops saying "Folded by this!" and rotates **Want it? / Payback time! / Check it out!**, each slapped on with a wobble about every 1.5 s, the knock sound only on the first slap. Done when he says it looks right in Play (Dev > Match > "Fold cam, paid gun (Buy now)").

> Read on demand: AGENTS.md → this file; then only what the step touches: `src/client/FoldCam.luau` (`STICKER`, `fill`'s sticker block, `moment`'s sticker slam and `knock`). Memories: offer-pieces-catch-the-eye, count-everything-in-beta, mute-studio-tests, studio-play-is-shared, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD `1414dc707` plus this handoff's commit, on main; the commit hook copies to GitHub ("github: pushed"; plain `git push` says main has no upstream: expected). Confirm: `git rev-parse --short HEAD`.
- Tests: 949 of 949 at `d695a1b8b` (one test changed since, not re-run). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (place 132768925825316): Edit, DevMute cleared, Rojo connected (the FoldOffer script is gone from it). Nothing saved, uploaded or published.
- Cost: no helper agents, no Codex; about 12 short muted Plays of mine. Primary's context at handoff: about 47%.

## NEXT ACTION + PLAN
1. Sticker words (above). The text sits in `fill` (`"Folded by this!"`, fitted to the sticker); cycle it in `moment` after the first slam, re-slap with the same `stickPop` curve, no sound after the first.
2. Ask Alan to check in Play what I could not: **press Cancel in Roblox's purchase box** opened from the fold cam (Buy now on a skin, or the weapon's note → Buy): the fold cam should close about 2 s later. If it stays up to 60 s instead, the client is not hearing `MarketplaceService.PromptProductPurchaseFinished`: then have the server (CommerceService already hears it) tell the client.
3. Then the next item on `docs/plan/BETA-ROADMAP.md` section 1b (check each against git log first).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC (my own muted Play checks are authorized; never stop his Play: ask).

## DECISIONS & WHY (this session)
- **Two buttons** (his ruling): yellow Find in Hangar + green Buy now at their pictures' own shapes along the card's bottom, on its outer side (the skin's at its left); side cards move 48 apart while the weapon card sells, or its swell covers them. A look not sold for Robux shows Find in Hangar only (my call, in the decision note).
- **Hold** (his idea): while the mouse is on a fold cam button, or the buy note or Roblox's box is up, the client sends `foldHold` every 0.5 s; the server holds the desk 2 s past the last (`combat.fold_cam_hold_seconds`), capped 60 s past the usual wait (`fold_cam_hold_max_seconds`, my safety cap, told to him). Taps meanwhile are not refolds. Tested: hover held to 24 s and the desk came 1.6 s after; the cap ended an unanswered box at 64 s.
- **Fold card removed** (his ruling): `FoldOffer.luau`, its FlightHUD hookup, the dev row and `DevNoFoldCam` deleted; `FoldGoal` for the shop's Featured card kept. Count names: "fold weapon" → event `FoldWeapon`; looks → `FoldLook`.
- **Sticker words** (his pick of my three): recorded in the decision note, not built.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and the holds above; design-theory checklist on full-size crops before Alan sees a screen; player-psychology for offers; memories offer-pieces-catch-the-eye, count-everything-in-beta.

## CARRY NOTES / GOTCHAS
- The shop is live: in Studio a Robux button opens Roblox's TEST purchase box (no charge); screenshots don't show it and I can't press its buttons (lessons.md, "Shop pieces...").
- On a phone the fold cam's buttons are small to tap (about 17 pt against Apple's 44); the whole box is drawn at that scale. Told Alan; not asked to fix.
- `asked` (bought counts) is never cleared: a cancelled box and a later buy elsewhere counts as bought from the fold cam (ponytail note in code).
- Still owed from earlier handoffs: the 2026-12-13 0101 handoff's carry list; the one 1.6 s freeze.

## WHAT SHIPPED / OTHER QUEUED
- `d695a1b8b` Fold cam skin and trail cards: Find in Hangar and Buy now, counted (seen, each button, bought)
- `1cbb72d44` Fold cam two buttons: before and after picture
- `3a547819f` Fold cam stays while you look at a buy...; the desk fold card and its dev button are removed (held only the file deletion)
- `9650eb156` Fold cam hold and fold card removal, the rest of the change
- `1414dc707` Alan's ruling: the fold cam sticker rotates Want it? / Payback time! / Check it out!
- Queued: sticker words (his go given); his Cancel check.

## KNOWLEDGE UPDATED
- `docs/systems/tutorial.md`: the two buttons, the hold, the removal. `economy-and-shop.md`: FoldWeapon / FoldLook counts. `menus-and-hud.md`, `ranks.md`, `sound-and-effects.md`, `design-examples.md`, `BETA-ROADMAP.md`: fold card mentions updated or removed.
- `docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md`: two buttons built, the hold, the removal, the sticker words.
- `docs/workshop/lessons.md` ("Shop pieces..."): keepShape on sheet strips distorts; scripted clicks vs a 10 s screen; live shop's test box; `git add` after `git rm`.
- `state/STATE.md`: the fold cam line. Checker: OK (389 pages).

## POINTERS
- `src/client/FoldCam.luau`: constants (HANGAR_W..ROOM, SPREAD), `interested`, `lookCard`, `fill`, `moment`, the render step's hold. `src/server/FlightService.luau` `foldHold` and `Service:watch`.
- Pictures: `.planning/fold-buy/two-buttons-before-after.jpg`.
