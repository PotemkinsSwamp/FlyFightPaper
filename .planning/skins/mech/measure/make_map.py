"""Mech: writes piece-map.json (the numbered pieces, their cards, the questions and the exceptions). A working file: Alan
gets the questions as plain pictures (.planning/skins/questions_page.py mech).
    python .planning/skins/mech/measure/make_map.py
    python .claude/skills/concept-to-blender/sheet_tools.py map .planning/skins/mech/measure/piece-map.json
Every number is in sheet pixels, read off grid-*.png and `.planning/skins/sheet_sizes.py mech`. The top and bottom views
lead for lengths and widths. The side view is drawn from ahead and above: a piece off the middle line is drawn about as
far BEHIND its real place as it is out from the middle (the near side; the far side's copy that far AHEAD), and about
0.57 of that distance LOWER (the far copy that much HIGHER). So a place along the body comes from the top view, and a
height off the middle line is the middle of the near and far copies. The front view is drawn 1.16 times wider and 1.28
times taller: directions only. Sizes are along each piece's own length, width and thickness; restate them the way
`sheet_tools.py numbers` measures when the build's traced.py exists.
"""
import json
import os

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
import sys; sys.path.insert(0, HERE)
import traced as t


def card(plates):
    """A group of stacked plates' card: the median long and wide of their traced outlines (a high plate reaches LAP over
    its neighbours all round) and the median thickness (its height above the skin plus how deep its base sits in).
    plates: [(outline, height, grown)]."""
    def ext(P):
        P = np.array(P, float); c = P - P.mean(0); e = np.sort(np.ptp(c @ np.linalg.svd(c, full_matrices=False)[2].T, 0))[::-1]; return e[0], e[1]
    rows = [(ext(P)[0] + 2 * t.LAP * g, ext(P)[1] + 2 * t.LAP * g, h + t.SINK) for P, h, g in plates]
    return [round(float(v), 1) for v in np.median(np.array(rows), 0)]


HEIGHT = {"low": t.LOW, "high": t.HIGH}
stacked = lambda plates, groups, low=None, high=None: [(plates[n][1], (low or t.LOW) if g == "low" else (high or t.HIGH), g == "high") for g in ("low", "high") for n in groups[g]]
SHEET = ".planning/skins/model-sheets/legendary/mech/mech-sheet.png"
P = []
_a = np.asarray(Image.open(os.path.join(HERE, "..", "..", "..", "..", SHEET)).convert("RGB")).astype(int)
_fg = np.sqrt(((_a - np.median(_a[:20, :20].reshape(-1, 3), axis=0)) ** 2).sum(axis=2)) > 60
_near = ndimage.distance_transform_edt(~_fg, return_indices=True)[1]


def on_piece(m):
    """A mark that fell on the background moves to the nearest drawn pixel (thin fin tips are a few pixels wide)."""
    x, y = int(round(m[0])), int(round(m[1]))
    if not _fg[y, x]:
        y, x = (int(v) for v in _near[:, y, x])
    return [x, y] + list(m[2:])


def piece(i, name, kind, count, marks, size=None, parent=None, of_parent=None, note=None, count_in=None):
    d = {"id": i, "name": name, "kind": kind, "count": count, "marks": {v: [on_piece(m) for m in ms] for v, ms in marks.items()}}
    if size:
        d["size"] = size
    if parent:
        d["parent"], d["of_parent"] = parent, of_parent
    if note:
        d["note"] = note
    if count_in:
        d["count_in"] = count_in
    P.append(d)


