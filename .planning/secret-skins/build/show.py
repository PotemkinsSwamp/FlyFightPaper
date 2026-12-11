"""The sheet for judging a round: the picture beside the model through the same camera, then the chase and underside views.

    python show.py ROUND [OUT.jpg]
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops

rd = sys.argv[1]; out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(rd, "sheet.jpg")
SKY, PAPER, INK = (117, 193, 253), (246, 242, 232), (28, 30, 36)
F = lambda n, b=True: ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf" % ("b" if b else ""), n)
sheet = Image.open(".planning/secret-skins/idea-4-noob-blade.png").convert("RGB")


def view(name):
    """A render on the picture's sky, with a soft warm halo round the glow pieces."""
    m = Image.open(os.path.join(rd, "view-%s.png" % name)).convert("RGBA"); base = Image.new("RGBA", m.size, SKY + (255,)); base.alpha_composite(m)
    base = base.convert("RGB"); g = os.path.join(rd, "glow-%s.png" % name)
    if os.path.exists(g):
        a = Image.open(g).convert("RGBA").getchannel("A")
        for radius, tint, gain in ((5, (255, 244, 214), 1.0), (16, (255, 214, 150), 0.75), (40, (255, 190, 120), 0.4)):
            halo = a.filter(ImageFilter.GaussianBlur(radius)).point(lambda v: min(255, int(v * gain * 1.6)))
            base = ImageChops.screen(base, Image.merge("RGB", [halo.point(lambda v, c=c: v * c // 255) for c in tint]))
    return base


def fit(im, w): return im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)


big_box = (0, 30, 1672, 880); W = 1500
a, b = fit(sheet.crop(big_box), W), fit(view("three_quarter").crop(big_box), W)
rear_box = (1000, 500, 1650, 800)
c, d = fit(sheet.crop(rear_box), 740), fit(view("rear").crop(rear_box), 740)
e, f = fit(view("chase"), 1500), fit(view("under"), 1500)
M, T = 30, 56
rows = [[("The picture", a), ("The model, same camera", b)], [("The picture's small rear view", c), ("The model from there", d)], [("From the chase camera", e), ("From underneath", f)]]
H = M + sum(T + max(im.height for _, im in r) + M for r in rows)
page = Image.new("RGB", (M + 2 * (W + M), H), PAPER); dr = ImageDraw.Draw(page); y = M
for r in rows:
    x = M
    for t, im in r:
        dr.text((x, y), t, font=F(36), fill=INK); page.paste(im, (x, y + T)); x += max(im.width, W if r is not rows[1] else 740) + M
    y += T + max(im.height for _, im in r) + M
page.save(out, quality=90); print(out, page.size)
