"""Mech: the page Alan sees from a finished round. The reference is the picture WITH THE BALLS (the sheet's three-quarter
view; his ruling, 2026-12-07), so the model is shown beside that picture at its angle, then close on the vent, the ball
and the stacked plates beside the same crop of it, then the bottom beside the sheet's bottom view.
    D:/Blender/blender.exe -b ROUND/model.blend --python .planning/skins/mech/build/for_alan.py -- ROUND_ABS     (renders alan-*.png)
    python .planning/skins/mech/build/for_alan.py ROUND          (plain Python: writes ROUND/mech-for-alan.jpg)
The game-camera pictures are a page of their own: ROUND/player-views.jpg (the Hot Rod's player_view.py).
"""
import os, sys

SHOTS = {       # name: where the camera is (model lengths; nose 0, tail 1, y across, z up), what it looks at, lens, picture size
    "balls": ((-0.62, -1.42, 1.38), (0.50, 0.0, 0.06), 70, (1500, 1050)),
    "close": ((0.02, -0.72, 0.52), (0.55, -0.10, 0.04), 85, (1500, 1000)),
    "under": ((-0.35, -0.75, -1.05), (0.5, 0.0, 0.0), 50, (1500, 1000)),
    "bottom": ((0.5, 0.0, -6.0), None, 190, (1500, 1200)),          # straight up from below, nose to the left, like the sheet's bottom view
}
try:
    import bpy
except ImportError:
    bpy = None

if bpy:
    from mathutils import Vector
    out = os.path.abspath(sys.argv[sys.argv.index("--") + 1]); sc = bpy.context.scene; cam = sc.camera
    cam.data.type = "PERSP"; cam.data.clip_end = 50; sc.render.resolution_percentage = 100
    for name, (at, to, lens, res) in SHOTS.items():
        cam.data.lens = lens; cam.location = at; cam.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler() if to else (3.141592653589793, 0, 0)
        sc.render.resolution_x, sc.render.resolution_y = res; sc.render.filepath = "%s/alan-%s.png" % (out, name); bpy.ops.render.render(write_still=True)
    sys.exit(0)

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); rd = sys.argv[1]
F = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 34); INK, PAPER, SKY = (32, 30, 36), (244, 240, 230), (141, 190, 232)
SHEET = Image.open(os.path.join(HERE, "..", "..", "model-sheets", "legendary", "mech", "mech-sheet.png")).convert("RGB")


def on_sky(im, crop=True):
    """The magenta background swapped for a sky blue, cropped to the model with a little room."""
    a = np.asarray(im.convert("RGB")).astype(float); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    k = np.clip((np.minimum(r, b) - g - 60) / 120, 0, 1) * (abs(r - b) < 70)
    out = Image.fromarray((a * (1 - k[..., None]) + np.array(SKY) * k[..., None]).astype(np.uint8))
    if not crop: return out
    ys, xs = np.nonzero(k < 0.5); m = 30
    return out.crop((max(xs.min() - m, 0), max(ys.min() - m, 0), min(xs.max() + m, im.width), min(ys.max() + m, im.height)))


def pair(title_a, a, title_b, b, h):
    a, b = (im.resize((int(im.width * h / im.height), h), Image.LANCZOS) for im in (a, b))
    row = Image.new("RGB", (a.width + b.width + 30, h + 56), PAPER); d = ImageDraw.Draw(row)
    d.text((10, 6), title_a, font=F, fill=INK); d.text((a.width + 20, 6), title_b, font=F, fill=INK)
    row.paste(a, (10, 52)); row.paste(b, (a.width + 20, 52)); return row


shot = lambda name: Image.open(os.path.join(rd, "alan-%s.png" % name))
tris = len(np.load(os.path.join(rd, "mesh.npz"))["T"])
rows = [pair("The picture with the balls", on_sky(SHEET.crop((1092, 30, 1670, 428))), "The model, same angle ({:,} of 4,000 triangles)".format(tris), on_sky(shot("balls")), 760),
        pair("Close: vent, ball, stacked plates", on_sky(SHEET.crop((1290, 150, 1640, 400)), crop=False), "The model, close", on_sky(shot("close"), crop=False), 700),
        pair("The sheet's picture of the bottom", on_sky(SHEET.crop((1008, 432, 1566, 880))), "The model's bottom", on_sky(shot("bottom")), 640),
        pair("The model from below, at an angle", on_sky(shot("under")), "", Image.new("RGB", (10, 10), PAPER), 640)]
W = max(r.width for r in rows); page = Image.new("RGB", (W, sum(r.height + 14 for r in rows)), PAPER); y = 0
for r in rows: page.paste(r, (0, y)); y += r.height + 14
out = os.path.join(rd, "mech-for-alan.jpg"); page.save(out, quality=90); print(out, page.size)
