"""Writes one Codex model-sheet brief per booster (sheet-brief-<id>.txt): orthographic views for building in Blender
(concept-to-blender skill, "Briefing a new sheet"). The approved concept art is concepts-2.png."""
from pathlib import Path

HERE = Path(__file__).parent

BOOSTERS = {
    "balloon": ("BALLOON BOOSTER (the left column of the concept)",
        """- A round red party balloon, blown up, a little longer than it is tall (about 1.3 : 1), with its knotted neck at the BACK.
- A red-and-white striped drinking straw runs along the TOP of the balloon, the full length of the balloon and sticking out a little at both ends; the balloon's neck is pulled onto the straw's back end.
- ONE small black binder clip pinches the balloon's neck shut, its two silver wire handles folded back.
- Two short strips of cream masking tape hold the straw onto the balloon.
- The blue paper strap sits on top of the straw, in the middle.
- Overall size (rough): length 2.4, width 1.4, height 1.5 (straw to balloon bottom, strap not counted)."""),
    "propeller": ("PROPELLER BOOSTER (the middle column of the concept)",
        """- Two flat wooden craft sticks glued side by side make a flat stick with rounded ends, running front to back.
- At the front end under the stick: a small bent-wire hook. At the back end: a short wire shaft through a small red bead, holding a red plastic two-blade PROPELLER that turns in the upright plane facing backward (draw it with its blades pointing straight UP and DOWN, as one separate piece).
- A bright orange flat rubber band runs under the stick from the front hook to the propeller's shaft, twisted into tight little coils along its length.
- Two short strips of cream masking tape hold the blue paper strap on top of the stick.
- Overall size (rough): stick length 2.4, stick width 0.8, stick thickness 0.2; the rubber band hangs 0.3 under the stick; the propeller 1.3 from tip to tip."""),
    "bottles": ("TWIN BOTTLE ROCKETS (the right column of the concept, but the two bottles SIDE BY SIDE)",
        """- Two small clear green soda bottles lying on their sides, SIDE BY SIDE: one on the left, one on the right, at the same height, touching. Seen from above you see both bottles next to each other; seen from the side the near bottle hides the far one; seen from the front you see two round bottle bottoms next to each other.
- The rounded bottle BOTTOMS (with the five-bump base) point FORWARD; the necks and green screw caps point BACKWARD.
- Each bottle has a plain yellow paper label band round its middle (no writing) and is about half full of pale blue water (draw the water line in the side view).
- Two bands of grey duct tape wrap round both bottles together.
- Each bottle has three small yellow cardboard fins near its neck end: one sticking straight down and one out to each side at the bottom corners; none sticking up (the top is where the plane goes).
- The blue paper strap sits on top, across the middle of the pair.
- Overall size (rough): length 2.8, width 1.8 (both bottles), height 0.9 (one bottle), fins reach 0.3 out."""),
}

COMMON = """Use your image generation / image editing tool only. The picture you generate is collected by hand afterwards: do NOT run shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or copy files. Do not open Roblox Studio. One generated picture is the whole job.

One picture is attached: CONCEPT (concepts-2.png), the approved concept art of three boosters for a paper-plane game. Each booster hangs under a paper plane's belly from the blue paper strap on its top, and pushes the plane forward. In the concept the front points LEFT.

Draw ONE MODEL SHEET of the {name}, for a 3D artist to build it from. It is a technical reference, not an illustration.

The booster, as built:
{parts}
- The BLUE PAPER STRAP on top: a short piece of folded blue paper, a flat-topped bridge shape about 0.9 long and 0.7 wide and 0.35 tall, its two feet taped down. Its flat top is where it attaches to the plane.
- Only the booster at rest (no motion, no air, no spray, no blur).

Views, all at the SAME SCALE, laid out in a clean grid with plenty of space between them, each view complete and not overlapping any other:
1. SIDE view (top left, the largest): seen exactly from the right side, front pointing LEFT, flat orthographic, no perspective.
2. TOP view (below the side view, lined up with it so the front is at the same left position): seen exactly from above, front LEFT.
3. FRONT view (top right): seen exactly from the front (nose end), flat.
4. BACK view (middle right): seen exactly from the back, flat.
5. THREE-QUARTER view (bottom right): from the front-left, slightly above, so the true 3D shape shows.
Keep every part the same size and in the same place in every view.

Drawing: clean flat colours with soft simple shading, thin dark brown lines exactly on the edges, crisp. No crayon scribble texture, no glow, no white halo round the shapes, no drop shadows, nothing laid flat or turned just to show it off. Background: ONE flat bright magenta colour (#FF00FF) everywhere, with nothing else on it: no grid, no words, no letters, no numbers, no arrows, no labels, no frames.

One picture, landscape 1536x1024.

When done, say in one line that the picture is generated and anything you could not do as asked.
"""

for key, (name, parts) in BOOSTERS.items():
    (HERE / f"sheet-brief-{key}.txt").write_text(COMMON.format(name=name, parts=parts), encoding="utf-8")
print(len(BOOSTERS), "briefs")
