"""Bumblebee: writes piece-map.json (the numbered pieces, their cards, the questions and the exceptions).
    python .planning/skins/bumblebee/measure/make_map.py
    python .claude/skills/concept-to-blender/sheet_tools.py map .planning/skins/bumblebee/measure/piece-map.json
Every number is in sheet pixels, read off grid-*.png and sizes.py. The top view leads for lengths and widths, the side
view for heights; the front view is drawn from a little above and gives directions only. The side view also looks a
little down on the plane and from ahead: the far side's copy of a piece is drawn ahead of and above the near one, so a
height off the middle line is the middle of the near and far copies. Sizes are along each piece's own length, width and
thickness; restate them the way `sheet_tools.py numbers` measures when the build's traced.py exists.
"""
import json
import os

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = ".planning/skins/model-sheets/legendary/bumblebee/bumblebee-sheet.png"
P = []
_a = np.asarray(Image.open(os.path.join(HERE, "..", "..", "..", "..", SHEET)).convert("RGB")).astype(int)
_fg = np.sqrt(((_a - np.median(_a[:20, :20].reshape(-1, 3), axis=0)) ** 2).sum(axis=2)) > 60
_near = ndimage.distance_transform_edt(~_fg, return_indices=True)[1]


def on_piece(m):
    """A mark that fell on the background moves to the nearest drawn pixel (thin fin tips and wires are a few pixels wide)."""
    x, y = int(round(m[0])), int(round(m[1]))
    if not _fg[y, x]:
        y, x = (int(v) for v in _near[:, y, x])
    return [x, y] + list(m[2:])


def piece(i, name, kind, count, marks, size=None, parent=None, of_parent=None, note=None):
    d = {"id": i, "name": name, "kind": kind, "count": count, "marks": {v: [on_piece(m) for m in ms] for v, ms in marks.items()}}
    if size:
        d["size"] = size
    if parent:
        d["parent"], d["of_parent"] = parent, of_parent
    if note:
        d["note"] = note
    P.append(d)


piece(1, "body: a folded-paper hull (pointed nose with a ridge on top, widest at the shoulder, flat deck, shallow V underside, narrowing to the back plate)",
      "body", 1, {"top": [[110, 664]], "side": [[105, 308]], "three_quarter": [[1205, 385]], "front": [[836, 312]], "bottom": [[1230, 662]]},
      [476, 85, 57], note="476 long from the nose tip to the back plate (the stinger starts there), 85 wide at the shoulder (175 from the tip), 72 across the deck between the wings, 55 at the back; 57 tall at the shoulder, about 35 at the back. The nose is a plain wedge: its top slopes up from the tip to the shoulder, its underside is nearly level. At the shoulder the deck steps up about 15 above the nose's top line (side view x 219 to 242), with raised folds in the three-quarter view: part of the body, with the dark faceted band painted on it")
piece(2, "wing: flat swept triangle, level, low on the body; its tip is its rearmost point", "sheet", 2,
      {"top": [[385, 520], [385, 806]], "side": [], "three_quarter": [[1560, 292], [1235, 205]], "front": [[700, 286], [972, 286]], "bottom": [[1425, 520], [1425, 806]]},
      [283, 130, 8], 1, 0.59, "283 along its front edge, 207 along the body, reaches 176 out; wingtip to wingtip 425. Thickness is my estimate (8 at the root to 3 at the tip): no view shows the wing edge-on")
piece(3, "deck rail: a square paper beam along the back, one each side of the middle groove", "plate", 2,
      {"top": [[300, 656], [352, 672]], "side": [[262, 266]], "three_quarter": [[1400, 215], [1432, 196]], "front": [[836, 243]], "bottom": []},
      [135, 9, 9], 1, 0.28, "135 long, 9 wide, with a groove 6 wide between them; about as tall as wide (three-quarter view). They wear the body's bands. Hidden from below; end-on in the front view they are the one yellow block between the antennae")
