# The Mission Planner overlay put together from the cut pieces the way the game will, at the approved concept's
# places (concept pixels x S), beside the concept, for Alan's look before any upload.
# Fixes over the raw pieces (handoff 2026-12-04): green label leaned from olive to the concept's fresher green; the
# cream nub above "Mission" removed (its i dot kept on the paper); "Earn 4,000 Paper" pays Paper so it shows the Paper
# icon, not a chest; the days row is shorter so the weekly rows get the room.
import numpy as np
from PIL import Image, ImageDraw, ImageFont

S = 2
CW, CH = 1672, 941
UI = "../../../assets/ui/"
FONT = "../../profile-sheet/fonts/Kalam-Bold.ttf"
INK, CREAM = (40, 30, 24), (255, 248, 232)
P = {n: Image.open(f"pieces/{n}.png").convert("RGBA") for n in
     ["book", "title", "rowA", "rowB", "rowC", "labelGreen", "labelCream", "swapTab", "claimPaper", "daysGrid",
      "tickBox", "tick", "circle"]}
BAR = {n: Image.open(f"../../profile-sheet/piece-{n}.png").convert("RGBA") for n in ["barEmpty", "barFill", "barOutline"]}
star = Image.open(UI + "results/ready/gold-star.png").convert("RGBA")
paperIcon = Image.open(UI + "shop/ready/icon-paper-small.png").convert("RGBA")
boxRed = Image.open(UI + "mainmenu/ready/box-red.png").convert("RGBA")
atlas = Image.open(UI + "hangarshelf/chests/classroom-chests.png").convert("RGBA")
CHESTS = {"sticker": atlas.crop((512, 0, 1024, 512)), "blue_ribbon": atlas.crop((0, 512, 512, 1024))}

# --- fixes on the pieces ---------------------------------------------------------------------------------------
def fresher_green(img):
    a = np.array(img).astype(float)
    m = a[:, :, 3] > 200
    mean = a[m][:, :3].mean(0)
    target = np.array([178, 206, 120])  # the concept's label: a lighter, cooler crayon green than the olive cut
    a[:, :, :3] = np.clip(a[:, :, :3] * (target / mean), 0, 255)
    return Image.fromarray(a.round().astype(np.uint8))

def no_nub(img):
    """The i of "Mission" had its dot on a cream disc poking above the paper. Paper from just left fills the disc's
    place; the dot goes back 10 px lower, on the paper."""
    a = np.array(img)
    dot = a[40:70, 766:798].copy()
    dark = dot[:, :, :3].mean(2) < 110
    a[0:78, 757:806] = a[0:78, 707:756]
    region = a[50:80, 766:798]
    region[dark] = dot[dark]
    return Image.fromarray(a)

P["labelGreen"] = fresher_green(P["labelGreen"])
P["title"] = no_nub(P["title"])

# --- helpers ----------------------------------------------------------------------------------------------------
def fit(img, w=None, h=None):
    if w and h:
        return img.resize((round(w), round(h)), Image.LANCZOS)
    if w:
        return img.resize((round(w), round(img.height * w / img.width)), Image.LANCZOS)
    return img.resize((round(img.width * h / img.height), round(h)), Image.LANCZOS)

def shadow(im, pos, off=(4, 6), blur=4, strength=0.72):
    """Soft shadow down-right under a paper, so the layers read as stacked (Alan 2026-12-04)."""
    from PIL import ImageFilter
    pad = blur * 3 * S
    m = Image.new("L", (im.width + 2 * pad, im.height + 2 * pad), 0)
    m.paste(im.split()[3], (pad, pad))
    m = m.filter(ImageFilter.GaussianBlur(blur * S)).point(lambda v: round(v * strength))
    sh = Image.new("RGBA", m.size, (35, 22, 12, 0))
    sh.putalpha(m)
    out.alpha_composite(sh, (pos[0] - pad + off[0] * S, pos[1] - pad + off[1] * S))

def put(img, x, y, w=None, h=None, shade=False):
    """Concept coordinates; scaled to w (or h) keeping its shape, never squashed. h with w: a paper made shorter by
    taking a band out of its middle. Returns the paper's own box (concept pixels) for centring words on it."""
    im = cut_middle(img, w, h) if (w and h) else fit(img, w and w * S, h and h * S)
    pos = (round(x * S), round(y * S))
    if shade:
        shadow(im, pos)
    out.alpha_composite(im, pos)
    l, t, r, b = im.split()[3].point(lambda v: 255 if v > 128 else 0).getbbox()
    return ((pos[0] + l) / S, (pos[1] + t) / S, (pos[0] + r) / S, (pos[1] + b) / S)

def inset(box, dx, dy=None):
    dy = dx if dy is None else dy
    return (box[0] + dx, box[1] + dy, box[2] - dx, box[3] - dy)

