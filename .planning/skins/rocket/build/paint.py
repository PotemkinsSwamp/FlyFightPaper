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
        # beside the real ring like a second ring (whole-02's reviewer). Plain shadowed wall red under the real ring instead;
        # the sheet's own soft shadow round the ring is kept.
        for cx, cr in t.PORTHOLES:
            k = (N[:, 1] > 0.6) & (np.hypot(xs - cx, row - cr) < t.PORT["ring"] + 1)
            if k.any(): colour[k] = np.array((0.855, 0.247, 0.251)) * 0.72        # the sheet's wall red (218, 63, 64), in shadow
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
    if piece.startswith("porthole"):
        # The ring's outer rim faces out round the porthole, edge-on to the side view, so it took the one dark pixel on the
        # drawn ring's outline (portholes-01: a thick black collar). Plain silver instead, lighter on top, darker underneath.
        k = np.abs(N[:, 1]) < 0.5
        if k.any(): colour[k] = np.array((0.66, 0.67, 0.70)) * (0.95 + 0.3 * N[k, 2:3])
    if piece == "nozzle":
        # The open end: no flat view looks into it. A dark hole inside a chrome lip.
        k = N[:, 0] > 0.8
        if k.any():
            r = np.hypot(P[k, 1], P[k, 2] - NOZ_Z) / NOZ_R
            colour[k] = np.where((r < 0.8)[:, None], (0.05, 0.045, 0.05), (0.42, 0.43, 0.45))
    return colour
