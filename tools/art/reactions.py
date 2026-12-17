"""The reactions' pictures (docs/plan/PLAYER-INTERACTION-PLAN.md piece 5): Codex's six crayon sheets torn by hand, then each
one folded into a paper airplane, step by step, as a real dart is folded.

    python tools/art/reactions.py            # assets/ui/reactions/ready/: sheets.png, folds-1.png, folds-2.png, look.jpg

sheets.png   six open sheets, 3 x 2 cells of 341 (the order of KINDS)
folds-N.png  three reactions each, 5 x 5 cells of 204: reaction k's eight steps are cells 8k..8k+7, nose up
The fold is worked out, not drawn: the sheet is cut along its creases, each piece turns about its crease, and the picture
is the pieces seen straight on (so the crayon keeps its own colours), nearest on top, shaded by how they lean.
"""
from pathlib import Path
import math, zlib
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/ui/reactions/source/six.png"
OUT = ROOT / "assets/ui/reactions/ready"
KINDS = ["angry", "laughing", "crying", "shocked", "smug", "respect"]
BIG, CELL, STEPS, TEX = 341, 204, 8, 480
PAPER = (240, 230, 222)


def cut():
    """The six sheets out of Codex's see-through picture, in reading order."""
    im = Image.open(SOURCE).convert("RGBA")
    labels, n = ndimage.label(np.asarray(im)[..., 3] > 128)
    boxes = [s for s in ndimage.find_objects(labels) if (s[0].stop - s[0].start) > 200]
    assert len(boxes) == 6, len(boxes)
    boxes.sort(key=lambda s: (s[0].start > im.height / 3, s[1].start))
    return [im.crop((s[1].start, s[0].start, s[1].stop, s[0].stop)).resize((TEX, TEX), Image.LANCZOS) for s in boxes]


def tear(im, name):
    """No straight edge, no two alike (.planning/daily-gift/build/roughen.py's way, inwards only: the size stays)."""
    a = np.asarray(im).astype(np.float32)
    yy, xx = np.mgrid[0:TEX, 0:TEX]
    d = np.minimum(np.minimum(xx, yy), np.minimum(TEX - 1 - xx, TEX - 1 - yy)).astype(np.float32)
    rng = np.random.default_rng(zlib.crc32(name.encode()))
    big, mid, fine = (ndimage.gaussian_filter(rng.standard_normal((TEX, TEX)), s) for s in (16, 5, 1.6))
    depth = 8 + big / big.std() * 3.2 + mid / mid.std() * 1.8 + fine / fine.std() * 0.8
    torn = d > np.clip(depth, 1, 20)
    labels, n = ndimage.label(torn)
    torn = ndimage.binary_fill_holes(labels == 1 + int(np.argmax(ndimage.sum(torn, labels, range(1, n + 1)))))
    solid = ndimage.binary_erosion(a[..., 3] > 250, iterations=3)  # (the old soft rim takes the paper beside it)
    _, (iy, ix) = ndimage.distance_transform_edt(~solid, return_indices=True)
    rgb = a[..., :3][iy, ix]
    rim = ndimage.distance_transform_edt(torn)
    rgb = rgb + (255 - rgb) * np.clip(1 - rim / 4, 0, 1)[..., None] * 0.7
    alpha = ndimage.gaussian_filter(torn.astype(np.float32), 0.7) * 255
    return np.dstack([np.clip(rgb, 0, 255), np.clip(alpha, 0, 255)]).astype(np.uint8)