# Heights are side-view rows: the nose tip and the wings are at row 306, the keel at 312.
piece(1, "body: a gunmetal folded-paper hull (a tall pointed nose wedge, a low wide shoulder ledge behind it, a full-height block at the back that the fins stand on, a nearly flat underside)",
      "body", 1, {"top": [[130, 652]], "side": [[200, 302]], "three_quarter": [[1215, 335]], "front": [[836, 262]], "bottom": [[1200, 640]]},
      [490, 110, 76], note="490 long from the nose tip to the back plate (the fins' tips reach 535: the whole length). Half width, from the bottom view and the top view ahead of the wings: 9 at 25 from the tip, 17 at 50, 25 at 75, 33 at 100, 41 at 125, 44 at 150, 52 at 185 (where the wing's front edge leaves), about 55 along the wings, 48 at the back plate. Underside nearly level at row 312, rising to about 300 under the back plate, which is raked (its foot 55 ahead of its top). Nose: a ridge on the middle line rising from the tip (row 306) to 282 at 50, 269 at 75, 257 at 100, then gently to 246 at 175. Behind the nose the hull's top is the shoulder ledge at row 282 (30 above the keel), where the struts and shoulder plates sit, out to the wing root; the rails stand on it. From about 420 to the back the hull is a full-width block as tall as the rails (row 236): the fins stand on it")
piece(2, "wing: a flat swept slab, level, low on the body (row 306); its clipped tip is its rearmost point", "sheet", 2,
      {"top": [[400, 520], [400, 786]], "side": [[430, 314]], "three_quarter": [[1500, 290], [1215, 150]], "front": [[680, 276], [990, 276]], "bottom": [[1380, 550], [1380, 756]]},
      [310, 116, t.WING_T[0]], 1, 0.69, "BUILT AS one solid blue piece, 6 thick at the root to 3.5 at the tip (my estimate), its flat panels and seams painted; the plates of piece 12 lie on it. Top view, out from the middle line: front edge from 185 along the body and 53 out, straight to the tip's front corner at 449 along and 210 out (307 long); the tip is clipped 6 long; back edge from the tip (455, 206 out) forward to the body at 409 along. Wingtip to wingtip 424 (the bottom view 420, the front view draws 491: not used). Thickness is my estimate from the front view, which draws thick riveted slabs: 10 at the root to 4 at the tip. The side view draws the near wing as a long strip seen from above (exception X2)")
piece(3, "deck rail: a tall square beam along the back, one each side of the middle groove, its front end sloped; its outer wall carries the vent panel", "plate", 2,
      {"top": [[400, 643], [400, 663]], "side": [[330, 247]], "three_quarter": [[1400, 238], [1352, 212]], "front": [[826, 232], [847, 232]], "bottom": []},
      [322, 61, 19], 1, 0.72, "BUILT from 168 along, 50 tall (61 the way `numbers` measures it, along its own axes: its underside rises with the raked back face) (the beam with its sloped front; the 63 ahead of it is the brow plate, piece 14), level. From 105 behind the nose tip to the back plate (385 long). Top view: the groove is 10 wide; each rail's top runs from 5 to 21 out (16 wide); its outer wall's foot is about 27 out (the wall leans out a little). Top at about row 236, with a sloped front: row 262 at 105 along, 241 at 200. The side view draws the near rail's top rising from row 243 at 198 along to 228 at 383 along (the hull grows a little taller towards the back, as on the Pirate; the fins' feet average row 235): TO READ at the build whether the top is level or rises about 10. It stands on the shoulder ledge (row 282): 46 tall, 2 more sunk in. Your picture and the three-quarter view both draw two beams with a slit between: the paper plane's centre fold, as on the Rocket and the Bumblebee")
piece(4, "tail fin: a swept blade with a sloped top, standing on the back block's outer edge, leaning out about 8 degrees", "sheet", 2,
      {"top": [[545, 608], [545, 697]], "side": [[505, 200], [450, 195, "far"]], "three_quarter": [[1560, 150], [1480, 110]], "front": [[782, 150], [892, 150]], "bottom": [[1525, 607], [1525, 698]]},
      [142, 66, t.FIN_T[0]], 1, 0.32, "BUILT AS one solid blue piece, 5 thick at the foot to 3.5 at the top, with the plates of piece 13 lying on both faces. Side view, the near fin (drawn 14 behind its real place): foot from 452 to 532 at row 244 (80 long), front edge up to (500, 152), a sloped top to its back corner (558, 140), back edge down to the foot: 103 tall, top 58 long, swept back 48. Top view: foot front at 421 along and 36 out, foot back at the back plate (487 along), the top's back corner at 531 along and 47 out. The foot is at the rails' height (row 236: the near copy is drawn at 244, the far one at 226). Lean: the front view draws 11 degrees, the top view 6; built at 8, as on the Rocket and the Bumblebee. About 7 thick at the foot, 5 at the top (front and top views). Two fins only: the side view's second fin is the far one (exception X1); their tips show behind the body in the bottom view")
