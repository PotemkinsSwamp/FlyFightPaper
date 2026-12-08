"""Model-sheet briefs for the five new Mythical skins. Each design Alan OK'd (`../../next-round/short-fins/<id>/<id>.png`,
fins that point back instead of up, 2026-12-08) shows one angle, so Codex draws that exact craft as a six-view sheet,
like the Legendaries' (`../legendary/template.txt`) plus a BACK view (his fin check). The guns and shots are left off:
each Mythical's gun is its own model (decision 2026-12-08).
    python make_briefs.py      then: sh run.sh [ids]    then: sh collect.sh [ids]
"""
import os
import shutil

HERE = os.path.dirname(os.path.abspath(__file__))
UP = os.path.join(HERE, "..")
CON = os.path.join(UP, "..", "next-round", "short-fins")

NO_TOOLS = (
    "Use your image generation / image editing tool only. The picture you generate is collected by hand afterwards: "
    "do NOT run shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or "
    "copy files. Do not open Roblox Studio. One generated picture is the whole job.\n\n"
    "Make ONE finished MODEL SHEET. Landscape 16:9, at least 1600 pixels wide. ONE image generation.\n\n"
    "The attached picture `design.png` IS THE DESIGN. It is the approved picture of one skin for a Roblox game where "
    "players fly paper planes in a giant classroom town: a craft that replaces the folded paper plane, the same size and "
    "footprint (a nose in front, two wings, a tail). Your job is to draw THAT EXACT CRAFT, unchanged, as a model sheet a "
    "3D modeller can measure. Do NOT redesign it. Do not change its shape, its proportions, its parts, its colours, its "
    "materials or its patterns; do not add parts; do not leave parts out; do not make it rounder, cuter, shorter or "
    "simpler. Where the picture cannot show something (the underside, the far side), continue what it does show in the "
    "plainest matching way.\n\n"
    "What is in `design.png`, so nothing is missed: {WHAT}\n"
    "Ignore five things in `design.png`: the written name under the craft; the effect trailing behind its tail "
    "({TRAIL}); the two small guns hanging under the wings ({GUNS}); the shots flying forward from them; and the small "
    "second drawing of the craft in the lower right corner. Draw only the craft itself, and leave the undersides of the "
    "wings clean where the guns were.\n\n"
    "TWO THINGS EARLIER SHEETS GOT WRONG, so watch them:\n"
    "- THE TAIL IS LOW. {TAIL} Nothing at the back stands taller than {TOP}: in the SIDE, FRONT and BACK views no fin "
    "sticks up above that. The layout guide `shark-jet-a4.png` has tall tail fins: do NOT copy them.\n"
    "- THE CRAFT IS LONG. Do not draw it short and stubby. In the TOP view it is clearly longer from nose tip to tail "
    "end than it is wide from wing tip to wing tip, with the long pointed nose of `design.png`.\n\n"
    "The attached picture `shark-jet-a4.png` is a guide for the LAYOUT and the drawing finish of a model sheet only. Copy "
    "nothing of its design.\n"
)

# everything from "A MODEL SHEET shows" on is the Legendaries' own text, word for word, plus the BACK view
RULES = open(os.path.join(UP, "legendary", "template.txt"), encoding="utf-8").read()
RULES = RULES[RULES.index("A MODEL SHEET shows"):].replace("the plane of `design.png`", "the craft of `design.png`")
BACK = ("\nONE MORE VIEW than the layout above: bottom row, middle, between TOP and BOTTOM: a BACK view, seen exactly "
        "from behind, flat (no perspective), at the same scale as the FRONT view and with the same wing span and "
        "heights, labelled \"BACK\". It shows the craft's rear end and how low the tail is.\n")
DONE = "\nWhen done, say in one line that the picture is generated and anything you could not keep.\n"

SKINS = {
    "ufo": dict(
        WHAT="a sleek alien craft in silver and dark green: a long sharp silver nose and narrow body with a dark green "
             "gem-like canopy; two broad crescent saucer wings, like a flying saucer cut in half with the body between "
             "the halves, THICK like a saucer with a rounded rim, silver with dark green bands and short glowing green "
             "light strips; a flat tail with NO fins, the body ending in a blunt notched end.",
        TRAIL="glowing green rings", GUNS="small glowing green domes",
        TAIL="This craft has no tail fins at all.", TOP="the green canopy"),
    "crystal-jet": dict(
        WHAT="a jet cut from one gemstone: the body and the swept wings are big flat crystal facets, deep violet shading "
             "to sapphire blue, with a bright cyan core of light inside the body; low chunky violet crystals lie along "
             "the back of the body, leaning backwards, and two long crystal spikes reach out backwards past the tail "
             "in place of fins. The wings are clean facets with no crystals on them.",
        TRAIL="a stream of small crystal shards", GUNS="small blue crystal jets",
        TAIL="Its crystals and its two tail spikes point BACKWARDS, almost level, not up.",
        TOP="the low crystals on the back of the body"),
    "pixel-invader": dict(
        WHAT="an arcade ship built entirely of square cubes, like chunky pixels: a dark navy body with a bright cyan "
             "stripe that steps down to the nose and lime-green squares on its back; two magenta wings with stepped "
             "(staircase) edges, each with one lime-green square; two low block tail fins that sweep backwards, dark "
             "navy with cyan top cubes, two cubes high at most.",
        TRAIL="rows of small magenta, cyan and lime squares", GUNS="small dark cubes with a glowing white-pink square",
        TAIL="Its two block fins are two cubes high at most and step down towards the rear.",
        TOP="those two-cube fins"),
    "phantom": dict(
        WHAT="a smoky, slightly see-through ghost jet in dark teal and deep green, with faint swirling mist inside its "
             "surface; ragged, torn edges along the backs of the wings; two narrow glowing green eyes on the nose; the "
             "tail has no upright fins: it tapers into two low ragged points that trail backwards like torn cloth.",
        TRAIL="green ghostly smoke", GUNS="small dark lanterns with a green flame",
        TAIL="Its tail is two low torn points trailing BACKWARDS, lying almost flat.",
        TOP="the ridge down the middle of the body"),
    "boombox": dict(
        WHAT="a long black angular jet with hot pink edges and cyan light strips: a row of five small round speaker "
             "cones along each side wall of the body, like an airliner's windows, each with a thin pink or cyan ring; "
             "each wing's flat top covered by a panel of glowing equalizer bars in cyan, pink and purple with one thin "
             "wavy glowing line along the wing's front edge (flat lights, nothing standing up); no speakers on the "
             "wings or on top of the body; two low thin tail fins that sweep backwards past the tail.",
        TRAIL="pink and blue music notes", GUNS="small round black speakers",
        TAIL="Its two tail fins are thin blades that sweep BACKWARDS past the tail, almost level.",
        TOP="the ridge of the body"),
}

for sid, f in SKINS.items():
    d = os.path.join(HERE, sid)
    os.makedirs(d, exist_ok=True)
    shutil.copy(os.path.join(CON, sid, f"{sid}.png"), os.path.join(d, "design.png"))
    shutil.copy(os.path.join(UP, "shark-jet-a4.png"), d)
    text = NO_TOOLS.format(**f) + "\n" + RULES + BACK + DONE
    open(os.path.join(d, "prompt.txt"), "w", encoding="utf-8").write(text)
print(len(SKINS), "briefs written")
