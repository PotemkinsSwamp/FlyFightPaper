"""Alan's thumbnail prompts (2026-12-28) run on our own pictures, through Codex (his ChatGPT plan).
python make.py            every job, side by side      python make.py p1-throw i1-throw      only these
Each job = his master prompt + what is true in our game + the change asked. The first picture attached is the one being edited."""
import re, subprocess, sys, shutil
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).parent
UP, REF = HERE.parent / "upload", HERE.parent / "first-match" / "refs"
MASTER = (HERE / "master-prompt.txt").read_text(encoding="utf8").split("## MY REQUEST")[0]

START = """Use your image generation tool to make ONE picture by EDITING the first attached picture. Do not run any commands, do not read or write files, do not ask questions. Make it, look at it, and if anything below is broken make it again (at most 2 tries in all).

"""
TRUE = """
## TRUE IN THIS GAME (these win over everything above)
Game: "Fly Fight Paper". You throw a folded paper plane off your school desk and shoot the other players' paper planes down with school supplies, over a toy town inside a giant classroom.
- The planes are folded PAPER with crisp creases, not plastic. Copy them from the attached plane sheets: same wings, tail, colours, proportions. The player's plane: LEFT half (pilot's side) red with white squares, RIGHT half blue with a white circle, white nose cone, one upright white fin at the back. Flying toward us, its blue wing is on OUR left.
- A plane that is shot down tears apart into paper pieces and small white scraps. No fire, no smoke, no explosions.
- Never: guns, crosshairs, game buttons, health bars, logos, watermarks, round building-brick studs on anything, hands with separate fingers (Roblox hands are plain blocks), extra toys or buildings the first picture does not have.
- It is seen about 240 pixels wide on a phone. Nothing important in the bottom tenth or in the corners. Paint to the edges: no frame, no rounded corners.

## MY REQUEST
The first attached picture is the CURRENT THUMBNAIL. The other attached pictures only show how the real planes look.
"""
FIX = """Keep everything exactly the same, but:
1. Make {main} bigger so it fills more of the picture.
2. Make the colors brighter and the background simpler.
{more}Don't add anything new. Output one 16:9 image.
"""
ICON = """Edit this image into a square game icon for my Roblox game "Fly Fight Paper".
CHANGE:
1. {main}, big and centered, filling most of the square.
2. Change the background to a simple bright {color}, with nothing in it but a soft glow behind the subject and a few speed lines.
3. {band}
4. Remove all tiny details.
DO NOT CHANGE: the characters, the faces, the plane, and the bold, simple style.
Output one square 1:1 image.
"""
KEEP = "Keep everything exactly the same, but:\n"
END = "Don't add anything new. Output one 16:9 image.\n"
THROW = "The boy in the yellow hoodie shouting as he throws, and the red and blue paper plane flying straight at us"
JOBS = {
    # pictures: his "fix it up"
    "p1-throw": ("9-the-throw.jpg", ["starter-real.jpg"], FIX.format(main="the paper plane and the shouting face", more="3. Bring the face closer, so the face and the plane together fill about two thirds of the picture.\n")),
    "p2-ripped": ("11-ripped-apart.jpg", ["starter-real.jpg", "torn-sheet.jpg"], FIX.format(main="the red and blue winning plane and the shocked player at the desk", more="3. The shocked player is much too small now: about three times as big, close behind the burst on the right, face clear.\n4. Fewer torn pieces: keep the two big blue wings, the nose and the tail; the town below becomes soft and quiet.\n")),
    "p3-my-plane": ("12-my-plane.jpg", ["torn-sheet.jpg", "red-sheet.jpg"], FIX.format(main="the shocked face", more="3. The background is a brighter, warmer orange-red with a strong rim light round the player, not nearly black.\n4. The red plane flying away a little bigger, so it reads when tiny.\n")),
    "p4-chase": ("5-street-chase.jpg", ["starter-real.jpg", "red-sheet.jpg"], FIX.format(main="the chasing plane behind", more="3. The chasing plane is now all RED (red-sheet), about twice as big, so everyone sees at once that it is hunting the front plane.\n4. The pale beige sky and wall become a clear bright blue light from the windows, soft and out of focus.\n5. The buildings have plain smooth tops: remove the small round studs on the yellow and green one.\n")),
    "p5-giant": ("3-the-giant-reaches-in.jpg", ["starter-real.jpg"], FIX.format(main="the paper plane", more="3. The plane a third bigger and brighter, closer to us. The face keeps its place, size and grin.\n4. The room behind the face darker and plainer, so the face stands out.\n")),
    "p6-got-one": ("1-got-one-B-town.jpg", ["red-sheet.jpg", "torn-sheet.jpg"], FIX.format(main="the two players and the red plane", more="3. Both players about twice as big, close behind the planes: the winner in red cheering, the loser in blue with both hands on the head. Their faces are the second thing the eye goes to.\n4. Take out the wall drawings, shelves, globe and bunting. The background is one calm deep teal wall with sun from the left. Only two or three soft town roofs along the bottom.\n")),
    "p7-look-up": ("2-look-up.jpg", ["starter-real.jpg", "red-sheet.jpg", "torn-sheet.jpg"], FIX.format(main="the nearest plane", more="3. The nearest red and blue plane about twice as big, diving straight at us between the towers. Behind it, one all RED plane chasing. High up, one all BLUE plane torn into pieces.\n4. The beige ceiling becomes a bright clear blue, with no planets and only one paper chain. The towers stay at the sides as a dark, simple frame.\n")),
    "p8-winners": ("4-winners.jpg", ["starter-real.jpg"], FIX.format(main="the winner in the yellow hoodie", more="3. Move the camera low and close: the winner fills half the picture, cheering, holding the paper plane up high, on top of the stack of books. The girl and the red-haired boy stay beside and lower, a bit smaller and softer.\n4. A warm golden spotlight on the winner and a richer blue behind, so it no longer looks dark.\n")),
    # the same winner picture with words: his "thumbnail edit"
    "t1-throw-words": ("9-the-throw.jpg", ["starter-real.jpg"], """Edit this image into a thumbnail for my Roblox game "Fly Fight Paper".
My game is about: throwing a paper plane off your school desk and shooting the other paper planes down.
CHANGE:
1. Make the plane and the shouting face bigger, so together they fill about two thirds of the picture.
2. Add one title, exactly these words: "PAPER DOGFIGHT!" on one or two lines in the upper left, over the window. Huge, bold, rounded capitals, white to yellow, thick black outline, tilted a little upward. It may not cover the face or the plane, and it stays away from the edges.
3. Make the colors brighter and the background simpler.
DO NOT CHANGE: the camera angle, the plane, the face, the energy of the picture.
Output one 16:9 image. No other words anywhere.
"""),
    # icons
    "i1-throw": ("9-the-throw.jpg", ["starter-real.jpg"], ICON.format(main=THROW, color="sky blue", band="No text and no band.")),
    "i2-throw-band": ("9-the-throw.jpg", ["starter-real.jpg"], ICON.format(main=THROW, color="sky blue", band='Add a bold yellow band along the bottom with exactly these words: "PAPER DOGFIGHT" in heavy black-outlined white capitals, as large as fits. No other words.')),
    "i3-my-plane": ("icon-my-plane.png", ["torn-sheet.jpg"], ICON.format(main="The shocked player with both hands on the head, and the blue paper plane ripped in two in front", color="orange", band="No text and no band.")),
    # second round, his "smallest change" rule: each starts from its own first try in v1/
    "p3-my-plane": ("../refine/v1/p3-my-plane.png", ["torn-sheet.jpg"], KEEP + "1. The two torn edges are clean jagged torn paper with a thin white rim, big simple teeth: no tiny spikes, stars or barbs.\n" + END),
    "p4-chase": ("../refine/v1/p4-chase.png", ["red-sheet.jpg"], KEEP + "1. The place behind is INSIDE a giant classroom, not outdoors: the blue sky becomes a smooth light blue classroom wall in soft focus, and the window sits in that wall with a white frame and sunlight pouring in from it.\n2. The row of white paper pellets starts at the red plane's nose and runs straight into the front plane's tail.\n" + END),
    "p6-got-one": ("../refine/v1/p6-got-one.png", ["red-sheet.jpg"], KEEP + "1. The flying plane on the left is ALL RED: both wings, body and tail red with white squares (copy red-sheet). Nothing on it is blue, no circle.\n2. The empty teal wall gets strong warm sunlight falling across it from a big window on the left, so the picture is bright and has depth.\n" + END),
    "p7-look-up": ("../refine/v1/p7-look-up.png", ["red-sheet.jpg"], KEEP + "1. The row of white paper pellets now goes from the red plane's nose straight toward the tail of the big front plane. Remove the row that flies off to the left.\n2. Remove the thin white loop trail.\n3. It is INSIDE a giant classroom, not outdoors: the sky becomes a light blue classroom wall and ceiling in soft focus with one tall sunlit window behind the towers on the right. Remove the grey city skyline at the bottom.\n" + END),
    "t1-throw-words": ("../refine/v1/t1-throw-words.png", [], KEEP + "1. Make the title text 1.7x bigger with a thicker black outline. Same words, style and tilt. It may lie over the window and the bunting, never over the face, the hand or the plane.\n" + END),
}


def run(name):
    base, refs, ask = JOBS[name]
    args = [shutil.which("codex"), "exec", "--skip-git-repo-check", "-s", "read-only", "-"]
    for p in [UP / base] + [REF / r for r in refs]:
        args += ["-i", str(p)]
    (HERE / f"{name}.txt").write_text(TRUE.split("## MY REQUEST")[1] + ask, encoding="utf8")
    r = subprocess.run(args, input=START + MASTER + TRUE + ask, capture_output=True, text=True, encoding="utf8", errors="replace", cwd=HERE)
    log = (r.stdout or "") + (r.stderr or "")
    (HERE / f"{name}.log").write_text(log, encoding="utf8")
    s = re.search(r"session id: (\S+)", log)
    pics = sorted((Path.home() / ".codex/generated_images" / s[1]).glob("*.png"), key=lambda p: p.stat().st_mtime) if s else []
    if not pics:
        return f"{name} NOTHING: {log[-300:]}"
    shutil.copy(pics[-1], HERE / f"{name}.png")
    return f"{name} ok ({len(pics)} tries)"


with ThreadPoolExecutor(4) as pool:
    for line in pool.map(run, sys.argv[1:] or JOBS):
        print(line, flush=True)
