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
put(out, "card", ox, oy)
# Photo: sky, the player's picture (the concept's own here; the game uses Roblox's head shot), the frame, the clip.
frame = P["photoFrame"]
fx, fy = ox + 40, oy + 33
fw, fh = frame.width - 2 * SHADOW, frame.height - 2 * SHADOW
pw_, ph_ = round(fw * 0.86), round(fh * 0.86)  # the print almost fills its frame (concept: a thin cream border)
photo = P["sky"].resize((pw_, ph_))
concept = Image.open("id-crop-3x.png").convert("RGBA")
face = concept.crop((140, 140, 480, 500)).resize((pw_, ph_))
fa_face = np.array(face.convert("RGB")).astype(int)
sky_blue = (fa_face[:, :, 2] > fa_face[:, :, 0] + 40) & (fa_face[:, :, 2] > 150)
photo.paste(face, (0, 0), Image.fromarray(np.where(sky_blue, 0, 255).astype(np.uint8)))
mount = frame.copy()
mount.alpha_composite(photo, (SHADOW + (fw - pw_) // 2, SHADOW + (fh - ph_) // 2))
mount = mount.rotate(2, resample=Image.BICUBIC, expand=False)
put(out, mount, fx - SHADOW, fy - SHADOW)
put(out, P["clip"].rotate(8, resample=Image.BICUBIC, expand=True), ox + 36, oy - 46)  # (no shadow: it doubled the thin wire)
d = ImageDraw.Draw(out)
# Name: a plate as a layer, the name big and bold on it.
put(out, "namePlate", ox + 330, oy + 52)
words(d, "Pilotkid", (ox + 350, oy + 52, ox + 690, oy + 148), 96)
# Rank: our badge big at the plate's left, over its edge (a sticker), the rank name beside it.
put(out, P["rankPlate"].resize((round(P["rankPlate"].width * 0.82), round(P["rankPlate"].height * 0.82))), ox + 398 - SHADOW, oy + 182 - SHADOW)
put(out, badge, ox + 340, oy + 158, 158)
words(d, "Dart", (ox + 505, oy + 186, ox + 705, oy + 262), 86)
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
    words(d, num, (left, oy + y + 8, ox + x + pw - 10, oy + y + 86), 80)
    words(d, label, (left, oy + y + 84, ox + x + pw - 10, oy + y + ph - 8), LABEL, loud=False)
# My profile, and the pins.
put(out, "profileStrip", ox + 117, oy + 858)
words(d, "My profile", (ox + 175, oy + 858, ox + 600, oy + 940), 64)
put(out, pin, ox + 133, oy + 880, 40)
put(out, pin, ox + 600, oy + 880, 40)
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
