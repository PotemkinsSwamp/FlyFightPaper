# Puts the cut pieces together the way the game will (2x game size, places measured on the concept), beside the
# concept card, for Alan's look before any upload. Words: Kalam Regular stands in for the game's Kalam Bold.
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

P = {n: Image.open(f"piece-{n}.png").convert("RGBA") for n in ["card", "levelPanel", "profileStrip", "photoFrame", "sky",
    "clip", "namePlate", "rankPlate", "barEmpty", "barFill", "stat1", "stat2", "stat3", "stat4", "iconPaper",
    "iconDowned", "iconStar", "iconFlag"]}
pin = Image.open("../../assets/ui/hud/ready/pin-blue.png").convert("RGBA")
badge = Image.open("rank-dart.png").convert("RGBA")
FONT = r"C:\Program Files\Roblox\Versions\version-8d7a1009c17e4ff8\content\fonts\Kalam-Regular.ttf"
INK, CREAM = (40, 30, 24), (255, 248, 232)

def put(base, img, x, y, w=None):
    if w:
        img = img.resize((w, round(img.height * w / img.width)), Image.LANCZOS)
    base.alpha_composite(img, (round(x), round(y)))
    return img

def words(d, text, box, size, align="center", loud=True):
    font = ImageFont.truetype(FONT, size)
    x0, y0, x1, y1 = box
    l, t, r, b = font.getbbox(text)
    while r - l > x1 - x0 and size > 10:  # (the game keeps letters; here it only guards the preview)
        size -= 1; font = ImageFont.truetype(FONT, size); l, t, r, b = font.getbbox(text)
    x = x0 if align == "left" else x1 - (r - l) if align == "right" else (x0 + x1 - (r - l)) / 2
    y = (y0 + y1 - (b - t)) / 2 - t
    edge = max(2, round(size * (0.09 if loud else 0.05)))
    d.text((x, y), text, font=font, fill=INK, stroke_width=edge, stroke_fill=CREAM)
    if loud:
        d.text((x, y), text, font=font, fill=INK, stroke_width=max(1, round(size * 0.03)), stroke_fill=INK)

W, H = 860, 1080
out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
ox, oy = 50, 50  # the card's top left on the canvas (room for the clip and the pin above it)
put(out, P["card"], ox, oy)
# Photo: sky, the player's picture (the concept's own here; the game uses Roblox's head shot), the frame, the clip.
frame = P["photoFrame"]
fa = np.array(frame)[:, :, 3] == 0
lab, n = ndimage.label(fa)
inner = [s for i, s in enumerate(ndimage.find_objects(lab)) if s[0].start > 0 and s[1].start > 0 and s[0].stop < frame.height and s[1].stop < frame.width]
win = max(inner, key=lambda s: (s[0].stop - s[0].start) * (s[1].stop - s[1].start))  # (the window: the biggest see-through hole)
fx, fy = ox + 40, oy + 33
wx, wy, ww, wh = fx + win[1].start, fy + win[0].start, win[1].stop - win[1].start, win[0].stop - win[0].start
put(out, P["sky"].resize((ww + 8, wh + 8)), wx - 4, wy - 4)
concept = Image.open("id-crop-3x.png").convert("RGBA")
face = concept.crop((150, 150, 470, 490)).resize((ww, wh))
mask = Image.new("L", face.size, 0)
fa_face = np.array(face.convert("RGB")).astype(int)
sky_blue = (np.abs(fa_face - np.array([120, 170, 220])).sum(2) < 120) & (fa_face[:, :, 2] > fa_face[:, :, 0] + 40)
m = Image.fromarray(np.where(sky_blue, 0, 255).astype(np.uint8))
out.paste(face, (wx, wy), m)
put(out, frame, fx, fy)
put(out, P["clip"], ox + 57, oy - 20)
# Name and rank.
d = ImageDraw.Draw(out)
put(out, P["namePlate"], ox + 327, oy + 57)
words(d, "Pilotkid", (ox + 345, oy + 60, ox + 685, oy + 152), 78)
put(out, P["rankPlate"], ox + 343, oy + 160)
put(out, badge, ox + 352, oy + 168, 120)
words(d, "Dart", (ox + 475, oy + 168, ox + 690, oy + 272), 72)
# Level: the panel, its words, the bar (the green fill shows a share by its width, the rest clipped off).
put(out, P["levelPanel"], ox + 40, oy + 323)
words(d, "Level 12", (ox + 70, oy + 332, ox + 330, oy + 397), 50, "left")
words(d, "1000 / 3200 XP", (ox + 360, oy + 332, ox + 705, oy + 397), 42, "right")
put(out, P["barEmpty"], ox + 63, oy + 397)
share = 1000 / 3200
fill = P["barFill"]
fill = fill.crop((0, 0, max(1, round(fill.width * share)), fill.height))
put(out, fill, ox + 70, oy + 399)
words(d, "Next: Spool Booster at level 14", (ox + 70, oy + 455, ox + 705, oy + 508), 40, "left")
# The four stats.
spots = [(27, 547, "stat1", "iconPaper", "3000", "Paper"), (387, 547, "stat2", "iconDowned", "0", "Planes downed"),
         (27, 710, "stat3", "iconStar", "0", "Wins"), (387, 710, "stat4", "iconFlag", "0", "Matches")]
for x, y, plate, icon, num, label in spots:
    p = put(out, P[plate], ox + x, oy + y)
    put(out, P[icon], ox + x + 18, oy + y + (p.height - P[icon].height) / 2)
    words(d, num, (ox + x + 140, oy + y + 2, ox + x + 330, oy + y + 70), 66)
    words(d, label, (ox + x + 130, oy + y + 64, ox + x + 336, oy + y + p.height - 6), 38)
# My profile, and the pins.
put(out, P["profileStrip"], ox + 117, oy + 870)
words(d, "My profile", (ox + 170, oy + 868, ox + 600, oy + 952), 66)
put(out, pin, ox + 133, oy + 890, 40)
put(out, pin, ox + 600, oy + 890, 40)
put(out, pin, ox + 365, oy - 22, 52)
out.save("assembled.png")
bars = Image.new("RGBA", (760, 300), (140, 180, 205, 255))
for i, share in enumerate([0.05, 0.31, 0.8]):
    put(bars, P["barEmpty"], 60, 20 + i * 95)
    f = P["barFill"].crop((0, 0, max(1, round(P["barFill"].width * share)), P["barFill"].height))
    put(bars, f, 67, 22 + i * 95)
bars.convert("RGB").save("bar-levels.png")
# Beside the concept card at the same size.
c = Image.open("id-crop.png").convert("RGBA")
c = c.resize((round(c.width * 2), round(c.height * 2)), Image.LANCZOS)
board = Image.new("RGBA", (c.width + W + 60, max(c.height, H) + 20), (166, 116, 70, 255))
board.alpha_composite(c, (10, 10))
board.alpha_composite(out, (c.width + 40, 0))
board.convert("RGB").save("assembled-vs-concept.png")
