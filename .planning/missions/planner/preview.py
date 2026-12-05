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

def put(img, x, y, w=None, h=None):
    """Concept coordinates; w/h in concept pixels (one given = keep the shape)."""
    im = fit(img, w and w * S, h and h * S)
    out.alpha_composite(im, (round(x * S), round(y * S)))
    return im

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

def chest(kind, x, y, w):
    put(CHESTS[kind], x, y, w)

# --- the overlay over the menu board, dimmed ----------------------------------------------------------------------
board = Image.open("menu-board.jpg").convert("RGBA")
bh = CH * S  # fill the height (the menu board is wider than this screen), sides cut off
board = board.resize((round(board.width * bh / board.height), bh), Image.LANCZOS)
out = Image.new("RGBA", (CW * S, CH * S), (60, 40, 25, 255))
out.alpha_composite(board, (-(board.width - CW * S) // 2, 0))
out.alpha_composite(Image.new("RGBA", out.size, (0, 0, 0, 120)))

put(P["book"], 125, 100, 1475)
put(P["title"], 398, -8, 870)
put(boxRed, 1462, 72, 92, 82)
words("X", (1462, 76, 1554, 150), 64, "center", loud=True)

# left page: Today
put(P["labelGreen"], 188, 166, 222)
words("Today", (204, 172, 396, 238), 56, "center")
put(P["labelCream"], 452, 194, 316)
words("New missions in 22 h 29 m", (468, 200, 754, 240), 25, "center", loud=False)
DAILY = [
    ("rowA", 292, "Fold 12 planes", 4 / 12, "4 / 12", "100 Paper + 150 XP", "swap", "free"),
    ("rowB", 486, "Deal 3,600 damage", 1, "3,600 / 3,600", None, "claim", None),
    ("rowC", 652, "Earn 850 Paper in one match", 0, "0 / 1", "300 Paper + 400 XP", "swap", "free"),
]
for piece, y, goal, share, count, reward, button, price in DAILY:
    put(P[piece], 168, y, 604)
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
        put(P["swapTab"], 646, y + 46, 116)
        words("Swap", (662, y + 60, 748, y + 86), 22, "center", loud=False)
        words(price, (662, y + 86, 748, y + 110), 22, "center", loud=False)
    else:
        put(P["claimPaper"], 650, y + 42, 118)
        words("Claim!", (668, y + 60, 752, y + 102), 30, "center")

# right page: This week
week = cut_middle(P["labelGreen"], 270, 72)  # trimmed like the slips, so it clears the days row
out.alpha_composite(week, (862 * S, 166 * S))
words("This week", (876, 168, 1118, 234), 50, "center")
GRID = (878, 244, 640, 84)  # shorter than the concept's 102 so the four rows below get the room
put(P["daysGrid"], *GRID)
LINES = [10, 124, 230, 334, 437, 544, 648, 761]  # the drawn grid's own lines (piece pixels of 772): cells follow them
edge = [GRID[0] + v * GRID[2] / 772 for v in LINES]
for i, day in enumerate(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]):
    x0, x1 = edge[i], edge[i + 1]
    words(day, (x0 + 6, 253, x1 - 6, 283), 25, "center", loud=False)
    if i < 3:
        put(star, (x0 + x1) / 2 - 14, 291, 28)
put(P["circle"], edge[3] + 12, 251, edge[4] - edge[3] - 24, 34)

WEEKLY = [
    ("rowA", 334, "Earn 4,000 Paper", 0.3, "1,200 / 4,000", "paper", "2,000 Paper", "500 Paper"),
    ("rowB", 450, "Hit 6 paper targets in Free-for-all matches", 2 / 6, "2 / 6", "sticker", "Sticker chest", "750 Paper"),
    ("rowC", 566, "In 7 matches, fold 9 planes", 3 / 7, "3 / 7 matches", "sticker", "Sticker chest + 2,000 Paper", "1,250 Paper"),
    ("rowA", 682, "Finish 15 daily missions", 9 / 15, "9 / 15", "blue_ribbon", "Blue Ribbon chest", None),
]
for piece, y, goal, share, count, icon, reward, price in WEEKLY:
    slip = cut_middle(P[piece], 676, 112)
    out.alpha_composite(slip, (round(866 * S), round(y * S)))
    words(goal, (892, y + 12, 1362 if price else 1520, y + 44), 27)
    bar(896, y + 48, 284, 22, share)
    words(count, (1192, y + 46, 1362, y + 72), 23, "left", loud=False)
    if icon == "paper":
        put(paperIcon, 898, y + 70, 42)
    else:
        chest(icon, 898, y + 70, 40)
    words(reward, (948, y + 74, 1362, y + 104), 24, "left", loud=False)
    if price:
        put(P["swapTab"], 1382, y + 16, 140)
        words("Swap", (1402, y + 32, 1502, y + 58), 22, "center", loud=False)
        words(price, (1402, y + 58, 1502, y + 84), 22, "center", loud=False)
put(P["labelCream"], 1002, 806, 390, 64)
words("New missions in 3 days 22 h", (1020, 814, 1376, 862), 28, "center", loud=False)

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
