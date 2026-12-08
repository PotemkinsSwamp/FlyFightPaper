# Codex job: Crystal Jet round 6, layered crystal slabs

You built rounds 1 to 5 of this skin. Everything in `.planning/skins/codex-mythical-prompt.md` still applies (how to
talk to Alan, the method, his standing rules, what you must not touch). This file only says what changes.

## Why a round 6
Alan on round 5: "getting closer but it's just missing that edge that makes it a Mythical, right now it's in Legendary
range." Then: "The whole thing is insanely sharp. But a crystal isn't like that ... a crystal grows", and the model is
"super flat and smooth and just not much." He looked at four concept pictures and picked the one with layered slabs.

## The new design (Alan picked it 2026-12-08; it replaces the old painting for the LOOK)
- **`.planning/skins/crystal-jet/edge/d/rear-rules.png` rules.** It is the small rear drawing of the picked picture,
  enlarged. Alan: "it just needs to make it look like the behind view. And add layered slabs." Put it on every page
  beside the model from the same angle.
- `.planning/skins/crystal-jet/edge/d/concept-d.png` is the whole picked picture. Use its big drawing only for the
  finish and for how one slab steps onto the next. **Its far wing has long sharp spikes the near wing does not have.
  Do NOT build them.** Alan: "It doesn't need that. All it needs to do is split it in half and then mirror the left
  side." Build one half and mirror it: both wings are the same.
- Ignore in both pictures: the name, the trail, the guns under the wings, the shots.
- The pictures were drawn by an image model. Where the two drawings disagree, the rear drawing wins.

## Keep from round 5 (do not change)
- The size (16.8 x 14.61 x 2.15 studs), the four gun spots, the nose, and the body plan: two arrowhead plates and the
  long shield on one centre ridge, two blades growing back from the shoulders, the stepped eight-sided nozzle.
- Four separate objects: glowing core, body shell, wings, crest with blades and collar. The shell stays solid.
- Round 5's light: cyan-white at the shoulder and along the centre, the one four-point sparkle, the glow map.
- Low and swept back. Nothing stands up in the camera's view. Render straight from behind and check it.

## What changes
1. **The wings are built from layered slabs.** Each wing is five to seven BIG flat crystal slabs running from the
   root toward the tip, overlapping like growth layers. Each slab is a real piece sitting ON the one below, with a
   real, sharp, shallow step at its edge (his rule: layers are real layers, not painted tiles). No step is taller
   than the wing's own thickness. The slabs differ in size and shape. No regular rows: it must not read as roof
   slates, scales or feathers. Fewer and bigger than the big drawing shows.
2. **A ragged rear edge that comes from the slabs.** The slabs end at different lengths along the rear of the wing,
   so the rear edge is broken and stepped, with a few short chips. The wing tip stays one sharp point. No long
   spikes, no comb, no row of points. The front edge stays clean and straight, with at most two small chips.
3. **Nothing on the wings.** His earlier ruling stands: "I don't like the growth on the wings." The slabs ARE the
   wing. No crystal stands on it.
4. **The body sides get slabs too**, three or four a side, bigger and simpler than the wings', as the rear drawing
   shows. The three top plates and the blades keep their round 5 shapes; give their outer edges a few small chips.
5. **Light in the cracks.** Thin cyan light where slabs meet, painted and marked in the glow map, strongest at the
   body and fading to nothing by the outer third of the wing.
6. **The three top plates are bright violet-pink cut gems** with thin cyan-white light around each. In round 5's
   chase view they were a dark lump.
7. **Still sharp.** Ragged means uneven and grown. Every slab, step and chip has flat faces and crisp edges, each
   face its own brightness, a thin white glint on sharp edges only. Nothing soft, melted or rounded.
8. **The underside** gets three or four big slabs a wing in the same spirit, simpler than the top.
9. **Triangles:** use what it needs, up to 4,000 in all. Planned and mirrored, never random or noise-made.

## Floating crystals (Alan likes them; they are NOT part of the skin's mesh)
- Build ONE small loose crystal as its own model: double-pointed, faceted, violet to cyan, under 100 triangles, in
  `.planning/skins/crystal-jet/floaters/`, with one preview picture.
- Add six named empties `Float1` to `Float6` to the skin's .blend where they hover: two close behind each wing tip,
  two beside the tail, all level with the wings, none above the body. Write their positions into the notes.
- The game will hold and bob them later. No animation in this job. Show them on the page in place.

## The two stops with Alan
1. **Before you build:** one plain picture of ONE wing from above with your slab layout drawn on it (where each
   slab lies, where the steps and the broken rear edge fall), beside the same wing cropped from `rear-rules.png`.
   Two or three plain sentences. Get his yes. This is the "say it back" step that saved the UFO.
2. **After the first whole build that passes its checks:** build the wing alone first and check it in close-up beside
   its crop, then assemble. One page, `build/r06/crystal-jet-for-alan.jpg`: the model beside `concept-d.png`'s big
   drawing, the rear view beside `rear-rules.png`, the chase camera, straight behind, the underside, and round 5
   beside round 6 from the chase camera. In words: triangle count, what is still short of the picture (worst first),
   what you changed.

## When you are done
As in the main prompt: notes in `build/r06/notes.md`, commit by exact path, add what Alan decided to
`docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`. No upload, no Studio, no place save.
