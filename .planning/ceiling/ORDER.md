# The classroom ceiling: a good texture (Astra: the look; Claude: the code round it)

We work on this together, in the real project (`D:\FlyFightPaper`), in the real game. You own how the ceiling looks.
The game: paper planes dogfight over a toy town built on a classroom floor. The ceiling is what fills the screen
whenever a player climbs.

## What Alan (the owner) and a playtester said
- A playtester, 2026-12-19: "Add a ceiling tile texture, because it's really hard to tell how far you are from the
  ceiling." Alan: "That's a good idea."
- I drew plain strips on a flat colour myself. Alan: **"The ceiling tile texture, not great. I would work with Astra on
  that and try to get like a good texture for the roof."** The first attached picture is that try, refused.
- His taste elsewhere: hand-made and warm beats clean, generic Roblox; but this is the school's own ceiling, a real
  thing in a real classroom, not something a child made. Alan on bright surfaces: "the whites are too bright ... like
  looking at snow on a sunny day". Small print and gimmicks annoy him.

## What to make
**Three different good ceilings, A, B and C, each finished**, so Alan can pick from the real game. All three must be a
believable school ceiling a player knows at a glance (for instance: pinholed mineral-fibre tiles in a thin metal grid;
square perforated acoustic tiles; a warmer, older, slightly worn one). Choose the three yourself; they must differ in
more than colour. Say in `NOTES.md` which one you would ship and why.

What a good one does:
1. **It tells you how near it is.** From far: a calm grid whose squares grow as you climb. Closer: detail that was
   invisible appears (pinholes, fissures, the grid's bevel, its shadow line). At 30 studs away the surface must look
   close and solid, not blurry and not empty. This is the reason for the whole job.
2. **It looks good at every distance**, with no visible repeat: one picture must hold several tiles, each a little
   different (some turned, a faint water mark, one tile a little off), and nothing so striking that the eye finds it
   again every few tiles. No shimmer or moire far away.
3. **It stays behind the game.** Planes (many are white or pale paper), tracers and the hanging toys must read clearly
   in front of it. Low contrast, warm off-white, a little darker than the lamps. The room's walls are cream.
4. The tiles' size is yours to pick (now 70 studs; a plane is 16 studs long, the room 2,800 x 2,200, the ceiling
   620 up). A real 2-foot tile beside a paper plane would be about 35 to 45 studs.

## How it works (tested today, all true in this Studio)
- **You own one file, `src/client/CeilingLook.luau`**, and the folder `.planning/ceiling/`. `lay(piece, picture, studs)`
  in that file covers a piece's underside with a picture on the room's own grid, joined across all 18 pieces: leave its
  offsets alone. `build(pieces)` returns a function that gets `true` in a match and `false` at the desk and in menus.
- **Your pictures:** save them as PNG in `.planning/ceiling/tex/`; Studio shows them as
  `rbxasset://textures/ffpceiling/NAME.png`. Studio remembers a picture by its name: **a changed picture needs a new
  name** (a1.png, a2.png ...). At most 1024 x 1024, and it must join itself on all four sides. Picture top = +Z side.
- `texture.Color3` multiplies the picture, and may go above 1 to lift it out of the ceiling's shade (the underside gets
  no sun). Use it for the match and menu brightness.
- A second `Texture` may lie over the first (a higher `ZIndex`, a see-through PNG, a different `studs`): handy for broad
  faint stains that hide the repeat, or fine grain for close up. Two layers at most: phones draw this.
- Bump maps (`NormalMapContent`) and glow masks (`EmissiveMaskContent`) do NOT show local files in Studio, so you can't
  judge them: paint the light into the picture instead (a soft lit edge and a shadow line on the grid's bars).
- Real parts are allowed for the grid's bars where a picture can't do it, at most about 150 for the whole ceiling,
  anchored, no collide, no query, no touch, no shadow. Prefer none. The bars must not hang lower than 4 studs.
- Put the three in one table, `LOOKS = { A = ..., B = ..., C = ... }`, and `build(pieces, pick)` with `pick` defaulting
  to your favourite. The look tool shows one with `--pick B`.
- Make the pictures however you do it best (your image tool, or drawn with Python and PIL/numpy; both are installed).
  A painted one must still join itself: check it laid 3 x 3.

## How you see the real game
Roblox Studio is open on the real place, in its editor, and Rojo is connected: about a second after you save
`CeilingLook.luau`, Studio has it. Then:

    python .planning/ceiling/look.py .planning/ceiling/a-sheet.jpg --pick A      nine views on one sheet (a few seconds)
    python .planning/ceiling/look.py .planning/ceiling/near.jpg --only climb --pick A
    python .planning/ceiling/look.py --one .planning/ceiling/room.png room --pick A      one view, full size
    python .planning/ceiling/look.py --plane OUT.png X Y Z CLIMB HEADING --pick A        a plane anywhere, chase camera

Read the tool's top lines. The first word it prints must be `ok`. **Open every picture and look at it: the picture is
the judge, not arithmetic.** Build, look, fix, look again. Judge one view at full size too, and one scaled to 780 wide
(a phone). Views: climb-300/450/540/595 are the same climb at rising heights (the ceiling is at 620).

## Limits
- Edit only `src/client/CeilingLook.luau` and files in `.planning/ceiling/` (not `look.py` or `preview.lua`: ask me in
  the notes). No git commands that change anything. Never press Play, save or publish in Studio; never use another
  Studio window than the tool's.
- **No uploads of any kind.** The owner decides on that later.
- The finished picture goes through Roblox's automatic picture check, which has banned this account over an accidental
  pattern: no shape that could read as a symbol, letter, number, cross-with-hooked-arms, or body part, also not where
  four tiles meet or in the fissures. Look at each picture flat and 3 x 3 with that in mind.
- Check that the file compiles before you hand in:
  `D:/FlyFightSteam/tools/luau/bin/luau-compile.exe --null src/client/CeilingLook.luau`.

## Hand in (in `.planning/ceiling/`)
- `a-sheet.jpg`, `b-sheet.jpg`, `c-sheet.jpg` (the nine views of each), and `a-595.png`, `b-595.png`, `c-595.png`.
- `flat-3x3.jpg`: each picture laid 3 x 3, flat, side by side.
- `NOTES.md`, short: the three in one line each, your favourite and why, what you could not judge.
- Last thing: `python .planning/ceiling/look.py --clean` (puts the place's own light back; it must answer "clean").

Aim for about 25 minutes. If something blocks you (Studio stops answering, the tool fails for a reason that isn't your
file), stop and write what happened in `NOTES.md`.
