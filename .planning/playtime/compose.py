"""Assembled preview of the Treasure Map and the chest's choice, at the game's sheet size (1920x1080), from Codex's
raw pieces (assets/ui/playtime/raw) and art the game already loads. Not game code: a picture for Alan before upload.
    python compose.py            -> map.png, map-full.png, chest.png, wheel.png in this folder
"""
import glob, math, os
from PIL import Image, ImageDraw, ImageFont, ImageChops

ROOT = "D:/FlyFightPaper/"
OUT = ROOT + ".planning/playtime/"
RAW = ROOT + "assets/ui/playtime/raw/"
FONT = glob.glob(os.path.expandvars("$LOCALAPPDATA/Roblox/Versions/*/content/fonts/Kalam-Regular.ttf"))[0]
W, H = 1920, 1080
INK, CREAM = (40, 30, 24), (255, 248, 232)
MINT = (96, 170, 153)  # the shop's picture-circle tint (design-theory 1.2)
GREY = (184, 196, 210)  # a big stop not reached yet: the same greying as the small ones
AHEAD = (168, 196, 204)  # an unreached stop's circle: paler and greyer, still solid so the path stays hidden


def art(name):
    screen, piece = name.split("/")
    return Image.open(f"{ROOT}assets/ui/{screen}/ready/{piece}.png").convert("RGBA")


def raw(name, trim=True):
    image = Image.open(RAW + name + ".png").convert("RGBA")
    return image.crop(image.getchannel("A").getbbox()) if trim else image


def fit(image, w, h):
    s = min(w / image.width, h / image.height)
    return image.resize((max(1, round(image.width * s)), max(1, round(image.height * s))), Image.LANCZOS)


def tint(image, color):
    """ImageColor3: multiplies the picture."""
    r, g, b, a = image.split()
    solid = Image.new("RGB", image.size, color)
    return Image.merge("RGBA", (*ImageChops.multiply(Image.merge("RGB", (r, g, b)), solid).split(), a))


def fade(image, amount):
    """ImageTransparency: amount 0 = solid."""
    r, g, b, a = image.split()
    return Image.merge("RGBA", (r, g, b, a.point(lambda v: round(v * (1 - amount)))))


def put(sheet, image, cx, cy, w=None, h=None, turn=0, stretch=False):
    """Centred on (cx, cy); kept in shape inside w x h unless stretch."""
    if w:
        image = image.resize((round(w), round(h)), Image.LANCZOS) if stretch else fit(image, w, h)
    if turn:
        image = image.rotate(-turn, Image.BICUBIC, expand=True)
    sheet.alpha_composite(image, (round(cx - image.width / 2), round(cy - image.height / 2)))
    return image.size


def font_for(size):
    f = ImageFont.truetype(FONT, 100)
    a, d = f.getmetrics()
    return ImageFont.truetype(FONT, max(4, round(size * 100 / (a + d))))


