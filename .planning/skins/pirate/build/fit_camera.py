"""Pirate: fits a real (perspective) camera to Alan's picture and to the sheet's three-quarter view from landmarks, so
for_alan.py can render the model from the same place and the two line up. A flat (no-perspective) fit was 30 to 160 px
off and turned the model: both pictures are drawn close up, the nose much nearer than the tail (r09).
    python .planning/skins/pirate/build/fit_camera.py        prints the CAMS for for_alan.py and how far off each landmark is
A camera: where it is (model lengths), its right / up / back directions, its focal length in picture pixels, the picture
pixel it looks straight at (taken as the middle of the drawing: left free, the sheet's fit ran off to a flat camera). Blender's camera looks along -back with +up up.
"""
import os, sys

import numpy as np
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "measure"))
import traced as t

P = lambda a, d, r: (t.mx(a), t.my(d), t.mz(r))
FT = t.FIN_DRAWN[2]                                                            # the fins as the pictures draw them, not as cut down since
fin_top = lambda s: P(FT[0], s * (t.FIN_OUT + (t.FIN_FOOT_ROW - FT[1]) * np.tan(np.radians(t.FIN_LEAN))), FT[1])
tip = lambda s: P(t.WING[1][0], s * t.WING[1][1], t.WING_ROW)
ball = lambda k: P(t.MASTS[k]["a"], 0, t.MASTS[k]["top"])
band = P(t.CAP["band"][1], 0, t.at(t.DECK, t.CAP["band"][1]))                 # the gold band's back edge, on the ridge
root = P(t.WING[0][0], -t.WING[0][1], t.WING_ROW)                              # the near wing's front edge at the hull
# model point -> picture pixel. The near side is -y. His masts and sails are bigger than the sheet's: not used for his picture.
MARKS = {
    "his": ((1608, 940), (804, 470), [((0, 0, 0), (75, 905)), (tip(-1), (1385, 605)), (tip(1), (255, 195)), (fin_top(-1), (1198, 105)), (fin_top(1), (1028, 100)),
                                (band, (213, 792)), (root, (548, 708))]),
    "sheet": ((1672, 941), (1385, 258), [((0, 0, 0), (1114, 429)), (tip(-1), (1655, 318)), (tip(1), (1175, 140)), (fin_top(-1), (1613, 95)), (fin_top(1), (1537, 85)),
                                   (ball("rear"), (1397, 132)), (ball("front"), (1305, 187)), (band, (1167, 394))]),
}


def project(q, X, size, centred):
    C, rot, f = q[:3], Rotation.from_rotvec(q[3:6]).as_matrix(), q[6]
    cx, cy = centred
    c = (X - C) @ rot                                                # columns of rot: right, up, back
    return np.stack([cx + f * c[:, 0] / -c[:, 2], cy - f * c[:, 1] / -c[:, 2]], 1)


def fit(name):
    size, centred, marks = MARKS[name]; X = np.array([m[0] for m in marks], float); Q = np.array([m[1] for m in marks], float)
    C0 = np.array((0.5, 0.0, 0.1)) + 2.6 * np.array((-0.78, -0.45, 0.44)); back = (C0 - (0.5, 0, 0.1)); back /= np.linalg.norm(back)
    right = np.cross((0, 0, 1), back); right /= np.linalg.norm(right); up = np.cross(back, right)
    q0 = list(C0) + list(Rotation.from_matrix(np.stack([right, up, back], 1)).as_rotvec()) + [1.5 * size[0]]
    # the wing tips count for less: his picture draws the wings broader than the sheet does, and fitted at full weight they
    # turned the camera towards the nose (the body ran 45 degrees up the picture where his runs 32: r10)
    wgt = np.array([0.3 if abs(x[1]) > 0.3 else 1.0 for x in X])[:, None]
    res = least_squares(lambda q: ((project(q, X, size, centred) - Q) * wgt).ravel(), q0, x_scale="jac")
    q = res.x; rot = Rotation.from_rotvec(q[3:6]).as_matrix(); cx, cy = centred
    off = np.linalg.norm(project(q, X, size, centred) - Q, axis=1)
    return {"size": size, "at": [round(float(v), 4) for v in q[:3]], "right": rot[:, 0].round(4).tolist(), "up": rot[:, 1].round(4).tolist(), "back": rot[:, 2].round(4).tolist(),
            "f": round(float(q[6]), 1), "centre": [round(float(cx), 1), round(float(cy), 1)]}, off


if __name__ == "__main__":
    for name in MARKS:
        cam, off = fit(name); print('"%s": %s,' % (name, cam)); print("    # landmarks off by (px):", off.round(0).tolist())
