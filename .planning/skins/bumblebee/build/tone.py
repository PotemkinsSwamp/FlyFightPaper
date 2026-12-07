"""Bumblebee: the model's colours against the sheet's, patch by patch (the same spot in a view's render and on the sheet).
    python .planning/skins/bumblebee/build/tone.py ROUND        (after match_views.py: reads ROUND/view-<view>.png)
A render that is paler or duller than the sheet is the preview's light or the paint: this says by how much, in numbers.
"""
import json, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)); rd = sys.argv[1]
mp = json.load(open(os.path.join(HERE, "..", "measure", "piece-map.json"), encoding="utf-8"))
sheet = np.asarray(Image.open(os.path.join(HERE, "..", "..", "..", "..", mp["sheet"])).convert("RGB")).astype(float)
# view, name, box on the sheet (x0, y0, x1, y1)
PATCHES = [("top", "yellow nose", (62, 659, 90, 666)), ("top", "head band", (138, 659, 158, 667)), ("top", "wing", (380, 515, 392, 525)),
           ("top", "wing band", (415, 495, 425, 505)), ("side", "yellow nose", (62, 318, 88, 322)), ("bottom", "yellow nose", (1105, 658, 1130, 666)),
           ("bottom", "wing", (1420, 800, 1432, 812))]
for v, name, (x0, y0, x1, y1) in PATCHES:
    f = os.path.join(rd, "view-%s.png" % v)
    if not os.path.exists(f): continue
    c = mp["crops"][v]; r = np.asarray(Image.open(f).convert("RGB")).astype(float); z = r.shape[1] / (c[2] - c[0])
    a = sheet[y0:y1, x0:x1].reshape(-1, 3).mean(0); b = r[int((y0 - c[1]) * z):int((y1 - c[1]) * z), int((x0 - c[0]) * z):int((x1 - c[0]) * z)].reshape(-1, 3).mean(0)
    print("%-7s %-11s sheet %3d %3d %3d   model %3d %3d %3d   model/sheet %.2f %.2f %.2f" % (v, name, *a, *b, *(b / np.maximum(a, 1))))
