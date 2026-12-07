"""Pirate: writes piece-map.json (the numbered pieces, their cards, the questions and the exceptions). A working file: Alan
gets the questions as plain pictures (.planning/skins/questions_page.py pirate).
    python .planning/skins/pirate/measure/make_map.py
    python .claude/skills/concept-to-blender/sheet_tools.py map .planning/skins/pirate/measure/piece-map.json
Every number is in sheet pixels, read off grid-*.png and `.planning/skins/sheet_sizes.py pirate`. The three flat views agree
on the length (571, 571, 572) and the span (381, 382); the front view is drawn 1.06 times wider: directions only. The top
and bottom views lead for lengths and widths, the side view for heights ON the middle line (masts, deck); it draws the far
side's fin ahead of and above the near one, the near wing as a strip seen from above, and the sails turned to face the
viewer. Heights marked TO READ are not settled: read them when the build's traced.py is written. Sizes are along each
piece's own length, width and thickness; restate them the way `sheet_tools.py numbers` measures at the build.
"""
import json
import os

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = ".planning/skins/model-sheets/legendary/pirate/pirate-sheet.png"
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


# Heights are side-view rows: the nose tip is at row 358, the keel at 361. "Along" is from the nose tip (top view x - 96).
piece(1, "body: a wooden-plank folded-paper hull (a pointed nose with a gold cap, growing taller towards the back, a flat underside, a raked back plate)",
      "body", 1, {"top": [[190, 668]], "side": [[150, 340]], "three_quarter": [[1180, 380]], "front": [[836, 330]], "bottom": [[1200, 669]]},
      [529, 104, 100], note="529 long from the nose tip to the back plate (the fins' tips reach 571: the whole length). Half width, top and bottom views: 7 at 25 along, 14 at 50, 20 at 75, 26 at 100, 32 at 125, 39 at 150, about 52 along the wings (169 to 427), narrowing behind them to about 37 at the back. Underside level at row 361 to about 455 along, then the raked back plate rises to row 300 at 519 along. Top, on the middle line: a ridge from the tip (358) to 334 at 50, 316 at 100, 295 at 150, 287 at 175; the top where the masts stand is at row 288 at 237 along and 272 at 347 along (it rises towards the back: the hull is a wedge, about 100 tall at the back). TO READ: the height of the wing's level and of the ledge the rails stand on (the side view draws the near wing low, at rows 340 to 350; the front view puts the wings about 59 above the keel)")
piece(2, "wing: a flat swept slab, level; its tip is its rearmost point", "sheet", 2,
      {"top": [[430, 560], [430, 778]], "side": [[450, 348]], "three_quarter": [[1560, 300], [1215, 200]], "front": [[700, 318], [972, 318]], "bottom": [[1300, 560], [1300, 778]]},
      [342, 150, 8], 1, 0.65, "Top view, out from the middle line: front edge from 169 along and 54 out, straight to the tip at 482 along and 191 out (342 long); back edge from the tip forward to the body at 427 along, 57 out. Wingtip to wingtip 381. Thickness is my estimate (8 at the root to 3 at the tip): no view shows the wing edge-on. The side view draws the near wing as a strip seen from above, past its real tip (exception X2)")
piece(3, "deck rail: a big square wooden beam along the back, one each side of the middle groove, its front end sloped", "plate", 2,
      {"top": [[500, 652], [500, 686]], "side": [[360, 300]], "three_quarter": [[1400, 272], [1470, 208]], "front": [[826, 300], [846, 300]], "bottom": []},
      [354, 30, 22], 1, 0.67, "From about 175 along to the back plate (354 long). MY READING, TO CHECK on the top grid at the build: each rail's top runs from about 4 to 26 out (22 wide), with a groove about 8 wide between; about 30 tall (three-quarter view: a quarter of the fin's height). His picture and the three-quarter view draw two beams with a slit between: the paper plane's centre fold, as on the Rocket and the Bumblebee")
