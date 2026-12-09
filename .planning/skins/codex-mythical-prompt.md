# Codex job: build one Mythical skin in Blender, start to finish

**SKIN = none queued.** Built and taken already, all by you: the Pixel Invader (`.planning/skins/pixel-invader/`),
the UFO (`.planning/skins/ufo/`, round 8), the Crystal Jet (`.planning/skins/crystal-jet/`, round 9) and the Phantom
(`.planning/skins/phantom/`, round 11). The Golden Scarab and the Boombox are dropped (Alan, 2026-12-07 and
2026-12-09). Do not start a skin from this file until Alan names one; section 3b below is the Phantom's, kept as the
worked example of a per-skin section.

**One small job first (ten minutes):** the Crystal Jet's gun is not built yet. Build it as section 4 says: the
small faceted blue crystal jet of its painting (`.planning/skins/next-round/short-fins/crystal-jet/crystal-jet.png`,
under the wings), glowing cyan at its mouth, under 300 triangles, in `.planning/skins/crystal-jet/gun/`, with one
preview picture, painted with round 9's soft glow and no bright outline. Then start the Phantom.

You are working with Alan directly in this chat. He is not an engineer: talk to him in plain English, bad news first,
no logs or jargon. He looks at pictures, so show him pictures with arrows, not numbered maps or texture sheets.

## 0. First, prove you can work on this PC (2 minutes)
Run `python --version` and `D:/Blender/blender.exe --version`, and write then delete a file `tmp-ok.txt` in
`D:\FlyFightPaper\.planning\skins\`. If any of these fail (the known fault reads `CryptUnprotectData failed`), STOP and
tell Alan in one line. Do not reach for computer-use or any other workaround. Without commands this job cannot be done.

## 1. Read these, in this order (and only these)
1. `AGENTS.md` (repo root): the rules of the project. Hard limits apply to you too.
2. `.claude/skills/concept-to-blender/SKILL.md`: THE METHOD. Follow its steps 1 to 9 in order. Its tools sit beside it
   (`sheet_tools.py`, `match_views.py`, `measure.py`, `overlay.py`).
3. `docs/workshop/lessons.md`: the lesson on sheet views, points 13 to 15 (search "sheet views"), and the two notes on
   Blender paths (search "Blender in the background").
4. `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the last ten entries (the fin rule, the four settled
   designs, the weapons plan) and the "Mythicals must be easy to build" entry near the top.
