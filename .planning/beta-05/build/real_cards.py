"""Start cards and icons with the real models' pictures in place of the drawn ones (Alan 2026-12-31):
python .planning/beta-05/build/real_cards.py MODEL_PICTURES SPLASH_PICTURES -> upload/real/"""
import sys, os
import numpy as np, cv2
from PIL import Image, ImageFilter, ImageEnhance
models, splashes = sys.argv[1], sys.argv[2]
here = os.path.dirname(os.path.abspath(__file__)); beta = here + "/.."; out = here + "/upload/real/"; os.makedirs(out, exist_ok=True)
def load(p): im = Image.open(p).convert("RGBA"); return im.crop(im.getbbox())
def light(im, k): r = ImageEnhance.Brightness(im.convert("RGB")).enhance(k); r.putalpha(im.getchannel("A")); return r
crisp = lambda im: (lambda r: (r.putalpha(im.getchannel("A")), r)[1])(ImageEnhance.Contrast(ImageEnhance.Brightness(im.convert("RGB")).enhance(1.35)).enhance(1.2))
ball, paper, desk = crisp(load(models + "/ballPlainBlue.png")), light(load(models + "/aPlus.png"), 1.1), light(load(models + "/desk.png"), 1.06)
splash = [load(f"{splashes}/s{i}.png") for i in range(6)]
# The inked plane: the approved white plane with the real splashes lying on its paper, cut at its edge.
white = Image.open(beta + "/planes/white.png").convert("RGBA")
ink = Image.new("RGBA", white.size)
for i, x, y, w, turn in ((0, 190, 262, 290, 10), (1, 480, 130, 260, -20), (3, 290, 415, 220, 30), (2, 480, 440, 290, 0), (5, 360, 230, 170, 60), (0, 600, 60, 130, 90)):
    s = splash[i]; s = s.resize((w, round(w * s.height / s.width * .8)), Image.LANCZOS).rotate(turn, Image.BICUBIC, expand=True)
    ink.alpha_composite(s, (max(0, x - s.width // 2), max(0, y - s.height // 2)))
mask = np.minimum(np.asarray(ink.getchannel("A")), np.asarray(white.getchannel("A"))); ink.putalpha(Image.fromarray(mask))
inked = white.copy(); inked.alpha_composite(ink); inked.save(out + "inkPlane.png")
def put(card, im, cx, cy, w, shadow=True):
    im = im.resize((w, round(w * im.height / im.width)), Image.LANCZOS); at = (cx - im.width // 2, cy - im.height // 2)
    if shadow:
        s = Image.new("RGBA", card.size); d = Image.new("RGBA", im.size, (60, 40, 20, 0)); d.putalpha(im.getchannel("A").point(lambda a: a * 90 // 255)); s.paste(d, (at[0] + 4, at[1] + 7))
        card.alpha_composite(s.filter(ImageFilter.GaussianBlur(5)))
    card.alpha_composite(im, at)
def clean(card, box, src, round_=False): # bare paper from the same card laid over the drawing
    x0, y0, x1, y1 = box; w, h = x1 - x0, y1 - y0
    m = np.zeros((h, w), np.uint8)
    if round_: cv2.ellipse(m, (w // 2, h // 2), (w // 2 - 6, h // 2 - 6), 0, 0, 360, 255, -1)
    else: m[8:-8, 8:-8] = 255
    card.paste(card.crop((src[0], src[1], src[0] + w, src[1] + h)), (x0, y0), Image.fromarray(cv2.GaussianBlur(m, (13, 13), 0)))
def planes(base, done): # what the approved card has over the bare one: the planes
    a, b = (np.asarray(i.convert("RGB")).astype(int) for i in (base, done))
    m = cv2.morphologyEx((np.abs(a - b).max(2) > 14).astype(np.uint8) * 255, cv2.MORPH_OPEN, np.ones((3, 3)))
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((15, 15)))
    found = [c for c in cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0] if cv2.contourArea(c) > 2500]
    return sorted(found, key=lambda c: cv2.boundingRect(c)[0])
CARDS = {
 "paper-grab": ("05a-card-paper-grab", lambda c: (clean(c, (300, 335, 540, 560), (1150, 330)), clean(c, (742, 337, 962, 557), (1150, 330), True)), lambda c: (put(c, ball, 420, 447, 200), put(c, ball, 852, 447, 178))),
 "ink-spill": ("05c-card-ink-spill", lambda c: clean(c, (700, 246, 1070, 590), (1260, 246)), lambda c: put(c, splash[0], 888, 418, 380)),
 "homework": ("05d-card-homework", lambda c: (clean(c, (128, 355, 482, 520), (830, 340)), clean(c, (606, 372, 826, 505), (900, 380)), clean(c, (1345, 350, 1675, 650), (850, 330))), lambda c: (put(c, paper, 303, 440, 330), put(c, paper, 712, 438, 200), put(c, desk, 1510, 500, 262))),
 "gold-rush": ("05e-card-gold-rush", lambda c: clean(c, (246, 338, 472, 562), (862, 330)), lambda c: put(c, ball, 358, 448, 196)),
}
for name, (approved, wipe, lay) in CARDS.items():
    base, done = Image.open(f"{beta}/cards-without-planes/{name}.png").convert("RGB"), Image.open(f"{beta}/{approved}.jpg").convert("RGB")
    over = planes(base, done); card = base.convert("RGBA"); wipe(card); lay(card)
    boxes = [cv2.boundingRect(c) for c in over]; print(name, boxes)
    for i, c in enumerate(over):
        x, y, w, h = boxes[i]
        if name == "ink-spill" and i in (0, len(over) - 1, len(over) - 2):
            im = inked.crop(inked.getbbox()); put(card, im, x + w // 2, y + h // 2, w, False); continue
        m = np.zeros((done.height, done.width), np.uint8); cv2.drawContours(m, [c], -1, 255, -1); m = cv2.GaussianBlur(cv2.erode(m, np.ones((3, 3))), (3, 3), 0)
        card.paste(done, (0, 0), Image.fromarray(m))
    card.convert("RGB").save(f"{out}{approved}.png")
for n in ("ballRed", "ballBlue"): crisp(load(f"{models}/{n}.png")).save(f"{out}{n}.png")
paper.save(out + "aPlus.png"); desk.save(out + "desk.png")