piece(4, "tail fin: a swept wooden blade with a sloped top, standing at the back, leaning out about 8 degrees", "sheet", 2,
      {"top": [[640, 637], [640, 700]], "side": [[560, 230], [505, 210, "far"]], "three_quarter": [[1515, 150], [1590, 160]], "front": [], "bottom": [[1505, 637], [1505, 700]]},
      [150, 75, 6], 1, 0.28, "Side view, the near fin: foot front at (490, 283), front edge up to its front top corner (541, 191), a sloped top to its back top corner (600, 165), back edge down to the back plate (548, 300): 120 tall at the back corner, foot about 58 long. Top view: from 457 along to 570 along, 28 out at the foot leaning to 36 out at the top. Its foot is at the top deck's height (row 272: the near copy is drawn at 283, the far one at 262). Lean 8 degrees, as on the Rocket and the Bumblebee. About 6 thick. Two fins only: the side view's second fin is the far one (exception X1). Hidden behind the sails in the front view")
piece(5, "front mast: a wooden pole with a gold ring at its foot and a gold ball on top, on the middle line", "tube", 1,
      {"top": [[352, 662]], "side": [[268, 222]], "three_quarter": [[1305, 187]], "front": [[836, 203]], "bottom": []},
      [78, 30, 30], 1, 0.15, "At 245 along (top view yard at 247, side view 237). As the sheet draws it: foot at row 288, the ball's top at row 210 (78 tall); gold foot ring 30 across and 12 tall; pole about 8 across; gold ball 16 across on a short neck. Alan, 2026-12-07: the smaller sails, so the sheet's mast as measured")
piece(6, "rear mast: the same, taller, and it carries the flag", "tube", 1,
      {"top": [[441, 662]], "side": [[378, 180]], "three_quarter": [[1397, 137]], "front": [[836, 176]], "bottom": []},
      [104, 30, 30], 1, 0.20, "At 345 along (top view yard at 340, side view 347). As the sheet draws it: foot at row 272, the ball's top at row 168 (104 tall); the same ring, pole and ball. Alan, 2026-12-07: the smaller sails, so the sheet's mast as measured")
piece(7, "yard: the cross-bar a sail hangs from, across the body, just under the mast's ball", "tube", 2,
      {"top": [[343, 690], [436, 692]], "side": [[290, 235], [400, 205]], "three_quarter": [[1290, 207], [1420, 170]], "front": [[790, 213], [800, 197]], "bottom": []},
      [90, 5, 5], 1, 0.17, "Top view: the front one 87 long, the rear one 94, each about 5 thick with a knob at each end. Rows (side view): front 235, rear 205. MY CALL (told to him 2026-12-07 after he chose the sheet's sails; he raised nothing): gold, as the sheet draws them (his picture draws wood with white rope ties). The side view draws them along the body (exception X3)")
piece(8, "sail: a cream cloth hung from the yard, set across the body and bellied forward", "sheet", 2,
      {"top": [[318, 650], [408, 650]], "side": [[270, 262], [378, 240]], "three_quarter": [[1300, 245], [1395, 205]], "front": [[836, 250], [775, 235]], "bottom": []},
      [89, 64, 44], 1, 0.17, "As the sheet draws them (the two differ: the card is their average). Top view: the front sail 84 across and bellied 41 ahead of its yard, the rear one 94 across and 48 ahead. Height of the cloth (side view): front 57, rear 71; curved seams down the cloth. Cloth 3 thick (my number). Alan, 2026-12-07: 'the smaller sails are the ones that we should be using' (against the fins, 120 tall, the cloth is about 0.9 in his picture, 0.63 in the sheet's three-quarter view and 0.5 in its side view). Built at the sheet's size; MY CALL between its two views: the three-quarter view's share, 0.63, so about 60 tall in front and 76 behind, at the sheet's widths. The side view draws the sails turned to face the viewer (exception X3): from the side each is a bellied edge about 45 deep")
piece(9, "flag: a black swallow-tailed pennant flying back from the rear mast, just under its ball", "sheet", 1,
      {"top": [], "side": [[408, 185]], "three_quarter": [[1418, 142]], "front": [[858, 180]], "bottom": []},
      [70, 30, 3], 1, 0.13, "MY CALL (told to him 2026-12-07; he raised nothing): bigger than the sheet's, which is too small to see in a match (40 long, 18 tall), smaller than his picture's (about 95 long, 40 tall): about 70 long and 30 tall. 3 thick (my number). Edge-on and hidden from above", count_in=["side"])
