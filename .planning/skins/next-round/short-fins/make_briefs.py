"""Concept redraws of the five Mythicals with short tail fins (Alan, 2026-12-07: no more long fins on new skins).
Each brief hands Codex the concept Alan picked (`../mythical-<id>.png`) and asks for the same craft, guns, shots and
trail with the fins cut low, plus a small view from behind (his fin check).
    python make_briefs.py      then: sh run.sh      (pictures land in ~/.codex/generated_images/<session id>/)
"""
import os
import shutil

HERE = os.path.dirname(os.path.abspath(__file__))
CON = os.path.join(HERE, "..")

BRIEF = (
    "Use your image generation / image editing tool only. The picture you generate is collected by hand afterwards: "
    "do NOT run shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or "
    "copy files. Do not open Roblox Studio. One generated picture is the whole job.\n\n"
    "The attached picture `design.png` is the concept of one MYTHICAL skin for a Roblox game where players fly paper "
    "planes in a giant classroom town: a craft that replaces the folded paper plane, with its two small guns under the "
    "wings, its shots flying forward, its trail behind and its name written below. The game's owner picked this design. "
    "Draw THAT EXACT CRAFT again in the same three-quarter view: same shape, same proportions, same long pointed nose "
    "and full length, same wings, same colours, materials and patterns, same guns, same shots, same trail, same name in "
    "the same lettering, same plain soft sky-blue background. Do NOT redesign it, do not make it rounder, cuter, "
    "shorter or simpler.\n\n"
    "What is in `design.png`, so nothing is missed: {WHAT}\n\n"
    "THE CHANGE, asked for by the game's owner: THE TAIL FINS ARE FAR TOO TALL. In the game the camera flies behind and "
    "a little above the craft, and tall fins stand in the player's view. Redraw the tail SHORT AND LOW:\n"
    "- {FINS}\n"
    "- The attached picture `our-plane.png` shows the game's plain paper plane: its two tail fins are the size to aim "
    "for, small beside the body and the wings.\n"
    "- Each fin is long and low, swept back: at least three times as long as it is tall.\n"
    "- Nothing else at the back of the craft stands tall either. The craft's highest point is {TOP}.\n"
    "{EXTRA}\n"
    "ALSO ADD one small second drawing in the lower right corner, about a quarter of the picture's width, with no frame "
    "and no label: the same finished craft seen from directly BEHIND and a little above, flying away from the viewer "
    "(the game's camera), so the low tail can be checked. It must be the same object as the big drawing: same low "
    "fins, same wings, same colours, same two guns under the wings.\n\n"
    "Landscape 16:9, at least 1600 pixels wide. No other text, logos or watermarks. No people. Keep patterns plain: no "
    "letters or numbers anywhere except the name, no crosses with bent arms, no square spirals, no hooked or bent "
    "shapes in pairs, no paired lightning bolts.\n\n"
    "When done, say in one line that the picture is generated and anything you could not keep.\n"
)

