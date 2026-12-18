# HANDOFF — 2026-12-17 — Beta lane: Later and the repair/refuel are in and approved, First Fold saved; next, a clickable mock-up of the desk as a pit stop

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, docs, state, .planning/desk-menu
**Time:** 2026-12-17 23:25 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: build the clickable mock-up of a calmer desk screen as an artifact page (the game's real UI pictures over the desk pictures in `.planning/desk-menu/`), PC and phone, so Alan can click round it and perfect it. Done when he picks a layout in it; then build that layout and the free pit stop rule in the game, together.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file; [the decision](../../docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md); `src/client/DeskHangar.luau` (today's desk); the design-theory skill; `src/client/Scoreboard.luau` (the newest layered-paper look: cream board, torn strips, pins only on the title, papers never stretched). Memories: plan-before-building-features, explain-plans-in-text, familiar-roblox-layouts, no-flat-paper-edges, load-first-reuse-art, visual-qa-before-showing, context-hook-means-hand-off.

## STATE (verify before acting)
- main at this handoff's commit, pushed by the commit hook. Confirm: `git log --oneline -5`.
- Tests: 1,029 passed, 0 failed (Studio Play, server side, on `6cf2e9620`; nothing in src changed since). How: [testing](../../docs/workshop/testing.md).
- **First Fold saved as version 2109 (Alan's go)**, not published by me; he may have published since (Studio was restarted during the session). The open Studio holds today's code (DeskCare present). Rojo is stopped. Studio in Edit, normal size, DevMute off.
- Cost this session: one Sonnet frame reviewer (~132,000 tokens), about nine short muted Plays, no money, no Codex. Chat ended at about 50% of its window.

## NEXT ACTION + PLAN
1. **The mock-up.** An artifact page (Alan asked for one he can "look around" in). Toggles: PC / phone; Today (the real screenshot) / New; hurt or not. New desk: LAUNCH big with the safety time on it; Repair only when hurt ("Repair +50"); one Pit stop button with the plane's name; tapping it opens one sheet: the five planes as small taped photos, the **big photo and the four stat rows of the one tapped** (his rule: that is how players tell loadouts apart), Presets, Customize, Fresh plane ("ends your streak"), Fly this; Menu with a red count dot (Rewards, Missions, Invite friends move inside it: proposed, not ruled). Pictures: backdrops and today's look in `.planning/desk-menu/` (`pc-clean.jpg`, `pc-today.jpg` 1397x786 of a 1920x1080 screen; `phone-clean.jpg`, `phone-today.jpg` 852x393, iPhone 16); paper from `assets/ui/deskmenu/ready/` (photo, launch, strips, cork), `assets/ui/hangarshelf/ready/` (stats-paper, stat-label, stat-box(-empty), button-orange), `assets/ui/shop/ready/item-square.png` (the scoreboard's cream board, tinted 246,238,230), `assets/ui/hud/ready/pin-*.png`, `assets/ui/ingame/ready/tape-label.png`. All five Studio loadouts are the same starter plane: use the presets (Fighter, Striker, Scout, Marksman, Bomber: `config/catalog.json` classes) for planes that differ. Run the design-theory checklist and a fresh-eyes reviewer before he sees it.
2. **His yes to the exact pit stop rule** ([decision](../../docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md), "Proposed"): health and repair wear carried as a share; reload waits carry; safety clock keeps running; fold credit kept (scale the damage history); only at a desk; Fresh plane stays. He has said yes to the direction, not yet to these words.
3. Build both in one change: DeskHangar layout; the free swap in `DeskService` / `FlightService:refold` / `HangarService` ("Save & fly" loses its price); `CombatService:refit` (a weapon moved to another slot keeps its wait); tutorial desk lines and first-visit arrows; VISION's refold line. Unit tests for the share rule. Check in Play at PC and phone.
4. Then: live checks with RBXHitman17 (after his publish), and the 12-plane frame rate at the very end (Studio in front; ask first).

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking the screen while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan: Later closes the whole backpack.** Done (`UnlockMoment`).
- **Alan: the repair and refuel "are good"** (on the video). The tape finds flat wing on the plane's crash shapes, so every skin works; the note above LAUNCH steps away during a repair or refill (it hid the plane on a phone). Mine.
- **Alan: save First Fold.** Saved, version 2109.
- **Alan: the desk becomes a pit stop**, the Full refold goes, the desk collapses, the photo and stats stay in some form, mock-up first ([decision](../../docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md)).
- **Alan: no mid-session checkpoint handoffs**; one handoff per session (memory `context-hook-means-hand-off`, rewritten).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; design-theory before any screen; words fit their paper; torn edges, never stretched.

## CARRY NOTES / GOTCHAS
- A repair or refill from a test: `RoundAction:FireServer("service", "repair")`; `FlightAction` ignores it silently.
- Steam lane found a live fault: a Full refold into a ready-made plane answers "Refold unavailable" unless you own all its parts (`ProfileSchema.luau`, the `validateLoadout` assert; [its handoff](handoff-2026-12-17-0230-steam-lane-refold-fixed-stopped.md)). Removing the paid refold ends it; the free pit stop must let ready-made planes through.
- Studio's id changes when it restarts: `list_roblox_studios` first.
- Phone simulator: set the device before Play (or from the Client during Play), ActualResolution for sharp captures, FitToWindow and StopSimulationAsync after.

## WHAT SHIPPED / OTHER QUEUED
- `6cf2e9620` The backpack's Later closes the whole backpack; a repair tapes the plane up at the desk and a refuel lifts it on crayon wind
- `7df00ed7f` Alan: the repair and refuel are good; First Fold saved as version 2109
- This handoff's commit: the pit stop decision, STATE, the four desk pictures.
- Queued after the beta: Update 1 and 2 on the [roadmap](../../docs/plan/BETA-ROADMAP.md).

## KNOWLEDGE UPDATED
- desks-and-service (DeskCare), testing (the RoundAction line), UNLOCK-PLAN (Later), BETA-ROADMAP (23 and 24 done), the new pit stop decision and its README line, STATE. Checker: docs OK.

## POINTERS
- Approved video: `.planning/desk-care/repair-and-refuel.mp4` (not committed). Code: `DeskHangar`, `DeskCare`, `RefoldShow`, `DeskService`, `FlightService:refold`, `CombatService:refit`, `HangarService:select/picked`, `ServiceRules.repair`.
