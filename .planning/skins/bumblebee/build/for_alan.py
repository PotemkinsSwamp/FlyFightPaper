"""Bumblebee: one page for Alan from a finished round: his approved picture beside the model at the same angle, then the model
from the game's camera angles.
    python .planning/skins/bumblebee/build/for_alan.py ROUND      (after round.sh and the Hot Rod's player_view.py; writes ROUND/bumblebee-for-alan.jpg)
"""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); rd = sys.argv[1]
SHEETS = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "bumblebee")
F = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 30); INK, PAPER, SKY = (32, 30, 36), (244, 240, 230), (160, 196, 232)
crop = json.load(open(os.path.join(HERE, "..", "measure", "piece-map.json"), encoding="utf-8"))["crops"]["three_quarter"]


def on_sky(im):
    """The sheet's magenta background swapped for the game pictures' sky blue (edge pixels blended by how magenta they are)."""
    a = np.asarray(im.convert("RGB")).astype(float); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    k = np.clip((np.minimum(r, b) - g - 60) / 120, 0, 1)[..., None] * (abs(r - b) < 70)[..., None]
    return Image.fromarray((a * (1 - k) + np.array(SKY) * k).astype(np.uint8))


H = 640
sheet = on_sky(Image.open(os.path.join(SHEETS, "bumblebee-sheet.png")).crop(crop)); model = on_sky(Image.open(os.path.join(rd, "view-three_quarter.png")))
pair = [im.resize((int(im.width * H / im.height), H), Image.LANCZOS) for im in (sheet, model)]
views = Image.open(os.path.join(rd, "player-views.jpg")); W = max(pair[0].width + pair[1].width + 30, views.width + 20)
page = Image.new("RGB", (W, H + 60 + views.height + 20), PAPER); d = ImageDraw.Draw(page)
d.text((10, 8), "The sheet's picture", font=F, fill=INK); d.text((pair[0].width + 20, 8), "The model built from it, same angle ({:,} triangles)".format(len(np.load(os.path.join(rd, "mesh.npz"))["T"])), font=F, fill=INK)
page.paste(pair[0], (10, 50)); page.paste(pair[1], (pair[0].width + 20, 50)); page.paste(views, (10, H + 60))
out = os.path.join(rd, "bumblebee-for-alan.jpg"); page.save(out, quality=90); print(out, page.size)
