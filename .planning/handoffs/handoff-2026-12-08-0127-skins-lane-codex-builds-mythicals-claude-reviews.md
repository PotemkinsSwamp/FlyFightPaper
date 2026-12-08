# HANDOFF — 2026-12-08 — Skins: Codex builds the Mythicals from a pasted prompt, Claude reviews; Pixel Invader and UFO taken, Crystal Jet with Codex

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/codex-mythical-prompt.md, .planning/skins/next-round/short-fins, .planning/skins/ufo, .planning/skins/pixel-invader, docs/decisions, docs/workshop
**Time:** 2026-12-08 01:27 -05:00

★ START HERE: this seat WAITS for Alan (his words: "it's just going to be you waiting for instruction"). He runs Codex
himself on the Mythical skins; when he brings a round, look at it and tell him what is off, worst first, with a short
note he can paste back to Codex. Start nothing on your own: no builds, no Codex jobs, no uploads. Done per request = he
has your read and the paste-back note. Goal of the lane: 16 Common / 12 Rare / 9 Legendary / 7 Mythical skins.

> Read on demand: AGENTS.md → this file → `.planning/skins/codex-mythical-prompt.md` (what Codex was told) →
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, entries from "Short fins does not mean no fins" down →
> `docs/workshop/lessons.md` "Codex builds a skin, Claude reviews it". Memories: codex-prompts-alan-runs,
> inset-means-cut-into-the-surface, no-long-tail-fins, codex-code-jobs-broken-new-pc, look-before-explaining,
> ask-what-his-problem-is, measuring-sheet-is-mine, explain-plans-in-text.

## STATE (verify before acting)
- HEAD `d188797ef` + this handoff's commit (main), pushed by the commit hook. Confirm: `git rev-parse --short HEAD`.
  Codex and the beta lane commit to the same branch: commit by exact path. The beta lane has uncommitted edits in
  `src/client/` (not ours).
- Tests: not run (no game code, config or asset touched by this lane). Studio: not used. No upload, no place save.
- Codex's latest on the Crystal Jet: `d188797ef` "Measure the Crystal Jet and compare the two tail designs"
  (`.planning/skins/crystal-jet/measure/`); it is at its first stop with Alan. Codex writes its own handoffs.
- Cost this session: one Opus reviewer (133,000 tokens); Codex pictures launched from here about 420,000 Codex tokens
  (14 pictures, three shell tests); 12 Blender builds of the UFO by Claude; the primary ended near 60% of its context.
  Wall clock about 5 hours.

## NEXT ACTION + PLAN
1. **Wait for Alan.** When he sends a Codex round: open the round's `.blend` (triangles, closed shells, gun spots:
   `scratch` script below), read its page beside his picture AND the picture's small rear drawing, say what is off,
   give the paste-back note. Check = he has the note. Lead with the look, not the numbers.
