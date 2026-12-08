"""Outlines on a flat surface, for skins built as stacks of plates (the Mech, the Pirate): an outline's area, an outline
moved out or in, an outline kept inside a convex one, a point-in-outline test. Used by each skin's build/make_spec.py.
"""
import numpy as np


def area(P):
    P = np.array(P, float); return 0.5 * float(np.sum(P[:, 0] * np.roll(P[:, 1], -1) - np.roll(P[:, 0], -1) * P[:, 1]))


def offset(P, g):
    """An outline moved OUT by g pixels all round (in, when g is negative): each corner along the middle of its two edges."""
    P = np.array(P, float); s = 1.0 if area(P) > 0 else -1.0; out = []
    for i in range(len(P)):
        e1, e2 = P[i] - P[i - 1], P[(i + 1) % len(P)] - P[i]
        n1 = s * np.array((e1[1], -e1[0])) / np.linalg.norm(e1); n2 = s * np.array((e2[1], -e2[0])) / np.linalg.norm(e2)
        b = n1 + n2; b /= max(np.linalg.norm(b), 1e-9); out.append((P[i] + b * g / max(float(b @ n1), 0.5)).tolist())
    return out


def clip(P, Q):
    """The outline P, kept inside the convex outline Q (a plate never hangs past the wing it lies on)."""
    Q = np.array(Q, float); Q = Q if area(Q) > 0 else Q[::-1]; out = [np.array(p, float) for p in P]
    for i in range(len(Q)):
        a, b = Q[i], Q[(i + 1) % len(Q)]; src, out = out, []
        side = lambda p: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        for j in range(len(src)):
            p, q = src[j], src[(j + 1) % len(src)]; sp, sq = side(p), side(q)
            if sp >= 0: out.append(p)
            if (sp >= 0) != (sq >= 0): out.append(p + (q - p) * sp / (sp - sq))
    res = []
    for p in out:
        if not res or np.linalg.norm(p - res[-1]) > 0.3: res.append(p)
    if len(res) > 1 and np.linalg.norm(res[0] - res[-1]) <= 0.3: res.pop()
    return [p.tolist() for p in res]


def inside(pt, P):
    x, y = pt; k = False
    for (x0, y0), (x1, y1) in zip(P, P[1:] + P[:1]):
        if (y0 > y) != (y1 > y) and x < (x1 - x0) * (y - y0) / (y1 - y0) + x0: k = not k
    return k
