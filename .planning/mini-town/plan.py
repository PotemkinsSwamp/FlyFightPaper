"""The small town (lessons and duels): a top-down plan drawn with straight-down pictures of the real town's own pieces.
  python .planning/mini-town/plan.py   -> plan.jpg (the map), route.jpg (the quick lesson flown on it)
Studs: x to the right, z down, the fan at 0,0. The pictures in pieces/ are 2 px a stud (hidden PC version, 9,000 studs up)."""
import json, math, random
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from shapely.geometry import shape
HERE = Path(__file__).parent; ROOT = HERE.parents[1]
P = 2; ROOM = (760, 430)
SPOT = json.loads((HERE / "spots.json").read_text())
FOOT = {b["name"]: shape(b["footprint"]).bounds for b in json.loads((ROOT / "assets/rug/replan-v4.json").read_text())["buildings"]}
HIGH = {b["name"]: b["height"] for b in json.loads((ROOT / "assets/rug/replan-v4.json").read_text())["buildings"]}
# building: new middle x, z, quarter turns
TOWN = {"tissue-box-tower": (-236, -88, 0), "tape-roll-tower": (240, -88, 0),
        "juice-carton-tower": (-126, -204, 0), "jenga-tower": (104, -202, 0),
        "tape-dispenser-depot": (-283, -194, 0), "chalk-box-depot": (292, -194, 1),
        "milk-carton-tower": (-294, 122, 0), "crayon-box-tower": (292, 122, 0),
        "block-arch": (0, -140, 0), "pencil-case-bridge": (0, 172, 0)}
W, H = ROOM[0] * 2 * P, ROOM[1] * 2 * P
at = lambda x, z: ((x + ROOM[0]) * P, (z + ROOM[1]) * P)
def bx(x0, z0, x1, z1): return [*at(x0, z0), *at(x1, z1)]
def pic(name): return Image.open(HERE / f"pieces/fm-p-{name}.jpg").convert("RGB")
def cut(name, x0, z0, x1, z1):
    cx, cz = SPOT[name]; im = pic(name)
    return im.crop([round(640 + (x0 - cx) * 2), round(360 + (z0 - cz) * 2), round(640 + (x1 - cx) * 2), round(360 + (z1 - cz) * 2)])
def tiled(patch):
    w, h = patch.size; two = Image.new("RGB", (w * 2, h * 2))
    two.paste(patch, (0, 0)); two.paste(patch.transpose(0), (w, 0)); two.paste(patch.transpose(1), (0, h)); two.paste(patch.transpose(0).transpose(1), (w, h))
    out = Image.new("RGB", (W, H))
    for i in range(0, W, w * 2):
        for j in range(0, H, h * 2): out.paste(two, (i, j))
    return out
def calm(name, w, h, near, off=60):
    """The plainest w x h patch of about this colour in a picture (no bush, beam or line in it)."""
    im = np.asarray(pic(name)).astype(float); best = None
    for y in range(0, 720 - h, 10):
        for x in range(0, 1280 - w, 10):
            q = im[y:y + h, x:x + w]; m = q.mean((0, 1))
            if np.abs(m - near).max() < off:
                v = q[::3, ::3].mean(2); v = np.abs(v - v.mean()).max()
                if best is None or v < best[0]: best = (v, x, y)
    v, x, y = best; return pic(name).crop((x, y, x + w, y + h))
SAND, GRASS = tiled(calm("desk2", 180, 180, (232, 206, 155))), tiled(calm("park", 60, 60, (110, 180, 40)))
ROAD, WATER = tiled(calm("park", 60, 40, (80, 70, 66), 30)), tiled(calm("river", 130, 70, (90, 160, 215)))
def layer(im, tex, draw):
    m = Image.new("L", (W, H), 0); draw(ImageDraw.Draw(m)); im.paste(tex, (0, 0), m)