SKINS = {
    "ufo": dict(
        WHAT="a sleek alien craft in silver and dark green: a long sharp silver nose and narrow body with a dark green "
             "gem-like canopy; two broad crescent saucer wings that curve forward at the tips, silver with dark green "
             "bands and short glowing green light strips; two swept upright tail fins with green light strips; small "
             "glowing green dome guns, short bright green laser bolts, a trail of glowing green rings; the name \"UFO\".",
        FINS="The two tail fins become two short swept blades with their green light strips, their tops no higher than "
             "the top of the green canopy.",
        TOP="the green canopy", EXTRA=""),
    "crystal-jet": dict(
        WHAT="a jet cut from one gemstone: the body and the swept wings are big flat crystal facets, deep violet "
             "shading to sapphire blue, with a bright cyan core of light inside the body; clusters of violet crystals "
             "grow from the back of the body, and the tail fins are crystal shards; small blue crystal jet guns, "
             "crystal shard shots, a trail of small crystal shards; the name \"Crystal Jet\".",
        # round 1 said "almost lying along the body" and the growths all but vanished (reviewer: reads as a Legendary)
        FINS="KEEP EVERY crystal growth on the back of the body: five or six chunky, flat-sided violet crystal "
             "clusters in a row along the top of the body from behind the middle to the tail, plainly standing proud "
             "of it, as striking as in `design.png`. They are the whole point of this skin. Only their HEIGHT "
             "changes: each crystal leans backwards at about 45 degrees and is wide and thick, and each rises above "
             "the body by about the body's own thickness, no more (in `design.png` they are three times that). The "
             "two crystal tail fins are the same: two thick crystal shards leaning back at 45 degrees, no taller "
             "than the clusters in front of them.",
        TOP="the row of leaning crystals on the back of the body",
        EXTRA="- A SECOND CHANGE, also asked for by the owner: NO crystals on the wings. Remove the crystals standing on "
              "the wings and at the wing tips; the wings are clean flat facets.\n"),
    "pixel-invader": dict(
        WHAT="an arcade ship built entirely of square cubes, like chunky pixels: a dark navy body with a bright cyan "
             "stripe that steps down to the nose and lime-green squares on its back; two magenta wings with stepped "
             "(staircase) edges, each with one lime-green square; two dark navy block tail fins with cyan tops; small "
             "dark cube guns with a glowing white-pink square, square pixel shots, a trail of rows of small magenta, "
             "cyan and lime squares; the name \"Pixel Invader\".",
        # Alan, round 1 (one cube high): "going to look stupid without fins ... they can still have fins"
        FINS="KEEP two real block tail fins: the ship needs them. Only their direction changes: instead of standing "
             "tall they sweep BACKWARDS as two staircases of cubes, each two cubes high at its highest and four or "
             "five cubes long, stepping down towards the rear, their last cubes reaching out behind the end of the "
             "body. Dark navy with cyan top cubes, as now (in `design.png` they stand three or four cubes high).",
        TOP="the fins, two cubes above the body's top row of cubes", EXTRA=""),
    "phantom": dict(
        WHAT="a smoky, slightly see-through ghost jet in dark teal and deep green, with faint swirling mist inside its "
             "surface; ragged, torn edges along the backs of the wings and the two tall tail fins; two narrow glowing "
             "green eyes on the nose; small dark lantern guns with a green flame, green spirit wisps as shots, a trail "
             "of green ghostly smoke; the name \"Phantom\".",
        FINS="The two tail fins become two short ragged fins, low and swept far back like torn cloth lying in the "
             "wind, with the same torn edges, their tops no higher than the ridge of the body.",
        TOP="the ridge down the middle of the body", EXTRA=""),
    "boombox": dict(
        WHAT="a black angular jet with hot pink edges and cyan light strips: round speaker cones with pink and cyan "
             "rings set into the body and the wings, cyan and pink equalizer bars (rows of small upright bars) printed "
             "on each wing, and two tall tail fins in pink, cyan and black; small round black speaker guns, rings of "
             "sound in pink and cyan as shots, a trail of pink and blue music notes; the name \"Boombox\".",
        FINS="KEEP two tail fins in the same pink, cyan and black, but they sweep BACKWARDS instead of standing up: "
             "two long low blades whose tips reach out behind the end of the body, their tops no higher than the "
             "tops of the speaker cones on the body.",
        TOP="the speaker cones on the body",
        # Alan, round 1: "the boombox is short ... the whole plane is short. It's a short body."
        EXTRA="- A SECOND CHANGE, also asked for by the owner, and it overrides 'same proportions' above: THE CRAFT IS "
              "TOO SHORT AND STUBBY in `design.png`. The right half of `our-plane.png` shows the plain plane from "
              "above: it is clearly longer than it is wide (about 1.15 times its wingspan), with a long body that "
              "carries on well behind the wings. Give the Boombox that long, slender body: stretch the BODY, not "
              "only the nose, so the speaker cones sit in a row along it with room between them and the body "
              "continues behind the wings to the tail. Keep the wings' size and their equalizer bars. In the small "
              "drawing from behind it is the same long craft.\n"),
}

for sid, f in SKINS.items():
    d = os.path.join(HERE, sid)
    os.makedirs(d, exist_ok=True)
    src = "mythical-crystal-jet-2.png" if sid == "crystal-jet" else f"mythical-{sid}.png"
    shutil.copy(os.path.join(CON, src), os.path.join(d, "design.png"))
    shutil.copy(os.path.join(CON, "our-plane.png"), d)
    open(os.path.join(d, "prompt.txt"), "w", encoding="utf-8").write(BRIEF.format(**f))
print(len(SKINS), "briefs written")
