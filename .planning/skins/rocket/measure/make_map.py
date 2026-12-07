"""Rocket: writes piece-map.json (the numbered pieces, their cards, the questions and the exceptions).
    python .planning/skins/rocket/measure/make_map.py
    python .claude/skills/concept-to-blender/sheet_tools.py map .planning/skins/rocket/measure/piece-map.json
Every number is in sheet pixels, read off grid-*.png and sizes.py. The top view leads for lengths and widths, the side
view for heights; the front view is drawn from a little above and gives directions only.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
P = []


def piece(i, name, kind, count, marks, size=None, parent=None, of_parent=None, note=None):
    d = {"id": i, "name": name, "kind": kind, "count": count, "marks": marks}
    if size:
        d["size"] = size
    if parent:
        d["parent"], d["of_parent"] = parent, of_parent
    if note:
        d["note"] = note
    P.append(d)


piece(1, "body: a folded-paper hull (pointed nose with flat faces, flat deck, upright side walls, shallow V underside, narrowing to the back plate)",
      "body", 1, {"top": [[180, 661]], "side": [[190, 292]], "three_quarter": [[1268, 300]], "front": [[837, 300]], "bottom": [[1250, 661]]},
      [486, 88, 75], note="The long strip under each side wall in the side view is the hull's own lower face (the V underside), not a separate piece. 486 long to the nozzle's foot, 88 wide (86 top, 92 bottom, 90 front), 75 tall deck to belly. The nose takes the first 215: 38 wide at 70 from the tip, 58 at 120, 77 at 170, and about as tall as it is wide. The last 75 narrows to 62 wide")
piece(2, "wing: flat swept triangle, level, low on the body; its tip is its rearmost point", "sheet", 2,
      {"top": [[400, 530], [400, 790]], "side": [[350, 313]], "three_quarter": [[1545, 287], [1235, 150]], "front": [[765, 294], [910, 294]], "bottom": [[1400, 530], [1400, 790]]},
      [259, 172, 8], 1, 0.53, "259 along its front edge, 170 along the body, reaches 172 out; the tip sits 24 behind the root's back corner. Thickness is my estimate (8 at the root to 3 at the tip): no view shows the wing edge-on")
piece(3, "fold rail: a square paper beam along the deck, one each side of the middle groove", "plate", 2,
      {"top": [[337, 643], [337, 676]], "side": [[330, 246]], "three_quarter": [[1348, 238], [1385, 203]], "front": [[815, 236], [860, 236]], "bottom": []},
      [190, 14, 10], 1, 0.39, "190 long, 14 wide, 10 tall, with a groove about 17 wide between them (centres 33 apart). In the front view they are the two outer blocks, under the fins' feet. Hidden from below")
piece(4, "tail fin: tall swept blade with a clipped top, standing on the deck behind each rail (22 either side of the middle), leaning out about 8 degrees", "sheet", 2,
      {"top": [[480, 637], [480, 685]], "side": [[522, 162], [432, 190]], "three_quarter": [[1535, 112], [1467, 96]], "front": [[805, 180], [868, 180]], "bottom": []},
      [127, 82, 6], 1, 0.26, "stands 99 tall, 82 long at its foot (top view), 28 at its top, swept back 82; 127 along its front edge. 6 thick at the foot to 3 at the tip (top view). Two fins only")
piece(5, "tailplane: small flat swept wing each side of the body, behind the main wing", "sheet", 2,
      {"top": [[490, 592], [490, 730]], "side": [[480, 306]], "three_quarter": [[1547, 222]], "front": [[770, 247], [905, 247]], "bottom": [[1505, 592], [1505, 730]]},
      [72, 55, 5], 1, 0.15, "72 along the body, reaches 55 out, 22 long at its tip. The far one is hidden in the three-quarter view")
piece(6, "porthole: a silver ring with a blue glass dome, four along each side wall", "tube", 8,
      {"top": [[245, 611], [290, 611], [333, 611], [375, 611], [245, 710], [290, 710], [333, 710], [375, 710]],
       "side": [[239, 279], [288, 278], [334, 277], [378, 276]],
       "three_quarter": [[1297, 311], [1338, 289], [1374, 264], [1414, 246]], "front": [[795, 271], [880, 271]], "bottom": []},
      [33, 33, 7], 1, 0.07, "ring 33 across, glass 22 across, bulging 7 out of the wall; centres 46 apart, a little above the wall's middle. Four a side in every view that shows them")
piece(7, "nozzle: a round chrome can on the body's back plate", "tube", 1,
      {"top": [[535, 661]], "side": [[535, 277]], "three_quarter": [[1557, 176]], "front": [], "bottom": [[1554, 661]]},
      [37, 50, 50], 1, 0.08, "37 long, 50 across (53 side, 45 top, 51 bottom). Hidden from the front")
piece(8, "nose bands (painted): cream tip, red band, cream band", "paint", 1,
      {"top": [[95, 661]], "side": [[95, 293]], "three_quarter": [[1160, 376]], "front": [[837, 322]], "bottom": [[1115, 661]]},
      note="from the tip: cream 80, red 21, cream 30, then red. The same from above, the side and below")
piece(9, "wing bands (painted): two cream bands across each wing, top and underside alike", "paint", 2,
      {"top": [[415, 518], [415, 803]], "side": [], "three_quarter": [[1515, 300], [1262, 186]], "front": [[722, 296], [952, 296]], "bottom": [[1415, 518], [1415, 803]]},
      note="bands 23 and 20 wide with 8 of red between, the outer one 60 in from the tip")
piece(10, "fin bands (painted): cream bands across each fin, both faces", "paint", 2,
      {"top": [[502, 634], [502, 688]], "side": [[494, 206]], "three_quarter": [[1470, 112]], "front": [[803, 203], [871, 203]], "bottom": []})
piece(11, "body stripe and tailplane band (painted): a cream stripe on each side wall behind the portholes, a cream band on each tailplane", "paint", 2,
      {"top": [[507, 577], [507, 745]], "side": [[445, 266]], "three_quarter": [[1476, 211]], "front": [], "bottom": [[1512, 577], [1512, 745]]})
piece(12, "rivets and fold lines (painted)", "paint", 1,
      {"top": [[205, 640]], "side": [[200, 268]], "three_quarter": [[1240, 325]], "front": [[815, 292]], "bottom": [[1300, 640]]})

MAP = {
    "sheet": ".planning/skins/model-sheets/legendary/rocket/rocket-sheet.png",
    "out": ".planning/skins/rocket/measure",
    "zoom": 2,
    "count_in": ["top"],
    "crops": {"top": [20, 436, 565, 888], "side": [20, 120, 565, 335], "three_quarter": [1095, 50, 1662, 436],
              "front": [610, 120, 1062, 350], "bottom": [1040, 436, 1582, 888]},
    "cameras": {
        "top": {"at": [30, 661], "px": 525}, "side": {"at": [30, 298.5], "px": 524}, "bottom": {"at": [1051, 661], "px": 522},
        "front": {"at": [837, 298.5], "px": 525},
        "three_quarter": {"at": [1105, 427.5], "px": 663.0, "right": [0.6248, -0.7799, 0.0378], "up": [0.3941, 0.3568, 0.847],
                          "note": "rough fit (five landmarks, 20 px off on average): for likeness only, never for sizes"}},
    "modules": {
        "body": {"pieces": [1, 8, 12], "views": ["three_quarter", "side", "top", "bottom", "front"]},
        "wing": {"pieces": [2, 9], "views": ["three_quarter", "top", "bottom", "front"]},
        "rails": {"pieces": [3], "views": ["three_quarter", "top", "side", "front"]},
        "portholes": {"pieces": [6], "views": ["three_quarter", "side", "top", "front"]},
        "tail": {"pieces": [4, 5, 7, 10, 11], "views": ["three_quarter", "side", "top", "bottom", "front"]},
    },
    "pieces": P,
    "questions": [
        "Q1 Whole shape or add-ons? The sheet is a whole plane (its own hull, wings and fins). I recommend: a whole shape that replaces the plane and is the hitbox, sized like the other five Legendaries (as big a target as your plane, never shorter or narrower).",
        "Q2 Tail fins, where: the side view draws one fin a tenth of the plane's length ahead of the other; the top view stands both at the back, side by side; the three-quarter view is in between. I recommend side by side at the top view's place, mirrored. Two fins, leaning out about 8 degrees; the Tripo model's third middle fin is not built.",
        "Q2b Tail fins, which shape: the sheet draws the two fins a little differently (one blunter, with an upright back edge; one swept, with a clipped top). I recommend one shape for both: the swept one with the clipped top (the nearer fin in the approved picture; the far fin may only look blunter from its angle).",
        "Q3 Tailplanes (the small back wings): the front view draws them up at the deck, the side view hanging below the body; the three-quarter view puts them low, about level with the main wings. I recommend flat and level, at the main wings' height.",
        "Q4 Main wings: the side view draws the near wing as a flap hanging under the body; the front and three-quarter views show flat, level wings. I recommend flat and level, joining the body at its bottom edge.",
        "Q5 Portholes: real or painted? I recommend real: eight silver rings with shallow glass domes, about 600 of the skin's budget of 4,000 triangles.",
        "Q6 The deck: the top and three-quarter views show two rails with a groove between; the front view draws a third raised block in the middle, and the side view draws two bars one above the other. I recommend two rails and a groove.",
    ],
    "exceptions": [
        {"view": "side", "box": [243, 299, 446, 325], "governs": "front",
         "why": "The near wing is drawn as a face hanging under the body. A flat wing seen from the side is a thin edge. Build: flat and level."},
        {"view": "side", "box": [376, 132, 486, 236], "governs": "top", "numbers": "foot at 380 to 477; the top view has both fins at 438 to 520",
         "why": "This fin is drawn a tenth of the plane's length ahead of its twin, and blunter. The top view stands both fins side by side at the back. Build: both at the top view's place, in the rear fin's shape (Q2, Q2b)."},
        {"view": "side", "box": [234, 230, 422, 254], "governs": "top",
         "why": "The two fold rails are drawn like stairs, one above the other. The top and three-quarter views have them side by side on a flat deck. Build: side by side at one height (Q6)."},
        {"view": "side", "box": [449, 289, 530, 332], "governs": "three_quarter",
         "why": "The near tailplane is drawn as a face hanging under the body, with the far one's edge showing below it. Build: flat and level (Q3)."},
        {"view": "front", "box": [730, 215, 945, 345], "governs": "side", "numbers": "body 95 tall against 75; tailplanes 50 above the wings; a third block between the rails",
         "why": "Drawn from a little above: the body reads 1.27 times too tall, the tailplanes ride up at the deck and a third block shows between the rails. Used to see which way pieces face, not how big they are."},
    ],
}
json.dump(MAP, open(os.path.join(HERE, "piece-map.json"), "w", encoding="utf-8"), indent=1)
print("piece-map.json:", len(P), "pieces,", sum(p["count"] for p in P if p["kind"] != "paint"), "built")
