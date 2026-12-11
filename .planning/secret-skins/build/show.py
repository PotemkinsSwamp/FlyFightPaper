"""The sheet for judging a round's colours: the real 2008 sword beside the model from the same angle, then the game's views.

    python show.py ROUND [OUT.jpg]      (ROUND/noglow holds the same build made with --noglow)
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops

rd = sys.argv[1]; out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(rd, "sheet.jpg")
SKY, PAPER, INK = (117, 193, 253), (246, 242, 232), (28, 30, 36)
F = lambda n, b=True: ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf" % ("b" if b else ""), n)
real = Image.open(".planning/secret-skins/refs/ref-4-sword.jpg").convert("RGB")


def view(name, folder=rd):
    """A render on the sky, with a soft warm halo round the glow pieces (when the round has them)."""
    m = Image.open(os.path.join(folder, "view-%s.png" % name)).convert("RGBA"); base = Image.new("RGBA", m.size, SKY + (255,)); base.alpha_composite(m)
    base = base.convert("RGB"); g = os.path.join(folder, "glow-%s.png" % name)
    if os.path.exists(g):
        a = Image.open(g).convert("RGBA").getchannel("A")
        for radius, tint, gain in ((6, (255, 242, 205), 1.0), (22, (255, 210, 125), 1.0), (60, (255, 185, 95), 0.6)):
            halo = a.filter(ImageFilter.GaussianBlur(radius)).point(lambda v: min(255, int(v * gain * 1.6)))
            base = ImageChops.screen(base, Image.merge("RGB", [halo.point(lambda v, c=c: v * c // 255) for c in tint]))
    return base


def fit(im, h): return im.resize((round(im.width * h / im.height), h), Image.LANCZOS)


ng = os.path.join(rd, "noglow")
rows = [[("The real 2008 sword", fit(real, 1000)), ("The model, same angle", fit(view("from_tip"), 1000)), ("Same, without the glow", fit(view("from_tip", ng), 1000))],
        [("From the chase camera", fit(view("chase"), 760)), ("Chase camera, without the glow", fit(view("chase", ng), 760))],
        [("The concept picture's camera", fit(view("three_quarter"), 760)), ("From underneath (lit from below to show the paint)", fit(view("under"), 760))]]
M, T = 30, 56
W = M + max(sum(im.width + M for _, im in r) for r in rows); H = M + sum(T + max(im.height for _, im in r) + M for r in rows)
page = Image.new("RGB", (W, H), PAPER); dr = ImageDraw.Draw(page); y = M
for r in rows:
    x = M
    for t, im in r: dr.text((x, y), t, font=F(36), fill=INK); page.paste(im, (x, y + T)); x += im.width + M
    y += T + max(im.height for _, im in r) + M
page.save(out, quality=90); print(out, page.size)