CREAM, GREEN = Image.new("RGB", (W, H), (236, 217, 178)), Image.new("RGB", (W, H), (38, 96, 24))
RUG = (-420, -320, 420, 320); WALK = 7
ROADS = [(-420, -30, 420, 30), (-26, -285, 26, 245), (-395, -285, 395, -245), (-395, 205, 395, 245), (-395, -285, -355, 245), (355, -285, 395, 245)]
def base():
    im = SAND.copy()
    layer(im, GREEN, lambda d: d.rounded_rectangle(bx(*RUG), 40, fill=255))
    layer(im, GRASS, lambda d: d.rounded_rectangle(bx(-412, -312, 412, 312), 34, fill=255))
    layer(im, CREAM, lambda d: d.rectangle(bx(-412, 250, 412, 305), fill=255))
    layer(im, WATER, lambda d: d.rectangle(bx(-412, 257, 412, 299), fill=255))
    def paths(g):
        return lambda d: ([d.rectangle(bx(a - g, b - g, c + g, e + g), fill=255) for a, b, c, e in ROADS], d.ellipse(bx(-172 - g, -172 - g, 172 + g, 172 + g), fill=255))
    layer(im, CREAM, paths(WALK)); layer(im, ROAD, paths(0))
    layer(im, CREAM, lambda d: d.ellipse(bx(-119, -119, 119, 119), fill=255)); layer(im, GRASS, lambda d: d.ellipse(bx(-112, -112, 112, 112), fill=255))
    d = ImageDraw.Draw(im)
    def dash(x0, z0, x1, z1):
        n = math.hypot(x1 - x0, z1 - z0); ux, uz = (x1 - x0) / n, (z1 - z0) / n; s = 8
        while s + 14 < n: d.line([*at(x0 + ux * s, z0 + uz * s), *at(x0 + ux * (s + 14), z0 + uz * (s + 14))], fill=(240, 196, 60), width=5); s += 28
    for l in [(-350, 0, -180, 0), (180, 0, 350, 0), (0, -240, 0, -180), (0, 180, 0, 204), (-350, -265, -30, -265), (30, -265, 350, -265), (-350, 225, -30, 225), (30, 225, 350, 225), (-375, -240, -375, -34), (-375, 34, -375, 200), (375, -240, 375, -34), (375, 34, 375, 200)]: dash(*l)
    for k in range(26):
        a, b = math.radians(k * 13.85), math.radians(k * 13.85 + 6); d.arc(bx(-145, -145, 145, 145), math.degrees(a), math.degrees(b), fill=(240, 196, 60), width=5)
    for x in (-345, 345, -36, 36):
        for z0, z1 in ((-30, 30), (-285, -245), (205, 245)):
            if abs(x) == 36 and z0 == -30: continue
            for z in range(z0 + 4, z1 - 2, 8): d.rectangle(bx(x - 5, z, x + 5, z + 4), fill=(238, 232, 220))
    return im
def shadow(im, box, px):
    m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).rounded_rectangle([box[0] + px, box[1] + px, box[2] + px, box[3] + px], 8, fill=110)
    im.paste(Image.new("RGB", (W, H), (20, 26, 14)), (0, 0), m.filter(ImageFilter.GaussianBlur(7)))
def put(im, crop, x, z, turns=0, px=0, round_=False):
    if turns: crop = crop.rotate(90 * turns, expand=True)
    X, Z = at(x, z); w, h = crop.size; X, Z = round(X - w / 2), round(Z - h / 2)
    if px: shadow(im, (X, Z, X + w, Z + h), px)
    m = Image.new("L", crop.size, 0 if round_ else 255)
    if round_: ImageDraw.Draw(m).ellipse([0, 0, w - 1, h - 1], fill=255)
    im.paste(crop, (X, Z), m); return X, Z, X + w, Z + h
