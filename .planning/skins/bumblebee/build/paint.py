"""Bumblebee: the skin's own paint fixes, called by tools/art/sheet_model.py for every batch of texels painted from the sheet
(spec "paint_script", "paint_script_pieces"). Only what projecting the sheet gets wrong; everything else stays the sheet's paint.
P: points (model units, the far side mirrored to y >= 0), N: normals, ctx["piece"]: "body" or a part's name.
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "measure"))
import traced as t

PX = t.px
PALE, RIM, VEIN = np.array((0.93, 0.90, 0.88)), np.array((0.99, 0.98, 0.96)), np.array((0.93, 0.66, 0.20))
# Veins in a wing's own frame: (along 0..1, across -1 inner edge .. +1 outer edge) polylines. The forewing's follow the sheet's
# big wing; the hind wing's are fewer and simpler, as on a real bee (Alan's reference pictures).
VEINS = {"forewing": [[(0, -0.2), (0.35, -0.62), (0.7, -0.6), (0.97, -0.25)], [(0, 0), (0.3, -0.1), (0.62, 0.0), (0.95, 0.25)],
                      [(0.02, 0.3), (0.3, 0.42), (0.6, 0.62), (0.86, 0.7)], [(0.3, -0.1), (0.42, -0.6)], [(0.62, 0.0), (0.66, -0.6)],
                      [(0.45, -0.05), (0.52, 0.52)], [(0.62, 0.0), (0.74, 0.66)], [(0.8, 0.12), (0.84, -0.48)]],
         "hindwing": [[(0, -0.25), (0.45, -0.6), (0.92, -0.3)], [(0, 0.05), (0.5, 0.1), (0.93, 0.3)], [(0.03, 0.35), (0.4, 0.55), (0.75, 0.68)],
                      [(0.5, 0.1), (0.55, -0.55)], [(0.5, 0.1), (0.6, 0.62)]]}
WING = {"forewing": t.FOREWING, "hindwing": t.HINDWING}


def bee_wing(P, name):
    """Pale see-through paper, a white rim round the edge, yellow veins: plain clean paint, the same on both faces and both sides."""
    W = WING[name]; R, u, v, _ = t.bee_wing(W)
    Q = np.stack([P[:, 0] * t.TOP[2] + t.TOP[0], P[:, 1] * t.TOP[2], P[:, 2] * t.SIDE[2]], 1) - R       # sheet pixels from the wing's root
    s = np.clip(Q @ u / W["long"], 0, 1); half = t.bee_half(W, s) + 1e-6
    across = Q @ v; a = np.where(across >= 0, across / (half * t.BEE_OUT), across / (half * t.BEE_IN))       # -1 inner edge .. +1 outer edge
    edge = (1 - np.abs(a)) * half                                                                           # pixels in from the nearest edge
    c = np.tile(PALE * 1.0, (len(P), 1)) * (0.96 + 0.06 * s)[:, None]
    d = np.full(len(P), 1e9)
    for line in VEINS[name]:
        for (s0, a0), (s1, a1) in zip(line, line[1:]):
            p0, p1 = np.array((s0 * W["long"], 0.0)), np.array((s1 * W["long"], 0.0))
            y0, y1 = a0 * float(t.bee_half(W, max(s0, 0.02))), a1 * float(t.bee_half(W, max(s1, 0.02)))
            p0[1], p1[1] = y0, y1; X = np.stack([s * W["long"], a * half], 1); e = p1 - p0
            k = np.clip(((X - p0) @ e) / (e @ e), 0, 1); d = np.minimum(d, np.linalg.norm(X - (p0 + k[:, None] * e), axis=1))
    vein = 0.8 * np.clip(1.25 - d, 0, 1)[:, None]; rim = np.clip(1 - edge / 3.2, 0, 1)[:, None]      # 1.6 wide and solid read as heavy orange bars (beewings-01)
    c = c * (1 - vein) + VEIN * vein
    return c * (1 - rim) + RIM * rim


def is_pink(c):
    return (c[:, 0] > 0.6) & (c[:, 2] > 0.6) & (c[:, 1] < np.minimum(c[:, 0], c[:, 2]) - 0.15)


def unpink(colour, P, view, sample, to_pic, centre=None, shift=0.0):
    """A spot painted from a view that draws only background there (a wing's last pixels, a fin's edge) comes back as the
    sheet's magenta (whole-03: pink slivers along the wings' back edges; whole-05: pink blotches on the fins). It is read
    again a little nearer the piece's middle, step by step, until it lands on the drawn piece."""
    bad = is_pink(colour)
    if not bad.any() or (bad.all() and centre is None): return colour
    centre = np.array(centre, float) if centre is not None else P[~bad].mean(0); Q = P[bad].copy(); idx = np.flatnonzero(bad)
    for _ in range(8):
        Q += (centre - Q) * 0.12; c = sample(to_pic(view, Q + (shift, 0, 0))[0]); ok = ~is_pink(c)
        colour[idx[ok]] = c[ok]; Q, idx = Q[~ok], idx[~ok]
        if not len(idx): return colour
    if (~bad).any(): colour[idx] = colour[~bad].mean(0)
    return colour


