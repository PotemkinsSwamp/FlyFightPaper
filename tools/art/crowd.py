"""The winners' scene's two crowd pictures (docs/plan/PLAYER-INTERACTION-PLAN.md piece 4) out of Codex's one drawing:
assets/ui/crowd/ready/crowd.png, 512 x 256: clapping hands | crumpled paper ball, each fitted in its own 256 cell.

    python tools/art/crowd.py
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).parent))
from reactions import bleed  # noqa: E402  (plain paper under the see-through parts)

im = np.asarray(Image.open(ROOT / "assets/ui/crowd/source/drawn.png").convert("RGBA")).copy()
labels, n = ndimage.label(im[..., 3] > 40)
middles = ndimage.center_of_mass(labels > 0, labels, range(1, n + 1))
sheet = Image.new("RGBA", (512, 256), (240, 230, 222, 0))
for cell, keep in enumerate((lambda x: x < 770, lambda x: x >= 770)):
    mine = np.isin(labels, [k + 1 for k, (_, x) in enumerate(middles) if keep(x)])
    part = im.copy()
    part[..., 3] = np.where(ndimage.binary_dilation(mine, iterations=3), part[..., 3], 0)
    ys, xs = np.nonzero(part[..., 3] > 8)
    piece = part[ys.min():ys.max() + 1, xs.min():xs.max() + 1].astype(np.float32)
    piece[..., :3] *= piece[..., 3:] / 255
    k = 240 / max(piece.shape[:2])
    size = (round(piece.shape[1] * k), round(piece.shape[0] * k))
    small = np.dstack([np.asarray(Image.fromarray(piece[..., c]).resize(size, Image.LANCZOS)) for c in range(4)])
    small[..., :3] = np.where(small[..., 3:] > 1, small[..., :3] * 255 / np.maximum(small[..., 3:], 1), 0)
    tile = np.zeros((256, 256, 4), np.uint8)
    y, x = (256 - size[1]) // 2, (256 - size[0]) // 2
    tile[y:y + size[1], x:x + size[0]] = np.clip(small, 0, 255).astype(np.uint8)
    sheet.paste(Image.fromarray(bleed(tile)), (cell * 256, 0))
sheet.save(ROOT / "assets/ui/crowd/ready/crowd.png")
