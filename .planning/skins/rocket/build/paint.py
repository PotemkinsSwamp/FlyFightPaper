"""Rocket: the body's own paint fixes, called by tools/art/sheet_model.py for every batch of the body's texels
(spec "paint_script"). Only what projecting the sheet gets wrong; everything else stays the sheet's own paint.
"""
import numpy as np


def paint(P, N, colour, ctx):
    # The nose tip from below: it is a few pixels wide in the bottom view, so the builder's "can this view see it" test
    # fails there and the side view's shadowed edge got smeared along it (body-01, body-02: a brown zigzag). The bottom
    # view's own colours instead, read a little nearer the middle line so every spot lands inside the drawn tip.
    k = (N[:, 2] < -0.35) & (P[:, 0] < 0.12)
    if k.any(): colour[k] = ctx["sample"](ctx["to_pic"]("bottom", P[k] * (1, 0.6, 1))[0])
    # The deck: the top view is drawn lit from the top of the picture, so the half below the middle line lies in the
    # rails' drawn shadow (red 146 against 215), and the builder paints both sides from that half (body-05: a dull, dark
    # deck). The lit half instead, on both sides.
    k = N[:, 2] > 0.6
    if k.any(): colour[k] = ctx["sample"](ctx["to_pic"]("top", P[k] * (1, -1, 1))[0])
    return colour
