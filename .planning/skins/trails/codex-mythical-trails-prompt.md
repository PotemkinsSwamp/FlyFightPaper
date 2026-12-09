# Codex job: preview videos of the four new Mythical trails

Alan pastes one line into Codex per trail (or one line for all four):
`Read D:\FlyFightPaper\.planning\skins\trails\codex-mythical-trails-prompt.md and do the job for <trail name>.`

---

You are working with Alan directly. He is not an engineer: plain English, bad news first, pictures not logs.
Sections 0, 5 and 7 of `D:\FlyFightPaper\.planning\skins\codex-mythical-prompt.md` apply (prove you can run commands
first; commit by exact path; never upload, open Studio or save the place). Do not touch `config/`, `src/` or `tests/`.

## What this is
Every Legendary and Mythical skin comes with a matching trail. Alan approved these four trails in words, as beats
(below). The job: a short 3D preview video of each, flying behind its own skin, for Alan to judge. Nothing goes into
the game yet.

## Use the tool we already have
`tools/art/trail_preview.py` already makes trail videos (read its header and `docs/workshop/tools.md`, the rows for
`trail_preview.py` and `trail_pieces.py`). Run as
`blender -b --factory-startup --python tools/art/trail_preview.py -- <id>`. Trail looks still being reviewed live in
`tools/art/trail_drafts.json`: add one row per trail there, in the words `config/trails.json` uses. New 3D pieces go
in `tools/art/trail_pieces.py`. Change the tools only as far as these four need, and keep every older trail's video
the same (render one old trail before and after to prove it).

Two additions to the tool:
1. **Fly the real skin.** Load the Mythical's own model instead of the starter plane (paths below), at the same size
   and facing as the starter plane, with its trail leaving from the back of the body.
2. **A third shot: a chaser right behind.** Alan's rule for every trail: "If you're chasing a plane and you're right
   behind them, it actually makes it hard to see them and aim. So they can't plume out too much." Add a shot from a
   second plane chasing straight behind at close range (about 30 studs, a little above, aimed at the skin). Measure,
   over that shot, how much of the skin's outline the trail covers, and print the worst frame's number. **Pass: at
   least 75% of the skin stays visible in every frame** (Claude's number; Alan can change it). A trail that fails gets
   thinner or shorter, never the check weaker.

## Rules for all four
- Every piece lives **1 second** (`life` in `config/trails.json`), like every trail. The trail stretches with speed by
  itself; keep the tool's existing growth when fast.
- The main stream is **never wider than the skin's body**; loose pieces never wider than its wings.
- Pieces are small 3D models, tumbling; smoke and haze are the tool's soft cards. No flat drawings.
- Keep patterns plain: no crosses with bent arms, no square spirals, no hooked or bent shapes in pairs, no paired
  lightning bolts.

## The four trails (Alan's yes, 2026-12-09; beats in order)

### Pixel Invader: `pixel_burst`
Model: `D:\FlyFightPaper\.planning\skins\pixel-invader\build\r03\model.blend`. Colours: magenta, cyan, yellow on navy.
1. A thin glowing line leaves the tail in the ship's cyan.
2. Every tenth of a second a big glowing cube drops out onto the line, the colours taking turns: magenta, cyan, yellow.
3. A third of a second later each cube splits into four smaller cubes.
4. Those split again into tiny cubes, then blink out; every cube is gone within the second.
5. The line fades from the back.
Must not look like its shots (small bright square pixels flying forward fast): trail cubes only fall back, shrink and
blink out.

### UFO: `beam_rings`
Model: `D:\FlyFightPaper\.planning\skins\ufo\build\r08\model.blend` (brushed steel, green lights).
1. A soft green haze streams back from the saucer's back, like a levitation beam.
2. Green rings leave it one after another, widen like ripples and fade.
3. About every 3 seconds a tiny 3D cow fades in inside the beam, turning slowly, keeping up with the UFO for a moment
   as if being pulled in. Build the cow as a new piece: a simple, friendly low-poly cow (white with black patches,
   pink nose), about a third of a ring across, under 300 triangles.
4. The cow fades out before it reaches the saucer; the rings and haze fade from the back.
Must not look like its shots (green laser bolts).

### Crystal Jet: `shard_dust`
Model: `D:\FlyFightPaper\.planning\skins\crystal-jet\build\r09\model.blend`. Colours: cyan near the body, blue, violet,
pink at the tips.
1. A thin mist streams back, cyan near the plane, turning violet and pink further back.
2. Small rough crystal chips (like its six hovering stones, but smaller) drop out of the mist and tumble slowly.
3. Each chip glints once, then fades.
4. The mist fades from the back.
Must not look like its shots (crystal shards, long and straight): trail chips are small, rough and slow.
Keep the skin's six hovering stones where they are.

### Phantom: `spirit_wake`
Model: `D:\FlyFightPaper\.planning\skins\phantom\build\r11\model.blend` (teal shroud, green light through tears).
1. Thick teal-green ghost smoke curls out from between its five tail strips.
2. The smoke twists as it drifts back, lit green from inside.
3. Now and then a small green wisp, shaped like its four hovering flames, peels off to the side, flickers and fades.
4. The smoke thins and fades from the back.
The thickest of the four: it gets the strictest look in the chaser shot.

## What to hand back, in `D:\FlyFightPaper\.planning\skins\trails\mythical-review\`
- `<id>.mp4` for each trail you were asked for: the chase camera, the plane alongside, then the close chaser, at
  normal speed then boosting (the tool's usual order).
- `notes.md`: per trail, the chaser shot's worst-frame number (share of the skin still visible), triangle counts of
  any new piece, and anything you could not do.
- If you added tool features or pieces, update their rows in `docs/workshop/tools.md` and run
  `python tools/check_docs.py` before committing.

## When you are done
Commit by exact path. Add one line to `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` saying which trail
videos wait for Alan's look.