def cut_middle(img, w, h):
    """Paper slip made shorter without squashing: scaled to width, then a band out of the middle (torn top and
    bottom edges kept)."""
    im = fit(img, w * S)
    H = round(h * S)
    if im.height <= H:
        return im
    top = H // 2
    out_ = Image.new("RGBA", (im.width, H))
    out_.paste(im.crop((0, 0, im.width, top)), (0, 0))
    out_.paste(im.crop((0, im.height - (H - top), im.width, im.height)), (0, top))
    return out_

def three_slice(img, w, h):
    """Bar piece made longer with its rounded ends kept: ends scaled with the height, middle stretched."""
    k = h / img.height
    end = round(img.height * 1.1)
    L, R = img.crop((0, 0, end, img.height)), img.crop((img.width - end, 0, img.width, img.height))
    M = img.crop((end, 0, img.width - end, img.height))
    e = round(end * k)
    out_ = Image.new("RGBA", (round(w), round(h)))
    out_.paste(L.resize((e, round(h)), Image.LANCZOS), (0, 0))
    out_.paste(M.resize((round(w) - 2 * e, round(h)), Image.LANCZOS), (e, 0))
    out_.paste(R.resize((e, round(h)), Image.LANCZOS), (round(w) - e, 0))
    return out_

def bar(x, y, w, h, share):
    """The profile card's crayon bar: outline 640x62, fill 626x59 at (7, 2)."""
    k = h / 62
    ow, oh = w * S, h * S
    empty = BAR["barEmpty"].crop((18, 18, 18 + 640, 18 + 62))  # the empty bar's cream inside, shadow trimmed
    out.alpha_composite(three_slice(empty, ow, oh), (round(x * S), round(y * S)))
    fw = round(626 * ow / 640 * share)
    if fw > 0:
        fill = BAR["barFill"].resize((round(626 * ow / 640), round(59 * k * S)), Image.LANCZOS).crop((0, 0, fw, round(59 * k * S)))
        out.alpha_composite(fill, (round(x * S + 7 * ow / 640), round(y * S + 2 * k * S)))
    out.alpha_composite(three_slice(BAR["barOutline"], ow, oh), (round(x * S), round(y * S)))

def words(text, box, size, align="left", loud=True, ink=INK):
    x0, y0, x1, y1 = [v * S for v in box]
    size *= S
    while True:
        font = ImageFont.truetype(FONT, size)
        l, t, r, b = font.getbbox(text)
        if (r - l <= x1 - x0 and b - t <= y1 - y0) or size <= 12:
            break
        size -= 1
    x = x0 - l if align == "left" else x1 - r if align == "right" else (x0 + x1 - (r - l)) / 2 - l
    y = (y0 + y1 - (b - t)) / 2 - t
    d = ImageDraw.Draw(out)
    if loud:
        d.text((x, y), text, font=font, fill=ink, stroke_width=max(2, round(size * 0.11)), stroke_fill=CREAM)
        d.text((x, y), text, font=font, fill=ink, stroke_width=max(1, round(size * 0.035)), stroke_fill=ink)
    else:
        d.text((x, y), text, font=font, fill=ink)

def lines(texts, box, size, loud=False):
    """Two or more lines centred together on their paper, each line centred."""
    x0, y0, x1, y1 = box
    n = len(texts)
    step = (y1 - y0) / n
    for i, t in enumerate(texts):
        words(t, (x0, y0 + step * i, x1, y0 + step * (i + 1)), size, "center", loud)

def chest(kind, x, y, w):
    put(CHESTS[kind], x, y, w)

