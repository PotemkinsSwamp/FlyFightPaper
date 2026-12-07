"""Bumblebee: the numbered piece map as one page, drawn from piece-map.json (a working page: Alan found it hard to read,
so questions go to him as plain pictures with arrows).
    python .planning/skins/bumblebee/measure/for_alan.py     writes bumblebee-map.jpg
"""
import json
import os
import textwrap

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
M = json.load(open(os.path.join(HERE, "piece-map.json"), encoding="utf-8"))
SHEET = Image.open(os.path.join(ROOT, M["sheet"])).convert("RGB")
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
        "5 Forewing x2: %s long, %s wide, its tip %s higher than its root" % (st(215), st(80), st(58)),
        "6 Hind wing x2: %s long, %s wide (my numbers, from a real bee: no picture draws it at its size)" % (st(150), st(50)),
        "7 Antenna x2: stands %s tall, wire %s thick, curl %s across (Alan: half the sheet's height, bent back then forward)" % (st(42), "%.2f" % (7.5 * STUDS), st(26)),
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


if __name__ == "__main__":
    the_map()