def town():
    im = base(); fx, fz = SPOT["fan"]
    put(im, cut("fan", fx - 105, fz - 105, fx + 105, fz + 105), 0, 0, round_=True)
    dx, dz = SPOT["desk"]
    desk = cut("desk", dx - 167, dz - 104, dx + 167, dz + 118)
    for side in (-1, 1): put(im, desk, side * 552, 0, 1 if side < 0 else 3, 10)
    dice = random.Random(4); tree, orange = [pic("jenga-tower").crop(b) for b in ((731, 297, 767, 333), (901, 250, 929, 278))]
    for x, z, t in [(x * m, z, t) for m in (-1, 1) for x, z, t in ((334, -60, 1), (334, -110, 2), (210, -165, 0), (186, 50, 2), (222, 62, 0), (170, 130, 0), (205, 180, 1), (150, 178, 2), (215, 120, 1), (402, -160, 0), (402, 90, 1))]:
        put(im, (tree, tree, orange)[t], x, z, round_=True)
    for n, (x, z, r) in TOWN.items():
        f = FOOT[n]; g = 0 if n in ("block-arch", "pencil-case-bridge") else 3
        if n == "block-arch": c = cut(n, f[0] + 2, f[1] + 5, f[2] - 2, f[3] - 6)
        else: c = cut(n, f[0] - g, f[1] - g, f[2] + g, f[3] + g)
        put(im, c, x, z, r, round(HIGH[n] / 22))
    d = ImageDraw.Draw(im) # the monorail along the north street, wall to wall
    for w, c in ((20, (70, 62, 52)), (14, (226, 208, 176))): d.line([*at(-760, -265), *at(760, -265)], fill=c, width=w)
    for x in range(-700, 701, 100): d.ellipse(bx(x - 7, -272, x + 7, -258), fill=(214, 194, 150), outline=(120, 100, 70))
    for k, x in enumerate((-250, -196, -142)): d.rounded_rectangle(bx(x, -275, x + 50, -255), 10, fill=(250, 246, 236), outline=(200, 40, 36), width=5)
    for s in (-1, 1): d.rectangle(bx(min(s * 760, s * 738), -295, max(s * 760, s * 738), -235), fill=(120, 84, 52)); d.rectangle(bx(min(s * 760, s * 742), -285, max(s * 760, s * 742), -245), fill=(30, 24, 20))
    d.rectangle([0, 0, W - 1, H - 1], outline=(150, 116, 78), width=16)
    return im
def font(n): return ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", n)
def tag(d, text, x, z, n=34, fill=(255, 255, 255), back=(28, 30, 36)):
    X, Z = at(x, z); f = font(n); b = d.multiline_textbbox((X, Z), text, font=f, anchor="mm", align="center", spacing=4)
    d.rounded_rectangle([b[0] - 12, b[1] - 8, b[2] + 12, b[3] + 8], 10, fill=back); d.multiline_text((X, Z), text, font=f, fill=fill, anchor="mm", align="center", spacing=4)
def arrow(d, pts, col, w=12, head=True):
    p = [at(*q) for q in pts]; d.line(p, fill=(255, 255, 255), width=w + 8, joint="curve"); d.line(p, fill=col, width=w, joint="curve")
    if head:
        (a, b), (c, e) = p[-2], p[-1]; t = math.atan2(e - b, c - a); s = 34
        d.polygon([(c + s * math.cos(t), e + s * math.sin(t)), (c + s * .8 * math.cos(t + 2.2), e + s * .8 * math.sin(t + 2.2)), (c + s * .8 * math.cos(t - 2.2), e + s * .8 * math.sin(t - 2.2))], fill=col, outline=(255, 255, 255))
