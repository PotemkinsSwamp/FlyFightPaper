"""Pirate: the page Alan sees from a finished round. His picture beside the model at its angle; the sheet's picture (the
smaller sails he chose come from it) beside the model's deck; the wing tip and the nose close, beside the same crops of
his picture; the bottom beside the sheet's bottom view; the model from behind and above, as the game shows it.
    D:/Blender/blender.exe -b ROUND/model.blend --python .planning/skins/pirate/build/for_alan.py -- ROUND_ABS     (renders alan-*.png)
    python .planning/skins/pirate/build/for_alan.py ROUND          (plain Python: writes ROUND/pirate-for-alan.jpg)
"""
import os, sys

# Cameras fitted to the two pictures by fit_camera.py (perspective; landmarks: nose tip, wing tips, fins' top back corners,
# the gold band, a wing root, the masts' balls), so a crop of the picture and the model's render of the same box line up as
# well as one rigid camera can: the body's landmarks are 13 to 51 px off in his picture and 2 to 28 in the sheet's; the far wing's
# tip is 321 and 134 off (both pictures draw the far wing bigger than a solid model can show; the wing tips count for less in the fit).
CAMS = {
    "his": {'size': (1608, 940), 'at': [-1.3388, -1.0924, 0.8761], 'right': [0.5227, -0.8276, 0.2048], 'up': [0.1669, 0.3349, 0.9274], 'back': [-0.836, -0.4505, 0.3132], 'f': 3649.9, 'centre': [804.0, 470.0]},
    "sheet": {'size': (1672, 941), 'at': [-48.5425, -31.0106, 17.1389], 'right': [0.5672, -0.8058, 0.1704], 'up': [0.1388, 0.2974, 0.9446], 'back': [-0.8118, -0.5121, 0.2805], 'f': 44360.4, 'centre': [1385.0, 258.0]},
}
BOXES = {"his": ("his", (40, 0, 1420, 930)), "his_tip": ("his", (880, 430, 1420, 790)), "his_nose": ("his", (40, 560, 640, 930)),
         "sheet": ("sheet", (1102, 76, 1668, 440)), "sheet_deck": ("sheet", (1210, 96, 1530, 330))}       # name: (camera, the picture's box)
SHOTS = {       # free cameras: where it is (model lengths; nose 0, tail 1, y across, z up), what it looks at, lens, picture size
    "behind": ((1.95, -0.25, 0.85), (0.45, 0.0, 0.08), 60, (1500, 1000)),
    "under": ((-0.35, -0.75, -1.05), (0.5, 0.0, 0.0), 50, (1500, 1000)),
    "bottom": ((0.5, 0.0, -6.0), None, 190, (1500, 1200)),          # straight up from below, nose to the left, like the sheet's bottom view
}
try:
    import bpy
except ImportError:
    bpy = None

if bpy:
    from mathutils import Matrix, Vector
    out = os.path.abspath(sys.argv[sys.argv.index("--") + 1]); sc = bpy.context.scene; cam = sc.camera
    only = sys.argv[sys.argv.index("--") + 2:]
    sc.render.resolution_percentage = 100
    cam.data.type = "PERSP"; cam.data.sensor_fit = "AUTO"; cam.data.sensor_width = 36
    for name, (c, (x0, y0, x1, y1)) in BOXES.items():
        if only and name not in only: continue
        k = CAMS[c]; (W, H), (cx, cy) = k["size"], k["centre"]; hx, hy = max(cx, W - cx), max(cy, H - cy)       # a canvas with the looked-at pixel in its middle
        m = Matrix((k["right"], k["up"], k["back"])).transposed().to_4x4(); m.translation = Vector(k["at"]); cam.matrix_world = m
        far = Vector(k["at"]).length; cam.data.lens = 36 * k["f"] / (2 * max(hx, hy)); cam.data.clip_start = max(0.05, far - 4); cam.data.clip_end = far + 6
        z = 1500 / (x1 - x0); sc.render.resolution_x, sc.render.resolution_y = round(2 * hx * z), round(2 * hy * z)
        sc.render.use_border = sc.render.use_crop_to_border = True                                              # only the picture's box is rendered
        sc.render.border_min_x, sc.render.border_max_x = (x0 - cx + hx) / (2 * hx), (x1 - cx + hx) / (2 * hx)
        sc.render.border_min_y, sc.render.border_max_y = 1 - (y1 - cy + hy) / (2 * hy), 1 - (y0 - cy + hy) / (2 * hy)
        sc.render.filepath = "%s/alan-%s.png" % (out, name); bpy.ops.render.render(write_still=True)
    sc.render.use_border = sc.render.use_crop_to_border = False; cam.data.clip_start = 0.05; cam.data.clip_end = 50
    cam.data.type = "PERSP"
    for name, (at, to, lens, res) in SHOTS.items():
        if only and name not in only: continue
        cam.data.lens = lens; cam.location = at; cam.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler() if to else (3.141592653589793, 0, 0)
        sc.render.resolution_x, sc.render.resolution_y = res; sc.render.filepath = "%s/alan-%s.png" % (out, name); bpy.ops.render.render(write_still=True)
    sys.exit(0)

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); rd = sys.argv[1]
F = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 34); INK, PAPER, SKY = (32, 30, 36), (244, 240, 230), (141, 190, 232)
REF = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "pirate")
SHEET = Image.open(os.path.join(REF, "pirate-sheet.png")).convert("RGB"); HIS = Image.open(os.path.join(REF, "design.png")).convert("RGB")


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


if __name__ == "__main__":
    shot = lambda name: Image.open(os.path.join(rd, "alan-%s.png" % name))
    tris = len(np.load(os.path.join(rd, "mesh.npz"))["T"])
    ref = lambda name: {"his": HIS, "sheet": SHEET}[BOXES[name][0]].crop(BOXES[name][1])
    both = lambda title, name, title_b, h: pair(title, ref(name) if BOXES[name][0] == "his" else on_sky(ref(name), crop=False), title_b, on_sky(shot(name), crop=False), h)
    rows = [both("Your picture", "his", "The model, same view ({:,} of 4,000 triangles)".format(tris), 720),
            both("The sheet's picture: its smaller sails", "sheet", "The model, same view", 640),
            both("The sheet's picture, close: masts, sails, flag", "sheet_deck", "The model, close", 640),
            both("Your picture: the wing tip", "his_tip", "The model's wing tip", 600),
            both("Your picture: the nose", "his_nose", "The model's nose", 600),
            pair("The model from behind and above (the game's view)", on_sky(shot("behind")), "The model from below, at an angle", on_sky(shot("under")), 600),
            pair("The sheet's picture of the bottom", on_sky(SHEET.crop((938, 466, 1534, 870))), "The model's bottom", on_sky(shot("bottom")), 600)]
    W = max(r.width for r in rows); page = Image.new("RGB", (W, sum(r.height + 14 for r in rows)), PAPER); y = 0
    for r in rows: page.paste(r, (0, y)); y += r.height + 14
    out = os.path.join(rd, "pirate-for-alan.jpg"); page.save(out, quality=90); print(out, page.size)
