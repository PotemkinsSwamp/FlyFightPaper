# HANDOFF — 2026-12-09 — Skins: the Dragon's hatchling is with Codex; plan the other Mythical guns with Alan, starting with the Crane's

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/dragon/gun, .planning/skins/crane/gun, .planning/skins/codex-mythical-prompt.md, docs/decisions
**Time:** 2026-12-09 00:42 -05:00

★ START HERE: Alan wants to TALK THROUGH the plans for the remaining themed guns while Codex builds the Dragon's
hatchling. Open with the Origami Crane: he called its concept picture "really poor", so ask what he saw before
proposing anything, then settle the idea in words and only then redraw. Done = he has said yes to a plan for the
Crane's gun (and the Phantom's lantern, if he wants it discussed). Start no build and launch no Codex job yourself.
Lane goal: 16 Common / 12 Rare / 9 Legendary / 6 Mythical.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, the last four
> entries → `.planning/skins/codex-mythical-prompt.md` section 4 (the weapons rule). Memories:
> ask-what-his-problem-is, explain-plans-in-text, weapons-need-no-explaining, mythical-reads-from-behind,
> codex-prompts-alan-runs, prove-with-the-real-thing, look-before-explaining.

## STATE (verify before acting)
- HEAD `c73e36bd2` + this handoff's commit (main), pushed by the commit hook. Confirm: `git rev-parse --short HEAD`.
  Codex and the beta lane commit to the same branch: commit by exact path.
- Tests: not run (no game code, config or asset touched by this lane). No upload, no place save, Studio untouched.
- Mythicals (six, final): Dragon and Origami Crane in the game; Pixel Invader, UFO, Crystal Jet and Phantom built in
  Blender and taken, not uploaded. Golden Scarab and Boombox dropped.
- Themed guns: built for Pixel Invader, UFO, Crystal Jet. **With Codex now:** the Dragon's hatchling
  (`.planning/skins/dragon/gun/codex-hatchling-prompt.md`; Alan pastes it; output goes to
  `.planning/skins/dragon/gun/hatchling/`). **Not designed:** the Crane's. **Not built:** the Phantom's lantern.
- Cost since the 00:27 handoff: no agents, no pictures; one prompt file. The primary ended near 64% of its context.

## NEXT ACTION + PLAN
1. **Talk the Crane's gun through with Alan.** What exists: his yes to "four flowers" in words, and a picture he
   then called "really poor" (`.planning/skins/crane/gun/concept/concept.png`). Do not assume which part is poor
   (the flowers themselves, how they sit under the wing, the picture's quality): ask. Have the real model in front
   of you first (`.planning/skins/crane/crane-on-starter.jpg`: indigo paper, white waves and blossoms, wings in a V).
2. **The rule he has not answered:** do shots leave from the themed gun's spot or from where the guns sit today?
   Claude recommends the themed gun's spot.
3. When he brings the hatchling page: check it beside the full Dragon (same outline, hard to tell apart at a fifth
   of the size, four in place two under each wing facing forward). The paste-back note is the deliverable.
4. Then, each as a small prompt he pastes: the Crane's gun once designed; the Phantom's lantern (the design is in
   `.planning/skins/phantom/edge/d/concept-d.png`, under the wings). The Dragon's fireball is a Roblox effect, not a
   model; a concept picture of its look was offered and not yet drawn.
5. After the guns: gun-swap code, the hover spring (crystals, ghost-flames, hatchlings), the Phantom's cloth sway,
   screen sizes, hit copy, uploads, trails; then the four Legendaries.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.
- **Stop rule:** Claude does not take a Codex model over unless Alan asks; a review is one page and one close-up.

## DECISIONS & WHY (since the 00:27 handoff; in the decisions note)
- **The Dragon's hatchling is a lightweight copy** (Alan: "ok lets get codex to make a lightweight model"): one rigid
  piece, 400 to 600 triangles, a 256 colour picture (Claude's numbers). Spots, three sizes, hover with inertia and
  the fireball shot are Roblox work, later.
- **The Crane's concept picture is not accepted** (Alan: "the concept image is really poor for the origami crane").
  The idea of flowers was his yes in words; whether it survives is open until he says what was poor.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above.

## CARRY NOTES / GOTCHAS
- Codex's picture tool drew both gun pictures with placement mistakes; name a picture's mistakes before Alan looks.
- The first Dragon gun idea (orbs in its claws) failed because the proposal was made before checking where the legs
  sit: under the body, too far back. Look at the model first.
- Everything from the 00:27 handoff's CARRY NOTES still applies (see POINTERS).
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- 669696306 Handoff: skins lane, six Mythicals; the Dragon's and Crane's gun pictures wait for Alan
- c73e36bd2 A prompt for Codex to make the Dragon's hatchling as a lightweight copy
- (+ this handoff's commit.)
- Queued: steps 2 to 5 above; older: the doubled Graffiti letter, Cherry Blossom's glow, the moving undersides' cost.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the hatchling as a lightweight copy; the Crane's
  picture not accepted. Checker: docs OK at this handoff's commit.

## POINTERS
- Previous handoff, with the whole session's lessons and carries:
  `handoff-2026-12-09-0027-skins-lane-six-mythicals-dragon-and-crane-gun-pictures.md`.
- Gun pictures: `.planning/skins/dragon/gun/hatchlings/concept.png`, `.planning/skins/crane/gun/concept/concept.png`.
- Built guns: `.planning/skins/pixel-invader/gun/`, `ufo/gun/`, `crystal-jet/gun/`.