def paint(P, N, colour, ctx):
    piece = ctx.get("piece", "body"); sample, to_pic = ctx["sample"], ctx["to_pic"]
    top = lambda Q: sample(to_pic("top", Q * (1, -1, 1))[0])
    xs, d = P[:, 0] * t.TOP[2] + t.TOP[0], P[:, 1] * t.TOP[2]                    # top-view x, pixels out from the middle line
    def strip(k, x=None):
        """The deck's own bands, read from the clean strip of deck between a rail and the bee wings' roots (13 to 22 out)."""
        Q = P[k].copy(); Q[:, 1] = 17 * PX                                    # one line of the strip: any width of it showed as ribs along the deck (wing-01, tail-01)
        Q[:, 0] = t.tx(x) if x is not None else np.minimum(Q[:, 0], t.tx(498))   # past 500 the strip runs into the fins' drawn tops (wing-01: pink at the back)
        return top(Q)
    if piece == "body":
        # The deck and the walls behind the shoulder: the top view draws the bee wings, the rails and the fins' tops lying on
        # the deck, and the side view draws the bee wings and the main wing over the wall (body-01: pale lobes and a strip
        # painted on the hull). The bands run straight across, so both take the deck's clean strip at the same place along
        # the body; the walls a little darker, as a face turned from the light.
        k = (xs >= 238) & (N[:, 2] > -0.05) & (N[:, 0] < 0.7)
        if k.any(): colour[k] = strip(k) * np.where(N[k, 2] > 0.6, 1.0, 0.88)[:, None]
        k = N[:, 0] > 0.7                                                         # the back plate, round the stinger's foot
        if k.any(): colour[k] = strip(k, 496) * 0.8
        # The head: the top view draws the antennae lying across it. The same band nearer the middle line instead.
        k = (N[:, 2] > 0.2) & (xs > 112) & (xs < 172) & (d > 9)
        if k.any(): Q = P[k].copy(); Q[:, 1] *= 0.3; colour[k] = top(Q)
        # The whole underside straight from the bottom view, which draws it clean with the bands running on into the wings.
        # Left to the builder, the steep faces of the V took the side view's wing strip and shadows (whole-05: chevron
        # smears and a glassy strip down the belly), and its narrow back end a zigzag (body-01).
        k = N[:, 2] < -0.05
        if k.any(): colour[k] = sample(to_pic("bottom", P[k])[0]); colour[k] = unpink(colour[k], P[k], "bottom", sample, to_pic)
    if piece == "wing":
        # The wing from above: the top view draws the bee wings lying over it (wing-01: pale lobes painted on the wing). The
        # bottom view draws the same wing clean, bands and all, so the top takes the underside's paint at the same spot.
        k = N[:, 2] > 0.3
        if k.any(): colour[k] = sample(to_pic("bottom", P[k])[0])
        colour[:] = unpink(colour, P, "bottom", sample, to_pic, (t.tx(370), 95 * PX, t.sz(t.WING_ROW)))
    if piece == "fin":
        # The fin stands FIN_SHIFT ahead of where the side view draws it, so it reads its paint that far back; anything that
        # still lands on background is read again nearer the fin's middle.
        sh = t.FIN_SHIFT / t.SIDE[2]; mid = (t.sx(sum(q[0] for q in t.FIN) / len(t.FIN) - t.FIN_SHIFT), 30 * PX, t.sz(215))
        colour[:] = sample(to_pic("side", P + (sh, 0, 0))[0]); colour[:] = unpink(colour, P, "side", sample, to_pic, mid, sh)
    if piece == "stinger":                                                        # a plain red-brown paper cone, lit from above (the sheet's colour, Alan's ruling)
        L = np.array((-0.3, 0.35, 0.89)); f = np.clip(N @ (L / np.linalg.norm(L)), 0, 1)[:, None]
        colour[:] = np.array((0.50, 0.17, 0.08)) * (0.72 + 0.6 * f)
    if piece == "rail":
        # Tops from the top view. Sides and sloped ends: the top view sees them edge-on and they took the rail's outline
        # pixels (tail-01: near black). The rail's own top colour along its middle line instead, a little darker.
        # The deck's own bands carried up over the rails, as Alan's picture and the sheet's three-quarter view draw them (the
        # top view draws plain yellow bars; whole-05's reviewer read plain rails on a banded deck as unfinished). Tops a
        # little lighter than the deck, sides and sloped ends darker.
        up = N[:, 2] > 0.6; allp = np.ones(len(P), bool)
        colour[:] = strip(allp) * np.where(up, 1.07, 0.84)[:, None]
    if piece in WING:
        colour[:] = bee_wing(P, piece)
    if piece == "antenna":                                                        # a plain dark red-brown wire, lit from above, as the sheet paints it
        L = np.array((-0.3, 0.35, 0.89)); f = np.clip(N @ (L / np.linalg.norm(L)), 0, 1)[:, None]
        colour[:] = np.array((0.42, 0.15, 0.07)) * (0.7 + 0.75 * f ** 2)
    # A spot painted from a view that draws only background there (a wing's last pixels, a fin's edge) comes back as the
    # sheet's magenta (whole-03: pink slivers along the wings' back edges). It takes the piece's own average colour instead.
    pink = (colour[:, 0] > 0.7) & (colour[:, 1] < 0.45) & (colour[:, 2] > 0.7)
    if pink.any() and (~pink).any(): colour[pink] = colour[~pink][:, :3].mean(0) if colour.shape[1] == 3 else colour[~pink].mean(0)
    return colour
