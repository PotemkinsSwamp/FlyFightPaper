"""Mech: the paint of the pieces that have no plain colour of their own (the body, the rails, the pods), called by
tools/art/sheet_model.py for every batch of their texels (spec "paint_script", "paint_script_pieces"). The sheet's side view
is drawn oblique, so nothing is projected from it: clean gunmetal, the glow (tip and visor), the vent's dark recess with
its glowing slits, the thin lines that cut each rail into blocks, polished pods.
P: points (model units, the far side mirrored to y >= 0), N: normals, ctx["piece"]: "body" or a part's name.
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "measure"))
import traced as t

col = lambda name: np.array(t.COLORS[name]) / 255.0


def inside(x, y, poly):
    """Which points lie inside the polygon (even-odd rule)."""
    k = np.zeros(len(x), bool); P = np.array(poly, float)
    for (x0, y0), (x1, y1) in zip(P, np.roll(P, -1, 0)):
        c = ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / np.where(y1 == y0, 1e-9, y1 - y0) + x0); k ^= c
    return k


def glow_share(a, d):
    """0..1: how much of a spot is glow (the tip, then the visor arm), read at five points a pixel apart so the edge is
    soft (a hard edge came out as saw teeth on the nose: whole-06's reviewer)."""
    return np.mean([(a + dx < t.GLOW_TIP) | inside(a + dx, d + dy, t.GLOW) for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1))], 0)


def paint(P, N, colour, ctx):
    piece = ctx.get("piece", "body"); a, d, r = P[:, 0] * t.L, P[:, 1] * t.L, t.SIDE[1] - P[:, 2] * t.L
    lit = np.clip(0.86 + 0.30 * N[:, 2], 0.72, 1.16)[:, None]            # tops lighter, undersides a little darker
    if piece == "body":
        colour[:] = col("hull") * lit
        g = (glow_share(a, d) * (N[:, 2] > -0.2))[:, None]               # the glowing tip and the visor arm down each side
        w = np.maximum(np.interp(a, *np.array(t.HALF).T), 1); q = d / w
        hot = np.clip(1 - q / 0.35, 0, 1)[:, None] ** 2; rim = np.clip((q - 0.55) / 0.45, 0, 1)[:, None]      # a yellow streak down the middle, deep orange at the edges
        fire = (col("glow") * (1 - hot) + col("glow_hot") * hot) * (1 - rim) + np.array((0.84, 0.33, 0.04)) * rim
        colour[:] = colour * (1 - g) + fire * g
    elif piece == "rail":
        colour[:] = col("rail") * lit
        cut = (np.abs((a - 230) % 62 - 31) > 30.2) & (a > 215)           # a thin dark line every 62 px: the rail's blocks
        colour[cut] *= 0.5
        V = np.array(t.VENT, float); vc = V.mean(0); Vi = vc + (V - vc) * (1 - 2 * t.VENT_BAR / np.linalg.norm(V[2] - V[0]) * 2.0)
        wall = (N[:, 1] > 0.6) & inside(a, r, Vi)
        if wall.any():
            colour[wall] = np.array((0.07, 0.07, 0.09))
            # slits: narrow orange bands parallel to the frame's front edge, spread along its top edge
            e1, e2 = Vi[3] - Vi[0], Vi[1] - Vi[0]; M = np.linalg.inv(np.array([e1, e2]).T)
            uv = (np.stack([a[wall], r[wall]], 1) - Vi[0]) @ M.T; u = uv[:, 0] * t.VENT_SLITS
            s = (np.abs(u % 1 - 0.5) < 0.15) & (uv[:, 1] > 0.16) & (uv[:, 1] < 0.84)
            idx = np.nonzero(wall)[0][s]; hot = (1 - np.abs(uv[s, 1] - 0.5) * 2)[:, None] * 0.45
            colour[idx] = col("glow") * (1 - hot) + col("glow_hot") * hot
    elif piece in ("pod", "pod_band"):                                   # polished metal: light from above and a little ahead, one crisp shine
        Lg = np.array((-0.35, 0.45, 0.82)); f = np.clip(N @ (Lg / np.linalg.norm(Lg)), -1, 1)[:, None]
        base = col("pod") if piece == "pod" else col("gold")
        colour[:] = base * (0.42 + 0.62 * np.clip(0.5 + 0.5 * f, 0, 1) ** 1.3)
        shine = np.clip((f - 0.88) / 0.07, 0, 1); colour[:] = colour * (1 - shine) + np.array((1.0, 1.0, 0.98)) * shine
    return colour
