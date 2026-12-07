"""Mech: the paint of the pieces that have no plain colour of their own (the body, the rails and their clad wall, the
wings, the fins, the pods), called by tools/art/sheet_model.py for every batch of their texels (spec "paint_script",
"paint_script_pieces"). The sheet's side view is drawn oblique, so nothing is projected from it: clean gunmetal, the glow
(tip and visor), the light on the floor of the vent's pocket, the thin lines that cut each rail into blocks, the wing's
flat blue panels and seam lines (top: the top view's panels; underside: the bottom view's seams), the belly's seams,
polished pods.
P: points (model units, the far side mirrored to y >= 0), N: normals, ctx["piece"]: "body" or a part's name.
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "measure"))
import traced as t

col = lambda name: np.array(t.COLORS[name]) / 255.0
FACE = lambda N: np.clip(0.80 + 0.75 * N[:, 2], 0.70, 1.55)[:, None]   # how light a face of the hull or a rail is: what faces up light slate, walls dark
SEAM, SEAM_W = 0.50, 1.4                                               # how dark a seam line is; its half width in sheet pixels
RAISED = set(t.WING_STACK["low"]) | set(t.WING_STACK["high"])
SKIN = [(mat, P) for name, (mat, P) in t.WING_PLATES.items() if name not in RAISED]      # the wing's flat panels: paint
TOP_SEAMS = [(p, q) for _, P in SKIN for p, q in zip(P, P[1:] + P[:1])]
VI = t.vent_open()


def inside(x, y, poly):
    """Which points lie inside the polygon (even-odd rule)."""
    k = np.zeros(len(x), bool); P = np.array(poly, float)
    for (x0, y0), (x1, y1) in zip(P, np.roll(P, -1, 0)):
        c = ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / np.where(y1 == y0, 1e-9, y1 - y0) + x0); k ^= c
    return k


def line_share(x, y, segs, w=SEAM_W):
    """0..1: how much of a spot is seam line: 1 on a line, fading out over w pixels."""
    s = np.zeros(len(x))
    for p, q in segs:
        p, q = np.array(p, float), np.array(q, float); v = q - p; rel = np.stack([x - p[0], y - p[1]], 1)
        k = np.clip(rel @ v / max(float(v @ v), 1e-9), 0, 1); s = np.maximum(s, 1 - np.linalg.norm(rel - np.outer(k, v), axis=1) / w)
    return np.clip(s, 0, 1)


VISOR = [t.GLOW[1], t.GLOW[2], t.GLOW[3], t.GLOW[4], (t.GLOW[4][0], t.GLOW[4][1] - 30.0)]
VISOR = [(a, d - 4.0) if i < 2 else (a, d) for i, (a, d) in enumerate(VISOR)]      # its inner edge pushed past the hood's edge: the wall's own top corner ends it, crisply


def glow_share(a, d, wall):
    """0..1: how much of a spot is glow: the whole tip all round, then, behind a dark bar, the visor's window: the nose's
    steep WALL under the hood's edge, down to its silver sill (the wall's own corner is its upper edge: painted to a traced
    line it came out ragged, whole-12). Returns the tip's share and the window's."""
    tip = np.mean([a + dx < t.GLOW_TIP for dx in (0, 1, -1)], 0)
    return tip, (inside(a, d, VISOR) & wall & (a > t.GLOW_TIP + t.VISOR_FRAME)).astype(float)


def fire(share):
    """The glow's colour: a yellow core (share 0), deep orange at the edge (share 1)."""
    hot = np.clip(1 - share / 0.35, 0, 1)[:, None] ** 2; rim = np.clip((share - 0.55) / 0.45, 0, 1)[:, None]
    return (col("glow") * (1 - hot) + col("glow_hot") * hot) * (1 - rim) + np.array((0.84, 0.33, 0.04)) * rim


