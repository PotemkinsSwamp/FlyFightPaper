# Puts the cut pieces together the way the game will (2x game size, places measured on the concept), beside the
# concept card, for Alan's look before any upload. Words in Kalam Bold (the game's font), ink with a cream edge.
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

SHADOW = 18  # pack.py's shadow room round the shadowed pieces
SHADOWED = {"card", "levelPanel", "profileStrip", "photoFrame", "namePlate", "rankPlate", "barEmpty",
            "stat1", "stat2", "stat3", "stat4"}
P = {n: Image.open(f"piece-{n}.png").convert("RGBA") for n in SHADOWED | {"clip", "sky", "barFill", "barOutline", "iconDowned", "iconFlag"}}
ROOT = "../../assets/ui/"
P["iconPaper"] = Image.open(ROOT + "shop/ready/icon-paper-small.png").convert("RGBA")  # our own Paper picture
P["iconStar"] = Image.open(ROOT + "results/ready/gold-star.png").convert("RGBA")       # our own gold star sticker
pin = Image.open(ROOT + "hud/ready/pin-blue.png").convert("RGBA")
badge = Image.open("rank-dart.png").convert("RGBA")                                    # our own rank badge
FONT = "fonts/Kalam-Bold.ttf"
INK, CREAM = (40, 30, 24), (255, 248, 232)

def put(base, name_or_img, x, y, w=None):
    img = P[name_or_img] if isinstance(name_or_img, str) else name_or_img
    pad = SHADOW if isinstance(name_or_img, str) and name_or_img in SHADOWED else 0
    if w:
        img = img.resize((w, round(img.height * w / img.width)), Image.LANCZOS)
    base.alpha_composite(img, (round(x - pad), round(y - pad)))
    return img.width - 2 * pad, img.height - 2 * pad

def cutout(base, text, center, size, ink=INK, reach_left=0, thick=0.2, band=0.0):
    """A name cut out of cream paper round its letters (Alan 2026-12-04; reviewer: blockier, torn): the letters' thick
    outline (about 20% of letter height, 35% at the word's ends), the dips between letters filled, a torn edge 3-5%
    rough, a faint darker rim, a soft shadow; ink words on top. reach_left: the patch runs on left (behind a badge)."""
    from PIL import ImageFilter
    import math
    rng = np.random.default_rng(len(text) * 7 + size)
    font = ImageFont.truetype(FONT, size)
    l, t, r, b = font.getbbox(text)
    cx, cy = center
    x, y = cx - (r + l) / 2, cy - (b + t) / 2
    letter_h = b - t
    layer = Image.new("L", base.size, 0)
    ld = ImageDraw.Draw(layer)
    ld.text((x, y), text, font=font, fill=255, stroke_width=round(letter_h * thick), stroke_fill=255)
    # fill the dips between letters (close), and run on past the ends
    m = layer.filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.MinFilter(15))
    ends = Image.new("L", base.size, 0)
    ImageDraw.Draw(ends).rounded_rectangle((x + l - letter_h * 0.35 - reach_left, y + t + letter_h * (0.12 - band), x + r + letter_h * 0.35, y + b - letter_h * (0.1 - band)), radius=letter_h * 0.3, fill=255)
    m = Image.fromarray(np.maximum(np.array(m), np.array(ends)))
    # torn edge: noise on the soft edge, then a hard cut
    soft = np.array(m.filter(ImageFilter.GaussianBlur(letter_h * 0.04))).astype(float)
    noise = rng.normal(0, 1, soft.shape)
    noise = np.array(Image.fromarray(((noise - noise.min()) / np.ptp(noise) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))).astype(float) - 128
    cut = (soft + noise * 2.2 > 128).astype(np.uint8) * 255
    mask = Image.fromarray(cut)
    rim = np.array(mask).astype(float) - np.array(mask.filter(ImageFilter.MinFilter(5))).astype(float)
    shadow = Image.new("RGBA", base.size, (40, 28, 18, 0))
    sm = np.array(mask.filter(ImageFilter.GaussianBlur(2.5))).astype(float) * 0.62
    shadow.putalpha(Image.fromarray(np.roll(np.roll(sm, 4, 0), 2, 1).astype(np.uint8)))
    base.alpha_composite(shadow)
    paper = np.zeros((*cut.shape, 4), np.uint8)
    tone = rng.normal(0, 3, cut.shape)
    paper[:, :, 0] = np.clip(250 - rim * 0.16 + tone, 0, 255)
    paper[:, :, 1] = np.clip(243 - rim * 0.24 + tone, 0, 255)
    paper[:, :, 2] = np.clip(228 - rim * 0.32 + tone, 0, 255)
    paper[:, :, 3] = cut
    base.alpha_composite(Image.fromarray(paper))
    ImageDraw.Draw(base).text((x, y), text, font=font, fill=ink, stroke_width=max(1, round(size * 0.035)), stroke_fill=ink)
    return r - l