piece(5, "side pod: a silver ball with a gold band round its middle, lying along the shoulder ledge beside the rail's vent wall (Alan, 2026-12-07: the sheet's ball, not his picture's piston)", "tube", 2,
      {"top": [[328, 601], [328, 705]], "side": [[343, 292], [242, 236, "far"]], "three_quarter": [[1425, 268], [1272, 226]], "front": [[781, 258], [892, 258]], "bottom": []},
      [49, 37, 37], 1, 0.10, "PLACE (Alan, 2026-12-07): the near side of the three-quarter view, mirrored: 274 to 322 along, its middle 45 out and at row 266.5, right behind the vent, against the rail's clad wall, its back end in the housing, the gold band on its back half. Alan, 2026-12-07: the ball. 'The ball is easier to build ... there's really no difference in look between the two ... the pistons just add so much more complexity' (his picture draws a piston: two joints and a gold rod; not built). 49 long and 37 across, rounded at both ends, from 242 to 291 along the body, its middle 52 out and at row 264 (the near copy is drawn at 292, the far one at 235), sitting on the ledge beside the rail's vent wall, its back end going into the shoulder plate's housing. The gold band is 12 wide round the middle, a little proud of the silver (three-quarter view)")
piece(6, "shoulder plate: a thick silver riveted slab with angled ends, raised on a low housing on the shoulder ledge, behind the strut", "plate", 6,
      {"top": [[420, 602], [420, 704], [395, 620], [395, 728], [370, 618], [372, 730]], "side": [[410, 275], [330, 220, "far"]], "three_quarter": [[1465, 225], [1375, 182]], "front": [[780, 226], [893, 226]], "bottom": []},
      [81, 30, 9], 1, 0.18, "BUILT AS three plates a side: two lower ones on the housing and the upper one LYING ON both (the lower ones run 6 in under it), its top nearly level with the rail's top as the three-quarter view draws it; 9 to 10 thick; the sizes here their median. Top view: from 294 to 419 along the body (125 long), from 28 to 75 out (47 wide), drawn as two overlapping angular plates with a V-shaped front end and a square back end. About 10 thick (three-quarter view), its top about 20 above the ledge (row 262), on a darker housing block about 12 tall that the strut's back end goes into. The side view stacks the near copy as two plates (rows 240 to 290) and draws the far copy above the rails (exception X4)")
piece(7, "body paint: gunmetal panels with thin light edges and rivets; silver riveted plates on the nose's lower edge and at each wing root; the orange nose tip and visor (glowing); on each rail's outer wall a recessed dark panel with four slanted orange slits (glowing)", "paint", 1,
      {"top": [[110, 650]], "side": [[272, 277]], "three_quarter": [[1370, 282]], "front": [[836, 300]], "bottom": [[1060, 653]]},
      note="Glow: the nose tip (the first 83 of the body, gold-orange), the visor (top view to 120 along; a chevron seen from above, a slanted panel on each side of the nose), the vents. Vent panel, side view (the near one, drawn about 24 behind its place): 235 to 310 along the sheet (75 long), rows 262 to 292, a parallelogram leaning forward; four slits each 6 wide and 24 tall")
piece(8, "wing paint: blue panels with dark seams and rivets; silver riveted plates across the tip, at the root's front edge and at the root's back edge; a gunmetal corner at the very tip; top and underside alike", "paint", 2,
      {"top": [[480, 480], [480, 826]], "side": [], "three_quarter": [[1560, 300], [1190, 130]], "front": [[640, 282], [1035, 282]], "bottom": [[1420, 480], [1420, 826]]})