def paint(P, N, colour, ctx):
    piece = ctx.get("piece", "body"); a, d, r = P[:, 0] * t.L, P[:, 1] * t.L, t.SIDE[1] - P[:, 2] * t.L
    lit = np.clip(0.86 + 0.30 * N[:, 2], 0.72, 1.16)[:, None]            # tops lighter, undersides a little darker
    if piece == "body":
        under = N[:, 2] < -0.5
        # the picture's metal is not one tone: light slate on what faces up, dark on the walls (measured: its darkest tenth 21,
        # its middle 61, its lightest tenth 123; one flat tone read near-black: whole-13). The belly is slate: the bottom view's middle is 84.
        colour[:] = col("hull") * np.where(under[:, None], 1.34, FACE(N))
        frame = (N[:, 2] < 0.72) & (N[:, 2] > -0.2) & (a >= t.GLOW_TIP) & (a <= t.GLOW_TIP + t.VISOR_FRAME)
        colour[frame] *= 0.55
        under = N[:, 2] < -0.5                                           # the belly: a seam down the middle, slanted seams across the outer strips
        seam = under & (a > t.GLOW_TIP + 8) & ((d < 0.7) | ((d > 24) & (np.abs((a + d * 0.6) % 58 - 29) > 28.2)) | ((a < 180) & (np.abs((a - d * 1.4) % 46 - 23) > 22.3)))
        colour[seam] *= 0.62
        tip, win = glow_share(a, d, (N[:, 2] > -0.2) & (N[:, 2] < 0.72))  # the gold tip; the visor's window on each side wall
        w = np.maximum(np.interp(a, *np.array(t.HALF).T), 1)
        colour[:] = colour * (1 - tip[:, None]) + fire(d / w * 0.8) * tip[:, None]
        top_edge = 0.5 + (a - 63.75) * 0.388; low_edge = 21.5 + (a - 66.5) * 0.11         # the window, from the hood's edge down to its sill
        v = np.clip((d - top_edge) / np.maximum(low_edge - top_edge, 1e-6), 0, 1)
        colour[:] = colour * (1 - win[:, None]) + fire(0.35 + 0.6 * np.abs(v - 0.45) * 2) * win[:, None]   # deeper orange than the tip, a hot streak along its middle
    elif piece == "rail" or piece.startswith("clad_"):
        colour[:] = col("rail") * FACE(N)
        k = (a - 230) % 62; cut = ((k < 0.9) | (k > 61.1)) & (a > 215)   # a thin dark line every 62 px: the rail's blocks, each with a light front edge
        colour[cut] *= 0.5; colour[(k > 0.9) & (k < 2.6) & (a > 215)] *= 1.3
        worn = (r < np.interp(a, *np.array(t.RAIL["top"]).T) + 2.2) & (N[:, 2] < 0.9)       # a light worn line along the beam's top edges, as the picture draws them
        colour[worn] *= 1.45
        if piece == "rail":                                              # the pocket's floor is the light: hot down the middle, orange at its rim
            floor = (N[:, 1] > 0.6) & inside(a, r, VI)
            if floor.any():
                e1, e2 = np.array(VI[3]) - VI[0], np.array(VI[1]) - VI[0]; M = np.linalg.inv(np.array([e1, e2]).T)
                uv = (np.stack([a[floor], r[floor]], 1) - VI[0]) @ M.T
                colour[floor] = fire(np.clip(np.abs(uv[:, 1] - 0.5) * 2, 0, 1) * 0.9)
        else:                                                            # the pocket's own walls catch the light
            wall = (np.abs(N[:, 1]) < 0.5) & inside(a, r, t.VENT)
            colour[wall] = colour[wall] * 0.35 + np.array((0.84, 0.33, 0.04)) * 0.65
    elif piece == "wing":
        up, down = N[:, 2] > 0.3, N[:, 2] < -0.3
        c = np.tile(col("blue"), (len(a), 1))
        for mat, poly in SKIN: k = up & inside(a, d, poly); c[k] = col(mat)
        seam = np.where(up, line_share(a, d, TOP_SEAMS), 0) + np.where(down, line_share(a, d, t.WING_UNDER_SEAMS), 0)
        c *= (1 - SEAM * seam)[:, None]
        c[~up & ~down] = col("blue_dark") * 0.85                         # its own edge
        colour[:] = c * np.where(down, 0.92, 1.08)[:, None]              # the underside only a little darker: it has its own design
    elif piece == "fin":
        colour[:] = col("blue") * np.clip(0.95 + 0.25 * np.abs(N[:, 1]), 0.85, 1.12)[:, None]
    elif piece in ("pod", "pod_band"):                                   # polished metal: light from above and a little ahead, one crisp shine
        Lg = np.array((-0.35, 0.45, 0.82)); f = np.clip(N @ (Lg / np.linalg.norm(Lg)), -1, 1)[:, None]
        base = col("pod") * 0.80 if piece == "pod" else col("gold")            # (the render's light washed both out to white: whole-10)
        colour[:] = base * (0.36 + 0.64 * np.clip(0.5 + 0.5 * f, 0, 1) ** 1.6) if piece == "pod" else base * (0.62 + 0.42 * np.clip(0.5 + 0.5 * f, 0, 1))
        shine = np.clip((f - 0.93) / 0.05, 0, 1) * (0.7 if piece == "pod" else 0.0); colour[:] = colour * (1 - shine) + np.array((1.0, 1.0, 0.98)) * shine     # no white blotch on the gold
    return colour