def words(d, text, box, size, align="center", loud=True):
    """Words that keep inside their box: as big as `size`, smaller only when the box is too narrow (the game's
    TextScaled with a size cap does the same)."""
    x0, y0, x1, y1 = box
    while True:
        font = ImageFont.truetype(FONT, size)
        l, t, r, b = font.getbbox(text)
        if (r - l <= x1 - x0 and b - t <= y1 - y0) or size <= 12:
            break
        size -= 1
    x = x0 - l if align == "left" else x1 - r if align == "right" else (x0 + x1 - (r - l)) / 2 - l
    y = (y0 + y1 - (b - t)) / 2 - t
    edge = max(2, round(size * (0.11 if loud else 0.06)))
    if loud:  # (names and big numbers: the cream edge and a heavier stroke; words written on paper: plain ink)
        d.text((x, y), text, font=font, fill=INK, stroke_width=edge, stroke_fill=CREAM)
        d.text((x, y), text, font=font, fill=INK, stroke_width=max(1, round(size * 0.035)), stroke_fill=INK)
    else:
        d.text((x, y), text, font=font, fill=INK)

W, H = 880, 1090
out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
ox, oy = 50, 50
ca = np.array(P["card"]).astype(float); ca[:, :, :3] *= np.array([142 / 146, 175 / 191, 197 / 216]); P["card"] = Image.fromarray(np.clip(ca, 0, 255).round().astype(np.uint8))
# The paper clip in two layers (Alan 2026-12-04): its short leg behind the blue card (the back-most paper), the rest
# in front of the photo; split just under the top bend, so it still reads as one clip holding them together.
clip = P["clip"].resize((round(P["clip"].width * 0.68), round(P["clip"].height * 0.68)), Image.LANCZOS)
ca = np.array(clip).astype(float); g = ca[:, :, :3].mean(2, keepdims=True); ca[:, :, :3] = g * 0.85 + ca[:, :, :3] * 0.15
clip = Image.fromarray(ca.round().astype(np.uint8))
# A paper clip holds the photo with one loop in front and one behind (Alan 2026-12-04). The outer loop is the clip's
# silhouette edge (the wire within its own thickness of the filled outline); the inner loop is the rest.
# This clip is one wire: a short outer leg on the left, the top bend, the long right side, the bottom bend and a
# long inner leg back up. Like a real clip on paper, the short outer leg is behind the photo and the rest in front
# (Alan's reference: one side of the clip on each side of the paper). Rows with three wire runs: the first run is the
# short outer leg.
alpha = np.array(clip)[:, :, 3] > 40
# Split on a straight line down from the top middle of the bend (Alan's line): the left half goes behind the card.
rot = Image.fromarray(np.array(clip)).rotate(8, resample=Image.BICUBIC, expand=True)
ra = np.array(rot)
top_row = int(np.flatnonzero((ra[:, :, 3] > 40).any(1))[0])
cols = np.flatnonzero(ra[top_row:top_row + 3, :, 3].max(0) > 40)
split_x = int(round(cols.mean()))
back = ra.copy(); back[:, split_x:, 3] = 0
front = ra.copy(); front[:, :split_x, 3] = 0
clip_back, clip_front = Image.fromarray(back), Image.fromarray(front)
clip_back.save("piece-clipBack.png")
ca_top = np.array(P["card"])[:, :, 3] > 128
clip_x = ox + 62
card_edge = int(np.flatnonzero(ca_top[:, clip_x - ox + SHADOW + split_x])[0]) - SHADOW  # card's top edge under the split
CLIP_AT = (clip_x, oy + card_edge + 4)
clip_front.save("piece-clipFront.png")
put(out, clip_back, *CLIP_AT)  # behind the card
put(out, "card", ox, oy)
# Photo: sky, the player's picture (the concept's own here; the game uses Roblox's head shot), the frame, the clip.
frame = P["photoFrame"]
fx, fy = ox + 40, oy + 33
fa = np.array(frame)[:, :, 3] == 0
lab, n = ndimage.label(fa)
holes = [s for s in ndimage.find_objects(lab) if s[0].start > 0 and s[1].start > 0 and s[0].stop < frame.height and s[1].stop < frame.width]
win = max(holes, key=lambda s: (s[0].stop - s[0].start) * (s[1].stop - s[1].start))
wx, wy = fx - SHADOW + win[1].start, fy - SHADOW + win[0].start
ww, wh = win[1].stop - win[1].start, win[0].stop - win[0].start
put(out, P["sky"].resize((ww + 40, wh + 40)), wx - 20, wy - 20)  # our sky fills the window and runs under the frame
put(out, "photoFrame", fx, fy)
put(out, clip_front, *CLIP_AT)  # in front of the photo
d = ImageDraw.Draw(out)
# Name and rank: cut out of paper round their letters (no plates), each centred in the room right of the photo.
AREA = (ox + 322, ox + 722)
cutout(out, "Pilotkid", ((AREA[0] + AREA[1]) / 2, oy + 104), 100)
font = ImageFont.truetype(FONT, 92)
l, t, r, b = font.getbbox("Dart")
BADGE, GAP = 160, -8
group = BADGE + GAP + (r - l) + round(92 * 0.12) * 2
gx = (AREA[0] + AREA[1]) / 2 - group / 2
mid = oy + 236
DART_AT = None
cutout(out, "Dart", (gx + BADGE + GAP + round(92 * 0.12) + (r - l) / 2, mid + 8), 92, reach_left=BADGE * 0.55, thick=0.3, band=0.22)
put(out, badge, gx, mid + 4 - BADGE * badge.height / badge.width / 2, BADGE)
# Level: the panel; Level and XP; the bar in three layers (cream inside, green crayon, black outline on top).
put(out, P["levelPanel"].resize((P["levelPanel"].width, round(P["levelPanel"].height * 1.1))), ox + 40 - SHADOW, oy + 318 - SHADOW)
words(d, "Level 12", (ox + 66, oy + 328, ox + 330, oy + 394), 58, "left", loud=False)
words(d, "1000 / 3200 XP", (ox + 360, oy + 332, ox + 705, oy + 394), 46, "right", loud=False)
put(out, "barEmpty", ox + 63, oy + 397)
share = 1000 / 3200
fill = P["barFill"].crop((0, 0, max(1, round(P["barFill"].width * share)), P["barFill"].height))
put(out, fill, ox + 70, oy + 399)
put(out, P["barOutline"], ox + 63, oy + 397)
words(d, "Next: Spool Booster at level 14", (ox + 66, oy + 466, ox + 705, oy + 520), 44, "left", loud=False)
# The four stats: picture at the left, the number big over its label in the room right of it.
SQ_H = 145  # 19% of the card's width (the concept); the squares' own pictures are 120 tall: drawn a little taller
spots = [(27, 540, "stat1", "iconPaper", 118, "3000", "Paper"), (387, 540, "stat2", "iconDowned", 96, "0", "Planes downed"),
         (27, 704, "stat3", "iconStar", 108, "0", "Wins"), (387, 704, "stat4", "iconFlag", 92, "0", "Matches")]
