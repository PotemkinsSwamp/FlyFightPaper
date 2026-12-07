"""Model-sheet briefs for the six new Mythical skins (Alan, 2026-12-07: single views of every Legendary and Mythical,
ready for Tripo). Each concept picture (`../../next-round/mythical-<id>.png`) shows one angle only, so Codex first draws
that exact craft as a sheet, like the Legendaries' (`../legendary/template.txt`); `../../tripo-input/cut_views.py` then
cuts it. The guns and shots of each concept are left off: they are separate models in the game.
    python make_briefs.py      then: bash run.sh      (pictures land in ~/.codex/generated_images/<session id>/)
"""
import os
import shutil

HERE = os.path.dirname(os.path.abspath(__file__))
UP = os.path.join(HERE, "..")
CON = os.path.join(UP, "..", "next-round")

NO_TOOLS = (
    "Use your image generation / image editing tool only. The picture you generate is collected by hand afterwards: "
    "do NOT run shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or "
    "copy files. Do not open Roblox Studio. One generated picture is the whole job.\n\n"
    "Make ONE finished MODEL SHEET. Landscape 16:9, at least 1600 pixels wide. ONE image generation.\n\n"
    "The attached picture `design.png` IS THE DESIGN. It is the approved picture of one skin for a Roblox game where "
    "players fly paper planes in a giant classroom town: a craft that replaces the folded paper plane, the same size and "
    "footprint (a nose in front, two wings, a tail). Your job is to draw THAT EXACT CRAFT, unchanged, as a model sheet a "
    "3D modeller can measure. Do NOT redesign it. Do not change its shape, its proportions, its parts, its colours, its "
    "materials or its patterns; do not add parts; do not leave parts out; do not make it rounder, cuter or simpler. "
    "Where the picture cannot show something (the underside, the far side), continue what it does show in the plainest "
    "matching way.\n\n"
    "What is in `design.png`, so nothing is missed: {WHAT}\n"
    "Ignore four things in `design.png`: the written name under the craft; the effect trailing behind its tail "
    "({TRAIL}); the two small guns hanging under the wings ({GUNS}); and the shots flying forward from them. Draw only "
    "the craft itself, and leave the undersides of the wings clean where the guns were.\n"
    "{CHANGE}\n"
    "The attached picture `shark-jet-a4.png` is a guide for the LAYOUT and the drawing finish of a model sheet only. Copy "
    "nothing of its design.\n"
)

# everything from "A MODEL SHEET shows" on is the Legendaries' own text, word for word
RULES = open(os.path.join(UP, "legendary", "template.txt"), encoding="utf-8").read()
RULES = RULES[RULES.index("A MODEL SHEET shows"):].replace("the plane of `design.png`", "the craft of `design.png`")
DONE = "\nWhen done, say in one line that the picture is generated and anything you could not keep.\n"

SKINS = {
    "ufo": dict(
        WHAT="a sleek alien craft in silver and dark green: a long sharp silver nose and narrow body with a dark green "
             "gem-like canopy; two broad crescent saucer wings that curve forward at the tips, silver with dark green "
             "bands and short glowing green light strips; two swept upright tail fins with green light strips.",
        TRAIL="glowing green rings", GUNS="small glowing green domes", CHANGE=""),
    "crystal-jet": dict(
        WHAT="a jet cut from one gemstone: the body and the swept wings are big flat crystal facets, deep violet shading "
             "to sapphire blue, with a bright cyan core of light inside the body; clusters of upright violet crystals "
             "grow from the back of the body, and the tail fins are tall crystal shards.",
        TRAIL="a stream of small crystal shards", GUNS="small blue crystal jets",
        CHANGE="ONE CHANGE from `design.png`, asked for by the game's owner: NO crystal clusters on the wings. Remove the "
               "crystals standing on the wings and at the wing tips, in every view; the wings are clean flat facets. "
               "Keep the crystal clusters on the back of the body and the crystal tail fins exactly as they are.\n"),
    "pixel-invader": dict(
        WHAT="an arcade ship built entirely of square cubes, like chunky pixels: a dark navy body with a bright cyan "
             "stripe that steps down to the nose and lime-green squares on its back; two magenta wings with stepped "
             "(staircase) edges, each with one lime-green square; two dark navy block tail fins.",
        TRAIL="rows of small magenta, cyan and lime squares", GUNS="small dark cubes with a glowing white-pink square",
        CHANGE=""),
    "phantom": dict(
        WHAT="a smoky, slightly see-through ghost jet in dark teal and deep green, with faint swirling mist inside its "
             "surface; ragged, torn edges along the backs of the wings and the two tall tail fins; two narrow glowing "
             "green eyes on the nose.",
        TRAIL="green ghostly smoke", GUNS="small dark lanterns with a green flame", CHANGE=""),
    "golden-scarab": dict(
        WHAT="a scarab beetle in polished gold and deep lapis blue: a rounded domed body in two blue shell halves with "
             "curved gold bands, a gold head at the front with two small rounded bumps, and two broad flat pointed wings "
             "spread to the sides, pale steel-blue with gold edges and fine gold veins.",
        TRAIL="a ribbon of gold sparkle dust", GUNS="small round gold emitters", CHANGE=""),
    "boombox": dict(
        WHAT="a black angular jet with hot pink edges and cyan light strips: three round speaker cones with pink and "
             "cyan rings set into the top of the body, cyan equalizer bars (rows of small upright bars) printed on each "
             "wing, and two tall tail fins in pink, cyan and black.",
        TRAIL="pink and blue music notes", GUNS="small round black speakers", CHANGE=""),
}

for sid, f in SKINS.items():
    d = os.path.join(HERE, sid)
    os.makedirs(d, exist_ok=True)
    shutil.copy(os.path.join(CON, f"mythical-{sid if sid != 'crystal-jet' else 'crystal-jet-2'}.png"),
                os.path.join(d, "design.png"))
    shutil.copy(os.path.join(UP, "shark-jet-a4.png"), d)
    text = NO_TOOLS.format(**f) + "\n" + RULES + DONE
    open(os.path.join(d, "prompt.txt"), "w", encoding="utf-8").write(text)
print(len(SKINS), "briefs written")