if __name__ == "__main__":
    im = town(); plan = im.copy(); d = ImageDraw.Draw(plan)
    for t, x, z in [("Your desk", -552, 140), ("The other desk", 552, 140), ("Fan", 0, 0), ("Monorail", -330, -300), ("River", -200, 278), ("Arch:\nfly through", 0, -140), ("Pencil-case bridge:\nfly under", 0, 172),
                    ("Tissue boxes\n280 high", -236, -88), ("Tape roll 270:\nfly through", 240, -88), ("Juice cartons\n260", -126, -204), ("Wood blocks\n240", 104, -202), ("Milk carton\n216", -294, 122), ("Crayon box\n215", 292, 122), ("Tape depot 90", -283, -194), ("Chalk box 60", 292, -194)]: tag(d, t, x, z, 28)
    # how big: the small room laid on the big one
    ox, oz, k = 1150, 1408, 0.13
    plan.resize((2280, 1290), Image.LANCZOS).save(HERE / "plan.jpg", quality=90)
    route = im.copy(); d = ImageDraw.Draw(route); RED, BLUE = (222, 48, 40), (24, 96, 220)
    arc = lambda cx, cz, r, a, b: [(cx + r * math.cos(math.radians(t)), cz + r * math.sin(math.radians(t))) for t in (range(a, b, 6) if b > a else range(a, b, -6))]
    ONE, TWO = (24, 96, 220), (236, 110, 16) # first lap: balloons; second lap: from the fan to home
    first = [(-400, 0), (250, 0)] + arc(250, -132, 132, 90, -90) + [(-250, -264)] + arc(-250, -132, 132, 270, 90) + [(-120, 0)]
    second = [(60, 0), (170, 0)] + arc(170, 125, 125, -90, 90) + [(-270, 250)] + arc(-270, 145, 105, 90, 180) + [(-376, 62)]
    far = lambda q: sum(math.dist(u, v) for u, v in zip(q, q[1:])); print("seconds at 116 studs/s: laps", round((150 + far(first)) / 116), round((180 + far(second)) / 116))
    arrow(d, first, ONE); arrow(d, second, TWO)
    for x, z in ((120, 0), (382, -132), (40, -264)): d.ellipse(bx(x - 13, z - 13, x + 13, z + 13), fill=RED, outline=(255, 255, 255), width=5)
    d.ellipse(bx(-425, -45, -335, 45), outline=(255, 214, 40), width=14)
    X, Z = at(20, 250); d.polygon([(X - 36, Z), (X + 26, Z - 24), (X + 12, Z), (X + 26, Z + 24)], fill=RED, outline=(255, 255, 255))
    for t, x, z in [("1  Pop three balloons", 250, -300), ("2  The fan throws you up", 0, 52), ("3  Boost after the red plane", 300, 58), ("4  Missile locks: boom!", 20, 296), ("5  Touch the ring: home", -500, -120)]: tag(d, t, x, z, 36)
    route.resize((2280, 1290), Image.LANCZOS).save(HERE / "route.jpg", quality=90)
    # the same scale: today's room and the small one
    K = .55; BW, BH = int(2800 * K), int(2200 * K); sw, sh = int(1520 * K), int(860 * K)
    size = Image.new("RGB", (BW + sw + 90, BH + 110), (28, 30, 36)); d = ImageDraw.Draw(size)
    big = SAND.resize((BW, BH)); r = Image.open(ROOT / "assets/rug/playmat-v4-preview.png").convert("RGB").resize((int(2000 * K), int(1400 * K))); big.paste(r, ((BW - r.width) // 2, (BH - r.height) // 2))
    e = ImageDraw.Draw(big)
    for x in (-1125, -675, -225, 225, 675, 1125):
        for z in (-850, 850): e.rectangle([(x - 165 + 1400) * K, (z - 105 + 1100) * K, (x + 165 + 1400) * K, (z + 105 + 1100) * K], fill=(214, 176, 120), outline=(120, 90, 56), width=3)
    size.paste(big, (30, 80)); size.paste(im.resize((sw, sh), Image.LANCZOS), (BW + 60, 80 + (BH - sh) // 2))
    d.text((30, 22), "Today's room: 12 desks", font=font(38), fill=(255, 255, 255)); d.text((BW + 60, 22 + (BH - sh) // 2), "The small one: 2 desks, a fifth of the floor", font=font(32), fill=(255, 255, 255))
    size.save(HERE / "size.jpg", quality=88)
