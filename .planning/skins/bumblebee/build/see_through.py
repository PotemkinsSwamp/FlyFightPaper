"""Bumblebee: show the bee wings see-through in a round's pictures, without touching the model.
    python .planning/skins/bumblebee/build/see_through.py ROUND ROUND_WITHOUT_BEE_WINGS [how solid, default 0.6]
Both rounds are rendered from the same cameras (player_view.py, the builder's own views). Wherever the two pictures differ
there is a bee wing in front: that spot becomes `solid` of the wing and the rest of what is behind it. The solid pictures are
kept as *-solid.png. In the game each bee wing is its own see-through piece; this is only how the preview shows it.
"""
import os, sys
import numpy as np
from PIL import Image

rd, bare = sys.argv[1], sys.argv[2]; solid = float(sys.argv[3]) if len(sys.argv) > 3 else 0.6; SKY = (160, 196, 232)
names = [f for f in os.listdir(rd) if f.endswith(".png") and (f.startswith("player-") or f.startswith("view-")) and not f.endswith("-solid.png")]
for f in names:
    if not os.path.exists(os.path.join(bare, f)): continue
    keep = os.path.join(rd, f[:-4] + "-solid.png")
    if not os.path.exists(keep): Image.open(os.path.join(rd, f)).save(keep)
    a, b = (np.asarray(Image.open(p).convert("RGBA")).astype(float) for p in (keep, os.path.join(bare, f)))
    if a.shape != b.shape: continue
    wing = (np.abs(a - b).max(axis=2) > 10)[..., None]
    bg = (b[..., 0] > 200) & (b[..., 1] < 80) & (b[..., 2] > 200) & (b[..., 3] > 200)        # a view on the sheet's magenta: behind a wing there is sky
    b[bg] = SKY + (255,)
    aa, ba = a[..., 3:] / 255 * solid, b[..., 3:] / 255 * (1 - solid); alpha = aa + ba          # mixed by how solid each is (a see-through picture's empty pixels are black)
    mix = np.concatenate([(a[..., :3] * aa + b[..., :3] * ba) / np.maximum(alpha, 1e-6), alpha * 255], 2)
    Image.fromarray(np.where(wing, mix, a).astype(np.uint8)).save(os.path.join(rd, f)); print(f, int(wing.sum()), "wing pixels")
