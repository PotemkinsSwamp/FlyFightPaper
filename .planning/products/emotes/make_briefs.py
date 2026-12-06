"""Writes one Codex picture brief per emote (brief-<Id>.txt) next to the captures."""
from pathlib import Path

HERE = Path(__file__).parent

EMOTES = {
    "CameraFlick": "CAMERA FLICK: the kid flicks their own paper plane straight at the viewer. The plane (blue and red paper with white tips, as in the capture) is big in the front, nose toward the viewer; the kid stands behind it on a teal book, throwing arm forward.",
    "BookKicker": "BOOK KICKER: the kid kicks a book out of a stack of school books standing beside them (teal, red, green, yellow, orange books, as in the capture); one leg swung, arms out for balance.",
    "Bubblegum": "BUBBLEGUM: the kid blows a huge round pink bubblegum bubble in front of their face; the bubble is a little see-through so the face shows faintly through it; arms loose at the sides; standing on a teal book.",
    "Magician": "MAGICIAN: the kid makes plain white paper planes fly around them like magic: several white paper planes swirl in the air close around the kid; the kid floats a little, one knee raised, hands out.",
    "APlus": "A+: the kid proudly holds a test paper flat in front of their chest with both hands; on the paper a big red circled 'A+' and a red smiley face, exactly as in the capture; standing on a teal book.",
    "SkeetShoot": "SKEET SHOOT: the kid shoots a rubber band off their finger like a sharpshooter: arm raised across the face, a thin green rubber band on the finger; a small blue and red paper plane flies in the air to the side as the target; standing on a teal book.",
    "FoldItUp": "FOLD IT UP: the kid holds up, with both hands, a big hand-drawn crayon picture of the three winners: three stick figures on stacks of books under yellow spotlights on a dark blue page, labelled 2nd, 1st, 3rd, exactly as in the capture; standing on a teal book.",
    "Nap": "NAP: the kid sits cross-legged on a red book, fast asleep: the head hangs forward and down, a small white bubble at the nose, and two big white zig-zag Z shapes rising above the head.",
    "NextOne": "NEXT ONE: the kid sits cross-legged on a red book and holds up beside their head a plain white paper plane they just folded, looking at the viewer, ready for the next round. Draw the plane clearly enough to read.",
    "SoClose": "SO CLOSE: the kid sits cross-legged on a red book, slumped and let down: head hanging, shoulders dropped, hands resting on the knees.",
    "SneakyToss": "SNEAKY TOSS: the kid has just lobbed a small white crumpled paper ball over their shoulder; the ball has just left the raised hand; the kid looks off to the side, acting innocent; standing on a red book.",
    "SoreLoser": "SORE LOSER: the kid stands on a red book with arms crossed tight, body turned away to the side, looking back over the shoulder, sulking.",
    "TestFlight": "TEST FLIGHT: the kid sits cross-legged on a red book and holds a small blue and red paper plane up high in one hand, flying it like a toy.",
    "Doodler": "DOODLER: the kid sits cross-legged on a red book and holds up a drawing they made: a stick figure on a stack of coloured books, a big orange '1' above it and the red word 'me' with an arrow pointing at the figure, exactly as in the capture.",
}

COMMON = """Use your image generation / image editing tool only. The picture you generate is collected by hand afterwards: do NOT run shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or copy files. Do not open Roblox Studio. One generated picture is the whole job.

Three pictures are attached.

CAPTURE (capture-{id}.png): a screenshot from a paper-plane dogfight game of a plain blocky avatar doing one of the game's emotes. This is the REAL pose and the REAL props: copy the pose, the view, the body's proportions and every prop's shape and colours from it. Ignore the green chalkboard, the desk and everything behind the kid.

STYLE PICTURE 1 (style-weapons.png): approved game icons from the same set. Match their crayon look, outline weight, light and level of detail exactly, so the new icon sits beside them as one family.

STYLE PICTURE 2 (sheet-chest.png): the game's drawing style: wax crayon with dark brown crayon outlines, bright flat colours with lighter scribbled crayon highlights and soft darker crayon shading, a hand-made look like a talented kid drew it, but neat and polished. Copy ONLY its drawing style.

Draw ONE new picture: a polished game icon of this emote, in that crayon look.

The emote: {what}

The kid: a plain blocky game avatar, the same in every icon of this set: a square head with rounded corners and no hair, two small black dot eyes and a small black smile, tan skin, a plain red T-shirt, plain blue trousers, blocky arms and legs, as in the capture. No hat, no hair, no shoes or clothes details beyond these. Keep exactly the capture's pose and view; do not change it into a different pose.

Only the kid, their props and the book under them. Nothing else: no background, no chalkboard, no desk, no ground shadow, no motion lines, no sparkles, no glow, no extra objects. No words, letters or numbers except the ones written on a paper prop in the capture.

Everything complete and inside the picture, centred, as large as the square allows, with about 40 pixels of empty transparent space around it. Light from the upper left. Crisp clean crayon edges, no blur, no coloured fringe around the outline. One picture, square 1024x1024, fully TRANSPARENT background.

When done, say in one line that the picture is generated and anything you could not do as asked.
"""

for emote_id, what in EMOTES.items():
    (HERE / f"brief-{emote_id}.txt").write_text(COMMON.format(id=emote_id, what=what), encoding="utf-8")
print(len(EMOTES), "briefs")
