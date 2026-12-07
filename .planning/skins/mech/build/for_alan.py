"""Mech: one page for Alan from a finished round: his approved picture beside the model at about the same angle, then the
model from the game's camera angles.
    python .planning/skins/mech/build/for_alan.py ROUND      (after round.sh and the Hot Rod's player_view.py; writes ROUND/mech-for-alan.jpg)
"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); rd = sys.argv[1]
F = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 30); INK, PAPER, SKY = (32, 30, 36), (244, 240, 230), (141, 190, 232)


def on_sky(im):
    """The render's magenta background swapped for his picture's sky blue, cropped to the model with a little room."""
    a = np.asarray(im.convert("RGB")).astype(float); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    k = np.clip((np.minimum(r, b) - g - 60) / 120, 0, 1) * (abs(r - b) < 70)
    ys, xs = np.nonzero(k < 0.5); m = 30
    out = Image.fromarray((a * (1 - k[..., None]) + np.array(SKY) * k[..., None]).astype(np.uint8))
    return out.crop((max(xs.min() - m, 0), max(ys.min() - m, 0), min(xs.max() + m, im.width), min(ys.max() + m, im.height)))


H = 700
his = Image.open(os.path.join(HERE, "..", "..", "model-sheets", "legendary", "mech", "design.png")).convert("RGB").crop((60, 20, 1500, 930))
model = on_sky(Image.open(os.path.join(rd, "render-three_quarter.png")))
pair = [im.resize((int(im.width * H / im.height), H), Image.LANCZOS) for im in (his, model)]
views = Image.open(os.path.join(rd, "player-views.jpg")); W = max(pair[0].width + pair[1].width + 30, views.width + 20)
page = Image.new("RGB", (W, H + 60 + views.height + 20), PAPER); d = ImageDraw.Draw(page)
d.text((10, 8), "Your picture", font=F, fill=INK)
d.text((pair[0].width + 20, 8), "The model, about the same angle ({:,} of 4,000 triangles)".format(len(np.load(os.path.join(rd, "mesh.npz"))["T"])), font=F, fill=INK)
page.paste(pair[0], (10, 50)); page.paste(pair[1], (pair[0].width + 20, 50)); page.paste(views, (10, H + 60))
out = os.path.join(rd, "mech-for-alan.jpg"); page.save(out, quality=90); print(out, page.size)