def words(sheet, text, cx, cy, size, color=INK, loud=False, black=False, turn=0):
    """PaperUI.words: Kalam Bold stands in as Regular with a stroke of its own colour."""
    f = font_for(size)
    a, d = f.getmetrics()
    wide = f.getlength(text)
    bold = size * 0.012
    heavy = size * (0.03 if size >= 40 else 0.018) if loud else 0
    edge = heavy + max(2, size * 0.07) if loud else 0
    edge_color = (0, 0, 0) if black else CREAM
    layer = Image.new("RGBA", (round(wide + size * 2), round((a + d) + size)), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(layer)
    x, base = layer.width / 2, layer.height / 2 - (a + d) / 2 + a
    if loud:
        d2.text((x, base), text, font=f, anchor="ms", fill=edge_color + (255,), stroke_width=round(edge + bold), stroke_fill=edge_color + (255,))
    d2.text((x, base), text, font=f, anchor="ms", fill=color + (255,), stroke_width=max(1, round(heavy + bold)), stroke_fill=color + (255,))
    put(sheet, layer, cx, cy, turn=turn)
    return wide


def board():
    sheet = Image.new("RGBA", (W, H))
    for i, (x, y) in enumerate([(0, 0), (960, 0), (0, 540), (960, 540)]):
        sheet.alpha_composite(art(f"mainmenu/bg-{i + 1}"), (x, y))
    return sheet


def tick(size):
    """A green crayon tick (the game has a loaded check piece; this stands in for it)."""
    s = size * 4
    image = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(image)
    pts = [(s * .12, s * .55), (s * .40, s * .82), (s * .90, s * .18)]
    d.line(pts, fill=(255, 255, 255, 255), width=round(s * .30), joint="curve")
    d.line(pts, fill=(40, 170, 60, 255), width=round(s * .18), joint="curve")
    return image.resize((size, size), Image.LANCZOS)


# ---------------------------------------------------------------- the map
SMALL = {"paper": "shop/icon-paper-small", "xp": "shop/icon-clock-star", "paper2x": "shop/icon-clock-paper"}
STOPS = [  # (x, y, kind, label, big landmark, time); the path runs from the top left to the chest at the bottom right
    (560, 330, "paper", "100 Paper", None, None), (755, 330, "xp", "5 min 2x XP", None, None),
    (950, 330, "paper", "100 Paper", None, None), (1180, 330, "paper2x", "15 min 2x Paper", "landmark-lighthouse", "30 min"),
    (1410, 330, "paper", "150 Paper", None, None),
    (1480, 575, "xp", "5 min 2x XP", None, None), (1270, 575, "paper", "150 Paper", None, None),
    (1020, 575, "paper", "400 Paper", "landmark-island", "1 h"), (770, 575, "paper", "200 Paper", None, None),
    (560, 575, "xp", "5 min 2x XP", None, None),
    (470, 820, "paper", "200 Paper", None, None), (690, 820, "xp", "30 min 2x XP", "landmark-bridge", "1 h 30"),
    (905, 820, "paper", "250 Paper", None, None), (1100, 820, "xp", "5 min 2x XP", None, None),
    (1295, 820, "paper", "250 Paper", None, None), (1530, 808, "chest", "Treasure chest", "chest", "2 h"),
]
START = (370, 330)
CONTROL = [START] + [(s[0], s[1]) for s in STOPS[:5]] + [(1570, 330), (1650, 395), (1650, 510), (1580, 575)] \
    + [(s[0], s[1]) for s in STOPS[5:10]] + [(420, 575), (345, 640), (345, 755), (400, 820)] + [(s[0], s[1]) for s in STOPS[10:]]
BIG = {"landmark-lighthouse": (140, 196, -22), "landmark-island": (232, 176, -8), "landmark-bridge": (232, 150, -2)}  # w, h, lift


def spline(points, step=3):
    """Catmull-Rom through the control points, resampled every `step` pixels."""
    dense = []
    p = [points[0]] + points + [points[-1]]
    for i in range(1, len(p) - 2):
        p0, p1, p2, p3 = p[i - 1], p[i], p[i + 1], p[i + 2]
        for t in [k / 40 for k in range(40)]:
            t2, t3 = t * t, t * t * t
            dense.append(tuple(0.5 * ((2 * p1[a]) + (-p0[a] + p2[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t2
                                      + (-p0[a] + 3 * p1[a] - 3 * p2[a] + p3[a]) * t3) for a in (0, 1)))
    dense.append(points[-1])
    out, carry = [dense[0]], 0.0
    for a, b in zip(dense, dense[1:]):
        seg = math.dist(a, b)
        while carry + seg >= step:
            f = (step - carry) / seg
            a = (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)
            out.append(a)
            seg, carry = math.dist(a, b), 0.0
        carry += seg
    return out


def along(path, point):
    return min(range(len(path)), key=lambda i: math.dist(path[i], point))


def crayon(color, size):
    fill = Image.open(RAW + "crayon-fill.png").convert("L").resize(size, Image.LANCZOS)
    mean = sum(fill.resize((8, 8)).tobytes()) / 64
    layers = [fill.point(lambda v, c=c: max(0, min(255, round(c * (0.55 + 0.45 * v / mean))))) for c in color]
    return Image.merge("RGB", layers)


def draw_path(sheet, path, done):
    """Behind you: a solid strip of teal paper. Ahead: dark blue dashes."""
    mask = Image.new("L", (W * 2, H * 2), 0)
    d = ImageDraw.Draw(mask)
    d.line([(x * 2, y * 2) for x, y in path[:done + 1]], fill=255, width=40, joint="curve")
    for x, y in (path[0], path[done]):
        d.ellipse((x * 2 - 20, y * 2 - 20, x * 2 + 20, y * 2 + 20), fill=255)
    mask = mask.resize((W, H), Image.LANCZOS)
    sheet.paste(crayon((38, 170, 180), (W, H)), (0, 0), mask)
    dash = Image.new("L", (W * 2, H * 2), 0)
    d = ImageDraw.Draw(dash)
    i = done + 8
    while i + 6 < len(path):  # 18 px of dash, 15 px of gap
        d.line([(x * 2, y * 2) for x, y in path[i:i + 7]], fill=255, width=20, joint="curve")
        i += 11
    dash = dash.resize((W, H), Image.LANCZOS)
    sheet.paste(crayon((52, 78, 150), (W, H)), (0, 0), dash)


def label(sheet, text, cx, cy, size, dim=0.0, color=CREAM):
    f = font_for(size)
    w = f.getlength(text) + size * 1.5
    paper = tint(art("shop/sticker-white"), color).resize((round(w), round(size * 1.95)), Image.LANCZOS)
    put(sheet, paper if dim == 0 else tint(paper, (226, 232, 238)), cx, cy)
    words(sheet, text, cx, cy + size * 0.02, size, color=INK if dim == 0 else (66, 62, 70))
    return w


def flag(sheet, text, cx, cy, size=30):
    f = font_for(size)
    w = f.getlength(text) + size * 1.4
    put(sheet, art("shop/tab-yellow").resize((round(w), round(size * 1.8)), Image.LANCZOS), cx, cy, turn=-4)
    words(sheet, text, cx, cy + 1, size, turn=-4)


def stop(sheet, spec, state, circle_tint):
    x, y, kind, text, big, time = spec
    ahead = state == "ahead"
    if big == "chest":
        put(sheet, tint(raw("x-mark"), GREY) if ahead else raw("x-mark"), x, y + 14, 236, 236)
        put(sheet, tint(raw("chest-closed"), GREY) if ahead else raw("chest-closed"), x, y - 8, 204, 204)
        spot = (x - 96, y - 108)
        label(sheet, text, x, y + 122, 28, dim=0.5 if ahead else 0)
        star, burst, check = (x - 104, y + 60), spot, (x + 104, y + 56)
    elif big:
        w, h, lift = BIG[big]
        put(sheet, tint(raw(big), GREY) if ahead else raw(big), x, y + lift, w, h)
        spot = (x + w / 2 + 26, y + lift - h / 2 + 14)
        label(sheet, text, x, y + 106, 28, dim=0.5 if ahead else 0)
        star, burst, check = (x - w / 2 - 6, y + 52), (spot[0] - 8, spot[1] + 10), (x + w / 2 + 8, y + 52)
    else:
        put(sheet, tint(art("shop/circle-pale"), AHEAD if ahead else circle_tint), x, y, 116, 116)
        put(sheet, fade(art(SMALL[kind]), 0.45 if ahead else 0), x, y, 88, 82)
        label(sheet, text, x, y + 88, 27, dim=0.5 if ahead else 0)
        spot = None
        star, burst, check = (x - 46, y + 36), (x, y - 96), (x + 46, y + 38)
    if spot and state != "ready":  # the time tag gives way to "Open!" once the stop is reached
        flag(sheet, time, spot[0], spot[1])
    if state in ("opened", "ready"):
        put(sheet, art("results/gold-star"), star[0], star[1], 52, 52, turn=-10)
    if state == "opened":
        put(sheet, tick(54), check[0], check[1])
    if state == "ready":
        put(sheet, art("shop/burst-new"), burst[0], burst[1], 128, 92, turn=-8)
        words(sheet, "Open!", burst[0], burst[1] + 2, 30, turn=-8)


def map_screen(circle_tint=MINT, reached=5, opened=3, toward=0.44, name="map"):
    sheet = board()
    put(sheet, raw("map-sheet"), 960, 556, 1500, 964, stretch=True)
    put(sheet, art("ingame/tape-label"), 960, 80, 400, 56, turn=-1.5)
    words(sheet, "Treasure Map", 560, 150, 76, loud=True)
    if reached < 16:
        words(sheet, "Next stop in 4:12", 1345, 152, 44)
    put(sheet, art("shop/close"), 1630, 148, 78, 78)
    path = spline(CONTROL)
    marks = [along(path, START)] + [along(path, (s[0], s[1])) for s in STOPS]
    here = round(marks[reached] + (marks[reached + 1] - marks[reached]) * toward) if reached < 16 else marks[16]
    draw_path(sheet, path, here)
    put(sheet, raw("start-flag"), START[0], START[1] - 40, 110, 130)
    label(sheet, "Start", START[0], START[1] + 62, 30)
    for n, spec in enumerate(STOPS, 1):
        stop(sheet, spec, "opened" if n <= opened else "ready" if n <= reached else "ahead", circle_tint)
    if reached < 16:
        a, b = path[max(0, here - 4)], path[min(len(path) - 1, here + 4)]
        heading = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        put(sheet, art("mainmenu/plane"), path[here][0], path[here][1] - 6, 104, 90, turn=heading + 32)
    words(sheet, "A new map every day.", 960, 992, 32)
    sheet.convert("RGB").save(OUT + name + ".png")
    return sheet


# ---------------------------------------------------------------- the wheel
CHEST_TILE = {"sticker": (512, 0), "blue_ribbon": (0, 512), "golden_star": (512, 512)}
SLICES = [  # clockwise from the top; angles are the chances (weight / 100 * 360)
    ("paper3000", 30, (250, 160, 60)), ("golden_star", 2, (255, 208, 40)), ("boosts", 27, (110, 200, 92)),
    ("blue_ribbon", 6, (74, 142, 232)), ("sticker", 25, (172, 112, 226)), ("paper5000", 10, (240, 106, 122)),
]


def chest_icon(base):
    atlas = Image.open(ROOT + "assets/ui/hangarshelf/chests/classroom-chests.png").convert("RGBA")
    x, y = CHEST_TILE[base]
    tile = atlas.crop((x, y, x + 512, y + 512))
    return tile.crop(tile.getchannel("A").getbbox())


def wheel():
    size, c, radius = 1024, 512, 384
    image = raw("wheel-plate", trim=False).copy()
    start = -90 - SLICES[0][1] * 1.8  # the first slice sits centred under the pointer
    big = 4
    for key, weight, color in SLICES:
        sweep = weight * 3.6
        mask = Image.new("L", (size * big, size * big), 0)
        gap = 0.2
        ImageDraw.Draw(mask).pieslice(((c - radius) * big, (c - radius) * big, (c + radius) * big, (c + radius) * big),
                                      start + gap, start + sweep - gap, fill=235)
        mask = mask.resize((size, size), Image.LANCZOS)
        image.paste(crayon(color, (size, size)).rotate(start, Image.BICUBIC), (0, 0), mask)
        mid = math.radians(start + sweep / 2)
        turn = 0  # pictures stay upright: in the game they sit on the wheel and are turned back as it spins

        def at(picture, r, w, h, side=0.0):
            px = c + math.cos(mid) * r - math.sin(mid) * side
            py = c + math.sin(mid) * r + math.cos(mid) * side
            put(image, picture, px, py, w, h, turn=turn)

        if key == "paper3000": at(art("shop/icon-paper-small"), 228, 250, 196)
        elif key == "paper5000": at(art("shop/icon-paper-box"), 262, 168, 124)
        elif key == "boosts":
            at(art("shop/icon-clock-paper"), 236, 176, 132, side=-78)
            at(art("shop/icon-clock-star"), 236, 176, 132, side=78)
        elif key == "sticker": at(chest_icon("sticker"), 226, 236, 214)
        elif key == "blue_ribbon": at(chest_icon("blue_ribbon"), 286, 128, 120)
        elif key == "golden_star":
            pending = (chest_icon("golden_star"), mid)  # wider than its sliver: drawn last, on a white sticker, over the sliver
        start += sweep
    icon, mid = pending
    gx, gy = c + math.cos(mid) * 292, c + math.sin(mid) * 292
    put(image, art("shop/rays"), gx, gy, 196, 196)
    put(image, art("shop/circle-pale"), gx, gy, 132, 132)
    put(image, icon, gx, gy, 112, 104)
    put(image, raw("wheel-fastener"), c, c, 84, 84)
    image.save(OUT + "wheel.png")
    return image


# ---------------------------------------------------------------- the chest's choice
def button(sheet, text, cx, cy, w, h, size):
    put(sheet, art("shop/claim-green"), cx, cy, w, h, stretch=True)
    words(sheet, text, cx, cy + 2, size, color=(255, 255, 255), loud=True, black=True)


def chest_screen(background):
    sheet = background.copy()
    sheet.alpha_composite(Image.new("RGBA", (W, H), (26, 21, 29, round(255 * 0.72))))
    words(sheet, "Pick one!", 960, 56, 72, color=(255, 232, 90), loud=True, black=True)
    put(sheet, raw("chest-open"), 960, 928, 216, 216)
    # left: the sure Paper
    put(sheet, art("ingame/sticky-note"), 400, 470, 360, 378)
    put(sheet, art("shop/icon-paper-pile"), 400, 440, 236, 178)
    words(sheet, "3,000 Paper", 400, 576, 46)
    button(sheet, "Take", 400, 752, 240, 92, 50)
    # right: the sure boosts
    put(sheet, art("ingame/sticky-note"), 1520, 470, 360, 378)
    put(sheet, art("shop/icon-clock-paper"), 1444, 418, 150, 116)
    put(sheet, art("shop/icon-clock-star"), 1598, 418, 150, 116)
    words(sheet, "1 h 2x Paper", 1520, 530, 38)
    words(sheet, "+ 1 h 2x XP", 1520, 580, 38)
    button(sheet, "Take", 1520, 752, 240, 92, 50)
    # middle: the wheel
    put(sheet, wheel(), 960, 420, 548, 548)
    put(sheet, raw("wheel-pointer"), 960, 168, 78, 140)
    button(sheet, "Spin!", 960, 752, 300, 100, 58)
    put(sheet, art("shop/circle-pale"), 1262, 610, 70, 70)
    words(sheet, "?", 1262, 612, 50)
    put(sheet, art("shop/close"), 1630, 148, 78, 78)  # the usual corner; closing keeps the chest waiting on the map
    sheet.convert("RGB").save(OUT + "chest.png")


if __name__ == "__main__":
    map_screen()
    full = map_screen(reached=16, opened=15, name="map-full")
    chest_screen(full)