piece(4, "tail fin: tall swept blade with a clipped top, standing on the deck at the back, leaning out about 8 degrees", "sheet", 2,
      {"top": [[500, 639], [500, 689]], "side": [[515, 205], [452, 200, "far"]], "three_quarter": [[1487, 110], [1553, 108]], "front": [[796, 170], [873, 170]], "bottom": []},
      [135, 50, 5], 1, 0.28, "stands 100 tall (the near fin 99, the far one drawn 105), 65 long at its foot, 25 at its top, swept back 75; 26 either side of the middle at the foot. Lean: the front view draws 11 degrees, the top view about 6; built at 8, as on the Rocket. About 5 thick (front view). Two fins only: the side view's second fin is the far one")
piece(5, "big bee wing: a see-through teardrop with yellow veins, from the shoulder, raised about 17 degrees and angled out", "sheet", 2,
      {"top": [[365, 592], [365, 736]], "side": [[405, 250], [335, 213, "far"]], "three_quarter": [[1340, 160], [1500, 245]], "front": [[757, 225], [915, 225]], "bottom": []},
      [215, 80, 3], 1, 0.45, "215 long, 80 wide at its widest (three quarters of the way to the tip), rooted 191 from the nose tip and 32 from the middle line; its tip is 86 out and about 58 above its root. The side view draws the near one rising 12 degrees and the far one 21: the truth is between, 17. Thickness is my number (3): the sheet draws it paper-thin")
piece(6, "small bee wing: a short see-through lobe from the same root, tucked against the big wing's inner edge", "sheet", 2,
      {"top": [[300, 634], [300, 694]], "side": [[300, 262]], "three_quarter": [[1288, 195], [1392, 252]], "front": [[737, 252], [936, 252]], "bottom": []},
      [118, 35, 3], 1, 0.25, "118 long, a little over half the big wing (top view 120, side view 116, about half in the three-quarter view and in Alan's picture), 35 wide, lying against the big wing a few degrees lower. Only the front view draws it as long as the big one and spread out to the side (Q1)")
piece(7, "antenna: a thin curled wire rising from the head's dark band, leaning forward and out, ending in a spiral", "tube", 2,
      {"top": [[140, 639], [140, 688]], "side": [[160, 228], [142, 262, "far"]], "three_quarter": [[1158, 272], [1140, 322]], "front": [[815, 203], [858, 203]], "bottom": []},
      [85, 52, 6], 1, 0.18, "stands 80 tall, reaches 50 forward of its foot; foot 119 from the nose tip and 15 from the middle line, the spiral 32 from the middle line; wire 6 thick, the spiral 22 across. A mirrored pair at one place along the body")
piece(8, "stinger: a plain cone on the back plate", "tube", 1,
      {"top": [[548, 664]], "side": [[552, 277]], "three_quarter": [[1574, 147]], "front": [], "bottom": [[1592, 662]]},
      [62, 19, 19], 1, 0.13, "62 long, 19 across at its foot. Red-brown on the sheet, dark brown in Alan's picture (Q2). Hidden from the front")
piece(9, "body paint: dark bands across the body with fuzzy edges, the faceted dark band at the shoulder, the slit and chevron at the nose tip, the small dot on the head", "paint", 1,
      {"top": [[190, 664]], "side": [[212, 290]], "three_quarter": [[1290, 300]], "front": [[836, 290]], "bottom": [[1330, 662]]})
piece(10, "wing bands (painted): dark bands across each wing, top and underside alike", "paint", 2,
      {"top": [[420, 500], [420, 826]], "side": [], "three_quarter": [[1480, 300], [1235, 150]], "front": [[665, 287], [1010, 287]], "bottom": [[1410, 560], [1410, 768]]})
piece(11, "fin bands (painted): dark bands across each fin, both faces", "paint", 2,
      {"top": [[524, 640], [524, 688]], "side": [[530, 185]], "three_quarter": [[1483, 150]], "front": [[790, 150], [878, 150]], "bottom": []})
piece(12, "bee-wing veins (painted): yellow veins and a white rim on every bee wing", "paint", 4,
      {"top": [[400, 575], [400, 752], [262, 628], [262, 700]], "side": [[392, 262]], "three_quarter": [[1345, 200], [1520, 225]], "front": [[775, 213], [897, 213]], "bottom": []})

