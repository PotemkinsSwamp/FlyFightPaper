# HANDOFF — 2026-12-13 — Items 12 and 13 done, item 14 built (his look in the real places left), the shake found and fixed

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/CombatEffects.luau, src/server/CombatService.luau, src/client/PartBuyNote.luau, src/client/HangarCustomize.luau, src/client/FoldOffer.luau, src/client/ShopScreen.luau, src/shared/CommerceRules.luau, tests/unit, serve.project.json, default.project.json, docs
**Time:** 2026-12-13 14:30 -05:00

★ START HERE: The goal is a finished beta: the agreed list on `docs/plan/BETA-ROADMAP.md` section 1b is now done except Alan's look at item 14 in the real places. Open by confirming Alan's save and publish landed with Workspace > PhysicsSteppingMethod = Fixed (he said "I'll save and publish it"); then ask him to try the Robux part buy note from the Hangar's buy row, its "Not enough Paper" note, a fold card and the shop's part cards, and on a phone size. Done when he has said so. Then the Shark's fin through walls, told to him in plain words first.

> Read on demand: AGENTS.md → this file; then only what the step touches (`src/client/PartBuyNote.luau`, `docs/systems/flight.md`). Memories: avoid-sticky-note-and-tape (new), whats-next-list, play-runs-to-check-are-authorized, mute-studio-tests, text-fits-its-box, studio-play-is-shared.

## STATE (verify before acting)
- HEAD `8558d3787` plus this handoff's commit, on main, pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 948 of 948 in Play at `806fdbfa0` (later commits are project-file and docs only). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (its id changed this session: list the studios): Alan's; DevMute cleared; nothing of mine in the place. **The Fixed physics setting was set by Alan's click in Properties**; it is in both Rojo project files for the next rebuild.
- Published: the time capsule, plus whatever Alan saves and publishes now (he said he would). Check the place's version before assuming.
- Cost: one Sonnet reviewer (about 116k tokens); about 20 short muted Plays; read-only measurements of four of Alan's flights. Primary's context at handoff: about 50%.

## NEXT ACTION + PLAN
1. Confirm the save and publish carried the Fixed setting (Studio Properties or the place file; a script cannot read it).
2. Item 14: Alan's look at the buy note from the four real buttons and on a phone size. Words: `CommerceRules.prestigeWarning`.
3. Known bug left: the Shark's fin through walls. Plain words to Alan before building.
4. Open, not chased: one 1.6 s freeze in his match. His read: maybe his busy PC; never seen on his phone.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **Item 12:** slips about you are tinted paper (gold fold, red death, blue assist); the server's death news now names the assisting pilots. Pins unchanged. Alan: "looks good to me move on".
- **Item 13:** the game already gave the fold to the last hitter within 15 s on a crash or out of bounds; a test now guards it.
- **Item 14 as a pop-up note, not a line:** his call ("too wordy to put as the bottom note"); it shows the part's price and the early-access price separately, then the Prestige words; Buy (the total) opens Roblox's box.
- **No sticky note and tape** (his word: "looks really bad", "something with layers"): cream sheet, pinned blue name strip, pinned price slips. Memory saved.
- **Name white on the blue strip** (his pick of three) after yellow on dark was "incredibly difficult to see".
- **The shake: Fixed physics (240 a second).** Adaptive stepped slow planes at 60; measured 60% uneven to 8%, wobble 0.84 to 0.18 studs; physics costs under 1 ms a frame in a 12-plane match. He called what is left "subtle enough where we can move on". What is left: a 4-or-5 step hitch per frame, and the plane trailing the aim by up to 15 deg while steering (not a fault).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above. Design pass with measured contrast, letter edges included, on enlarged crops before Alan sees a screen.

## CARRY NOTES / GOTCHAS
- `Workspace.PhysicsSteppingMethod` cannot be read or set by any script, even in Edit: Studio Properties or the place file only.
- Studio behind another window draws 15 frames a second, which hides step judder; measure feel in Alan's own Play, read-only.
- Showing the buy note from a script: `require(PlayerScripts.FlyFightPaper.PartBuyNote).show(part, function() end)`.
- The prize paper picture is stored at 1024 x 472 by Roblox: slice in those pixels.
- Still owed from earlier handoffs: see the 2026-12-13 0101 handoff's carry list (unchanged).

## WHAT SHIPPED / OTHER QUEUED
- `5f4652f33` Item 12: kill feed slips about you are coloured paper (gold your fold, red your death, blue your assist)
- `4d198c58c` Items 12 and 13 done: Alan OK'd the coloured kill feed slips; a test guards that a crash after a hit gives the hitter the fold
- `39a8cdca6` Item 14: a note before Roblox's buy box on every Robux part purchase
- `806fdbfa0` Item 14: the buy note is layered paper, no sticky note or tape
- `c6f469524` Item 14: Alan picked the blue strip for the buy note's name
- `06d6e5fc9` Slow planes no longer shake: physics steps at a fixed 240 a second instead of Adaptive
- `72e969e9c` Fixed physics passes the 12-plane frame check: physics costs under 1 ms a frame
- `25de502e0` The shake fix recorded in STATE; the one freeze noted as open
- `8558d3787` Playtest note: the shake measured in Alan's flights; lesson: a dark edge on a dark plate
- Queued, his go: nothing new beyond his own save and publish.

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md`: kill feed colours; `PartBuyNote.luau` in the Code table.
- `docs/systems/flight.md`: the shake's cause, fix, numbers, what is left.
- `docs/systems/performance.md`: the Fixed-physics frame check; the freeze, open.
- `docs/decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md`: the buy note as built, his rulings in his words.
- `docs/plan/BETA-ROADMAP.md`: items 12 and 13 struck, 14 built; the shake struck.
- `docs/playtests/2026-12-13-the-shake-measured-in-alans-flights.md` (new, indexed).
- `docs/workshop/lessons.md`: Adaptive physics and slow planes; a dark edge on a dark plate.
- `state/STATE.md`: items 12 to 14 and the shake. Checker: OK (388 pages).

## POINTERS
- `src/client/PartBuyNote.luau`, `src/shared/CommerceRules.luau` (`prestigeWarning`), `src/client/ChaseCamera.luau` (the camera aims at the raw plane position), `src/client/FlightController.luau` (PreSimulation drive).
- Pictures: `.planning/item12-feed-colours-zoom.png`, `.planning/item14-part-buy-note.jpg` (the three name choices).
