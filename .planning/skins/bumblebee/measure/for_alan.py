"""Bumblebee: the two pictures Alan rules on, drawn from piece-map.json.
    python .planning/skins/bumblebee/measure/for_alan.py     writes bumblebee-map.jpg and bumblebee-questions.jpg
"""
import json
import os
import textwrap

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
M = json.load(open(os.path.join(HERE, "piece-map.json"), encoding="utf-8"))
SHEET = Image.open(os.path.join(ROOT, M["sheet"])).convert("RGB")
DESIGN = Image.open(os.path.join(os.path.dirname(os.path.join(ROOT, M["sheet"])), "design.png")).convert("RGB")
for _box in ((280, 866, 342, 896), (1284, 866, 1400, 896)):       # the sheet's own big TOP and BOTTOM words
    SHEET.paste(SHEET.getpixel((5, 5)), _box)
STUDS = 16.8 / 538                      # one top-view pixel if the skin is as long as the Rocket (16.8 studs on the starter plane)
PAPER, INK, ORANGE = (244, 240, 230), (32, 30, 36), (225, 110, 0)


def F(n, bold=False):
    return ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf", n)


def st(px):
    return "%.1f" % (px * STUDS)


def view(v, Z=2):
    x0, y0, x1, y1 = M["crops"][v]
    im = SHEET.crop((x0, y0, x1, y1)).resize(((x1 - x0) * Z, (y1 - y0) * Z), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    for i, e in enumerate(M["exceptions"]):
        if e["view"] == v:
            b = [(e["box"][0] - x0) * Z, (e["box"][1] - y0) * Z, (e["box"][2] - x0) * Z, (e["box"][3] - y0) * Z]
            d.rectangle(b, outline=ORANGE, width=4)
            d.text((b[0] + 5, b[1] - 30 if b[1] > 34 else b[1] + 4), "X%d" % (i + 1), font=F(24, True), fill=(255, 255, 255),
                   stroke_width=3, stroke_fill=ORANGE)
    for p in M["pieces"]:
        for m in p["marks"].get(v, []):
            X, Y = (m[0] - x0) * Z, (m[1] - y0) * Z
            far = len(m) > 2
            r = 15
            d.ellipse([X - r, Y - r, X + r, Y + r], fill=(255, 226, 236) if far else (255, 255, 255), outline=(200, 0, 120) if far else INK, width=3)
            d.text((X, Y - 1), str(p["id"]) + ("'" if far else ""), font=F(15 if r == 11 else 20, True), fill=INK, anchor="mm")
    d.text((12, 8), {"three_quarter": "THREE-QUARTER"}.get(v, v.upper()) + " VIEW", font=F(26, True), fill=(255, 255, 255),
           stroke_width=3, stroke_fill=INK)
    return im


def text_block(d, x, y, lines, width_chars, size=25, gap=8):
    """Wrapped lines; a line starting with '#' is bold. Returns the y after the block."""
    for ln in lines:
        bold = ln.startswith("#")
        ln = ln.lstrip("#")
        for w in textwrap.wrap(ln, width_chars) or [""]:
            d.text((x, y), w, font=F(size, bold), fill=INK)
            y += size + gap
        y += gap
    return y


def the_map():
    top, side, front, tq, bottom = (view(v) for v in ("top", "side", "front", "three_quarter", "bottom"))
    G = 14
    W = top.width + G + max(side.width, tq.width)
    colx = top.width + G
    studs = [
        "#Sizes if it is as long as the Rocket (16.8 studs on the starter plane)",
        "Whole skin: 16.8 long, %s wingtip to wingtip, %s tall with the fins (%s without)" % (st(425), st(175), st(57)),
        "1 Body x1: %s long, %s wide, %s tall" % (st(476), st(85), st(57)),
        "2 Wing x2: front edge %s, reaches %s out from the body, 0.2 thick at the root, 0.1 at the tip (my estimate: no view shows a wing edge-on)" % (st(283), st(176)),
        "3 Deck rail x2: %s long, %s wide, %s tall" % (st(135), st(9), st(9)),
        "4 Tail fin x2: %s tall, %s long at the foot, %s thick" % (st(100), st(65), st(5)),
        "5 Big bee wing x2: %s long, %s wide, its tip %s higher than its root" % (st(215), st(80), st(58)),
        "6 Small bee wing x2: %s long, %s wide (question 1)" % (st(118), st(35)),
        "7 Antenna x2: stands %s tall, wire %s thick, spiral %s across" % (st(80), "%.2f" % (6 * STUDS), st(22)),
        "8 Stinger x1: %s long, %s across at its foot" % (st(62), st(19)),
        "9-12 Paint, from the sheet: body bands, the nose's slit and the head's dot, wing bands, fin bands, the bee wings' veins",
        "#Built pieces: 14 (body, 2 wings, 2 rails, 2 fins, 4 bee wings, 2 antennae, stinger). Everything else is paint.",
        "#A mark with ' (pink) is the far side's copy of a piece, seen behind the near one. It is not an extra piece.",
        "#The three flat views agree with each other: length within 1%.",
    ]
    exc = ["#Orange boxes: where one view is drawn wrong. These are not built."] + [
        "X%d (%s view): %s" % (i + 1, e["view"].replace("_", "-"), e["why"]) for i, e in enumerate(M["exceptions"])]
    probe = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    h1 = max(top.height, side.height + G + front.height)
    h2 = max(tq.height, bottom.height)
    Wt = (W - 60) // 2
    chars = Wt // 13
    H = 70 + h1 + G + h2 + 30 + max(text_block(probe, 0, 0, studs, chars), text_block(probe, 0, 0, exc, chars)) + 30
    page = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(page)
    d.text((16, 14), "Bumblebee: the model sheet broken into numbered pieces", font=F(36, True), fill=INK)
    y = 70
    page.paste(top, (0, y))
    page.paste(side, (colx, y))
    page.paste(front, (colx, y + side.height + G))
    y += h1 + G
    page.paste(bottom, (0, y))
    page.paste(tq, (colx, y))
    y += h2 + 30
    text_block(d, 20, y, studs, chars)
    text_block(d, 40 + Wt, y, exc, chars)
    out = os.path.join(HERE, "bumblebee-map.jpg")
    page.save(out, quality=90)
    print(out, page.size)


def crop(img, box, Z, label):
    im = img.crop(box).resize((round((box[2] - box[0]) * Z), round((box[3] - box[1]) * Z)), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    d.text((10, 6), label, font=F(24, True), fill=(255, 255, 255), stroke_width=3, stroke_fill=INK)
    return im


def arrow(im, tip, text, tail):
    """A labelled arrow on a tile: from the words at `tail` to the spot `tip` (tile pixels)."""
    import math
    d = ImageDraw.Draw(im)
    d.line([tail, tip], fill=(255, 255, 255), width=7)
    d.line([tail, tip], fill=INK, width=3)
    a = math.atan2(tip[1] - tail[1], tip[0] - tail[0])
    head = [tip] + [(tip[0] - 20 * math.cos(a + s), tip[1] - 20 * math.sin(a + s)) for s in (0.45, -0.45)]
    d.polygon(head, fill=INK, outline=(255, 255, 255))
    d.text((tail[0], tail[1] - 4), text, font=F(22, True), fill=(255, 255, 255), stroke_width=3, stroke_fill=INK, anchor="mb")
    return im


def questions():
    top = arrow(crop(SHEET, (215, 545, 445, 650), 2.6, "TOP"), (225, 232), "small wing", (330, 150))
    side = crop(SHEET, (215, 175, 455, 292), 2.3, "SIDE")
    arrow(side, (200, 205), "small wing", (120, 120))
    arrow(side, (300, 95), "the far side's big wing", (330, 62))
    arrow(side, (455, 160), "this side's big wing", (430, 235))
    rows = [
        ("Q1. The small bee wing: a short lobe at the big wing's root, or as long as the big one and spread out? (Every view draws two bee wings a side: a big one and a small one.)",
         [top, side, crop(SHEET, (1255, 100, 1572, 302), 1.5, "THREE-QUARTER: short, at the root"),
          crop(DESIGN, (240, 150, 780, 490), 0.95, "YOUR PICTURE: short, at the root"),
          crop(SHEET, (705, 190, 968, 282), 2.3, "FRONT: long, spread out (the odd one)")],
         "My pick: the short lobe. Four pictures agree on it, yours among them: a little over half as long as the big wing, tucked against its inner edge. Only the front view draws it long and spread out to the side."),
        ("Q2. The stinger's colour: dark brown or red-brown?",
         [crop(DESIGN, (640, 150, 830, 290), 2.4, "YOUR PICTURE: dark brown"), crop(SHEET, (1500, 100, 1625, 192), 3.4, "SHEET: red-brown"),
          crop(SHEET, (490, 250, 592, 300), 3.4, "SHEET, side view")],
         "My pick: the sheet's red-brown. It is the newer picture, it matches the antennae, and it stands out from the dark bands."),
        ("Carried over from your Rocket rulings, because this sheet is drawn with the same habits (say if the Bumblebee should differ)",
         [crop(SHEET, (405, 142, 592, 276), 2.3, "SIDE: one fin ahead of the other"), crop(SHEET, (425, 612, 592, 716), 2.6, "TOP: side by side"),
          crop(SHEET, (232, 636, 420, 692), 2.6, "TOP: two rails, a groove")],
         "A whole shape that replaces the plane and is what gets hit. The two tail fins side by side at the back, one shape, leaning out about 8 degrees (the front view draws 11, the top view about 6). Main wings flat and level, low on the body. Two deck rails with a groove between them."),
        ("For you to know, no answer needed",
         [crop(DESIGN, (240, 150, 780, 490), 0.95, "YOUR PICTURE: see-through bee wings"), crop(DESIGN, (812, 30, 1082, 140), 2.4, "THE LITTLE BEES: a trail idea")],
         "The bee wings are built see-through, as your picture and the sheet draw them: the stripes show faintly through. Each is its own piece, because Roblox only draws a piece see-through when it is separate from the body. The three little bees in your picture are an idea for its trail, not part of this model."),
    ]
    W = 2000
    probe = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    chars = (W - 60) // 14
    blocks = []
    H = 80
    for title, tiles, rec in rows:
        scale = min(1.0, (W - 40 - 14 * (len(tiles) - 1)) / sum(im.width for im in tiles)) if tiles else 1
        if scale < 1:
            tiles = [im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS) for im in tiles]
        th = max((im.height for im in tiles), default=-12)
        blocks.append((title, tiles, rec, th))
        H += text_block(probe, 0, 0, ["#" + title], chars, 30) + th + 12 + text_block(probe, 0, 0, [rec], chars, 26) + 34
    page = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(page)
    d.text((20, 16), "Bumblebee: where the sheet's views disagree, and my pick for each", font=F(36, True), fill=INK)
    y = 80
    for title, tiles, rec, th in blocks:
        y = text_block(d, 20, y, ["#" + title], chars, 30)
        x = 20
        for im in tiles:
            page.paste(im, (x, y))
            x += im.width + 14
        y += th + 12
        y = text_block(d, 20, y, [rec], chars, 26) + 14
        d.line([(20, y - 8), (W - 20, y - 8)], fill=(200, 192, 176), width=2)
        y += 12
    out = os.path.join(HERE, "bumblebee-questions.jpg")
    page.save(out, quality=90)
    print(out, page.size)


if __name__ == "__main__":
    the_map()
    questions()
