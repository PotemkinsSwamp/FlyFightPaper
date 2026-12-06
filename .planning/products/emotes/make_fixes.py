"""Codex edit briefs for the emote pictures the independent review sent back (2026-12-06): fix-<Id>.txt.
Each attaches the drawing as it is (current-<Id>.png), its capture and the style picture."""
from pathlib import Path

HERE = Path(__file__).parent

FIXES = {
    "APlus": "Make the test paper about 20% bigger (the kid's hands still hold its sides), so the red circled 'A+' and the smiley read when the picture is tiny.",
    "BookKicker": "Show the kick: the kid's foot is swung forward and hitting the stack, and one book flies out of the stack toward the viewer, tilted, in the air. Keep the kid and the stack's colours. The whole picture must stay compact (the stack no wider than now).",
    "Magician": "Replace the small yellow book at the bottom with a teal book like the other pictures' (the kid floats a little above it). Add a few light crayon swirl lines along the paper planes' circling path so it reads as magic.",
    "SkeetShoot": "Turn the kid to a three-quarter view so the face shows and the aiming hand makes a clear finger-gun: index finger pointing up and out to the side, a thin green rubber band stretched over the finger. Make the target paper plane (blue and red paper, white tips) about three times bigger, upper right, where the finger points, with a few short crayon impact lines where the band hits it. Keep the teal book under the kid.",
    "FoldItUp": "Move the kid's left hand so it no longer covers the 2nd-place stick figure's head (all three stick figures fully visible), and fold the board's top-right corner down a little so it reads as about to be folded up. Keep the writing 2nd / 1st / 3rd exactly.",
    "Nap": "Close the eyes (two small curved crayon lines, asleep) and keep a small relaxed mouth. Remove the little triangle marks on both forearms. Draw the legs clearly crossed in front (two blue shins crossing), like a kid sitting cross-legged, not a heap.",
    "NextOne": "Replace the finished paper plane with a white sheet of paper halfway through being folded into a plane: one corner folded down with a crease line, held up in front in both hands, the kid looking at it.",
    "SoClose": "Make the mood let down: a small flat or sad mouth instead of the smile, and two or three short curved crayon lines at the sides of the head showing it shaking 'no'.",
    "SneakyToss": "Make the paper ball about twice as big, a crumpled white paper ball just leaving the raised hand, with a short dashed arc line behind it showing it was lobbed over the shoulder. The kid's eyes glance to the side, innocent, with a small sly smile.",
    "SoreLoser": "Turn the kid to a three-quarter view from behind: back turned to the viewer, arms crossed tight in front, the head turned to peek back over the shoulder with a pouting frown. Both feet planted on the red book (no leg kicked up).",
    "TestFlight": "Keep the pose, and add a dashed crayon loop-the-loop line that goes out from the plane in the raised hand, around in one loop, and back to the hand, so it reads as the plane flying a loop.",
}

COMMON = """Use your image generation / image editing tool only. The picture you generate is collected by hand afterwards: do NOT run shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or copy files. Do not open Roblox Studio. One generated picture is the whole job.

Three pictures are attached.

DRAWING (current-{id}.png): a game icon already drawn in the game's crayon style. EDIT THIS DRAWING: keep the same kid (plain blocky avatar: square head, no hair, tan skin, red T-shirt, blue trousers), the same crayon look, outline weight, colours and light, and everything not named below exactly as it is.

CAPTURE (capture-{id}.png): the real in-game moment it was drawn from, for reference.

STYLE PICTURE (style-weapons.png): approved icons from the same set; the result must still match them.

Change only this: {fix}

Nothing else added: no background, no ground shadow, no glow, no sparkles, no words or letters except those already on a paper prop. Crisp clean crayon edges, no blur, no coloured fringe. Everything complete and inside the picture with about 40 pixels of empty space around it. One picture, square 1024x1024, fully TRANSPARENT background.

When done, say in one line that the picture is generated and anything you could not do as asked.
"""

for emote_id, fix in FIXES.items():
    (HERE / f"fix-{emote_id}.txt").write_text(COMMON.format(id=emote_id, fix=fix), encoding="utf-8")
print(len(FIXES), "fix briefs")
