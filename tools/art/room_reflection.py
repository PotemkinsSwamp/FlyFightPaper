"""Build the six sky faces for the match's room reflection from Studio captures.

Each capture is 1920x716 with a 90-degree vertical view; its centre square is one cube face. Directions that
point up and out through the classroom windows (-X) are painted as a plain daylight sky, because the same
pictures are also what a player sees through the windows.

Usage: python make_faces.py <capture folder> <out folder> <name prefix> Ft=<file> Bk=<file> ...
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

SIZE = 512
# Face -> (look, right, up), matching the camera frames the captures were taken with.
FRAMES = {
    "Ft": ((0, 0, -1), (1, 0, 0), (0, 1, 0)),
    "Bk": ((0, 0, 1), (-1, 0, 0), (0, 1, 0)),
    "Lf": ((1, 0, 0), (0, 0, 1), (0, 1, 0)),
    "Rt": ((-1, 0, 0), (0, 0, -1), (0, 1, 0)),
    "Up": ((0, 1, 0), (0, 0, -1), (1, 0, 0)),
    "Dn": ((0, -1, 0), (0, 0, -1), (-1, 0, 0)),
}
HORIZON, ZENITH = np.array([236, 240, 241.0]), np.array([150, 193, 232.0])


def smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def directions(face):
    look, right, up = (np.array(v, float) for v in FRAMES[face])
    u = (np.arange(SIZE) + 0.5) / SIZE * 2 - 1
    uu, vv = np.meshgrid(u, -u)  # row 0 is the top of the picture
    d = look + uu[..., None] * right + vv[..., None] * up
    return d / np.linalg.norm(d, axis=-1, keepdims=True)


def paint_sky(face, pixels):
    d = directions(face)
    out_of_window = smooth(-d[..., 0], 0.3, 0.6) * smooth(d[..., 1], 0.03, 0.12)
    sky = HORIZON + (ZENITH - HORIZON) * smooth(d[..., 1], 0.0, 0.8)[..., None]
    w = out_of_window[..., None]
    return pixels * (1 - w) + sky * w


def main():
    src, out, prefix = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
    out.mkdir(parents=True, exist_ok=True)
    for arg in sys.argv[4:]:
        face, name = arg.split("=")
        im = Image.open(src / name).convert("RGB")
        w, h = im.size
        square = im.crop(((w - h) // 2, 0, (w + h) // 2, h)).resize((SIZE, SIZE), Image.LANCZOS)
        pixels = paint_sky(face, np.asarray(square, float))
        Image.fromarray(pixels.round().astype(np.uint8)).save(out / f"{prefix}{face}.png")
        print(face, "done")


if __name__ == "__main__":
    main()