piece(9, "fin paint: blue with a wide silver riveted band across the middle and a gunmetal foot; a light edge strip up the front edge and along the top; both faces", "paint", 2,
      {"top": [[575, 607], [575, 698]], "side": [[520, 185]], "three_quarter": [[1470, 140]], "front": [[776, 130], [898, 130]], "bottom": []})

# ---- the raised parts (Alan, 2026-12-07, on the tinted picture mech-raised-parts.jpg: "Yes, build it"). Traced in traced.py.
piece(10, "back block: the hull's full-width block as tall as the rails, the fins stand on it, its back face raked", "plate", 1,
      {"top": [[520, 653]], "side": [[480, 262]], "three_quarter": [[1560, 230]], "front": [], "bottom": [[1490, 653]]}, [88, 76, 58], note="Profile and width: traced.py BLOCK (76 wide, 72 long, 50 tall; the sizes here are along its own slanted axes, as `numbers` measures)")
piece(11, "shoulder housing: a dark block on the ledge under the shoulder plates, its top following their undersides; the ball plugs into its front; outside the hull's edge it comes down to the wing", "plate", 2,
      {"top": [[418, 600], [418, 706]], "side": [], "three_quarter": [[1440, 240]], "front": [], "bottom": []}, [93, 64, 43], note="93 long, 38.5 across, 52.5 tall at its outer step; the sizes here are along its own slanted axes, as `numbers` measures")
# THE STACK (Alan, 2026-12-07, "Yes, that's it"): plates LIE ON the solid skin and on each other, touching; traced.py LOW, HIGH, SINK, LAP.
piece(12, "wing plates, lying on the solid wing: on top the dark tip and the raised blue panel (low), the two silver band plates and the silver root band, one piece from the hull's side along the leading edge (high: they reach over the low ones' edges); underneath, from the bottom view, the dark tip (low), the silver band and its strip (high). 8 a wing", "sheet", 16,
      {"top": [[480, 490], [480, 816]], "side": [], "three_quarter": [[1540, 300]], "front": [], "bottom": [[1420, 500]]},
      card(stacked(t.WING_PLATES, t.WING_STACK) + [(P, t.UNDER_HIGH if lvl == "high" else t.UNDER_LOW, lvl == "high") for _, lvl, P in t.WING_UNDER.values()]), count_in="spec")
piece(13, "fin plates, lying on both faces of the solid fin: the dark foot and the light front strip (low), the two silver band plates and the silver cap (high). 10 a fin", "sheet", 20,
      {"top": [], "side": [[515, 180]], "three_quarter": [[1470, 140]], "front": [], "bottom": []}, card(stacked(t.FIN_PLATES, t.FIN_STACK)), count_in="spec")
piece(14, "nose plates: hood, panel and jaw lie on the nose's slope with the visor's glow set back between them (low); brow and cheek lie over their edges, a thin silver sill frames the visor's lower edge (high). 6 a side", "sheet", 12,
      {"top": [[200, 665], [200, 641]], "side": [[150, 262]], "three_quarter": [[1250, 330]], "front": [], "bottom": []},
      [67, 25, 7], count_in="spec")       # 15 wide seen from above, 25 along the wall they lie on; 4.1 thick (low) and 5.9 (high), about 1 more as `numbers` measures a plate bent over the nose's faces
piece(15, "vent: a real pocket. The rail's outer wall is a skin 6 thick in four pieces round the opening; the rail's own wall at the bottom of the pocket is the orange light; five dark slats cross the opening flush with the wall's face, four slits between them. 9 a side", "sheet", 18,
      {"top": [], "side": [[272, 277]], "three_quarter": [[1370, 282]], "front": [], "bottom": []}, [39, 9.5, 2], count_in="spec",
      note="The sizes are a slat's (the median piece): 39 long across the opening and into the wall at both ends, 6 to 10 wide, 2 thick. The four wall pieces are 7 thick (6 and 1 sunk into the rail)")