def blank(sheet):
    """The same sheet's back: plain paper (the strip kept empty under every drawing, mirrored over it all)."""
    strip = sheet[int(TEX * 0.91):int(TEX * 0.965), 40:-40, :3]
    rows = np.concatenate([strip, strip[::-1]])
    rows = np.tile(rows, (TEX // len(rows) + 1, 1, 1))[:TEX]
    rows = np.concatenate([rows, rows[:, ::-1]], axis=1)[:, :TEX]
    rows = ndimage.gaussian_filter(rows.astype(np.float32), (2, 2, 0)) * 0.985
    return np.dstack([rows, sheet[:, ::-1, 3]]).astype(np.uint8)


# ---- the dart: x right, y up, the sheet from -.5 to .5; a piece = its polygon on the flat sheet + the creases it turns about
def clip(poly, flat, p, d, side):
    """The part of poly whose place once folded (flat) is on `side` of the line p, d."""
    n = np.array([-d[1], d[0]]) * side
    out = []
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]
        ha, hb = np.dot(flat(a) - p, n), np.dot(flat(b) - p, n)
        if ha >= -1e-9:
            out.append(a)
        if (ha > 1e-9 and hb < -1e-9) or (ha < -1e-9 and hb > 1e-9):
            out.append(a + (b - a) * ha / (ha - hb))
    return out if len(out) >= 3 else None


def placed(point, ops, angles):
    """Where a point of the sheet is, each crease turned by its angle (degrees)."""
    v = np.array([point[0], point[1], 0.0])
    for k, (p, d, sign) in enumerate(ops):
        a = math.radians(angles[k_of[(tuple(p), tuple(d))]] * sign)
        o, axis = np.array([p[0], p[1], 0.0]), np.array([d[0], d[1], 0.0])
        r = v - o
        v = o + r * math.cos(a) + np.cross(axis, r) * math.sin(a) + axis * np.dot(axis, r) * (1 - math.cos(a))
    return v


k_of = {}


def dart():
    unit = lambda x, y: np.array([x, y]) / math.hypot(x, y)
    top, bottom = np.array([0.0, 0.5]), np.array([0.0, -0.5])
    up = np.array([0.0, 1.0])
    pieces = [([np.array(c, float) for c in [(-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5)]], [])]
    # (fold number, a point, the crease's direction, the side that turns, which way round: + lifts it to the viewer)
    s, c = math.sin(math.radians(22.5)), math.cos(math.radians(22.5))
    folds = [(0, top, unit(1, -1), 1, 1), (0, top, unit(-1, -1), -1, -1),
             (1, top, unit(s, -c), 1, 1), (1, top, unit(-s, -c), -1, -1),
             (2, bottom, up, -1, None), (2, bottom, up, 1, None),
             (3, np.array([.085, -.5]), up, -1, None), (3, np.array([-.085, -.5]), up, 1, None)]
    for number, p, d, side, lift in folds:
        k_of[(tuple(p), tuple(d))] = number
        done = []
        for poly, ops in pieces:
            flat = lambda q, ops=ops: placed(q, ops, {0: 180, 1: 180, 2: 0, 3: 0})[:2]
            stays, turns = clip(poly, flat, p, d, -side), clip(poly, flat, p, d, side)
            if stays:
                done.append((stays, ops))
            if turns:
                done.append((turns, ops + [(p, d, lift if lift else (side if number == 2 else -side))]))
        pieces = done
    # (a wing turns about its own crease first, then with its half about the middle one)
    return [(poly, [o for o in ops if k_of[(tuple(o[0]), tuple(o[1]))] < 2]
             + [o for o in ops if k_of[(tuple(o[0]), tuple(o[1]))] == 3]
             + [o for o in ops if k_of[(tuple(o[0]), tuple(o[1]))] == 2]) for poly, ops in pieces]


# Each step: the corners', the slants', the halves' and the wings' angles; then how the plane is turned to the viewer
# (about its own length, then nodding back), and how much nearer it comes as it gets smaller.
VIEW = [
    (80, 0, 0, 0, 0, 0, 1), (176, 0, 0, 0, 0, 0, 1), (178, 85, 0, 0, 0, 0, 1), (178, 176, 0, 0, 0, 0, 1),
    (178, 178, 42, 0, 14, 6, 1.02), (178, 178, 80, 0, 50, 10, 1.05), (178, 178, 80, 48, 24, 16, 1.1), (178, 178, 74, 62, 10, 24, 1.16),
]


def render(front, back, pieces, view, size):
    f1, f2, half, wing, yaw, nod, near = view
    angles = {0: f1, 1: f2, 2: half, 3: wing}
    y, x = math.radians(yaw), math.radians(-nod)
    turn = np.array([[1, 0, 0], [0, math.cos(x), -math.sin(x)], [0, math.sin(x), math.cos(x)]]) @ \
        np.array([[math.cos(y), 0, math.sin(y)], [0, 1, 0], [-math.sin(y), 0, math.cos(y)]])
    n = size * 4
    scale = n * 0.9 * near
    colour, alpha = np.zeros((n, n, 3), np.float32), np.zeros((n, n), np.float32)
    deep = np.full((n, n), -9.0, np.float32)
    gx, gy = np.meshgrid((np.arange(n) + .5 - n / 2) / scale, -(np.arange(n) + .5 - n / 2) / scale)
    light = np.array([-.35, .45, .82]); light /= np.linalg.norm(light)
    every = np.array([turn @ placed(q, ops, angles) for poly, ops in pieces for q in poly])
    middle = (every.min(0) + every.max(0)) / 2
    for poly, ops in pieces:
        layer = sum(1 for o in ops if k_of[(tuple(o[0]), tuple(o[1]))] < 2)
        # the piece's plane: origin + u along the sheet's x + v along its y
        o, ex, ey = (turn @ placed(np.array(q, float), ops, angles) for q in ((0, 0), (1, 0), (0, 1)))
        ex, ey, o = ex - o, ey - o, o - middle
        normal = np.cross(ex, ey)
        facing = normal[2] > 0
        if abs(normal[2]) < 1e-3:
            continue
        m = np.linalg.inv(np.array([[ex[0], ey[0]], [ex[1], ey[1]]]))
        u = m[0, 0] * (gx - o[0]) + m[0, 1] * (gy - o[1])
        v = m[1, 0] * (gx - o[0]) + m[1, 1] * (gy - o[1])
        mask = Image.new("L", (TEX * 2, TEX * 2))
        ImageDraw.Draw(mask).polygon([((q[0] + .5) * TEX * 2, (.5 - q[1]) * TEX * 2) for q in poly], fill=255)
        tx, ty = (u + .5) * TEX - .5, (.5 - v) * TEX - .5
        inside = ndimage.map_coordinates(np.asarray(mask, np.float32) / 255, [ty * 2, tx * 2], order=1, cval=0) > .5
        z = o[2] + u * ex[2] + v * ey[2] + layer * .004
        here = inside & (z > deep)
        sheet = front if facing else back
        a = ndimage.map_coordinates(sheet[..., 3].astype(np.float32), [ty[here], tx[here]], order=1, cval=0) / 255
        rgb = np.stack([ndimage.map_coordinates(sheet[..., c].astype(np.float32), [ty[here], tx[here]], order=1, mode="nearest") for c in range(3)], -1)
        lit = abs(np.dot(normal / np.linalg.norm(normal), light)) if facing else abs(np.dot(-normal / np.linalg.norm(normal), light))
        rgb *= .7 + .3 * min(lit / light[2], 1.1)
        yes = a > .5
        ys, xs = np.nonzero(here)
        colour[ys[yes], xs[yes]], alpha[ys[yes], xs[yes]], deep[ys[yes], xs[yes]] = rgb[yes], 1, z[here][yes]
    # what lies higher throws a soft shadow down and right of it, and every crease and edge shows as a thin line
    shade = np.zeros((n, n), np.float32)
    for reach in (4, 8, 12):
        over = ndimage.shift(deep, (reach, reach * .6), order=0, cval=-9) - deep
        shade += ((over > .0025) & (over < 1) & (alpha > 0)).astype(np.float32)
    colour *= 1 - .1 * ndimage.gaussian_filter(shade, 3)[..., None]
    steep = ndimage.morphological_gradient(np.where(alpha > 0, deep, 0), size=(3, 3)) > .0035
    colour *= 1 - .22 * ndimage.gaussian_filter((steep & (alpha > 0)).astype(np.float32), 1.2)[..., None]
    out = np.dstack([np.clip(colour, 0, 255), alpha * 255])
    out[..., :3] *= out[..., 3:] / 255  # (premultiplied while it shrinks: no dark rim)
    small = out.reshape(size, 4, size, 4, 4).mean((1, 3))
    small[..., :3] = np.where(small[..., 3:] > 0, small[..., :3] * 255 / np.maximum(small[..., 3:], 1e-3), 0)
    return bleed(np.clip(small, 0, 255).astype(np.uint8))


def bleed(a):
    """The colour under the see-through pixels: the nearest paper's just outside the edge (no dark fringe when Roblox
    blends it), plain paper everywhere else (what a checker that ignores see-through sees)."""
    far, (iy, ix) = ndimage.distance_transform_edt(a[..., 3] < 8, return_indices=True)
    a = a.copy()
    a[..., :3] = np.where((far > 5)[..., None], PAPER, a[..., :3][iy, ix])
    return a


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    pieces = dart()
    sheets = np.full((BIG * 2, 1024, 4), (*PAPER, 0), np.uint8)
    folds = [np.full((1024, 1024, 4), (*PAPER, 0), np.uint8) for _ in range(2)]
    look = Image.new("RGB", (9 * 210, 6 * 210), (92, 110, 128))
    for n, (kind, im) in enumerate(zip(KINDS, cut())):
        front = tear(im, kind)
        back = blank(front)
        edge = 5  # (empty round each sheet: a neighbour never shows at its edge)
        rgba = front.astype(np.float32); rgba[..., :3] *= rgba[..., 3:] / 255
        small = np.dstack([np.asarray(Image.fromarray(rgba[..., c]).resize((BIG - edge * 2,) * 2, Image.LANCZOS)) for c in range(4)])
        small[..., :3] = np.where(small[..., 3:] > 1, small[..., :3] * 255 / np.maximum(small[..., 3:], 1), 0)
        open_ = np.zeros((BIG, BIG, 4), np.uint8)
        open_[edge:-edge, edge:-edge] = np.clip(small, 0, 255).astype(np.uint8)
        open_ = bleed(open_)
        x, y = n % 3 * BIG, n // 3 * BIG
        sheets[y:y + BIG, x:x + BIG] = open_
        row = [Image.fromarray(open_).resize((int(CELL * .9 / (1 - 2 * edge / BIG)),) * 2, Image.LANCZOS)]
        for k, view in enumerate(VIEW):
            cell = render(front, back, pieces, view, CELL)
            at = n % 3 * STEPS + k
            x, y = at % 5 * CELL, at // 5 * CELL
            folds[n // 3][y:y + CELL, x:x + CELL] = cell
            row.append(Image.fromarray(cell))
        for k, cell in enumerate(row):
            look.paste(cell, (k * 210, n * 210), cell)
        print(kind)
    Image.fromarray(sheets).save(OUT / "sheets.png")
    for n, sheet in enumerate(folds):
        Image.fromarray(sheet).save(OUT / f"folds-{n + 1}.png")
    look.save(OUT / "look.jpg", quality=90)


if __name__ == "__main__":
    main()
