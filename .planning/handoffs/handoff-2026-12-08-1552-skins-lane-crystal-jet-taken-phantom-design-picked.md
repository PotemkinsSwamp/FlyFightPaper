# HANDOFF — 2026-12-08 — Skins: Crystal Jet taken at round 9; the Phantom's design changed to picture D and waits for Alan to start Codex

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=.planning/skins/codex-mythical-prompt.md, .planning/skins/crystal-jet, .planning/skins/phantom/edge, docs/decisions, docs/workshop
**Time:** 2026-12-08 15:52 -05:00

★ START HERE: this seat still WAITS for Alan. He runs Codex himself on the Mythical skins from
`.planning/skins/codex-mythical-prompt.md` (now set to the Phantom). When he brings a round, look at it beside his
picked picture, above all its view from behind, say what is off, worst first, and give a short note he can paste back.
Done per request = he has the note. Start nothing on your own. Lane goal: 16 Common / 12 Rare / 9 Legendary / 7 Mythical.

> Read on demand: AGENTS.md → this file → `.planning/skins/codex-mythical-prompt.md` (sections 3b and 3d) →
> `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, the last six entries → `docs/workshop/lessons.md`
> "Reviewing a Codex skin round". Memories: mythical-reads-from-behind, prove-with-the-real-thing,
> codex-prompts-alan-runs, soft-edges-not-outlines, layered-parts-are-real-layers, no-long-tail-fins,
> ask-what-his-problem-is, explain-plans-in-text.

## STATE (verify before acting)
- HEAD `764399e35` + this handoff's commit (main), pushed by the commit hook. Confirm: `git rev-parse --short HEAD`.
  Codex and the beta lane commit to the same branch: commit by exact path.
- Tests: not run (no game code, config or asset touched by this lane). No upload, no place save. Studio was used once
  for a see-through test; the test folder `ZZ_CrystalTest` was deleted and re-checked (0 left).
- Crystal Jet: taken at `.planning/skins/crystal-jet/build/r09/` (Alan: "alright crystal is done lets move on to the
  next one"). Its gun is NOT built; the prompt asks Codex for it first.
- Phantom: no build yet. Design = `.planning/skins/phantom/edge/d/concept-d.png` (Alan: "i say D").
- Cost this session: no agents. Codex pictures launched from here: 8, about 270,000 Codex tokens (Alan's ChatGPT
  plan). Wall clock about 14 hours with long waits. The primary ended near 45% of its context.

## NEXT ACTION + PLAN
1. **Wait for Alan.** He pastes `Read .planning/skins/codex-mythical-prompt.md and do that job.` into Codex. Codex's
   first stop is a "say it back" picture of the lantern under the shroud; its second is the first whole build.
2. When he brings a Phantom round: check = the model reads from behind as the picked picture's right-hand drawing
   (`edge/d/rear-rules.png`), the spirit shows through real holes, the glow is one soft field, nothing stands up.
3. After the Phantom: the Boombox picture still needs his yes or no
   (`.planning/skins/next-round/short-fins/boombox/boombox-for-alan.jpg`); run the "from behind" check on it first.
4. After the Mythicals are built: gun-swap code, the loose-crystal spring code (plan OK'd, below), the Phantom's cloth
   sway (copy `src/client/NinjaMotion.luau`), screen sizes, hit copy, uploads; then the four Legendaries' sizes,
   movement and trails.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each Mythical's design.
- **Stop rule:** Claude does not take a Codex model over unless Alan asks. A review is one look at the round's page
  plus one close-up crop and, when light is the complaint, the brightness script; no agents.

## DECISIONS & WHY (this session; all in the decisions note)
- **Crystal Jet became layered crystal slabs** after five rounds that matched the painting and still read "legendary
  range": from behind it was a paper-plane outline in purple. He picked concept D of four drawn from round 5's model.
- **No plain see-through.** Tested in Studio on our own Blender-made plane pieces: it turns a model pale and
  ghost-like. Solid shell, painted glow, a real glowing piece in real openings.
- **Glow, not highlights** (his words in the note): one soft field from the body across the slabs, narrow indigo
  shadows in the cracks, no bright line round any piece.
- **Loose crystals move by a spring in code, for looks only** ("Yeah, that's how that'll work"): home spots
  `Float1`-`Float6`, leash, three numbers on a dev button; optional scatter on a kill, not decided. Not built.
- **Phantom redesigned before any build**: spirit in a long lantern under a torn shroud, torn fabric bat wings, cloth
  that sways like the Ninja's. He picked D over my pick C (shroud only); I told him D's lantern bars barely show.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the concept-to-blender skill; the memories named above; the global rule on a ruled picture.

## CARRY NOTES / GOTCHAS
- Three of my paste-back notes sent Codex the wrong way (lessons.md has the four patterns). Ask for both ends in one
  note, check each line against the picture that rules, and add a placement test to any number target.
- A concept picture drawn from the current model costs about 30,000 Codex tokens and settles a direction faster than a
  build round: `codex exec -s workspace-write - -i <pictures> < prompt.txt`, collect from
  `~/.codex/generated_images/<session id>/` (session id at the top of `log.txt`).
- Codex's picture tool draws the two views of one craft differently; name the mistakes to Alan before he looks.
- Studio is shared: someone started Play mid-test and my test folder could not be deleted until Edit was back.
- AAR, proposed and not applied (Alan's OK needed), for the concept-to-blender skill: a step 0, "from the chase
  camera, beside the plain plane, does it read as more than a recoloured plane? If not, concept pictures first";
  and, carried from the last two handoffs, step 6 "say back every unclear part on a marked picture" and step 8.5
  "render straight from behind and check height before showing".
- `state/STATE.md` is at 59 of its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- ef5241eb2 Alan: the Crystal Jet becomes layered crystal slabs; round 6 prompt for Codex and the four concept pictures
- d377eeb66 Crystal Jet: close-up of the picked picture's wing beside round 6
- 3a2ce2bd8 Crystal Jet: close-up of the picked picture's wing beside round 8
- c0b4a7270 Alan: the Crystal Jet is taken; the skin prompt now sends Codex to the Phantom with what the Crystal Jet taught
- 764399e35 Alan: the Phantom becomes a spirit in a lantern under a torn shroud; the skin prompt builds from picture D
- (+ this handoff's commit. Codex's own: Crystal Jet rounds 1 to 9, 31c1583cc..729adf151. Others in the range are the
  beta lane's.)
- Queued: steps 3 and 4 above; older: the doubled Graffiti letter, Cherry Blossom's glow, the moving undersides' cost.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the slab look, Crystal Jet taken, the spring plan for the
  loose crystals, the Phantom's new design.
- `docs/workshop/lessons.md`: "Reviewing a Codex skin round: four ways Claude's own notes sent it wrong".
- `.planning/skins/codex-mythical-prompt.md`: SKIN = phantom, section 3b rewritten, new section 3d.
- `state/STATE.md`: the Mythicals line. Memories: mythical-reads-from-behind, prove-with-the-real-thing (new).
- Checker: docs OK at this handoff's commit.

## POINTERS
- Prompts: `.planning/skins/codex-mythical-prompt.md`, `.planning/skins/crystal-jet/codex-round6-prompt.md`.
- Crystal Jet: `build/r09/`, concepts `edge/a..d/`, `floaters/`, close-ups `r03-`, `r06-`, `r08-*-closeup.jpg`,
  `build/brightness.py`.
- Phantom: `.planning/skins/phantom/edge/a..d/` (`d/concept-d.png`, `d/rear-rules.png`).
- Codex's skins handoffs: `.planning/handoffs/handoff-2026-12-08-skins-crystal-jet-round-nine.md` and earlier.
