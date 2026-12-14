"""The match look's two bump pictures (Alan 2026-12-13, "give it the full pass"), both seamless 1024 squares:
carpet-normal.png (the rug's pile, one picture over each 100-stud rug tile) and corrugated-normal.png (the town's
cardboard: faint flutes under the paper, soft dents; the FFP Cardboard material repeats it every 45 studs).
Also writes bumps-preview.png: each picture lit from the top left, to look at before uploading.
usage: python tools/art/room_bumps.py <outdir>"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

N = 1024
rng = np.random.default_rng(13)


def band(low, high):
    """Seamless noise keeping only features between `low` and `high` pixels across, scaled to -1..1."""
    f = np.fft.fftfreq(N)
    r = np.hypot(*np.meshgrid(f, f))
    keep = (r > 1 / high) & (r < 1 / low)
    noise = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * keep))
    return noise / np.abs(noise).max()


def normal(height, strength):
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strength
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength
    n = np.dstack([-dx, dy, np.ones_like(height)])  # Roblox wants OpenGL normals: green is up in the picture
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return Image.fromarray(((n * 0.5 + 0.5) * 255).round().astype(np.uint8))


def lit(img):
    n = np.asarray(img, dtype=float) / 127.5 - 1
    light = np.array([-0.5, 0.5, 0.7]) / np.linalg.norm([-0.5, 0.5, 0.7])
    return Image.fromarray((np.clip(n @ light, 0, 1) * 255).astype(np.uint8))


out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
# Carpet: every pixel its own fibre tip, clumped into small tufts, with a gentle wave of pile direction.
pile = rng.random((N, N)) * 0.5 + band(2, 6) * 0.6 + band(30, 120) * 0.25
carpet = normal(pile, 1.6)
# Cardboard: 140 flutes across the tile (a ridge every ~0.3 stud), faint under the paper, wavering a little,
# plus soft dents and paper grain.
y = np.arange(N)[:, None] * np.ones((1, N))
flutes = np.sin((y / N * 140 + band(150, 600) * 0.6) * 2 * np.pi) * 0.035
card = flutes + band(60, 400) * 1.0 + band(2, 8) * 0.1
corrugated = normal(card, 2.2)
carpet.save(out / "carpet-normal.png")
corrugated.save(out / "corrugated-normal.png")
sheet = Image.new("L", (N * 2 + 16, N), 40)
sheet.paste(lit(carpet), (0, 0))
sheet.paste(lit(corrugated), (N + 16, 0))
sheet.save(out / "bumps-preview.png")
print("wrote", out)
