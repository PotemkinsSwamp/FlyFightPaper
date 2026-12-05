"""Preview of the "What next?" card (FIRST-MINUTES-PLAN piece 7, decided 2026-12-03): after the first match's report
card and the Gift Calendar, a notebook sheet over the game with three strips: Keep playing (biggest, the pick),
Learn more (the Training board), Main menu. Built only from art already in the game. Writes preview.jpg + close.jpg."""
import os, glob
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.join(HERE, "..", "..")
KALAM = os.path.join(REPO, ".planning", "profile-sheet", "fonts", "Kalam-Bold.ttf")
INK, WHITE = (40, 30, 24), (255, 255, 255)

def art(path): return Image.open(os.path.join(REPO, path)).convert("RGBA")
def scaled(im, width): return im.resize((round(width), round(width * im.height / im.width)), Image.LANCZOS)
def font(size): return ImageFont.truetype(KALAM, size)

def shadow(im, blur=7, strength=0.45):
    a = im.split()[3].point(lambda v: int(v * strength))
    s = Image.new("RGBA", (im.width + blur * 4, im.height + blur * 4), (0, 0, 0, 0))
    s.paste(Image.new("RGBA", im.size, (0, 0, 0, 255)), (blur * 2, blur * 2), a)
    return s.filter(ImageFilter.GaussianBlur(blur)), blur * 2

def put(out, im, cx, cy, turn=0.0):
    if turn: im = im.rotate(turn, expand=True, resample=Image.BICUBIC)
    x, y = round(cx - im.width / 2), round(cy - im.height / 2)
    s, pad = shadow(im)
    out.alpha_composite(s, (x - pad + 4, y - pad + 6))
    out.alpha_composite(im, (x, y))

def words(im, text, size, colour=WHITE, edge=INK, dy=0):
    """Words centred on a paper: white with the dark edge (the house style on coloured paper), or ink alone."""
    d = ImageDraw.Draw(im)
    f = font(size)
    l, t, r, b = d.textbbox((0, 0), text, font=f)
    x, y = (im.width - (r - l)) / 2 - l, (im.height - (b - t)) / 2 - t + dy
    if edge: d.text((x, y), text, font=f, fill=colour, stroke_width=max(2, size // 12), stroke_fill=edge)
    else: d.text((x, y), text, font=f, fill=colour)
    return im

import numpy as np, cv2
shot = np.asarray(Image.open(os.path.join(REPO, ".planning", "first-minutes", "goal-round-over-full.jpg")).convert("RGB"))
mask = np.zeros(shot.shape[:2], np.uint8)
cv2.rectangle(mask, (684, 24), (1236, 130), 255, -1)  # the round's "Pencils down!" banner (gone by now)
base = Image.fromarray(cv2.inpaint(shot, mask, 9, cv2.INPAINT_TELEA)).convert("RGBA")
W, H = base.size
CX, CY = W / 2, H / 2 + 10

# the sheet
sheet = scaled(art("assets/ui/unlock/ready/sheet.png"), 470)
card = Image.new("RGBA", (sheet.width + 120, sheet.height + 120), (0, 0, 0, 0))
card.alpha_composite(sheet, (60, 70))
sx, sy = 60, 70
# the title tape across the top
tape = words(scaled(art("assets/ui/unlock/ready/tape-title.png"), 360), "What next?", 56, dy=-2)
card.alpha_composite(tape, (round(sx + sheet.width / 2 - tape.width / 2), sy - 46))
# the strips: Keep playing the biggest (the pick), then two smaller ones, each with a line saying where it goes
rows = [
    ("assets/ui/mainmenu/ready/strip-green.png", 400, "Keep playing", 48, "The next match, right here"),
    ("assets/ui/mainmenu/ready/strip-blue.png", 330, "Learn more", 36, "Short lessons in Training"),
    ("assets/ui/mainmenu/ready/strip-red.png", 330, "Main menu", 36, "Hangar, shop and rewards"),
]
y = sy + 125
for path, width, label, size, line in rows:
    strip = words(scaled(art(path), width), label, size, dy=6)
    card.alpha_composite(strip, (round(sx + sheet.width / 2 + 12 - strip.width / 2), round(y)))
    y += strip.height + 2
    d = ImageDraw.Draw(card)
    f = font(24)
    l, t, r, b = d.textbbox((0, 0), line, font=f)
    d.text((sx + sheet.width / 2 + 12 - (r - l) / 2 - l, y), line, font=f, fill=INK)
    y += 66

out = base.copy()
scale = (H - 40) / card.height
put(out, card.resize((round(card.width * scale), round(card.height * scale)), Image.LANCZOS), CX, CY, turn=1.2)
out.convert("RGB").save(os.path.join(HERE, "preview.jpg"), quality=92)
card.convert("RGBA").save(os.path.join(HERE, "card.png"))
close = Image.new("RGBA", card.size, (120, 110, 100, 255)); close.alpha_composite(card)
close.convert("RGB").save(os.path.join(HERE, "close.jpg"), quality=92)
print("ok", card.size, round(scale, 3))