piece(10, "paint: wooden planks with dark seams; the gold nose cap (the first 64 of the body, a riveted band at its back); a gold riveted strip along each wing's front and back edges with a bracket at the tip; a gold strip up each fin's front edge and along its top", "paint", 1,
      {"top": [[120, 668]], "side": [[70, 345]], "three_quarter": [[1140, 405]], "front": [[836, 360]], "bottom": [[975, 669]]})

MAP = {
    "sheet": SHEET,
    "out": ".planning/skins/pirate/measure",
    "zoom": 2,
    "count_in": ["top"],
    "crops": {"top": [84, 466, 680, 870], "side": [22, 146, 612, 374], "three_quarter": [1102, 76, 1668, 440],
              "front": [626, 158, 1046, 388], "bottom": [938, 466, 1534, 870]},
    "cameras": {
        "top": {"at": [96, 669], "px": 571}, "side": {"at": [31, 358], "px": 571}, "bottom": {"at": [949, 669], "px": 572},
        "front": {"at": [836, 345], "px": 605, "note": "drawn 1.06 times wider: directions only"}},
    "modules": {
        "body": {"pieces": [1, 10], "views": ["three_quarter", "side", "top", "bottom", "front"]},
        "wing": {"pieces": [2], "views": ["three_quarter", "top", "bottom", "front"]},
        "rails": {"pieces": [3], "views": ["three_quarter", "top", "side"]},
        "tail": {"pieces": [4], "views": ["three_quarter", "side", "top"]},
        "rigging": {"pieces": [5, 6, 7, 8, 9], "views": ["three_quarter", "side", "top", "front"]},
    },
    "pieces": P,
    "questions": [
        "Q1 ruled by Alan, 2026-12-07: the smaller sails (the sheet's), not his picture's. Q2, MY CALL, his to reverse (told to him 2026-12-07, he raised nothing): the sheet's gold yards and a flag between the two pictures' sizes. As asked: the flag and the yards (his picture: a big black flag, wooden yards with white ties; the sheet: a small flag, gold yards). My first pick was his picture's.",
        "Carried over from the Rocket's and the Bumblebee's rulings (told to him on the questions page): a whole shape that replaces the plane and is what gets hit; the two tail fins side by side at the top view's place, one shape, leaning out 8 degrees; main wings flat and level; two deck rails with a groove.",
        "Told, not asked: the sails are set across the body and belly forward (his picture and the top view); sails and flag are solid cloth with real thickness; the coins in his picture are a trail idea.",
        "LAYERS (Alan, 2026-12-07: parts drawn stacked on each other are real raised layers, never only paint; the Rocket fell short there). Piece 10 is NOT all paint: before the build, trace each of these as its own numbered piece (3 to 5 thick), told to Alan first. The gold nose cap with its riveted band, over the hull's point; the gold strip along each wing's front edge and back edge and the bracket at each tip, top and underside; the gold strip up each fin's front edge and along its top. Stay paint: the planks (their seams and grain in the bump picture) and the rivets. About 20 strips, about 300 triangles.",
    ],
    "exceptions": [
        {"view": "side", "box": [456, 152, 514, 264], "governs": "top",
         "why": "This fin is the far side's, drawn ahead of and above its twin. The top view stands both fins side by side at the back."},
        {"view": "side", "box": [250, 332, 602, 366], "governs": "top",
         "why": "The near wing is drawn as a strip seen from above, running past the wing's real tip. A flat wing seen from the side is a thin edge that ends where the top view ends it."},
        {"view": "side", "box": [222, 198, 432, 288], "governs": "top",
         "why": "Both sails and their yards are drawn turned to face the viewer. The top view, the three-quarter view and Alan's picture set them across the body: from the side each is a bellied edge."},
    ],
}
json.dump(MAP, open(os.path.join(HERE, "piece-map.json"), "w", encoding="utf-8"), indent=1)
print("pieces", len(P), "built", sum(p["count"] for p in P if p["kind"] not in ("paint",)))