LABEL = 36  # one size for every label: the size "Planes downed" fits at beside its picture
for x, y, plate, icon, iw, num, label in spots:
    sq = P[plate].resize((P[plate].width, round(SQ_H + 2 * SHADOW)), Image.LANCZOS)
    put(out, sq, ox + x - SHADOW, oy + y - SHADOW)
    pw, ph = sq.width - 2 * SHADOW, SQ_H
    img = P[icon].resize((iw, round(P[icon].height * iw / P[icon].width)), Image.LANCZOS)
    put(out, img, ox + x + 12, oy + y + (ph - img.height) / 2)
    left = ox + x + 12 + iw + 4
    words(d, num, (left, oy + y + 10, ox + x + pw - 10, oy + y + 86), 72)
    words(d, label, (left, oy + y + 84, ox + x + pw - 10, oy + y + ph - 8), LABEL, loud=False)
# My profile, and the pins.
STRIP_W = 460
strip = P["profileStrip"].point(lambda v: v).resize((STRIP_W + 2 * SHADOW, round(P["profileStrip"].height * (STRIP_W + 2 * SHADOW) / P["profileStrip"].width)))
sa = np.array(strip).astype(float); sa[:, :, :3] = sa[:, :, :3] * 0.72 + 255 * 0.28; strip = Image.fromarray(sa.round().astype(np.uint8))
sx = ox + (760 - STRIP_W) / 2
put(out, strip, sx - SHADOW, oy + 862 - SHADOW)
sh = strip.height - 2 * SHADOW
words(d, "My profile", (sx + 64, oy + 862 + 8, sx + STRIP_W - 64, oy + 862 + sh - 8), 52)
put(out, pin, sx + 14, oy + 862 + sh / 2 - 20, 40)
put(out, pin, sx + STRIP_W - 54, oy + 862 + sh / 2 - 20, 40)
put(out, pin, ox + 365, oy - 22, 52)
out.save("assembled.png")
bars = Image.new("RGBA", (760, 300), (140, 180, 205, 255))
for i, share in enumerate([0.05, 0.31, 0.8]):
    put(bars, "barEmpty", 60, 20 + i * 95)
    f = P["barFill"].crop((0, 0, max(1, round(P["barFill"].width * share)), P["barFill"].height))
    put(bars, f, 67, 22 + i * 95)
    put(bars, P["barOutline"], 60, 20 + i * 95)
bars.convert("RGB").save("bar-levels.png")
# Beside the concept card at the same size, both on cork-coloured ground.
c = Image.open("id-crop.png").convert("RGBA")
c = c.resize((c.width * 2, c.height * 2), Image.LANCZOS)
board = Image.new("RGBA", (c.width + W + 60, max(c.height, H) + 20), (166, 116, 70, 255))
board.alpha_composite(c, (10, 10))
board.alpha_composite(out, (c.width + 40, 0))
board.convert("RGB").save("assembled-vs-concept.png")
