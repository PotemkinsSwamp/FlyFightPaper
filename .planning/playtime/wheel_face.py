"""Draw the "Pick one!" wheel's face: the paper plate, a crayon slice per prize as wide as its real chance
(config/economy.json, playtime.chest.wheel: no percentages are written on it, the slice IS the chance), and each
prize's picture. Run again whenever the wheel's prizes or weights change.

    python .planning/playtime/wheel_face.py

Writes assets/ui/playtime/ready/pick-wheel.png (1024 x 1024) and pick-wheel.json: per slice its start and end angle
(degrees clockwise from the top), where its words go and the weights used (PickOne.luau checks them against the config).
The slice colours are read off the approved concept (.planning/playtime/chest-open.png).
"""
from pathlib import Path
import json
import math
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
CONCEPT = ROOT / "assets/ui/playtime/concept"
OUT = ROOT / "assets/ui/playtime/ready"
SS = 2  # drawn at twice the size, then shrunk: smooth edges
SIZE = 1024 * SS
C = SIZE / 2
PLATE_R = 482 * SS  # the plate's own edge in pick-plate.png
DISC_R = PLATE_R * 0.895  # the coloured part (300 of 335 in the concept)

wheel = json.load(open(ROOT / "config/economy.json"))["playtime"]["chest"]["wheel"]
total = sum(e["weight"] for e in wheel)


def kind(prize):
    if "chest" in prize:
        return prize["chest"]
    if "paper_seconds" in prize:
        return "boosts"
    return "paper"


# The concept's six slices, clockwise from the top: its colour is read at the middle of each (60 degrees apiece there).
CONCEPT_ORDER = [(3000, "paper"), (0, "boosts"), (0, "sticker"), (5000, "paper"), (0, "blue_ribbon"), (0, "golden_star")]
concept = Image.open(ROOT / ".planning/playtime/chest-open.png").convert("RGB")
CX, CY = 955, 507


def concept_colour(i):
    reds, greens, blues = [], [], []
    for da in range(-22, 23, 2):
        for r in (268, 276, 284, 292):  # the outer band: past the words and pictures
            a = math.radians(i * 60 + 30 + da)
            p = concept.getpixel((round(CX + r * math.sin(a)), round(CY - r * math.cos(a))))
            if sum(p) > 380:  # skip lettering
                reds.append(p[0]); greens.append(p[1]); blues.append(p[2])
    mid = len(reds) // 2
    return (sorted(reds)[mid], sorted(greens)[mid], sorted(blues)[mid])


colours = {}
for i, (paper, k) in enumerate(CONCEPT_ORDER):
    colours[(paper, k)] = concept_colour(i)

ICONS = {"paper": "pick-paper", "boosts": "pick-clock", "sticker": "pick-chest-sticker",
         "blue_ribbon": "pick-chest-blue", "golden_star": "pick-chest-gold"}

face = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
plate = Image.open(CONCEPT / "pick-plate.png").convert("RGBA").resize((SIZE, SIZE), Image.LANCZOS)
face.alpha_composite(plate)
crayon = Image.open(CONCEPT / "pick-crayon.png").convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)

layout = {"weights": [e["weight"] for e in wheel], "slices": []}
# The first slice starts a little left of the top: at rest the pencil points into it, clear of its words (they sit at
# the slice's middle) and of the rim picture of the thinnest slice (the great prize).
FIRST = -20.0
start = FIRST
box = (C - DISC_R, C - DISC_R, C + DISC_R, C + DISC_R)
icons = []
for e in wheel:
    sweep = 360 * e["weight"] / total
    k = kind(e["prize"])
    # Paper slices take the concept's colours by size (smaller Paper = the concept's 3,000), whatever the amounts now.
    paper = e["prize"].get("paper", 0)
    if paper:
        paper = (3000, 5000)[sorted(p["prize"]["paper"] for p in wheel if "paper" in p["prize"]).index(paper)]
    colour = colours[(paper, k)]
    mask = Image.new("L", (SIZE, SIZE), 0)
    # PIL measures from 3 o'clock, clockwise; ours from 12 o'clock.
    ImageDraw.Draw(mask).pieslice(box, start - 90, start + sweep - 90, fill=255)
    tint = Image.new("RGB", (SIZE, SIZE), colour)
    face.paste(ImageChops.multiply(crayon, tint), (0, 0), mask)
    mid = start + sweep / 2
    # Wide slices: the picture toward the middle, the words toward the rim (as the concept). A slice too thin for
    # words carries its picture only; one too thin even for that wears it on the plate's rim.
    chord = lambda r: 2 * r * math.sin(math.radians(sweep / 2))
    words = None
    if sweep >= 60:
        icon_r, icon_w, words = 0.36, 0.38, 0.73
    elif sweep >= 25:
        icon_r, icon_w, words = 0.46, min(0.30, chord(0.46) * 1.05), 0.78
    elif sweep >= 15:
        icon_r, icon_w = 0.66, 0.27
    else:
        icon_r, icon_w = 1.0, 0.30
    icons.append((ICONS[k], mid, icon_r * DISC_R, icon_w * DISC_R))
    layout["slices"].append({"from": round(start, 2), "to": round(start + sweep, 2), "words": words and round(words * DISC_R / PLATE_R, 4)})
    start += sweep

# Cream lines between the slices, and the plate's own colour round the disc.
draw = ImageDraw.Draw(face)
edge = FIRST
for e in wheel:
    a = math.radians(edge)
    draw.line((C, C, C + DISC_R * math.sin(a), C - DISC_R * math.cos(a)), fill=(252, 246, 234, 255), width=5 * SS)
    edge += 360 * e["weight"] / total

# Two rim pictures side by side (the two rarest chests, slices of a few degrees each) would overlap: the wider slice's
# picture moves in from the rim, a little smaller, so each stays on its own slice (reviewer 2026-12-02: fanned apart,
# the Blue Ribbon chest sat on the 4,000 Paper slice).
for i in range(len(icons) - 1):
    (n1, m1, r1, w1), (n2, m2, r2, w2) = icons[i], icons[i + 1]
    if r1 == r2 == DISC_R:
        icons[i] = (n1, m1, 0.74 * DISC_R, 0.22 * DISC_R)

for name, mid, r, w in icons:
    icon = Image.open(CONCEPT / f"{name}.png").convert("RGBA")
    icon = icon.crop(icon.getbbox())
    h = round(w * icon.height / icon.width)
    icon = icon.resize((round(w), h), Image.LANCZOS)
    a = math.radians(mid)
    face.alpha_composite(icon, (round(C + r * math.sin(a) - w / 2), round(C - r * math.cos(a) - h / 2)))

face = face.resize((1024, 1024), Image.LANCZOS)
OUT.mkdir(parents=True, exist_ok=True)
face.save(OUT / "pick-wheel.png")
json.dump(layout, open(OUT / "pick-wheel.json", "w"), indent=1)
check = Image.new("RGB", face.size, (128, 128, 128))
check.paste(face, (0, 0), face)
check.save(ROOT / ".planning/playtime/pieces/_check-pick-wheel.png")
print(json.dumps(layout))