piece(16, "bolt heads: a low dome on every bolt the sheet draws, on top of whatever is highest at its spot: the top view's on the wing's top, the bottom view's underneath, a fin's on both faces", "tube", 145,
      {"top": [[468, 812]], "side": [[547, 152]], "three_quarter": [], "front": [], "bottom": [[1437, 708]]}, [7.2, 6.3, 3.2], count_in="spec")       # drawn about 6 across; built 7 (5 for the small ones) so they read from the game camera
piece(17, "pod band: the gold band round each pod's back half, a little proud of the silver", "tube", 2,
      {"top": [[330, 601], [330, 705]], "side": [[343, 292]], "three_quarter": [[1425, 268]], "front": [], "bottom": []}, [36.4, 35.2, 14])
piece(18, "belly plates, from the bottom view: three centre plates in a row (the middle one lying over the ends of the other two), a silver cheek under each side of the nose, a silver plate under each wing root lying across the floor and the wing, the wing-root strip's twin", "sheet", 9,
      {"top": [], "side": [], "three_quarter": [], "front": [], "bottom": [[1300, 653], [1120, 676], [1385, 700], [1225, 716]]},
      card([(P + [(x, -y) for x, y in P[::-1] if y > 0.01], t.HIGH if n == "mid" else t.LOW, n == "mid") for n, P in t.BELLY.items()]
           + [(t.CHEEK_UNDER["plate"], t.UNDER_HIGH, False)] * 2 + [(t.ROOT_UNDER["plate"], t.UNDER_HIGH, False)] * 2 + [(t.NOSE_PLATES["cheek_rear"][1], t.UNDER_HIGH, False)] * 2), count_in="spec")

