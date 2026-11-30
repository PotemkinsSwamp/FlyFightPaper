"""Town rebuild: wall scans from tools/art/town_measure.luau (comma-separated files) -> one depth picture a wall.
Near = white, 12 studs deeper = black, miss = magenta."""
import sys
from PIL import Image, ImageDraw, ImageFont

faces, cur = [], None
for path in sys.argv[1].split(","):
    raw = open(path, encoding="utf-8").read().splitlines()
    for l in raw[next(i for i, l in enumerate(raw) if l.startswith("bounds")) + 1:]:
        if l.startswith("face"):
            _, name, umin, umax, ylo, yhi = l.split()
            cur = dict(name=name, umin=float(umin), ylo=float(ylo), yhi=float(yhi), rows=[]); faces.append(cur)
        elif cur is not None and l.strip():
            cur["rows"].append([-1 if ch == "~" else (ord(ch) - 33) / 2 for ch in l])
K = int(sys.argv[3]) if len(sys.argv) > 3 else 3
font, small = ImageFont.truetype("arial.ttf", 14), ImageFont.truetype("arial.ttf", 10)
imgs = []
for f in faces:
    h, w = len(f["rows"]), max(len(r) for r in f["rows"])
    finite = sorted(v for r in f["rows"] for v in r if v >= 0)
    from collections import Counter
    lo = Counter(finite).most_common(1)[0][0] - 6 if finite else 0  # the wall shows mid-grey
    im = Image.new("RGB", (w * K + 40, h * K + 20), "white")
    px = im.load()
    for y, r in enumerate(f["rows"]):
        for x, v in enumerate(r):
            c = (255, 0, 255) if v < 0 else (int(255 * (1 - min(1, max(0, (v - lo) / 12)))),) * 3
            for a in range(K):
                for b in range(K):
                    px[40 + x * K + a, 20 + y * K + b] = c
    d = ImageDraw.Draw(im)
    d.text((40, 2), f"{f['name']} (u from {f['umin']:.0f}, top y {f['yhi']:.0f}, near {lo})", fill="red", font=font)
    for yy in range(0, h, 10):
        d.line([(30, 20 + yy * K), (40, 20 + yy * K)], fill="red")
        d.text((0, 14 + yy * K), f"{f['yhi'] - yy:.0f}", fill="red", font=small)
    for xx in range(0, w, 10):
        d.line([(40 + xx * K, 10), (40 + xx * K, 20)], fill="red")
    imgs.append(im)
sheet = Image.new("RGB", (sum(i.width + 10 for i in imgs), max(i.height for i in imgs)), "white")
x = 0
for i in imgs:
    sheet.paste(i, (x, 0)); x += i.width + 10
sheet.save(sys.argv[2])
print(sheet.size, [(f["name"], len(f["rows"]), max(len(r) for r in f["rows"])) for f in faces])