5. The worked example, the Pirate, built the same way last week. Copy its layout and reuse its scripts:
   - measuring: `.planning/skins/pirate/measure/traced.py` (every number), `make_map.py`, `piece-map.json`
   - building: `.planning/skins/pirate/build/make_spec.py`, `paint.py`, `round.sh`, `whole.sh`, `for_alan.py`,
     `fit_camera.py`
   - the builder they drive: `tools/art/sheet_model.py`; shared outline helpers: `.planning/skins/outline_tools.py`
   - checks they call: `.planning/skins/hot_rod/build/player_view.py` (the game's camera) and `roblox_check.py`
   A second example with layered plates: `.planning/skins/mech/`. The first skin built from this prompt, by Codex:
   `.planning/skins/pixel-invader/` (its `build/r03/notes.md` and `rear-comparison.jpg` show the page Alan liked).

## 2. What you build from
- **The design (Alan OK'd it; it wins every argument):** `.planning/skins/next-round/short-fins/<id>/<id>.png`.
  Ignore four things in it: the written name, the trail, the two guns under the wings and the shots.
- **The small drawing in its lower right corner is his design for the BACK.** On the UFO he judged every round
  against it ("look at the rear detail concept. And look at yours. Completely different"). Put it on every page
  beside the model from the same angle. Where it disagrees with the big picture, show him both and ask which rules.
- **The measuring sheet (six flat views; drawn by an image model and NOT yet checked by anyone):**
  `.planning/skins/model-sheets/mythical/<id>/<id>-sheet.png`. Step 1 of the method is checking it: list where its
  views disagree with each other or with the design. If it is too wrong to measure, redraw it with your picture tool
  from the brief beside it (`prompt.txt`, made by `../make_briefs.py`) and say so.
- **Our plain plane, for size and length:** `.planning/skins/next-round/our-plane.png`. The skin covers the same
  footprint; length about 1.15 times the wingspan. Do not build it short.

## 3. Alan's standing rules for every skin (his words where quoted)
- **Fins:** "we need to stop making such long fins ... the fins are in the way" (the camera flies behind and above).
  But "they can still have fins ... we can get creative about the fins": fins point BACK past the tail, not up.
  A skin whose design has fins must still read as having fins from behind and from the side: low, stepping or
  sweeping back, at most a small step above the body's top (the Pixel Invader's first build laid them level with the
  body and they vanished). Render straight from behind and check this before he sees anything.
- **Every side has a design.** No blank underside or back. Use the sheet's BOTTOM and BACK views; if they are empty,
  draw a concept of that side first and show him.
- **Soft edge shading, never hard dark outlines** painted on the model.
- **Small details are real pieces** (windows, lights, rings): separate, joined, deep enough to read as 3D, plain paint.
- **Layers are real layers:** a plate that sits on a surface is a piece ON it, overlapping, not a painted tile.
- **One skin across parts:** no visible cut where pieces meet; one pattern, one colour run.
- **Match the design.** Same shape, proportions and colours. Any change you want: ask him first. Keep the design's
  THICKNESS too: the Pixel Invader's second build was flattened to a wafer and had to be thickened again.
- **Roblox limits:** one mesh, at most 4,000 triangles, one 1024 picture set, every piece closed with real thickness.
- **Colours:** measure the render against the design (the Pirate's `tones.py`); a dull render is your light, not the paint.

## 3b. This skin: the Phantom (Alan's rulings so far)
- **The design changed on 2026-12-08, before any build. Build from
  `.planning/skins/phantom/edge/d/concept-d.png`, which Alan picked out of four concept pictures.** It replaces
  `next-round/short-fins/phantom/phantom.png` for the look; that older picture and its measuring sheet
  (`model-sheets/mythical/phantom/phantom-sheet.png`) now only give the body plan, length and wingspan. If you need a
  six-view sheet of the new design, draw one from `concept-d.png` and check it as the method says.
- **Its right-hand drawing is the view from behind and it rules** (enlarged: `edge/d/rear-rules.png`). It is drawn
  from higher than the game's camera; still take the shapes of the top and back from it.
- What it is, in his words: "the fabric is covering the spirit" and "you can see the spirit underneath the tear."
  A long bright green spirit-flame lies along the back in a long low lantern (thin STRAIGHT bars running front to
  back, like the lantern guns), a dark teal torn cloth shroud is draped over it, and the spirit shows through
  long tears. He rejected hoop ribs round the spirit: "I just don't like those ribs."
- Build the tears as REAL holes in a solid shell, with the lantern and a real glowing flame piece inside (real
  depth, nothing see-through). The glow is one soft field spilling onto the cloth round each tear (3d).
- Wings: "torn fabric bat wings", as in the view from behind: thin spars fanning back from the body, cloth between
  them, a torn hem. Both wings mirror each other, and both drawings must be one object: where they disagree, the
  view from behind wins.
- The cloth must move: "it would need to move, kind of like how the Ninja's fabric moves." So the tail strips and
  the torn wing hems are built with joints (bones) the way the Ninja's scarf is (`.planning/skins/ninja/`,
  `src/client/NinjaMotion.luau`, and the lesson on the Ninja's rig in `docs/workshop/lessons.md`). The cloth over
  the body is stretched tight and stays still. Keep the moving cloth to a few long strips. You add the joints; the
  sway code is Claude's, later. No animation in this job.
- Fix these drawing mistakes, do not copy them: the extra pair of lantern mounts on top of the wings in the view
  from behind; the tail, which is too long (the longest strip passes the end of the body by no more than a third
  of the body's length); the saw-toothed cloth edges that read as leaves (fewer, bigger tears).
- Claude's warning to Alan, which he heard before picking: in this picture the lantern's bars barely show. At
  stop 1 say back, on a marked picture, how many bars there are and how much of the lantern shows through each
  tear, and get his yes.
- Three or four small loose ghost-flames hover behind the wing tips and tail: one small separate model plus named
  empties, as the Crystal Jet's crystals (3d).
- **Triangles: up to 6,000 for this skin** (Alan, 2026-12-08, on round 1 at 3,960: "we can up the triangle count
  for this one"). The 4,000 in section 3 stays the rule for every other skin. Spend the extra on cloth that reads as
  cloth (thin layered ribbons, ragged torn ends, the tears' curled lips), not on hidden parts.
- The smoke streaming off the back is the trail, not the model. The two lanterns under the wings are its guns,
  built apart (section 4). Nothing stands up above the body. Finish: a soft satin cloth, not mirror metal.

## 3c. What the UFO taught (it took eight rounds; these would have saved five)
- **Say it back before you build it.** Anything you cannot read off the picture with certainty (what a light is,
  where it sits, whether a line is one piece or two): mark up one picture, describe it in two or three plain
  sentences and get his yes first. The UFO's back lights failed three times without this and passed first time with it.
- **Inset means cut into the surface.** A light, socket or window drawn as part of a surface is sunk into that
  surface (hole, ring, recess, piece seated in it). Never hang it on, under or behind. If the surface is too thin
  there, thicken it locally and tell him.
- **One piece stays one piece.** Do not add joints, bands or splits the rear drawing does not show ("one continuous
  line from the cockpit down to the back ... no dividing band").
- **Sizes from both views.** Do not enlarge or shrink a part from the angled picture alone; check it in the rear
  drawing too (the UFO's cockpit was made a fifth too big this way).
- **Keep what he says is good.** When he says a view is right, do not touch it again; change only what he names.
- **Glow strength and final shine are set in Roblox.** Mark where it glows; do not spend rounds on halos.

## 3d. What the Crystal Jet taught (nine rounds; these would have saved six)
- **Ask "is it a Mythical from behind?" before you build.** Five rounds matched the Crystal Jet's painting and Alan
  still said "right now it's in legendary range": from the game's camera it was a plain plane's outline in a new
  colour, with flat smooth surfaces. At stop 1, put the design's rear drawing beside our plain plane from the same
  angle. If it reads as a recoloured paper plane, say so and offer ONE concept picture of what would lift it (he
  picked layered slabs out of four such pictures). His call; do not redesign on your own.
- **The rear drawing rules the shapes of the top and back. The big drawing rules light and colour.**
- **Planned, mirrored shapes. Never random or noise-made triangles** (he called them "diseased lumps").
- **Not too clean.** "It's just too perfect ... cartoony and blocky and less like actual crystals, like actual
  geology." Grown or torn things get uneven pieces, real thickness with real drops, and broken edges.
- **Depth comes from a narrow soft shadow in the crevices**, deep colour, never black, never an outline.
- **Glow is one soft field from its source that flows across the pieces.** No bright line round every piece: "it's
  just highlighting the edge of the object, which makes it look like it's not connected to the model."
- **Numbers say how much light, not where.** Use the brightness numbers (`crystal-jet/build/brightness.py`), then
  the blur test (blur both rear pictures by 3% of the width; same bright centre, same fade) and the line test (no
  piece has a bright line all the way round it).
- **No plain see-through.** It turns the model pale and ghost-like in Roblox (tested in Studio). Solid shell; the
  inner light is paint plus the glow map. Split the skin into separate objects only where the game must treat a
  piece differently, and say why.
- **Do not model what a solid shell hides.** The Crystal Jet's hidden core cost 320 triangles for five rounds.
- **Loose pieces the game will move** (hovering crystals, swaying tatters) are small separate models plus named
  empties at their spots, with positions in the notes.

## 4. Weapons (decided 2026-12-08; the gun is NOT part of the skin's mesh)
- The skin carries **four gun spots, two under each wing**, as named empties `Gun1` to `Gun4` in the .blend (inner
  pair, outer pair), each where a small gun can hang with its whole top under the wing. Write their positions into the
  round's notes. (The UFO was the exception: its guns sit in sockets in the wing's front lip.)
- After the skin passes, build **the skin's one gun as its own small model** (for `phantom`: the small dark iron lantern of the design, with a green spirit flame glowing inside its glass), under 300 triangles, in its own folder
  `.planning/skins/<id>/gun/`. The game will scale it to three sizes; build one.
- No shots, no trail, no animation in this job.

## 5. Where you work, and what you must not touch
- Everything goes in `.planning/skins/<id>/` with the Pirate's layout: `measure/` and `build/rNN/` per round.
- Another agent works in this repo on the same branch. Touch nothing outside `.planning/skins/<id>/`, and commit by
  exact path only (never `git add -A`). Commit after each working step with a plain message; the commit hook pushes.
- Scratch scripts go in your temp folder and get deleted.
- NEVER: upload anything, open or save the Roblox place, open Studio, spend Robux or credits, change `src/`,
  `config/`, `assets/` or `tools/` (if `sheet_model.py` truly lacks something, add an option that leaves old specs
  unchanged and say so), or use desktop/screen control.

## 6. The two stops with Alan
1. **After measuring (method step 6):** show him one plain picture of the design with arrows on anything you are
   unsure of, and your questions, each with your recommendation. Tell him how hard each choice is to build. Wait for
   his answer. Keep the numbered piece map to yourself.
2. **After the first whole build that passes its checks (method step 9):** one page, `build/rNN/<id>-for-alan.jpg`:
   the model beside his design picture at the same angle, the game's chase view, straight from behind, and the
   underside. With it, in words: triangle count, what is still short of the picture (worst first), and what you
   changed from the design. Do not polish for ten rounds before showing him; show the first honest pass.

## 7. Checking your own work
The method asks for an independent reviewer at steps 7 and 8. Do it as a separate fresh look: compare each close-up
and the whole model against the same crop of the design, write down every difference before deciding which matter,
fix the real ones once, then show Alan. Never report a check as passed without having run it; paste the numbers
(count, sizes, outline scores, triangles) into the round's `notes.md`.

## 8. When you are done
Follow AGENTS.md "Keeping the docs": add what Alan decided to the decisions note named above, then write the handoff
with the `handoff` skill (say which model built it and what it cost in tokens and minutes) and commit it.