# --- the overlay over the menu board, dimmed ----------------------------------------------------------------------
board = Image.open("menu-board.jpg").convert("RGBA")
bh = CH * S  # fill the height (the menu board is wider than this screen), sides cut off
board = board.resize((round(board.width * bh / board.height), bh), Image.LANCZOS)
out = Image.new("RGBA", (CW * S, CH * S), (60, 40, 25, 255))
out.alpha_composite(board, (-(board.width - CW * S) // 2, 0))
out.alpha_composite(Image.new("RGBA", out.size, (0, 0, 0, 120)))

put(P["book"], 125, 100, 1475, shade=True)
put(P["title"], 398, -8, 870, shade=True)
xb = put(boxRed, 1466, 70, 86, shade=True)
words("X", inset(xb, 14), 60, "center", loud=True)

# left page: Today
lab = put(P["labelGreen"], 176, 154, 258, 94, shade=True)
words("Today", inset(lab, 22, 12), 64, "center")
lab = put(P["labelCream"], 446, 178, 338, 76, shade=True)
words("New missions in 22 h 29 m", inset(lab, 12, 10), 36, "center", loud=False)
DAILY = [
    ("rowA", 292, "Fold 12 planes", 4 / 12, "4 / 12", "100 Paper + 150 XP", "swap", "free"),
    ("rowB", 486, "Deal 3,600 damage", 1, "3,600 / 3,600", None, "claim", None),
    ("rowC", 652, "Earn 850 Paper in one match", 0, "0 / 1", "300 Paper + 400 XP", "swap", "free"),
]
for piece, y, goal, share, count, reward, button, price in DAILY:
    put(P[piece], 168, y, 604, shade=True)
    put(P["tickBox"], 188, y + 40, 48)
    if share >= 1:
        put(P["tick"], 186, y + 30, 62)
    words(goal, (256, y + 20, 640, y + 64), 34)
    bw_ = 250 if share >= 1 else 276
    bar(255, y + 78, bw_, 34, share)
    words(count, (255 + bw_ + 10, y + 78, 640, y + 112), 26, "left", loud=False)
    if reward:
        words(reward, (260, y + 118, 640, y + 152), 27, "left", loud=False)
    if button == "swap":
        tab = put(P["swapTab"], 646, y + 46, 116, shade=True)
        lines(["Swap", price], (tab[0] + 14, tab[1] + 13, tab[2] - 14, tab[3] - 5), 25)
    else:
        tab = put(P["claimPaper"], 650, y + 42, 118, shade=True)
        words("Claim!", inset(tab, 12, 14), 30, "center")

# right page: This week
lab = put(P["labelGreen"], 858, 150, 312, 94, shade=True)
words("This week", inset(lab, 22, 12), 60, "center")
GRID = (892, 254, 612)  # the drawn calendar kept in its own shape (Alan 2026-12-04: squashed looked stupid)
gb = put(P["daysGrid"], *GRID)
LINES = [10, 124, 230, 334, 437, 544, 648, 761]  # the drawn grid's own lines (piece pixels of 772): cells follow them
edge = [GRID[0] + v * GRID[2] / 772 for v in LINES]
for i, day in enumerate(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]):
    x0, x1 = edge[i], edge[i + 1]
    words(day, (x0 + 6, gb[1] + 8, x1 - 6, gb[1] + 50), 32, "center", loud=False)
    if i < 3:
        put(star, (x0 + x1) / 2 - 20, gb[1] + 54, 40)
cw = edge[4] - edge[3] - 14
put(P["circle"], edge[3] + 7, gb[1] + 29 - cw * 137 / 210 / 2, cw)

WEEKLY = [
    ("rowA", 0, "Earn 4,000 Paper", 0.3, "1,200 / 4,000", "paper", "2,000 Paper", "500 Paper"),
    ("rowB", 1, "Hit 6 paper targets in Free-for-all matches", 2 / 6, "2 / 6", "sticker", "Sticker chest", "750 Paper"),
    ("rowC", 2, "In 7 matches, fold 9 planes", 3 / 7, "3 / 7 matches", "sticker", "Sticker chest + 2,000 Paper", "1,250 Paper"),
    ("rowA", 3, "Finish 15 daily missions", 9 / 15, "9 / 15", "blue_ribbon", "Blue Ribbon chest", None),
]
TOP = gb[3] + 6  # the missions start under the taller calendar
for piece, i, goal, share, count, icon, reward, price in WEEKLY:
    y = TOP + i * 115
    put(P[piece], 866, y, 676, 112, shade=True)
    words(goal, (902, y + 18, 1360 if price else 1510, y + 46), 27)
    bar(904, y + 52, 280, 20, share)
    words(count, (1196, y + 47, 1360, y + 73), 23, "left", loud=False)
    if icon == "paper":
        put(paperIcon, 904, y + 72, 38)
    else:
        chest(icon, 904, y + 73, 36)
    words(reward, (950, y + 75, 1360, y + 101), 24, "left", loud=False)
    if price:
        tab = put(P["swapTab"], 1374, y + 18, 128, shade=True)
        lines(["Swap", price], (tab[0] + 12, tab[1] + 15, tab[2] - 12, tab[3] - 5), 24)
lab = put(P["labelCream"], 1004, TOP + 4 * 115 + 2, 390, 64, shade=True)
words("New missions in 3 days 22 h", inset(lab, 16, 10), 31, "center", loud=False)

game = out.convert("RGB")
game.save("preview-planner-2x.png")
concept = Image.open("planner-1-swaps.png").convert("RGB")
side = Image.new("RGB", (CW * 2 + 20, CH + 60), (255, 255, 255))
side.paste(concept, (0, 60))
side.paste(game.resize((CW, CH), Image.LANCZOS), (CW + 20, 60))
d = ImageDraw.Draw(side)
f = ImageFont.truetype(FONT, 40)
d.text((20, 6), "Approved concept", font=f, fill=INK)
d.text((CW + 40, 6), "Built from the cut pieces (preview)", font=f, fill=INK)
side.save("preview-vs-concept.jpg", quality=90)
