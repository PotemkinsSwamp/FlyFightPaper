# The ceiling, round 2: real panel size

Alan saw your first pictures and refused them, and the fault is mine: I told you a tile is 35 to 45 studs. His words:
**"No, Astra did not make it better. The grids are way too small. Look at an actual classroom. The panels are way bigger
than that ... Real ceiling tiles are at minimum 2 feet ... it makes it look like a bathroom tile more than a ceiling."**

I measured the room by its furniture: a desk top is 108 studs up (30 inches), so **one foot is 43 studs**. A classroom's
usual lay-in panel, 2 x 4 feet, is **86 x 172 studs**; its metal strip (the T-bar, 15/16 inch) is about **3.4 studs**.

The attached picture is your own C picture stretched, three sizes top to bottom: 86 x 172, 120 x 240, 160 x 320. Already
at the top row it reads as a classroom, so size was the main thing. What is still wrong in it, and yours to fix:
1. **The lines read as grey grout.** A real T-bar is flat white-painted metal, a touch LIGHTER than the panel, with one
   thin soft shadow where the panel sits back behind it. No dark outline round every panel.
2. **Every panel has its own tint**, which is what bathroom tiles do. Real panels are all one colour; let them differ by
   almost nothing (a hair of brightness, the direction of the fissures). At most one faint old water mark in the whole
   repeat, or none.
3. **The detail grew with the panel** and goes blurry and worm-like close up. Pinholes and short fissures should be real
   size (roughly 0.3 to 1.5 studs, irregular, soft grey, not black) and sharp at 30 studs away.
4. **It came out grey.** Warm off-white, close to the room's cream walls but a little lighter, and bright: the sunny
   classroom's ceiling, without glaring. Still calm behind white planes.

How, if you agree: **two layers.** The panels and their T-bars as one picture that covers several panels (its own
`studs`), and over it (higher `ZIndex`) a see-through PNG of only pinholes and fissures that repeats at a smaller size,
about 100 to 140 studs per 1024 pixels, so it stays sharp near and fades away by itself far off. Its repeat must not
line up with the panels' repeat, and must never draw across a T-bar in a way you can see (keep it faint, or let the
panel picture carry the bars on the upper layer instead and the grain underneath: bars on top is probably right).
`lay` takes one width and height for both directions; change it if your picture isn't square, and keep its offsets'
meaning (the pattern counts from the room's middle). Long side of the panels: along X or Z, whichever looks better from
the desk and the room view; the lamps are 150 long (X) by 40 (Z).

Hand in **one ceiling in two sizes**, so Alan can judge the size in the real game: `LOOKS = { TRUE = 86 x 172,
BIG = 120 x 240 }`, default TRUE, the grain the same real size in both. Take the old A to F looks out of the file.
Delete your old pictures from `tex/` that nothing uses, and your scratch pictures from the folder.
- `true-sheet.jpg`, `big-sheet.jpg` (the nine views), `true-595.png`, `true-540.png`, `true-room.png` (full size).
- `NOTES.md` rewritten, short. Compile check. Last thing: `look.py --clean`, which must answer "clean".
Everything else in the first order still holds (new file name for every changed picture, no uploads, no symbols, only
your own files). Aim for about 12 minutes.
