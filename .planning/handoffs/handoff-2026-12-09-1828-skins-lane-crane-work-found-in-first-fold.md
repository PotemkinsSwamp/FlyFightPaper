# HANDOFF — 2026-12-09 — Skins: the Crane's flower and petal shot are in the First Fold place too (not flown there, not saved to Roblox)

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/FireShot.luau, src/client/MythicalMotion.luau, src/client/SkinShapes.luau, src/client/CombatEffects.luau, src/shared/SkinFit.luau, config/skin-shapes.json
**Time:** 2026-12-09 18:28 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. The Dragon and
the Crane are done and approved. Next: the four new Mythicals (Pixel Invader, UFO, Crystal Jet, Phantom), one at a
time: write Alan the gun-and-shot beats for the first one, in that skin's own colours, and get his yes before building.
Done = he has flown it firing and said yes or named fixes.

> This adds to `handoff-2026-12-09-1823-skins-lane-crane-petal-shot-approved-in-flighttest.md` (the full record of
> the session: decisions, gotchas, the test-room recipe). **One line there is out of date: "First Fold place: has none
> of this session's work".** Read on demand: AGENTS.md → that file → `docs/systems/planes-and-hangar.md`. Memories:
> themed-shots-stay-on-theme, effect-beats-before-building, ask-alan-for-his-one-click, studio-play-is-shared.

## STATE (verify before acting)
- HEAD `6b5dfeada` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`.
- **First Fold place (the main one): holds the Crane work.** Alan asked for it there before the handoff. Read in its
  running Play: `FireShot` 17551, `CombatEffects` 33492, `MythicalMotion` 7349, `SkinShapes` 10366, `Shared.SkinFit`
  28073, `Generated.SkinShapes` 55024 characters, the repo's own sizes (line ends as LF), and the Crane's
  `gun.opens.scale` reads 0.5, 0.75, 1. Its Rojo link carried them in; nothing was pushed by hand.
- **Not done there:** nobody has flown the Crane in that place, the tests were not run there after the change, and it
  has **not been saved to Roblox since** (a save needs Edit and Alan's go; another lane has his solo Play open there).
- FlightTest copy: as the 18:23 handoff says (left in Play for Alan, Crane on).
- Cost: as the 18:23 handoff; this check was three read-only Studio calls.

## NEXT ACTION + PLAN
1. The four new Mythicals, one at a time: beats to Alan first; he flies it.
2. When the First Fold place is next in Edit: fly the Crane there once, run the tests, and ask Alan for the save.
3. Rocket Smoke check in Play; why six tests fail in the First Fold place.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (this session)
- No hand push into the First Fold place: its scripts already matched the repo, and a script cannot be changed while
  a place is in Play (only in Edit; a change would not run until Play restarts anyway).
- The rest: the 18:23 handoff and the decision note.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above.

## CARRY NOTES / GOTCHAS
- Before pushing into the First Fold place, read its script sizes first: with Rojo connected the repo's files arrive
  by themselves, other lanes' commits included (`SkinShapes.luau` there carries the skin-motion lane's 8ac04deb0).
- The 18:23 handoff's other carry notes stand.

## WHAT SHIPPED / OTHER QUEUED
- This handoff's commit: the two docs lines corrected and this record. Earlier this session: fc72b9e5d · b1ee9518b ·
  9fde31157 · 26b3d728e · 6b5dfeada.

## KNOWLEDGE UPDATED
- `docs/systems/planes-and-hangar.md` and `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the Crane work is
  in the First Fold place, not flown there, not saved. Checker: docs OK.

## POINTERS
- Full session record: `handoff-2026-12-09-1823-skins-lane-crane-petal-shot-approved-in-flighttest.md`.
