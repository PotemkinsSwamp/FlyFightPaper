"""The four duel maps, cut from the real town along its rug's 100-stud tiles: no new ground, no uploads.
  python .planning/mini-town/four.py  -> map-1.jpg ... map-4.jpg, four.jpg (all at one scale)
Fan Circle is built since (src/shared/SmallMaps.luau, with more tall buildings: no view from hangar to hangar, sight.py); its entry here is the first
drawing. MAPS is the build list: the tiles' rectangle, the buildings that stay, fans on empty pads, the track, the desks.
mosaic/full.jpg and bare.jpg: the town straight down, 2 px a stud, with and without buildings (hidden PC version)."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from shapely.geometry import shape
HERE = Path(__file__).parent; ROOT = HERE.parents[1]
PLAN = json.loads((ROOT / "assets/rug/replan-v4.json").read_text())
FOOT = {b["name"]: shape(b["footprint"]).bounds for b in PLAN["buildings"]}; HIGH = {b["name"]: b["height"] for b in PLAN["buildings"]}
FOOT["bell-tower"], HIGH["bell-tower"] = (-107, -107, 107, 107), 430
PIECES = {"bell-tower": 401, "gateway-towers": 529, "notebook-tower": 521, "monorail-station-north": 484, "pencil-pillar-tower": 389, "sticky-note-tower": 368,
          "porthole-book-tower": 360, "ruler-stilt-tower": 343, "cereal-box-tower": 340, "sweet-shop": 336, "paint-jar-tower": 318, "stacking-cup-tower": 316, "book-apartments": 311,
          "book-stack-lookout": 298, "pencil-case-bridge": 270, "sharpener-tower": 259, "ring-binder-tower": 248, "stapler-offices": 235, "log-cabin-tower": 232, "monorail-station-south": 227,
          "tape-roll-tower": 221, "crayon-box-tower": 217, "scissors-gate-house": 184, "milk-carton-tower": 170, "jenga-tower": 167, "tape-dispenser-depot": 163, "tissue-box-tower": 160,
          "chalk-box-depot": 88, "block-arch": 87, "juice-carton-tower": 76} # counted in the hidden PC version, 2026-12-30
FULL, BARE = (Image.open(HERE / f"mosaic/{n}.jpg") for n in ("full", "bare"))
px = lambda x, z: (round((x + 1100) * 2), round((z + 800) * 2))
RIVER = [(x, 300 + 150 * 2.718281828 ** (-(x / 650) ** 2)) for x in range(-1000, 1001, 25)]
MAPS = [
 dict(n=1, title="1v1: Fan Circle", rug=(-1000, -400, -300, 400), track=[(-1400, -320), (300, -320)], fans=[], desks=[(-1, 0), (1, 0, 100)], swap=[((x, -400), (300, -400)) for x in (-900, -800)], keep="stapler-offices tape-roll-tower cereal-box-tower ring-binder-tower sweet-shop scissors-gate-house pencil-case-bridge",
      tags=[("Fan", -600, 0), ("Tape roll:\nfly through", -638, -238), ("Binder rings:\nfly through", -500, -187), ("Bridge:\nfly under", -400, 211), ("Monorail", -860, -340), ("River", -760, 335)]),
 dict(n=2, title="1v1: Town Square", rug=(-400, -300, 400, 300), track=None, fans=[(227, -126), (-212, 221)], desks=[(-1, 0), (1, 0)], keep="bell-tower book-apartments tissue-box-tower pencil-pillar-tower juice-carton-tower notebook-tower gateway-towers",
      tags=[("Bell tower 430:\nfly under", 0, 0), ("Fan", 227, -126), ("Fan", -212, 221), ("Twin gate:\nfly through", 0, 230), ("Books 260", -241, -130), ("Notebook 273", 228, 123), ("Pencil tower\n345", 80, -187)]),
 dict(n=3, title="2v2: River Run", rug=(-600, 100, 600, 700), track=[(-1000, 364)] + [p for p in RIVER if -600 <= p[0] <= 600] + [(1000, 364)], fans=[(192, 250), (-212, 226)], desks=[(-1, 200), (-1, 560), (1, 240), (1, 600)],
      keep="gateway-towers pencil-case-bridge monorail-station-south sticky-note-tower log-cabin-tower stacking-cup-tower crayon-box-tower",
      tags=[("Fan", 192, 250), ("Fan", -212, 226), ("Station:\nfly through", 0, 450), ("Twin gate:\nfly through", 0, 230), ("Bridge:\nfly under", -400, 211), ("The river, with the monorail over it", -330, 402), ("Cups 230", -487, 510), ("Crayon box 215", 484, 511)]),
 dict(n=4, title="2v2: The Gates", rug=(100, -700, 1000, -100), track=[(-400, -320), (1400, -320)], fans=[(612, -435)], desks=[(-1, -560), (-1, -200), (1, -520), (1, -160)], move=[("milk-carton-tower", 227, -166, 1), ("jenga-tower", 491, -179, 0), ("chalk-box-depot", 820, -165, 0), ("tissue-box-tower", 749, -551, 0)],
      keep="block-arch monorail-station-north ruler-stilt-tower paint-jar-tower sharpener-tower porthole-book-tower book-stack-lookout",
      tags=[("Fan", 612, -435), ("Arch:\nfly through", 400, -480), ("Station:\nfly through", 200, -330), ("Stilts:\nfly through", 485, -385), ("Porthole:\nfly through", 635, -216), ("Monorail", 850, -345)]),
]
DESK = Image.open(HERE / "pieces/fm-p-desk.jpg").convert("RGB"); FLOOR = Image.open(HERE / "pieces/fm-p-desk2.jpg").convert("RGB").crop((190, 20, 390, 140))
DESK = DESK.crop((640 - 334, 360 - 208, 640 + 334, 360 + 236))
font = lambda n: ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", n)
def lap(q): # how far a building's crop leans over its plot in the picture
    return (q[0] - 3, q[1] - 3, q[2] + 3, q[3] + 3)
def draw(m):
    x0, z0, x1, z1 = m["rug"]; X0, X1, Z0, Z1 = x0 - 330, x1 + 330 + max(sum(q[2:]) for q in m["desks"]), z0 - (90 if len(m["desks"]) < 4 else 140), z1 + (90 if len(m["desks"]) < 4 else 140)
    at = lambda x, z: ((x - X0) * 2, (z - Z0) * 2); W, H = (X1 - X0) * 2, (Z1 - Z0) * 2
    im = Image.new("RGB", (W, H)); f = [FLOOR, FLOOR.transpose(0)]
    for i in range(0, W, 200):
        for j in range(0, H, 120):
            t = f[i // 200 % 2]; im.paste(t if j // 120 % 2 else t.transpose(1), (i, j))
    d = ImageDraw.Draw(im); d.rounded_rectangle([*at(x0 - 9, z0 - 9), *at(x1 + 9, z1 + 9)], 14, fill=(34, 92, 22))
    town = BARE.copy()
    for (a, b), (c, e) in m.get("swap", ()): town.paste(BARE.crop((*px(c, e), *px(c + 100, e + 100))), px(a, b))
    for n in m["keep"].split(): b = lap(FOOT[n]); town.paste(FULL.crop((*px(*b[:2]), *px(*b[2:]))), px(*b[:2]))
    for n, x, z, t in m.get("move", ()):
        c = FULL.crop((*px(*FOOT[n][:2]), *px(*FOOT[n][2:]))).rotate(90 * t, expand=True); town.paste(c, px(x - c.width / 4, z - c.height / 4))
    ring = FULL.crop((*px(-678, -78), *px(-522, 78))); mask = Image.new("L", ring.size, 0); ImageDraw.Draw(mask).ellipse([0, 0, ring.width - 1, ring.height - 1], fill=255)
    for x, z in m["fans"]: town.paste(ring, px(x - 78, z - 78), mask)
    im.paste(town.crop((*px(x0, z0), *px(x1, z1))), tuple(map(int, at(x0, z0))))
    d = ImageDraw.Draw(im)
    if m["track"]:
        line = [at(*p) for p in m["track"]]; d.line(line, fill=(70, 62, 52), width=20, joint="curve"); d.line(line, fill=(232, 214, 182), width=14, joint="curve")
        for n in m["keep"].split(): # the stations stand over the track
            if "station" in n: b = lap(FOOT[n]); im.paste(FULL.crop((*px(*b[:2]), *px(*b[2:]))), tuple(map(int, at(*b[:2]))))
        mx = x0 + (x1 - x0) * .62
        for k in range(3):
            cx = mx + k * 54; cz = next(a[1] + (b[1] - a[1]) * (cx - a[0]) / (b[0] - a[0]) for a, b in zip(m["track"], m["track"][1:]) if a[0] <= cx <= b[0])
            d.rounded_rectangle([*at(cx - 25, cz - 10), *at(cx + 25, cz + 10)], 10, fill=(250, 246, 236), outline=(200, 40, 36), width=5)
    for side, z, *more in m["desks"]:
        k = DESK.rotate(90 if side < 0 else 270, expand=True); X, Z = at((x0 if side < 0 else x1) + side * (175 + sum(more)), z)
        im.paste(k, (round(X - k.width / 2), round(Z - k.height / 2)))
    d.rectangle([0, 0, W - 1, H - 1], outline=(150, 116, 78), width=16)
    plain = im.copy()
    for t, x, z in m["tags"]:
        X, Z = at(x, z); b = d.multiline_textbbox((X, Z), t, font=font(30), anchor="mm", align="center"); d.rounded_rectangle([b[0] - 12, b[1] - 8, b[2] + 12, b[3] + 8], 10, fill=(28, 30, 36)); d.multiline_text((X, Z), t, font=font(30), fill="white", anchor="mm", align="center")
    print(m["title"], "town", x1 - x0, "x", z1 - z0, "tiles", (x1 - x0) * (z1 - z0) // 10000, "building pieces", sum(PIECES[n] for n in m["keep"].split() + [q[0] for q in m.get("move", ())]), "tallest", max(HIGH[n] for n in m["keep"].split()))
    im.resize((round(W * .72), round(H * .72)), Image.LANCZOS).save(HERE / f"map-{m['n']}.jpg", quality=90)
    return im
if __name__ == "__main__":
    P = [draw(m) for m in MAPS]; K = .42; S = [p.resize((round(p.width * K), round(p.height * K)), Image.LANCZOS) for p in P]; g = 40; top = 70
    cw = [max(S[0].width, S[2].width), max(S[1].width, S[3].width)]; rh = [max(S[0].height, S[1].height), max(S[2].height, S[3].height)]
    o = Image.new("RGB", (sum(cw) + 3 * g, sum(rh) + 2 * top + 2 * g), (28, 30, 36)); d = ImageDraw.Draw(o)
    for i, s in enumerate(S):
        x = g + (i % 2) * (cw[0] + g); y = (i // 2) * (rh[0] + top + g // 2); d.text((x, y + 20), f"{MAPS[i]['n']}   {MAPS[i]['title']}", font=font(40), fill="white"); o.paste(s, (x, y + top))
    o.save(HERE / "four.jpg", quality=90); print(o.size)