MAP = {
    "sheet": SHEET,
    "out": ".planning/skins/bumblebee/measure",
    "zoom": 2,
    "count_in": ["top"],
    "crops": {"top": [20, 436, 600, 888], "side": [20, 140, 600, 340], "three_quarter": [1110, 30, 1672, 445],
              "front": [605, 125, 1065, 355], "bottom": [1060, 436, 1640, 888]},
    "cameras": {
        "top": {"at": [41, 662], "px": 538}, "side": {"at": [41, 322], "px": 540}, "bottom": {"at": [1081, 662], "px": 541},
        "front": {"at": [836, 288], "px": 538, "note": "drawn from a little above: directions only"},
        "three_quarter": {"note": "not fitted yet: fit it to the nose, wingtips and fin tops when the build starts; for likeness only"}},
    "modules": {
        "body": {"pieces": [1, 9], "views": ["three_quarter", "side", "top", "bottom", "front"]},
        "wing": {"pieces": [2, 10], "views": ["three_quarter", "top", "bottom", "front"]},
        "rails": {"pieces": [3], "views": ["three_quarter", "top", "side", "front"]},
        "tail": {"pieces": [4, 8, 11], "views": ["three_quarter", "side", "top", "front"]},
        "bee wings": {"pieces": [5, 6, 12], "views": ["three_quarter", "side", "top", "front"]},
        "antennae": {"pieces": [7], "views": ["three_quarter", "side", "top", "front"]},
    },
    "pieces": P,
    "questions": [
        "Q1 The small bee wing. Every view draws two bee wings a side, a big one and a small one. Four pictures agree on the small one (top, side, three-quarter, Alan's picture): a short lobe, a little over half the big wing, tucked at its root. The front view alone draws it as long as the big one and spread out to the side. I recommend the four.",
        "Q2 The stinger's colour: dark brown in Alan's picture, red-brown on the sheet. I recommend the sheet's red-brown (the newer picture; it matches the antennae and stands out from the dark bands).",
        "Carried over from the Rocket's rulings (same drawing habits on this sheet; say if the Bumblebee should differ): a whole shape that replaces the plane and is what gets hit; the two tail fins side by side at the top view's place, one shape, leaning out 8 degrees; main wings flat and level, low on the body; two deck rails with a groove.",
        "Told, not asked: the bee wings are see-through as both pictures draw them, each its own piece (Roblox only draws a piece see-through when it is separate from the body). The three little bees in Alan's picture are a trail idea, not part of this model.",
    ],
    "exceptions": [
        {"view": "side", "box": [418, 146, 484, 268], "governs": "top",
         "why": "This fin is drawn ahead of its twin. The top view stands both fins side by side at the back. Build: both at the top view's place, in the rear fin's shape."},
        {"view": "side", "box": [243, 286, 556, 304], "governs": "top",
         "why": "The main wing is drawn as a long strip under the body that runs past the wing's real tip by nearly a quarter of the body's length. A flat wing seen from the side is a thin edge that ends where the top view ends it. Build: flat and level."},
        {"view": "side", "box": [96, 222, 150, 286], "governs": "top",
         "why": "The far antenna is drawn ahead of the near one. They are a mirrored pair at one place along the body, as the top and front views show."},
        {"view": "side", "box": [222, 178, 422, 232], "governs": "top",
         "why": "The upper bee wing is the far side's big wing, drawn higher and ahead of the near one (the lower one, with the small wing inside it). They are a mirrored pair at one height."},
        {"view": "front", "box": [712, 232, 808, 278], "governs": "top",
         "why": "The small bee wing is drawn as long as the big one and spread out to the side. The four other pictures show a short lobe tucked at the big wing's root (question 1)."},
        {"view": "front", "box": [866, 232, 956, 278], "governs": "top",
         "why": "The same as X5, on the other side."},
    ],
}
json.dump(MAP, open(os.path.join(HERE, "piece-map.json"), "w", encoding="utf-8"), indent=1)
print("pieces", len(P), "built", sum(p["count"] for p in P if p["kind"] not in ("paint",)))
