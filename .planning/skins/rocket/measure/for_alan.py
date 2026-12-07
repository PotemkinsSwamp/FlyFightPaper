"""Rocket: the two pictures Alan rules on, drawn from piece-map.json.
    python .planning/skins/rocket/measure/for_alan.py     writes rocket-map.jpg and rocket-questions.jpg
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
for _box in ((280, 856, 350, 888), (1288, 856, 1410, 888)):       # the sheet's own big TOP and BOTTOM words
    SHEET.paste(SHEET.getpixel((5, 5)), _box)
TRIPO = os.path.join(ROOT, ".planning", "skins", "tripo-input", "rocket", "tripo-model", "renders")
STUDS = 16.8 / 525                      # one top-view pixel on the starter plane (16.8 studs long)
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
            r = 11 if p["id"] == 6 and v == "top" else 15
            d.ellipse([X - r, Y - r, X + r, Y + r], fill=(255, 255, 255), outline=INK, width=3)
            d.text((X, Y - 1), str(p["id"]), font=F(15 if r == 11 else 20, True), fill=INK, anchor="mm")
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
        "#Sizes on the starter plane (16.8 studs long)",
        "Whole skin: 16.8 long, %s wingtip to wingtip, %s tall with the fins (%s without)" % (st(437), st(189), st(85)),
        "1 Body x1: %s long, %s wide, %s tall" % (st(486), st(88), st(75)),
        "2 Wing x2: front edge %s, reaches %s out from the body, 0.3 thick at the root, 0.1 at the tip (my estimate: no view shows a wing edge-on)" % (st(259), st(172)),
        "3 Fold rail x2: %s long, %s wide, %s tall" % (st(190), st(14), st(10)),
        "4 Tail fin x2: %s tall, %s long at the foot, %s thick" % (st(99), st(82), st(6)),
        "5 Tailplane x2: %s along the body, reaches %s out" % (st(72), st(55)),
        "6 Porthole x8 (four a side): ring %s across, glass %s across, bulging %s" % (st(33), st(22), st(7)),
        "7 Nozzle x1: %s long, %s across" % (st(37), st(50)),
        "8-12 Paint, from the sheet: nose bands, wing bands, fin bands, body stripe and tailplane band, rivets and fold lines",
        "#Built pieces: 18 (body, 2 wings, 2 rails, 2 fins, 2 tailplanes, 8 portholes, nozzle). Everything else is paint.",
        "#The three flat views agree with each other: length within 1%, wingspan within 1%.",
    ]
    exc = ["#Orange boxes: where one view is drawn wrong. These are not built, and not counted as a fault."] + [
        "X%d (%s view): %s" % (i + 1, e["view"].replace("_", "-"), e["why"]) for i, e in enumerate(M["exceptions"])]
    probe = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    h1 = max(top.height, side.height + G + front.height)
    h2 = max(tq.height, bottom.height)
    Wt = (W - 60) // 2
    chars = Wt // 13
    H = 70 + h1 + G + h2 + 30 + max(text_block(probe, 0, 0, studs, chars), text_block(probe, 0, 0, exc, chars)) + 30
    page = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(page)
    d.text((16, 14), "Rocket: the model sheet broken into numbered pieces", font=F(36, True), fill=INK)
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
    out = os.path.join(HERE, "rocket-map.jpg")
    page.save(out, quality=90)
    print(out, page.size)


def crop(img, box, Z, label):
    im = img.crop(box).resize((round((box[2] - box[0]) * Z), round((box[3] - box[1]) * Z)), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    d.text((10, 6), label, font=F(24, True), fill=(255, 255, 255), stroke_width=3, stroke_fill=INK)
    return im


def tripo(name, box, Z, label):
    im = Image.open(os.path.join(TRIPO, name)).convert("RGBA")
    bg = Image.new("RGBA", im.size, PAPER + (255,))
    bg.alpha_composite(im)
    return crop(bg.convert("RGB"), box, Z, label)


def questions():
    rows = [
        ("Q1. A whole shape, or add-ons on your plane?", [],
         "My pick: a whole shape that replaces the plane and is what gets hit, like the other five Legendaries: as big a target as your plane, never shorter or narrower."),
        ("Q2. Tail fins: one ahead of the other, or side by side? (Two fins either way.)",
         [crop(SHEET, (370, 128, 560, 262), 2.4, "SIDE VIEW: one ahead"), crop(SHEET, (425, 600, 560, 722), 2.6, "TOP VIEW: side by side"),
          crop(SHEET, (1420, 50, 1600, 205), 2.1, "THREE-QUARTER: in between"), tripo("clay-front.png", (300, 240, 600, 480), 1.3, "TRIPO: 3 fins (not built)")],
         "My pick: side by side at the back, where the top view puts them, a mirrored pair leaning out about 8 degrees. The side view draws one fin a tenth of the plane's length ahead of the other. The Tripo model's third middle fin and its wide splay are not built."),
        ("Q2b. Tail fins: which shape?",
         [crop(SHEET, (370, 128, 492, 250), 3.0, "SIDE VIEW: blunter fin"), crop(SHEET, (428, 138, 556, 256), 3.0, "SIDE VIEW: swept fin"),
          crop(DESIGN, (540, 30, 860, 340), 1.15, "YOUR PICTURE")],
         "My pick: one shape for both fins, the swept one with the clipped top (the nearer fin in your picture). The sheet and your picture both draw the far fin blunter, which may only be the angle it is seen from."),
        ("Q3. Tailplanes (the small back wings): how high on the body?",
         [crop(SHEET, (720, 225, 955, 310), 2.6, "FRONT VIEW: up at the deck"), crop(SHEET, (410, 240, 560, 332), 2.6, "SIDE VIEW: hanging low"),
          crop(SHEET, (1440, 150, 1600, 260), 2.6, "THREE-QUARTER: low, level")],
         "My pick: flat and level, at the main wings' height. The front view is drawn from a little above, which lifts everything at the back; the three-quarter view puts the tailplane's tip at about wing level."),
        ("Q4. Main wings: flat and level, or hanging down?",
         [crop(SHEET, (20, 225, 565, 332), 1.5, "SIDE VIEW: the near wing hangs under the body"), crop(SHEET, (612, 262, 1060, 318), 1.5, "FRONT VIEW: flat and level"),
          crop(SHEET, (1280, 215, 1662, 330), 1.3, "THREE-QUARTER: flat and level")],
         "My pick: flat and level, joining the body at its bottom edge, as the front and three-quarter views show."),
        ("Q5. Portholes: real pieces or painted on?",
         [crop(SHEET, (215, 250, 405, 305), 3.6, "SIDE VIEW"), crop(SHEET, (225, 598, 395, 626), 4.0, "TOP VIEW: they bulge past the body")],
         "My pick: real. Eight silver rings with shallow blue glass domes. They use about 600 of the skin's budget of 4,000 triangles (the small flat faces a 3D model is made of)."),
        ("Q6. The deck: two rails with a groove, or three raised blocks?",
         [crop(SHEET, (230, 625, 445, 697), 2.6, "TOP VIEW: two rails, a groove"), crop(SHEET, (1285, 165, 1460, 268), 2.6, "THREE-QUARTER: two rails"),
          crop(SHEET, (790, 205, 885, 262), 4.0, "FRONT VIEW: a third block"), crop(SHEET, (230, 226, 430, 258), 2.6, "SIDE VIEW: two bars stacked")],
         "My pick: two rails with a groove between them, side by side at one height, as the top and three-quarter views show."),
        ("What I take from the Tripo model, and what I leave (your ruling: a 3D silhouette for structure)",
         [tripo("clay-threequarter.png", (120, 150, 820, 720), 0.85, "TRIPO, plain clay"), tripo("clay-chase.png", (180, 330, 720, 760), 0.95, "TRIPO from the chase camera"),
          crop(SHEET, (1095, 50, 1662, 436), 1.05, "YOUR SHEET")],
         "Taken: the body as a flat-sided box with the wings on its bottom edge, the portholes bulging from the upright walls, how tall the rails stand, the nozzle as wide as the body's end. Left out: the third middle fin, the round cone nose (yours is folded paper with flat faces), the rails and bumps on the underside, the dark crumpled paint."),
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
        H += 50 + th + 12 + text_block(probe, 0, 0, [rec], chars, 26) + 34
    page = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(page)
    d.text((20, 16), "Rocket: where the sheet's views disagree, and my pick for each", font=F(36, True), fill=INK)
    y = 80
    for title, tiles, rec, th in blocks:
        d.text((20, y), title, font=F(30, True), fill=INK)
        y += 50
        x = 20
        for im in tiles:
            page.paste(im, (x, y))
            x += im.width + 14
        y += th + 12
        y = text_block(d, 20, y, [rec], chars, 26) + 14
        d.line([(20, y - 8), (W - 20, y - 8)], fill=(200, 192, 176), width=2)
        y += 12
    out = os.path.join(HERE, "rocket-questions.jpg")
    page.save(out, quality=90)
    print(out, page.size)


if __name__ == "__main__":
    the_map()
    questions()