2. Open with him, his call each: **the Boombox picture** (`.planning/skins/next-round/short-fins/boombox/boombox-for-alan.jpg`:
   speakers down the body's sides like windows, sound bars on the wings; yes or no), then Phantom after the Crystal Jet.
3. After the five are built: the gun-swap code (one themed gun per Mythical, three sizes, four fixed spots; nothing
   exists in the game yet), screen sizes, hit copy, uploads; and the four built Legendaries' sizes, movement, trails.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each Mythical's design.
- **Stop rule:** Claude does not take a Codex model over to "polish" unless Alan asks; if he asks, say back what each
  unclear part is and get his yes before building, and stop after two rounds that do not land.

## DECISIONS & WHY (this session; all in the decisions note)
- **Fins point back, not up; short is not none** (Alan: "they can still have fins ... we can get creative"). My first
  redraw cut them to nothing; the Pixel Invader "is going to look stupid without fins".
- **Designs settled:** UFO (no fins), Crystal Jet (the FIRST redraw, crystals coming off the back), Pixel Invader,
  Phantom (cloth-like tail). **Boombox not settled** (redrawn twice; waits for his look).
- **Weapons plan OK'd:** one gun model per Mythical, built apart from the skin, three sizes by weapon weight, four
  fixed spots (bodies have 3 or 4 mounts, not 6). Trade-off told to him: a Pencil and a pellet gun differ by size only.
- **Codex builds, Claude reviews** (Alan, to save Claude usage): he pastes one line; Codex can run Blender when HE
  starts it (it cannot when launched from Claude's shell).
- **UFO:** one unbroken green slot a side, no joint; the picture's small rear drawing rules the back; the back lights
  are sunk into a locally thickened dark back edge 125 from the middle (Codex, round 8); guns in the front lip, so the
  pilot cannot see them (his choice stands unless he changes it); round 7's brushed-metal finish kept "for now".
- **Glow strength and final shine are set in Roblox** (his point): Blender carries shape, colour and where it glows.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above; the global rule on a ruled picture.

## CARRY NOTES / GOTCHAS
- Claude's UFO rounds 4 to 7 (`build/r04`..`r07`) were not taken; round 8 is Codex's. What to learn is in lessons.md.
- The four measuring sheets drawn this session (`model-sheets/mythical/<id>/<id>-sheet.png`, with a BACK view) were
  never checked by Claude; Codex checks its own. The Boombox's sheet is still the old short one.
- `git add` by folder would pick up `.blend` files; the GitHub mirror leaves them off anyway ("left off 2").
- Blender is `D:/Blender/blender.exe`. A quick file check: a script that triangulates each mesh and counts edges
  without exactly two faces (the session's copy was in scratch and is gone; ten lines).
- AAR, proposed and not applied (Alan's OK needed), for the concept-to-blender skill: step 6, "say back every part you
  cannot read with certainty, on a marked picture, and get a yes before building it"; step 8.5 (from last handoff),
  "render straight from behind and check fin height before showing".
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- aa6092187 Mythical concepts redrawn with fins that point back; short fins does not mean no fins
- 1fb713513 Alan's rulings on the designs; Boombox redrawn with speakers down its sides
- 908f17bfc The Mythical weapons plan; sheet briefs redone with a back view
- 1239f0865 A prompt for Alan to run a Mythical skin build in Codex himself
- d4c97cc8c The Pixel Invader Codex built is taken · 64b8e979d prompt set to the UFO
- e3cb343cb, c042d32c1, 6d21414e2, 440fb03dd UFO rounds 4 to 7 (Claude; not taken)
- 62e0543a4 A prompt for Codex to finish the UFO's back lights · 3fc583629 UFO taken; prompt set to the Crystal Jet
- (+ this handoff's commit. Codex's own commits: Pixel Invader 9fa14641a..c9d5174bf, UFO d4336b224..f30d4ef92,
  5e6ee2e31 the UFO dome, d188797ef Crystal Jet measuring. Others in the range are the beta lane's.)
- Queued: steps 2 and 3 above; older: the doubled Graffiti letter, Cherry Blossom's glow, the moving undersides' cost.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: fins, the four settled designs, the weapons plan, the
  Pixel Invader taken, the UFO's rounds and rulings, the Crystal Jet next.
- `docs/plan/SKINS-PLAN.md`: the open "what a Mythical does to weapons" now points at the ruling.
- `docs/workshop/lessons.md`: Codex works when Alan starts it; "Codex builds a skin, Claude reviews it".
- `state/STATE.md`: the Mythicals line. Memories: codex-prompts-alan-runs and inset-means-cut-into-the-surface (new),
  no-long-tail-fins and codex-code-jobs-broken-new-pc (updated).
- Checker: docs OK at this handoff's commit.

## POINTERS
- `.planning/skins/codex-mythical-prompt.md` (the skin job), `.planning/skins/ufo/codex-back-lights-prompt.md`.
- Designs: `.planning/skins/next-round/short-fins/<id>/<id>.png`, page `mythicals-short-fins.jpg`, `make_briefs.py`.
- Built: `.planning/skins/pixel-invader/build/r03/` + `gun/`; `.planning/skins/ufo/build/r08/` + `gun/`.
- Codex's skins handoffs: `.planning/handoffs/handoff-2026-12-07-2210-skins-pixel-invader-round-three.md` and later.
