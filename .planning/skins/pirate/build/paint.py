"""Pirate: the paint, called by tools/art/sheet_model.py for every batch of texels (spec "paint_script", "_pieces", "_all").
Nothing is projected from the sheet. Wood (hull, rails, wings, fins, mast poles): planks that follow each surface, a dark
seam and a light worn edge between them, staggered butt joints with two nails, grain along the plank. Gold (strips, cap,
bracket, rivets, rings, balls, yards): metal with a sweep of light, one line of shine, grit and scratches. Cloth: cream
with curved seams. Tones are matched to Alan's picture by numbers (tones.py).
P: points (model units, the far side mirrored to y >= 0), N: normals, ctx["piece"]: "body" or a part's name.
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "measure"))
import traced as t

col = lambda name: np.array(t.COLORS[name]) / 255.0
h1 = lambda i, k: np.modf(np.abs(np.sin(i * 127.1 + k * 311.7)) * 43758.5453)[0]


def n2(x, y):
    """Smooth noise 0..1 (value noise on a unit grid)."""
    xi, yi = np.floor(x), np.floor(y); xf, yf = x - xi, y - yi
    sx, sy = xf * xf * (3 - 2 * xf), yf * yf * (3 - 2 * yf)
    return (h1(xi, yi) * (1 - sx) + h1(xi + 1, yi) * sx) * (1 - sy) + (h1(xi, yi + 1) * (1 - sx) + h1(xi + 1, yi + 1) * sx) * sy


def planks(u, v, width, seed=0.0, gv=None):
    """Wood, as a tone (about 1): u runs along the planks, v across them, in sheet pixels; `width` is one plank. gv: the true
    distance across, where v is squeezed (the nose's tapering planks): the grain stays at its own size."""
    gv = v if gv is None else gv
    row = np.floor(v / width) + seed; across = (v / width - np.floor(v / width)) * width          # which plank; pixels from its edge
    tone = 0.78 + 0.50 * h1(row, 1.0)                                                             # every plank its own tone
    long_ = 62 + 70 * h1(row, 2.0); along = np.mod(u + long_ * h1(row, 3.0), long_)               # butt joints, staggered plank by plank
    seam = np.clip(1.4 - np.minimum(across, width - across) / 0.9, 0, 1)
    joint = np.clip(1.4 - np.minimum(along, long_ - along) / 0.8, 0, 1)
    worn = np.clip(1 - np.abs(across - 2.4) / 1.3, 0, 1) * (0.55 + 0.45 * n2(u / 17.0, row))      # the light worn edge beside each seam, broken up
    nail = np.clip(1.5 - np.hypot(np.minimum(along, long_ - along) - 4.5, np.minimum(across, width - across) - 3.4) / 0.9, 0, 1)
    grain = n2(u / 30.0 + row * 7.7, gv / 1.25) * 2 - 1; streak = n2(u / 90.0 + row * 2.3, gv / 3.5) * 2 - 1; blot = n2(u / 22.0 + row * 3.1, gv / 8.0) * 2 - 1
    f = tone * (1 + 0.13 * grain + 0.10 * streak + 0.08 * blot) * (1 + 0.34 * worn)
    return f * (1 - 0.74 * np.maximum(seam, joint)) * (1 - 0.6 * nail)


def wood(u, v, width, face, seed=0.0, gv=None):
    """Planked wood as a colour: red-brown in the middle, towards near-black in the seams and a warm tan on worn edges."""
    f = (planks(u, v, width, seed, gv) * face)[:, None]
    dark, mid, light = col("wood_dark"), col("wood"), col("wood_light")
    lo = np.clip(f, 0, 1); hi = np.clip(f - 1, 0, 0.75) / 0.75
    return (dark + (mid - dark) * lo ** 1.6) * (1 - hi) + light * hi


def gold(a, d, r, colour, k=1.0):
    """Gold, not yellow paint: a broad sweep from light to dark across each piece with one narrow line of shine in it,
    brushed streaks, worn blotches and a few fine scratches; the dark end goes to deep amber, the light end to pale yellow."""
    u = a - 0.7 * d + 0.6 * r
    sweep = np.sin(u / 150.0 * 2 * np.pi + 0.9)
    shine = np.exp(-(((u + 12) % 150.0) - 75.0) ** 2 / (2 * 2.0 ** 2))
    brushed = n2(a / 30.0, (d + r) / 1.2) * 2 - 1; blotch = n2(a / 17.0, (d - r) / 17.0 + 4.1) * 2 - 1
    scratch = ((n2((a * 0.94 + d * 0.34) / 48.0, (d * 0.94 - a * 0.34 + r) / 0.85) > 0.85) & (n2(a / 26.0 + 3.1, d / 26.0) > 0.45)).astype(float)
    f = 1 + k * (0.30 * sweep + 0.05 * brushed + 0.06 * blotch + 0.07 * scratch - 0.08 * np.clip(-blotch - 0.2, 0, 1))
    c = colour * np.clip(f, 0.4, 1.6)[:, None]
    c = c * np.array((1.0, 0.84, 0.58)) ** np.clip(1.15 - f, 0, 1)[:, None]                         # shadows lean to amber, not to grey
    s = (k * 0.45 * shine)[:, None]
    return c * (1 - s) + np.array((1.0, 0.95, 0.70)) * s


LIGHT = np.array((-0.35, 0.40, 0.85)) / np.linalg.norm((-0.35, 0.40, 0.85))


def polished(N, base, hot=0.75):
    """A rounded gold piece (ball, ring, rivet, yard): light from above and a little ahead, one crisp shine."""
    f = np.clip(N @ LIGHT, -1, 1)[:, None]
    c = base * (0.42 + 0.66 * np.clip(0.5 + 0.5 * f, 0, 1) ** 1.5) * np.array((1.0, 0.95, 0.82)) ** np.clip(0.5 - 0.5 * f, 0, 1)
    s = np.clip((f - 0.90) / 0.07, 0, 1) * hot
    return c * (1 - s) + np.array((1.0, 0.97, 0.80)) * s


def paint(P, N, colour, ctx):
    piece = ctx.get("piece", "body"); a, d, r = P[:, 0] * t.L, P[:, 1] * t.L, t.SIDE[1] - P[:, 2] * t.L
    up = N[:, 2]; face = np.clip(0.74 + 0.48 * up, 0.50, 1.24)       # what faces up lighter, walls in the middle, undersides darker
    if piece == "body":
        top, under, back = up > 0.55, up < -0.25, N[:, 0] > 0.7
        c = wood(a, r, 11.5, face, 3.0)                                                         # walls: planks along the hull
        taper = d / np.maximum(np.interp(a, *np.array(t.HALF).T), 3.0) * 54.0                   # planks that narrow towards the nose, as the top and bottom views draw them
        k = top; c[k] = wood(a[k], d[k], 12.0, face[k], 11.0)                                   # the deck
        k = (a < 176) & ~under; c[k] = wood(a[k], taper[k], 18.0, face[k], 11.0, d[k] + 0.6 * r[k])                # the nose: every face above the fold, steep or not (by height its planks ran slanted: r10)
        k = under; c[k] = wood(a[k], taper[k], 13.5, np.full(k.sum(), 1.10), 21.0, d[k])              # the V underside: its own design, lit nearly like the top (at 0.56 it came out near-black: r08)
        k = back; c[k] = wood(d[k], r[k], 11.0, face[k] * 0.9, 31.0)                            # the back plate: planks across
        keel = under & (d < 1.6); c[keel] *= 0.55                                               # the keel's seam
        groove = top & (d < t.RAIL["inner"] + 0.5) & (a > t.RAIL["top"][0][0]); c[groove] *= 0.62         # the slit between the rails
        colour[:] = c
    elif piece == "rail":
        c = wood(a, r, 13.0, face, 43.0); k = up > 0.55; c[k] = wood(a[k], d[k] - t.RAIL["inner"], 15.0, face[k] * 1.04, 47.0)
        edge = (r < np.interp(a, *np.array(t.RAIL["top"]).T) + 1.8) & (up < 0.9)      # a light worn line along the beam's top edges
        c[edge] = c[edge] * 0.6 + col("wood_light") * 0.5
        colour[:] = c
    elif piece == "wing":
        top, under = up > 0.3, up < -0.3; ang = np.radians(18.0)
        c = np.tile(col("wood_dark") * 1.5, (len(a), 1))                                         # its own edge
        k = top; c[k] = wood(a[k] * np.cos(ang) + d[k] * np.sin(ang), d[k] * np.cos(ang) - a[k] * np.sin(ang), 15.0, face[k], 61.0)     # the top view's planks run a little off the body's line
        k = under; c[k] = wood(a[k], d[k], 16.0, np.full(k.sum(), 1.10), 71.0)                           # the bottom view's run along it
        colour[:] = c
    elif piece == "fin":
        colour[:] = wood(a, r, 14.0, np.clip(0.86 + 0.22 * np.abs(N[:, 1]), 0.8, 1.08), 83.0)
    elif piece.startswith("mast_"):                                  # by height: gold ring and collar, wooden pole, gold neck and ball
        k = piece[5:]; foot = t.at(t.RAIL["top"], t.MASTS[k]["a"]); top = t.MASTS[k]["top"]
        metal = (r > foot - t.MAST["ring"][1] - t.MAST["collar"][1] - 0.5) | (r < top + 2 * t.MAST["ball"] + 5.5)
        ang = np.arctan2(d, a - t.MASTS[k]["a"])
        c = wood(r, ang * 4.0, 4.2, np.clip(0.8 + 0.3 * (N @ LIGHT), 0.6, 1.15), 97.0)
        c[metal] = polished(N[metal], col("gold"))
        colour[:] = c
    elif piece.startswith("sail_"):                                  # cream cloth: curved seams, a soft fall of light, the back a little darker
        s = t.SAILS[piece[5:]]; y_ = t.YARDS[piece[5:]]; v = np.clip((r - y_["row"]) / s["tall"], 0, 1.2); half = s["wide"] / 2 * (1 + t.SAIL_FLARE * np.minimum(v, 1) - 0.07 * np.sin(np.pi * np.minimum(v, 1))) / (1 + t.SAIL_FLARE)
        x = d / half                                                 # 0 in the middle, 1 at the edge
        seam = np.min([np.abs(x - k) for k in (0.2, 0.6)], 0) * half
        line = np.clip(1.3 - seam / 0.9, 0, 1); pillow = np.clip(seam / 6.0, 0, 1)             # each panel swells a little between its seams
        front = N[:, 0] < 0
        f = (1.02 + 0.04 * pillow) * (1 - 0.12 * line) * np.where(front, 1.0, 0.93) * (1.0 - 0.05 * v ** 2) * (0.975 + 0.05 * n2(d / 9.0, r / 2.0))
        f *= 1.05 - 0.15 * np.abs(x) ** 2                             # fullest and lightest down its middle
        colour[:] = col("cream") * f[:, None] * np.where(front[:, None], 1.0, np.array((1.0, 0.975, 0.93)))
        hem = (v < 0.045) | (x > 0.965); colour[hem] *= 0.86
    elif piece == "flag":
        colour[:] = col("flag") * np.clip(0.75 + 0.9 * np.abs(N[:, 1]) + 0.25 * n2(a / 5.0, r / 5.0), 0.6, 1.9)[:, None]
    elif "rivet" in piece:                                          # a small bright dome: lit from above, never grey
        colour[:] = col("gold_light") * np.clip(0.90 + 0.30 * (N @ LIGHT), 0.8, 1.15)[:, None]
    elif piece.startswith("yard_"):
        colour[:] = polished(N, col("gold"), 0.6)
    else:                                                            # a gold slab or the nose's gold, after its own facet shading
        colour[:] = gold(a, d, r, colour)
    return colour
