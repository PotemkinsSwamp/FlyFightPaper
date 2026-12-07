"""Rocket: the skin's own paint fixes, called by tools/art/sheet_model.py for every batch of texels painted from the sheet
(spec "paint_script", "paint_script_pieces"). Only what projecting the sheet gets wrong; everything else stays the sheet's paint.
P: points (model units, the far side mirrored to y >= 0), N: normals, ctx["piece"]: "body" or a part's name.
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "measure"))
import traced as t

PX = t.px                                        # one top-view pixel in model units
RAIL_Y = (t.RAILS["inner"] + t.RAILS["outer"]) / 2 * PX
NOZ_Z, NOZ_R = t.sz(t.NOZZLE["row"]), (t.NOZZLE["rim"] - 1.5) * 1.035 * PX


def paint(P, N, colour, ctx):
    sample, to_pic, piece = ctx["sample"], ctx["to_pic"], ctx.get("piece", "body")
    lit = lambda Q: sample(to_pic("top", Q * (1, -1, 1))[0])       # the top view's lit half (it is drawn lit from the top of the picture)
    if piece == "body":
        # The nose tip from below: it is a few pixels wide in the bottom view, so the builder's "can this view see it" test
        # fails there and the side view's shadowed edge got smeared along it (body-01, body-02: a brown zigzag). The bottom
        # view's own colours instead, read a little nearer the middle line so every spot lands inside the drawn tip.
        k = (N[:, 2] < -0.35) & (P[:, 0] < 0.12)
        if k.any(): colour[k] = sample(to_pic("bottom", P[k] * (1, 0.6, 1))[0])
        # The deck: the half of the top view below the middle line lies in the rails' drawn shadow (red 146 against 215),
        # and the builder paints both sides from that half (body-05: a dull, dark deck). The lit half instead, on both sides.
        k = N[:, 2] > 0.6
        if k.any(): colour[k] = lit(P[k])
        # The deck behind the rails: the top view draws the two fins lying on it as slivers, which stayed as flat copies
        # beside the real fins (tail-01). Clean deck paper instead, from the strip between a rail and the deck's edge.
        d = P[:, 1] / PX; k = (N[:, 2] > 0.6) & (P[:, 0] > t.tx(t.RAILS["x"][1] + 2))
        if k.any(): Q = P[k].copy(); Q[:, 0] -= 134 * PX; Q[:, 1] = (27 + 9 - np.abs(d[k] % 18 - 9)) * PX; colour[k] = lit(Q)
        # The wall under the tail's cream stripe: the side view hangs the tailplane there as a flap (exception 4), which
        # stayed as a flat copy on the wall. The clean wall just above it instead, mirrored down.
        row = t.SIDE[1] - P[:, 2] * t.SIDE[2]; xs = P[:, 0] * t.SIDE[2] + t.SIDE[0]; k = (N[:, 1] > 0.6) & (xs > 420) & (row > 287)
        if k.any(): Q = P[k].copy(); Q[:, 2] = t.sz(574 - row[k]); colour[k] = sample(to_pic("side", Q)[0])
        # The wall under each porthole: the side view's drawn porthole stayed there, and from an angle its ring showed
        # beside the real ring like a second ring (whole-02's reviewer). Plain wall red under and just round the real ring
        # instead; the baked crevice shadow draws the dark line where ring meets wall.
        for cx, cr in t.PORTHOLES:
            dx, dr = xs - cx, row - cr; r = np.hypot(dx, dr); R0 = t.PORT["ring"] + 4.5; k = (N[:, 1] > 0.6) & (r < R0)
            if k.any():              # the wall's own paper from the clean strip between two portholes, at the same height (a flat red
                Q = P[k].copy()      # patch showed as a disc: portholes-04; paint from round the drawn ring kept a pale arc of the wall's top edge: whole-04)
                Q[:, 0] = t.sx(cx + 23 + (dx[k] % 4 - 2)); Q[:, 2] = t.sz(np.clip(row[k], 256, 294)); colour[k] = sample(to_pic("side", Q)[0])
    if piece == "wing":
        # The wing's root from above: the top view draws the portholes' domes over it (44 to 52 out), and they were left
        # as flat blue blobs on the wing under the real portholes (wing-01). That strip takes the wing's own red from
        # just outside the domes instead.
        k = (N[:, 2] > 0.5) & (P[:, 1] < 54 * PX)
        if k.any(): Q = P[k].copy(); Q[:, 1] = 57 * PX; colour[k] = sample(to_pic("top", Q)[0])
    if piece == "rail":
        # Tops: the lit half's rail. Sides and the sloped front: the top view sees them edge-on, so they took the one pixel
        # on the rail's outline (rails-03: one side pale pink, the other near black). The rail's own top colour along its
        # middle line instead, darker, as the three-quarter view draws a rail's side.
        up = N[:, 2] > 0.6; colour[up] = lit(P[up])
        if (~up).any(): Q = P[~up].copy(); Q[:, 1] = RAIL_Y; colour[~up] = lit(Q) * 0.86      # 0.74 came out near black once the baked crevice shadow was on top (whole-01)
    if piece.startswith(("ring", "glass")):
        # Rings and glass: plain clean paint, the same on all eight (Alan, 2026-12-07: the sheet's drawn porthole stretched
        # over the shape was "kind of a textured mess"). The light is painted from above and a little ahead, as the sheet has it.
        L = np.array((-0.35, 0.45, 0.82)); f = np.clip(N @ (L / np.linalg.norm(L)), -1, 1)[:, None]
        if piece.startswith("ring"):     # chrome as the sheet paints it: mid grey, a bright line round the outer shoulder, a dark line round the glass
            xs, row = P[:, 0] * t.SIDE[2] + t.SIDE[0], t.SIDE[1] - P[:, 2] * t.SIDE[2]
            r = np.min([np.hypot(xs - cx, row - cr) for cx, cr in t.PORTHOLES], 0)[:, None]; face = N[:, 1:2] > 0.3
            colour[:] = np.array((0.74, 0.75, 0.78)) * (0.55 + 0.55 * f)
            colour[:] = colour * np.where(face & (r > t.PORT["ring"] - 3.4) & (r < t.PORT["ring"] - 1.4), 1.25, 1.0) * np.where(r < t.PORT["glass"] + 1.4, 0.45, 1.0)
        else:
            g = np.clip(0.5 + 0.5 * f, 0, 1) ** 1.5; colour[:] = np.array((0.10, 0.33, 0.56)) * (1 - g) + np.array((0.60, 0.84, 0.96)) * g
            shine = np.clip((f - 0.90) / 0.05, 0, 1); colour[:] = colour * (1 - shine) + np.array((0.95, 0.98, 1.0)) * shine     # one crisp spot of shine
    if piece == "nozzle":
        # The open end: no flat view looks into it. A dark hole inside a chrome lip.
        k = N[:, 0] > 0.8
        if k.any():
            r = np.hypot(P[k, 1], P[k, 2] - NOZ_Z) / NOZ_R
            colour[k] = np.where((r < 0.8)[:, None], (0.05, 0.045, 0.05), (0.42, 0.43, 0.45))
    return colour
