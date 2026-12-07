# HANDOFF — 2026-12-07 — Skins: Alan's word after the last handoff, the Legendary skins are next

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/handoffs
**Time:** 2026-12-07 01:39 -05:00

★ START HERE: Alan, right after the 01:37 handoff: "next we are going to look at the legendary skins". Open by
showing him where the Legendaries stand (five in the game: Shark Jet, Ninja, Hot Rod, Stealth, Race Car; four chosen
and waiting: Bumblebee, Rocket, Mech, Pirate, Rocket first) and ask what he wants from the look. Done = he has said
what the look is for, and the first piece of it is under way with its cost told.

> Read on demand: AGENTS.md → this file →
> `handoff-2026-12-07-0137-skins-lane-undersides-move-two-placing-faults-fixed.md` (the full record of the session:
> state, decisions, gotchas; this file only changes what comes first). Then
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the four Legendaries and his fixes to their sheets) and
> `docs/plan/SKINS-PLAN.md`. Memories: ask-what-his-problem-is, measure-concept-before-brief, no-meshy-blender-only,
> effect-beats-before-building, latest-approved-reference-first.

## STATE (verify before acting)
- HEAD `43f3b2d2a` + this handoff's commit (main), pushed by the hook. Confirm: `git rev-parse --short HEAD`.
- Tests, Studio, the saved place (version 1532, not published) and the session's cost: unchanged, in the 01:37 handoff.
  Nothing was built or run after it.

## NEXT ACTION + PLAN
1. **The Legendary skins** (above). "Look at" is his word and is not a go to build: his last word on building was
   "I don't want to build the legendary and mythical skins yet" (2026-12-07, decision note). Ask, then act on the answer.
2. The 12-plane match cost of the moving undersides, when Studio can be in front with the PC left alone (01:37
   handoff, step 1).
3. The doubled Graffiti letter on the heavy body; Cherry Blossom's glow on the desk.
- **HOLDS (Alan's go):** any Legendary or Mythical build; any new Robux product; a further place save; publishing.
- **Stop rule:** one independent look per new picture; a trade-off goes to Alan, not into another redo.

## DECISIONS & WHY (this session)
- The order changed on his word: Legendaries before the match cost. The cost run waits for a free PC anyway.
- This is a new file, not an edit of the 01:37 handoff: a committed handoff stays as written.

## CONSTRAINTS / PRINCIPLES
- As in the 01:37 handoff. For any Legendary model: the concept-to-blender skill and a measured sheet to Alan first
  (AGENTS.md "Measure the concept first"); every new whole-shape skin gets its screen sizes.

## CARRY NOTES / GOTCHAS
- The sheets he OK'd are in `.planning/skins/model-sheets/legendary/`; the older ones in `.planning/skins/next-round/`
  carry `-old` in their names: show the newest approved one (latest-approved-reference-first).
- Everything else: the 01:37 handoff's list.

## WHAT SHIPPED / OTHER QUEUED
- 43f3b2d2a Handoff: skins lane, every Rare moves underneath (OK'd); two placing faults fixed; next the match cost with Studio in front
- (+ this handoff's commit). The session's other commits are listed in the 01:37 handoff.
- Queued: steps 1 to 3 above; Mythicals only when Alan says.

## KNOWLEDGE UPDATED
- None beyond the 01:37 handoff: his sentence is recorded here and in LATEST. Checker: docs OK.

## POINTERS
- `config/looks.json` (the five Legendaries today), `docs/plan/SKINS-PLAN.md` ("Legendary: your plane plus add-ons",
  "Keeping skins cheap"), `docs/systems/planes-and-hangar.md` (screen sizes of whole-shape skins).
