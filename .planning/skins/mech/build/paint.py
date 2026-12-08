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
FACE = lambda N: np.clip(0.56 + 0.98 * N[:, 2], 0.44, 1.55)[:, None]   # how light a face of the hull or a rail is: what faces up light slate, walls dark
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


# the side windows, seen from above: from the ridge down to the glass's lower edge. The hood plate lies over the top of it,
# so the glass ends at the plate's own edge, crisply (ended at the wall's corner in paint, the edge came out in saw teeth: whole-19)
VISOR = [(t.GLOW[1][0], -6.0), (t.GLOW[2][0], -6.0), t.GLOW[2], t.GLOW[3], t.GLOW[4]]


def glass_share(a, d, N):
    """0..1: how much of a spot is the WINDSHIELD (Alan, 2026-12-07: ONE continuous piece of glass that wraps over the top
    and both sides of the nose, and none of it underneath): the whole nose tip above the side fold, running on unbroken
    into each steep side wall under the hood's edge, down to its silver sill."""
    above = N[:, 2] > -0.15
    tip = np.mean([a + dx < t.GLOW_TIP + 4.0 for dx in (0, 1, -1)], 0) * above        # 4 past the hood's point: it runs into the side windows with no gap (a 1.5 px gap there read as a break: whole-17)
    return np.maximum(tip, (inside(a, d, VISOR) & above).astype(float))


def n2(x, y):
    """Smooth noise 0..1 (value noise on a unit grid)."""
    xi, yi = np.floor(x), np.floor(y); xf, yf = x - xi, y - yi
    h = lambda i, j: np.modf(np.abs(np.sin(i * 127.1 + j * 311.7)) * 43758.5453)[0]
    sx, sy = xf * xf * (3 - 2 * xf), yf * yf * (3 - 2 * yf)
    return (h(xi, yi) * (1 - sx) + h(xi + 1, yi) * sx) * (1 - sy) + (h(xi, yi + 1) * (1 - sx) + h(xi + 1, yi + 1) * sx) * sy


def metal(a, d, r, colour, k):
    """Metal, not flat paint (Alan, round 16: "missing that shine, grit ... very flat"): a broad sweep from light to dark
    across every plate with one narrow line of shine in it, brushed streaks along the body, worn blotches and grime, a few
    fine scratches. k: how strong (silver 1, gunmetal 0.9, painted blue 0.55)."""
    u = a - 0.8 * d + 0.5 * r
    sweep = np.sin(u / 95.0 * 2 * np.pi + 0.7)
    shine = np.exp(-(((u + 20) % 95.0) - 47.5) ** 2 / (2 * 2.6 ** 2))
    brushed = n2(a / 34.0, (d + r) / 1.3) * 2 - 1
    blotch = n2(a / 21.0, (d - r) / 21.0 + 7.3) * 2 - 1
    scratch = ((n2((a * 0.94 + d * 0.34) / 55.0, (d * 0.94 - a * 0.34 + r) / 0.9) > 0.84) & (n2(a / 30.0 + 3.1, d / 30.0) > 0.42)).astype(float)
    f = 1 + k * (0.17 * sweep + 0.34 * shine + 0.09 * brushed + 0.13 * blotch + 0.20 * scratch - 0.10 * np.clip(-blotch - 0.25, 0, 1) * 2)
    return colour * np.clip(f, 0.45, 1.7)[:, None]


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
        under = N[:, 2] < -0.5                                           # the belly: a seam down the middle, slanted seams across the outer strips
        seam = under & (a > t.GLOW_TIP + 8) & ((d < 0.7) | ((d > 24) & (np.abs((a + d * 0.6) % 58 - 29) > 28.2)) | ((a < 180) & (np.abs((a - d * 1.4) % 46 - 23) > 22.3)))
        colour[seam] *= 0.62
        colour[:] = metal(a, d, r, colour, 0.9)
        g = glass_share(a, d, N)[:, None]                                # the windshield: one piece of glass, tip and both sides, nothing underneath
        back = np.clip(a / 122.0, 0, 1); low = np.clip((r - 262.0) / 44.0, 0, 1)       # gold at the tip to deep orange at its back end; darker towards its lower edge
        glass = fire(np.clip(0.30 + 0.45 * back + 0.25 * low, 0, 1))      # (0.12 at the tip came out one flat yellow: whole-18)
        top = np.interp(a, *np.array(t.RIDGE).T); line = top + 0.26 * (t.CHINE_ROW - top)                # a quarter of the way down the glass
        streak = np.exp(-((r - line) ** 2) / (2 * 1.2 ** 2))[:, None] * np.clip((a - 12) / 10.0, 0, 1)[:, None]      # one thin reflection along the glass, tip to back, as on a windshield
        glass = glass * (1 - 0.4 * streak) + np.array((1.0, 0.95, 0.62)) * 0.4 * streak
        colour[:] = colour * (1 - g) + glass * g
    elif piece == "rail" or piece.startswith("clad_"):
        colour[:] = col("rail") * FACE(N)
        k = (a - 230) % 62; cut = ((k < 0.9) | (k > 61.1)) & (a > 215)   # a thin dark line every 62 px: the rail's blocks, each with a light front edge
        colour[cut] *= 0.5; colour[(k > 0.9) & (k < 2.6) & (a > 215)] *= 1.3
        colour[:] = metal(a, d, r, colour, 0.9)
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
        colour[:] = metal(a, d, r, c * np.where(down, 0.92, 1.08)[:, None], 0.55)       # the underside only a little darker: it has its own design
    elif piece == "fin":
        colour[:] = metal(a, d, r, col("blue") * np.clip(0.95 + 0.25 * np.abs(N[:, 1]), 0.85, 1.12)[:, None], 0.55)
    elif piece in ("pod", "pod_band"):                                   # polished metal: light from above and a little ahead, one crisp shine
        Lg = np.array((-0.35, 0.45, 0.82)); f = np.clip(N @ (Lg / np.linalg.norm(Lg)), -1, 1)[:, None]
        base = col("pod") * 0.80 if piece == "pod" else col("gold")            # (the render's light washed both out to white: whole-10)
        colour[:] = base * (0.36 + 0.64 * np.clip(0.5 + 0.5 * f, 0, 1) ** 1.6) if piece == "pod" else base * (0.62 + 0.42 * np.clip(0.5 + 0.5 * f, 0, 1))
        shine = np.clip((f - 0.93) / 0.05, 0, 1) * (0.7 if piece == "pod" else 0.0); colour[:] = colour * (1 - shine) + np.array((1.0, 1.0, 0.98)) * shine     # no white blotch on the gold
    else:                                                                # a plain-colour plate, bolt or slat, after its own facet shading: metal's grit and shine
        if "bolt" in piece or "rivet" in piece or piece.startswith("vent_slat"): return colour
        blue = colour[:, 2] > colour[:, 0] + 0.12; bright = colour.max(1) > 0.6
        colour[:] = metal(a, d, r, colour, np.where(blue, 0.55, np.where(bright, 1.0, 0.9)))
    return colour
