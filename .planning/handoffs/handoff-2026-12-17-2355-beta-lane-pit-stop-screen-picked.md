# HANDOFF — 2026-12-17 — Beta lane: Alan picked the pit stop desk and sheet in the mock-up; next, his yes to the swap rule, then build both

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=docs/decisions, docs/workshop, state, .planning/desk-menu
**Time:** 2026-12-17 23:55 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: ask Alan for his yes to the exact pit stop rule (the
"Proposed" section of [the decision](../../docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md), in plain words). Then build
the screen he picked and the free plane swap together in the game. Done when he has seen it in Play at PC and phone size and
said yes. He said "handoff and then build after handoff": the build is wanted now; only the rule's wording waits for him.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → [the decision](../../docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md)
> (its "The screen" section is the spec). The mock-up: https://claude.ai/artifact/FQGQwkcRe5tqPUFFRFc4bP (private to Alan;
> one step behind his last word, see DECISIONS). Code: `src/client/DeskHangar.luau`, `src/client/FriendsTag.luau`,
> `src/client/Scoreboard.luau` (the cream board and torn-strip look the sheet copies). Memories: nod-to-another-screen-is-one-element,
> plan-before-building-features, alan-does-play-checks, studio-play-grabs-mouse, words-and-papers rules (text-fits-its-box,
> paper-fits-its-content).

## STATE (verify before acting)
- HEAD `07e3b38bc` before this handoff's commit (the Steam lane committed after the last beta handoff); this commit adds docs
  only. Confirm: `git log --oneline -3`. Push goes with the commit hook.
- Tests: 1,029 passed, 0 failed (Studio Play, server side, on `6cf2e9620`); no `src/` change since. How: [testing](../../docs/workshop/testing.md).
- First Fold: saved as version 2109 (Alan's go), not published by me. Studio open in Edit on First Fold. This session added and
  removed a temporary folder `ZZ_MockPhotos` there (the plane photos), so the place shows as changed; nothing was saved. Rojo off.
- Cost this session: one Sonnet reviewer (about 141,000 tokens); Studio Edit only (no Play); no money, no Codex, no uploads.
  Chat ended at about 45% of its window.

## NEXT ACTION + PLAN
1. **Ask his yes to the rule words** (decision, "Proposed"): health and repair wear carried as a share (half health stays
   half on any plane); reload waits carry; the safety clock keeps running; damage done to you still counts for the fold;
   only at your desk; Fresh plane stays (clears wear, ends the streak). Also ask once: on a PC does the friends tag stay in
   the top bar (my reading), or move to the corner like the phone?
2. **Build the screen** (no wait needed): `DeskHangar` collapses to LAUNCH (safety time on a plate), Pit stop (name of the
   plane) left of LAUNCH, Repair right only when hurt, Menu red count; the friends tag in the bottom-right corner at the desk
   on a phone (back to its flying place in flight, as `FriendsTag` does today). The Pit stop sheet as in the decision. Reuse
   the game's pieces as the mock-up did (deskmenu strips, photo, launch, hangarshelf stat pieces, the item-square board
   tinted 246,238,230, the desk cork strip turned on its side and tinted 240,225,210, pins, tape-label).
3. **After his yes, the free swap:** `DeskService` / `FlightService:refold` / `HangarService` ("Save & fly" loses its price),
   `CombatService:refit` (a moved weapon keeps its wait), the paid Full refold removed (ends the ready-made-plane
   "Refold unavailable" fault), tutorial desk lines and first-visit arrows, VISION's refold line. Unit tests for the share rule.
4. Check in Play at PC and phone size (design-theory checklist, words inside their paper), then Alan's look.
5. Then: live checks with RBXHitman17 (after his publish); the 12-plane frame rate at the very end (ask first).
- **Stop rule for reviews:** one fresh-eyes pass on the built screen; fix only what breaks the house rules or the spec.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking the screen
while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan picked desk layout A with Pit stop moved left of LAUNCH**: the kill feed is on the right, so the right side mustn't be
  heavy. **Friends tag to the bottom-right corner at the desk**, moving while flying (thumbs). Recorded in the decision.
- **Sheet = middle ground:** my first cream-board layout plus the photos taped on a cork strip. I overshot to a framed
  corkboard and the Hangar's shelf; he said "you're going too far into the Hangar" (memory nod-to-another-screen-is-one-element).
- **The mock-up is one step behind:** it still shows A with Pit stop on the right and the friends tag in its old place.
  He said to hand off and build, so I stopped there; build from the decision, not the mock-up.
- Mine: a weapons line on the stat sheet (Fighter and Marksman look the same from above); Customize first, Fresh plane under
  it, Fly this biggest and last (a reviewer found the main action unclear); only X closes the sheet (overlays catch taps).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; design-theory before any screen; words fit their paper; torn edges, never stretched
  (papers longer than their picture: two ends and a mirrored middle, as `Scoreboard.dress` does).

## CARRY NOTES / GOTCHAS
- Studio's id changes when it restarts: `list_roblox_studios` first. A repair from a test: `RoundAction:FireServer("service", "repair")`.
- Phone simulator: set the device before Play, ActualResolution for sharp captures, FitToWindow and StopSimulationAsync after.
- The mock-up's source is in `.planning/desk-menu/mockup/` (not committed, 3.2 MB): `build.py` cuts every paper to size,
  `site/index.html` holds the layout numbers in stage units (PC 1920x1080, phone 852x393), useful as a starting point.
- Plane pictures without a Play: the new line in [lessons](../../docs/workshop/lessons.md).

## WHAT SHIPPED / OTHER QUEUED
- This handoff's commit: the screen ruling in the decision, the photo lesson, STATE's first line, this handoff, LATEST.
- Not committed: the mock-up artifact (claude.ai, private) and its source folder.
- Queued after the beta: Update 1 and 2 on the [roadmap](../../docs/plan/BETA-ROADMAP.md).

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md`: status, "The screen" section (his words), the desk bullet moved out
  of Proposed. `docs/workshop/lessons.md`: plane pictures without a Play. `state/STATE.md`: first line. Memory: new
  nod-to-another-screen-is-one-element. Checker: docs OK (462 pages).

## POINTERS
- Today's desk pictures: `.planning/desk-menu/pc-today.jpg`, `phone-today.jpg` (and `-clean`). Mock-up shots of every state:
  `.planning/desk-menu/mockup/` (run `shots.py` with the local server). Code: `DeskHangar`, `DeskCare`, `FriendsTag`,
  `DeskService`, `FlightService:refold`, `CombatService:refit`, `HangarService:select/picked`, `ServiceRules.repair`.
