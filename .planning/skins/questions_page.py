"""A skin's questions for Alan as one plain page: crops of his picture and of the sheet, an arrow on each, my pick under each.
    python .planning/skins/questions_page.py mech|pirate      writes .planning/skins/<skin>/measure/<skin>-questions.jpg
(The numbered piece map stays a working file: Alan, 2026-12-07.)
"""
import math, os, sys, textwrap
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
PAPER, INK, RULE = (244, 240, 230), (32, 30, 36), (200, 186, 170)
F = lambda n, bold=False: ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf", n)
W, PAD, PIC_H = 2000, 20, 420

# section: (heading, [crop, ...], text). crop: (file "design"|"sheet", box, label, [arrow (text, from x, y, to x, y) in the file's pixels])
PAGES = {
    "mech": ("Mech: one thing the sheet changed from your picture, and my pick", [
        ("Q1. The strut on each side: a piston (your picture) or a silver ball with a gold band (the sheet)?", [
            ("design", (540, 380, 1060, 730), "YOUR PICTURE: a piston", [("two joints and a gold rod", 930, 690, 800, 590)]),
            ("sheet", (1290, 170, 1560, 330), "SHEET: a ball with a gold band", [("the same spot", 1500, 310, 1432, 272)]),
            ("sheet", (225, 540, 495, 650), "SHEET, from above", [("ball", 290, 640, 322, 612)]),
        ], "My pick: the piston from your picture. It is what makes the plane read as a machine; the sheet's artist shrank it to a ball. "
           "No flat view of the sheet draws a piston, so its length and thickness would be my numbers, read off your picture."),
        ("Carried over from your Rocket and Bumblebee rulings (say if the Mech should differ)", [
            ("sheet", (380, 130, 570, 300), "SIDE: one fin ahead of the other", []),
            ("sheet", (430, 585, 610, 725), "TOP: side by side", []),
            ("sheet", (700, 90, 975, 300), "FRONT: leaning out", []),
        ], "A whole shape that replaces the plane and is what gets hit. The two tail fins side by side at the back, one shape, leaning out about 8 "
           "degrees (the front view draws 11, the top view 6). Main wings flat and level, low on the body. In the side view the second ball, the "
           "second silver plate and the second fin are the far side's, seen over the body: one of each a side."),
        ("For you to know, no answer needed", [
            ("design", (80, 560, 620, 920), "GLOWS: nose tip and visor", []),
            ("sheet", (225, 250, 335, 310), "GLOWS: the side vents", []),
            ("design", (1040, 40, 1540, 380), "THE SPARKS: a trail idea", []),
        ], "The orange nose tip, the visor and the four vents on each side glow, as your picture shows. Every plate drawn "
           "on top of another is a real raised piece (your note); only rivets and flush panel lines are painted. The sparks behind the tail are an idea for its trail, not part of this model."),
    ]),
    "pirate": ("Pirate: where the pictures disagree, and my pick for each", [
        ("Q1. How tall are the sails? The sheet drew them smaller than your picture.", [
            ("design", (230, 0, 1240, 620), "A. YOUR PICTURE: nearly as tall as the fins", [("sail", 420, 560, 500, 420), ("fin", 1130, 420, 1010, 250)]),
            ("sheet", (1160, 70, 1660, 330), "B. SHEET, three-quarter: about two thirds of the fins", []),
            ("sheet", (200, 145, 610, 310), "C. SHEET, side view: about half the fins", []),
        ], "My pick: A, your picture. Measured against the tail fins (3.5 studs tall on the starter plane), the sail cloth is about 3 studs in your "
           "picture, 2.3 in the sheet's three-quarter view and 1.8 in its side view. Your front sail looks the biggest partly because it is nearest "
           "the camera: I would build the front one a little shorter than the rear one, as every picture's masts say."),
        ("Q2. The flag and the cross-bars the sails hang from: your picture's or the sheet's?", [
            ("design", (440, 0, 1000, 300), "YOUR PICTURE: big flag, wooden bars, white ties", []),
            ("sheet", (1230, 110, 1470, 240), "SHEET: small flag, gold bars", []),
        ], "My pick: your picture's. The big black flag is the first thing that says pirate, and the sheet's is too small to see in a match."),
        ("Carried over from your Rocket and Bumblebee rulings (say if the Pirate should differ)", [
            ("sheet", (440, 150, 615, 300), "SIDE: one fin ahead of the other", []),
            ("sheet", (520, 600, 690, 740), "TOP: side by side", []),
        ], "A whole shape that replaces the plane and is what gets hit. The two tail fins side by side at the back, one shape, leaning out about 8 "
           "degrees. Main wings flat and level, low on the body."),
        ("For you to know, no answer needed", [
            ("sheet", (270, 590, 470, 740), "TOP: sails set across the body", []),
            ("sheet", (215, 195, 440, 300), "SIDE: drawn turned to face you (not built)", []),
            ("design", (1120, 30, 1600, 400), "THE COINS: a trail idea", []),
        ], "The sails are set across the body and belly forward, as your picture and the top view draw them; the side view turns them to face "
           "you, which cannot be true at the same time, so it is not built. Sails and flag are solid cloth with real thickness. The gold edging "
           "is real raised strips (your note); planks and rivets are painted. The coins are an idea for its trail, not part of this model."),
    ]),
}