MAP = {
    "sheet": SHEET,
    "out": ".planning/skins/mech/measure",
    "zoom": 2,
    "count_in": ["top"],
    "crops": {"top": [40, 432, 612, 880], "side": [8, 124, 576, 338], "three_quarter": [1092, 30, 1670, 428],
              "front": [586, 88, 1094, 350], "bottom": [1008, 432, 1566, 880]},
    "cameras": {
        "top": {"at": [61, 653], "px": 535}, "side": {"at": [17, 306], "px": 535, "note": "one scale with the top view; what lies off the middle line is drawn behind (near) or ahead of (far) its place"},
        "bottom": {"at": [1021, 653], "px": 529},
        "front": {"at": [836, 262], "px": 620, "note": "drawn 1.16 times wider and 1.28 times taller than the other views: directions only"},
        "three_quarter": {"at": [1161.4, 461.9], "px": 612.6, "right": [0.5071, -0.8096, 0.2956], "up": [0.4939, 0.554, 0.6702],
                          "note": "rough fit, one scale and square axes, to five landmarks (nose tip, both wing tips, both fins' top back corners): 25 to 75 px off, the sheet draws this view with strong perspective. For likeness only, never for sizes"}},
    "modules": {
        "body": {"pieces": [1, 7, 14], "views": ["three_quarter", "side", "top", "bottom", "front"]},
        "wing": {"pieces": [2, 8, 12], "views": ["three_quarter", "top", "bottom", "front"]},
        "belly": {"pieces": [18], "views": ["bottom"]},
        "rails": {"pieces": [3, 15], "views": ["three_quarter", "top", "side", "front"]},
        "tail": {"pieces": [4, 9, 10, 13], "views": ["three_quarter", "side", "top", "front"]},
        "shoulders": {"pieces": [5, 6, 11, 17], "views": ["three_quarter", "side", "top", "front"]},
    },
    "pieces": P,
    "min_thick": 1.5,
    "questions": [
        "REBUILD, ruled by Alan, 2026-12-07 (after the first whole build, whole-08: 'the plates look like they're just thrown on there ... not conjoined ... layered on top of each other'): 'Yes, that's it' to this stack: one solid blue wing and fin with seam lines, no gaps; the silver bands, root plate, raised blue panel, dark tip and cap lying ON it, overlapping edges and touching; bolts on top; nose and shoulders stacked the same way; the vent a real glowing recess under real slats; the bottom built from the sheet's bottom view. The ball's place: the NEAR side of the sheet's three-quarter view (right behind the vent, in the pocket under the shoulder plates, against the rail), mirrored; the far side's ball is badly drawn and never built from. Pieces 12 to 18 are carded for this stack (the first build's separate through-slabs are gone).",
        "RAISED PARTS, ruled by Alan, 2026-12-07: shown his picture with every raised plate tinted and every bolt dotted (mech-raised-parts.jpg, raised_parts.py): 'Yes, build it'. Told to him with it and not objected to: the glowing tip is the nose's own point, painted (no separate cap); the dark side wall between the silver cheek and the vent is body; one wing's and one fin's layout, mirrored; the undersides and the fins' far faces get the same plates; a shoulder plate keeps its sloped edges as one piece. The plates' outlines are traced from the SHEET's flat views (traced.py), which draw the same kinds of plates as his picture: 14 a wing where his picture shows 10.",
        "Ruled by Alan, 2026-12-07: the side pods are the sheet's silver balls with a gold band, not his picture's pistons (easier to build, no difference in look to him).",
        "Carried over from the Rocket's and the Bumblebee's rulings (told to him on the questions page): a whole shape that replaces the plane and is what gets hit; the two tail fins side by side at the top view's place, one shape, leaning out 8 degrees; main wings flat and level, low on the body; two deck rails with a groove.",
        "Told, not asked: the orange nose tip, visor and vents glow; the shoulder plates are raised pieces; the sparks in his picture are a trail idea.",
        "LAYERS (Alan, 2026-12-07: parts drawn stacked on each other are real raised layers, never only paint; the Rocket fell short there). Pieces 7, 8 and 9 are NOT all paint: before the build, trace each of these as its own numbered plate piece (4 to 6 thick, the shoulder plates 10), told to Alan first. Nose: the gold tip as its own cap; a brow plate over the visor each side, the visor set back under it; the silver cheek plate along each lower edge. Body: a raised frame round each vent panel (the slits stay painted and glow); the silver chevron plate at each wing root. Wings: the silver tip band, the silver root plate and one raised blue panel on top; the two silver plates the bottom view draws underneath. Fins: the silver band on both faces and the light strip up the front edge. Stay paint: the colours of flush panels and the seams between them; rivets and fine seams go in the bump picture. About 40 slabs, about 560 triangles; the whole Mech about 2,200 to 2,700 of 4,000. ALAN ON THIS LIST, 2026-12-07: 'I feel like it's missing a lot', then, asked whether every plate and bolt drawn in his picture should be a raised piece: 'Yes, every one'. So the list above is only a start: EVERY plate his picture draws as its own piece is raised, and every bolt head is a small raised dome. My estimate, to count on his picture: 80 to 100 plates and about 80 bolts, about 3,300 of 4,000 triangles. Before the build: mark them all on his picture (raised parts tinted), show him, build on his OK.",
    ],
    "exceptions": [
        {"view": "side", "box": [404, 138, 478, 232], "governs": "top",
         "why": "This fin is the far side's, drawn ahead of and above its twin. The top view stands both fins side by side at the back."},
        {"view": "side", "box": [250, 297, 562, 330], "governs": "top",
         "why": "The near wing is drawn as a long strip seen from above, running past the wing's real tip. A flat wing seen from the side is a thin edge that ends where the top view ends it."},
        {"view": "side", "box": [218, 214, 268, 252], "governs": "top",
         "why": "The far side's strut (drawn as a ball), seen over the body, ahead of and above the near one. One a side, at one place along the body."},
        {"view": "side", "box": [274, 203, 390, 236], "governs": "top",
         "why": "The far side's shoulder plate, seen over the rails. One a side."},
    ],
}
json.dump(MAP, open(os.path.join(HERE, "piece-map.json"), "w", encoding="utf-8"), indent=1)
print("pieces", len(P), "built", sum(p["count"] for p in P if p["kind"] not in ("paint",)))
