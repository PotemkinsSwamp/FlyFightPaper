"""Fit a real (perspective) camera to the big view of idea-4-noob-blade.png from its stud grid and a few landmarks.
The orthographic reading put the wings twice too deep: the picture is a close wide-angle shot. Prints the camera and
the sizes it implies; writes camera.json for build.py."""
import json, numpy as np
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation as Rot

W, H = 1672, 941
# image-left wing, tip -> root; image-right wing, root -> tip. Back row (further from the blade) first.
L_back = [(340, 155), (385, 165), (432, 177), (482, 190), (535, 205), (592, 217), (655, 232), (715, 245)]
L_front = [(310, 171), (351, 182), (395, 197), (443, 212), (492, 227), (547, 245), (605, 260), (670, 275)]
R_back = [(970, 320), (1037, 340), (1110, 355), (1180, 370), (1247, 385), (1315, 397), (1380, 411), (1440, 425)]
R_front = [(930, 355), (1002, 374), (1077, 391), (1152, 405), (1227, 419), (1295, 430), (1362, 441), (1427, 452)]
TIP, POMMEL = (25, 842), (1178, 195)
SPIKE_L, SPIKE_R = (540, 378), (800, 480)
END_L, END_R = (250, 190), (1560, 480)
HORN_L, HORN_R = (327, 60), (1602, 312)


def project(cam, X):
    rv, C, f = cam[:3], cam[3:6], cam[6]
    P = Rot.from_rotvec(rv).apply(np.asarray(X, float) - C)            # camera frame: x right, y up, z towards the viewer
    return np.c_[W / 2 + f * P[:, 0] / -P[:, 2], H / 2 - f * P[:, 1] / -P[:, 2]]


def model(q, hand):
    """q: x0 left wing, x0 right wing, pitch, row middle y, row half gap, tip y, pommel y, spike x, spike y, horn x, horn y, horn z."""
    x0l, x0r, p, r, tip, pom, sx, sy, hx, hy, hz = q; yc = 0.0; pts = []
    for k in range(8): pts.append((hand * (x0l + (7 - k) * p), yc - r, 0))
    for k in range(8): pts.append((hand * (x0l + (7 - k) * p), yc + r, 0))
    for k in range(8): pts.append((-hand * (x0r + k * p), yc - r, 0))
    for k in range(8): pts.append((-hand * (x0r + k * p), yc + r, 0))
    pts += [(0, tip, 0), (0, pom, 0), (hand * sx, sy, 0), (-hand * sx, sy, 0), (hand * 0.5, yc, 0), (-hand * 0.5, yc, 0), (hand * hx, hy, hz), (-hand * hx, hy, hz)]
    return np.array(pts)


OBS = np.array(L_back + L_front + R_back + R_front + [TIP, POMMEL, SPIKE_L, SPIKE_R, END_L, END_R, HORN_L, HORN_R], float)
WT = np.r_[np.ones(32), [2, 0.5, 1, 1, 0.7, 0.7, 0.5, 0.5]]
best = None
for hand in (1, -1):
    for dist in (1.2, 2, 3, 6):
        B = np.array((hand * 0.49, 0.79, 0.36)); B /= np.linalg.norm(B); R = np.cross((0, 0, 1), B); R /= np.linalg.norm(R); U = np.cross(B, R)
        rv = Rot.from_matrix(np.array([R, U, B])).as_rotvec(); C = B * dist + np.array((0, 0.3, 0))
        x0 = np.r_[rv, C, 1542 * dist, 0.09, 0.09, 0.05, 0.025, 1.0, -0.35, 0.14, 0.2, 0.47, 0.0, 0.11]
        res = least_squares(lambda v: ((project(v[:7], model(v[7:], hand)) - OBS) * WT[:, None]).ravel(), x0, loss="soft_l1", f_scale=8)
        if best is None or res.cost < best[0].cost: best = (res, hand)
res, hand = best; v = res.x; cam, q = v[:7], v[7:]
err = np.linalg.norm(project(cam, model(q, hand)) - OBS, axis=1)
M = Rot.from_rotvec(cam[:3]).as_matrix(); C = cam[3:6]
names = "x0_left x0_right pitch row_half tip pommel spike_x spike_y horn_x horn_y horn_z".split()
print("hand", hand, "(+1: the picture's left wing is the craft's right)")
print("camera at", np.round(C, 3), "distance", round(float(np.linalg.norm(C)), 2), "focal px", round(cam[6]), "= field of view", round(2 * np.degrees(np.arctan(W / 2 / cam[6])), 1), "degrees across")
print("looks along", np.round(-M[2], 3))
for n, val in zip(names, q): print("  %-9s %.3f" % (n, val))
print("pixel error: studs mean %.1f max %.1f | tip %.0f pommel %.0f spikes %.0f %.0f ends %.0f %.0f horns %.0f %.0f" % (err[:32].mean(), err[:32].max(), *err[32:]))
json.dump(dict(rotvec=cam[:3].tolist(), at=C.tolist(), focal_px=float(cam[6]), hand=hand, fit=dict(zip(names, q.tolist()))), open(".planning/secret-skins/build/measure/camera.json", "w"), indent=1)