def crop_pic(skin, c):
    src, box, label, arrows = c
    im = Image.open(os.path.join(HERE, "model-sheets", "legendary", skin, "design.png" if src == "design" else skin + "-sheet.png")).convert("RGB").crop(box)
    z = PIC_H / im.height; im = im.resize((int(im.width * z), PIC_H), Image.LANCZOS); d = ImageDraw.Draw(im)
    for text, x0, y0, x1, y1 in arrows:
        a, b = ((x0 - box[0]) * z, (y0 - box[1]) * z), ((x1 - box[0]) * z, (y1 - box[1]) * z)
        ang = math.atan2(b[1] - a[1], b[0] - a[0])
        d.line([a, b], fill=(255, 255, 255), width=9); d.line([a, b], fill=INK, width=4)
        head = [b, (b[0] - 22 * math.cos(ang - 0.4), b[1] - 22 * math.sin(ang - 0.4)), (b[0] - 22 * math.cos(ang + 0.4), b[1] - 22 * math.sin(ang + 0.4))]
        d.polygon(head, fill=INK, outline=(255, 255, 255))
        d.text((a[0], a[1] + (6 if a[1] > b[1] else -6)), text, font=F(24, True), fill=(255, 255, 255), stroke_width=3, stroke_fill=INK, anchor="mt" if a[1] > b[1] else "mb")
    d.text((10, 6), label, font=F(24, True), fill=(255, 255, 255), stroke_width=3, stroke_fill=INK)
    return im


def page(skin):
    title, sections = PAGES[skin]
    page = Image.new("RGB", (W, 6000), PAPER); d = ImageDraw.Draw(page); y = PAD
    d.text((PAD, y), title, font=F(38, True), fill=INK); y += 62
    for head, crops, text in sections:
        for ln in textwrap.wrap(head, 105): d.text((PAD, y), ln, font=F(30, True), fill=INK); y += 40
        y += 6; x = PAD
        for c in crops:
            im = crop_pic(skin, c)
            if x + im.width > W - PAD: x = PAD; y += PIC_H + 12
            page.paste(im, (x, y)); x += im.width + 14
        y += PIC_H + 14
        for ln in textwrap.wrap(text, 130): d.text((PAD, y), ln, font=F(27), fill=INK); y += 36
        y += 12; d.line([(PAD, y), (W - PAD, y)], fill=RULE, width=2); y += 20
    out = os.path.join(HERE, skin, "measure", skin + "-questions.jpg")
    os.makedirs(os.path.dirname(out), exist_ok=True); page.crop((0, 0, W, y)).save(out, quality=90); print(out, (W, y))


if __name__ == "__main__":
    page(sys.argv[1])
