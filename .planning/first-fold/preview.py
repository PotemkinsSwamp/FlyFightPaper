"""Preview of the first fold (plan piece 6c, Alan 2026-12-04: look A, slow only the fold): over a real Play shot
(.planning/first-minutes/hints-play.jpg, panel 3, its tip note and edge arrow painted out), an enemy ahead tears in a
slowed shred burst, a red-ink FIRST FOLD! stamp thumps down above the aim, a +100 Paper slip peels off it and flies
into a Paper tab that slides down beside the match strip. Writes stamp.png, preview.jpg (one still) and preview.mp4."""
import math, os, random, subprocess, glob
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.join(HERE, "..", "..")
FONTS = sorted(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\content\fonts")))[-1]
MARKER = os.path.join(FONTS, "PermanentMarker-Regular.ttf")
KALAM = os.path.join(REPO, ".planning", "profile-sheet", "fonts", "Kalam-Bold.ttf")
INK, CREAM, RED = (40, 30, 24), (255, 246, 226), (160, 18, 26)
FPS = 30
random.seed(7)

# --- the background: panel 3 of the hint shots, tip note and the edge arrow painted out ---
shot = np.asarray(Image.open(os.path.join(REPO, ".planning", "first-minutes", "hints-play.jpg")).convert("RGB"))[1452:2132]
mask = np.zeros(shot.shape[:2], np.uint8)
cv2.rectangle(mask, (735, 58), (1205, 178), 255, -1)
cv2.rectangle(mask, (1796, 500), (1919, 585), 255, -1)
base = Image.fromarray(cv2.inpaint(shot, mask, 9, cv2.INPAINT_TELEA)).convert("RGBA")
W, H = base.size
AIM = (1010, 395)      # where the enemy is folded: just ahead of the plane, under the aim
STAMP_AT = (960, 225) # stamp centre: above the aim, under the match strip

def font(path, size): return ImageFont.truetype(path, size)

def stamp_picture():
    """Red ink, double border, worn like a real rubber stamp; a thin cream edge so it reads over the game."""
    f = font(MARKER, 118)
    text = "FIRST FOLD!"
    l, t, r, b = f.getbbox(text)
    pad_x, pad_y = 46, 30
    w, h = r - l + pad_x * 2, b - t + pad_y * 2
    ink = Image.new("L", (w + 40, h + 40), 0)
    d = ImageDraw.Draw(ink)
    d.rounded_rectangle((20, 20, 20 + w, 20 + h), 26, outline=255, width=11)
    d.rounded_rectangle((36, 36, 4 + w, 4 + h), 16, outline=255, width=4)
    d.text((20 + pad_x - l - 6, 20 + pad_y - t), text, font=f, fill=255)
    # wear: blotchy gaps and a lighter side where the stamp was pressed unevenly
    rng = np.random.default_rng(3)
    noise = Image.fromarray((rng.random((ink.height, ink.width)) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4))
    n = np.asarray(noise).astype(float)
    n = (n - n.mean()) / n.std()
    side = np.linspace(0.25, -0.15, ink.width)[None, :]
    keep = (n + side) > -1.9
    a = np.asarray(ink).astype(float) / 255 * keep * (0.92 + 0.08 * np.clip(n * 0.5 + 0.5, 0, 1))
    alpha = Image.fromarray((a * 255).astype(np.uint8))
    out = Image.new("RGBA", alpha.size, (0, 0, 0, 0))
    edge = alpha.filter(ImageFilter.MaxFilter(11)).filter(ImageFilter.GaussianBlur(1.2))
    out.paste(Image.new("RGBA", alpha.size, CREAM + (255,)), (0, 0), edge.point(lambda v: int(v * 0.95)))
    out.paste(Image.new("RGBA", alpha.size, RED + (255,)), (0, 0), alpha)
    # spatter round the edges
    sp = ImageDraw.Draw(out)
    for _ in range(26):
        ang = random.uniform(0, math.tau)
        rx, ry = out.width / 2 + math.cos(ang) * (w / 2 + random.uniform(6, 34)), out.height / 2 + math.sin(ang) * (h / 2 + random.uniform(6, 26))
        rad = random.choice([2, 2, 3, 3, 4, 6])
        sp.ellipse((rx - rad, ry - rad, rx + rad, ry + rad), fill=RED + (230,))
    return out

STAMP = stamp_picture()
STAMP.save(os.path.join(HERE, "stamp.png"))

def scaled(im, width):
    return im.resize((round(width), round(width * im.height / im.width)), Image.LANCZOS)

def paper_with_words(path, width, text, size, colour=INK):
    p = scaled(Image.open(os.path.join(REPO, path)).convert("RGBA"), width)
    d = ImageDraw.Draw(p)
    f = font(KALAM, size)
    l, t, r, b = d.textbbox((0, 0), text, font=f)
    d.text(((p.width - (r - l)) / 2 - l, (p.height - (b - t)) / 2 - t), text, font=f, fill=colour)
    return p

SLIP = paper_with_words("assets/ui/mainmenu/ready/strip-yellow.png", 270, "+100 Paper", 38)
def tab(n): return paper_with_words("assets/ui/ingame/ready/tape-label.png", 330, f"Paper  {n}", 28)
TAB_AT = (430, 14)  # top-left corner when down: between the Menu note and the match strip

def shadow(im, blur=6, strength=0.5):
    a = im.split()[3].point(lambda v: int(v * strength))
    s = Image.new("RGBA", (im.width + blur * 4, im.height + blur * 4), (0, 0, 0, 0))
    s.paste(Image.new("RGBA", im.size, (0, 0, 0, 255)), (blur * 2, blur * 2), a)
    return s.filter(ImageFilter.GaussianBlur(blur)), blur * 2

def put(out, im, cx, cy, turn=0, scale=1.0, alpha=1.0, shade=True):
    if scale != 1: im = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.LANCZOS)
    if turn: im = im.rotate(turn, expand=True, resample=Image.BICUBIC)
    if alpha < 1: im.putalpha(im.split()[3].point(lambda v: int(v * alpha)))
    x, y = round(cx - im.width / 2), round(cy - im.height / 2)
    if shade:
        s, pad = shadow(im)
        out.alpha_composite(s, (x - pad + 4, y - pad + 6))
    out.alpha_composite(im, (x, y))

# shreds: paper bits from the folded plane (its red and cream), a few big ones
SHREDS = [dict(a=random.uniform(0, math.tau), v=random.uniform(120, 520), size=random.uniform(10, 30),
               spin=random.uniform(-400, 400), col=random.choice([(246, 243, 230)] * 6 + [(214, 60, 52), (70, 110, 200)]))
          for _ in range(130)]

def ease_out(x): return 1 - (1 - x) ** 3
def clamp(x): return max(0.0, min(1.0, x))

# timeline, seconds
FOLD, SLOW_END = 0.40, 0.90          # the half second that runs slow (shreds, camera drift)
THUMP, LAND = 0.55, 0.70
PEEL, FLY, ARRIVE = 1.05, 1.30, 1.80
TAB_IN, TAB_OUT = 1.10, 2.95
STAMP_OUT = 2.10
END = 3.40

def shred_clock(t):
    """Seconds of shred time: a quarter speed during the slow half second, full speed after."""
    if t < FOLD: return -1
    if t < SLOW_END: return (t - FOLD) * 0.25
    return (SLOW_END - FOLD) * 0.25 + (t - SLOW_END)

def frame(t):
    # camera: drifts in 4% toward the fold during the slow part, knock at the stamp's landing
    zoom = 1 + 0.04 * math.sin(math.pi * clamp((t - FOLD) / (SLOW_END + 0.4 - FOLD)))
    knock = 7 * math.exp(-(t - LAND) * 18) * math.cos((t - LAND) * 50) if t >= LAND else 0
    bg = base.resize((round(W * zoom), round(H * zoom)), Image.LANCZOS)
    ox, oy = round((bg.width - W) * AIM[0] / W), round((bg.height - H) * AIM[1] / H)
    out = bg.crop((ox, oy - round(knock), ox + W, oy - round(knock) + H))
    # shreds
    st = shred_clock(t)
    if st >= 0:
        d = ImageDraw.Draw(out)
        for s in SHREDS:
            dist = s["v"] * (1 - math.exp(-st * 3)) / 3 * 3
            x = AIM[0] + math.cos(s["a"]) * dist
            y = AIM[1] + math.sin(s["a"]) * dist * 0.75 + 60 * st * st
            fade = clamp(1 - (st - 1.2) / 0.8)
            if fade <= 0: continue
            r = s["size"] / 2
            ang = math.radians(s["spin"] * st + s["a"] * 50)
            pts = [(x + r * math.cos(ang + k * math.pi / 2) * (1 if k % 2 else 0.55), y + r * math.sin(ang + k * math.pi / 2) * (1 if k % 2 else 0.55)) for k in range(4)]
            d.polygon(pts, fill=s["col"] + (round(255 * fade),))
    # the tab
    if TAB_IN <= t <= TAB_OUT + 0.4:
        drop = ease_out(clamp((t - TAB_IN) / 0.25)) - ease_out(clamp((t - TAB_OUT) / 0.3))
        count = round(100 * clamp((t - ARRIVE) / 0.4))
        pulse = 1 + 0.12 * math.sin(math.pi * clamp((t - ARRIVE) / 0.25))
        tb = tab(count)
        put(out, tb, TAB_AT[0] + tb.width / 2, TAB_AT[1] + tb.height / 2 - (1 - drop) * 80, turn=-2, scale=pulse)
    # the stamp
    if THUMP <= t < STAMP_OUT + 0.3:
        k = clamp((t - THUMP) / (LAND - THUMP))
        scale = 1.9 - 0.95 * ease_out(k) if t < LAND else 0.95 + 0.05 * clamp((t - LAND) / 0.12)
        alpha = min(1.0, k * 2.5) * (1 - clamp((t - STAMP_OUT) / 0.3))
        lift = 18 * clamp((t - STAMP_OUT) / 0.3)
        put(out, STAMP.copy(), STAMP_AT[0], STAMP_AT[1] - lift, turn=7, scale=scale * 0.74, alpha=alpha, shade=t >= LAND)
    # the slip: peels off the stamp's bottom edge, then flies on a curve into the tab
    if PEEL <= t < ARRIVE:
        sx, sy = STAMP_AT[0] + 40, STAMP_AT[1] + 105
        tx, ty = TAB_AT[0] + 300, TAB_AT[1] + 24
        if t < FLY:
            k = ease_out(clamp((t - PEEL) / (FLY - PEEL)))
            put(out, SLIP.copy(), sx, sy + 12 * k, turn=-4 - 8 * k, scale=0.6 + 0.4 * k)
        else:
            k = clamp((t - FLY) / (ARRIVE - FLY)); k = k * k * (3 - 2 * k)
            x = sx + (tx - sx) * k
            y = sy + (ty - sy) * k - 120 * math.sin(math.pi * k)
            put(out, SLIP.copy(), x, y, turn=-12 + 30 * k, scale=1 - 0.95 * k, alpha=1 - clamp((k - 0.7) / 0.3))
    return out.convert("RGB")

tmp = os.path.join(HERE, "frames")
os.makedirs(tmp, exist_ok=True)
for i in range(round(END * FPS)):
    frame(i / FPS).save(os.path.join(tmp, f"{i:04d}.png"))
frame(1.2).save(os.path.join(HERE, "preview.jpg"), quality=92)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(FPS), "-i", os.path.join(tmp, "%04d.png"),
                "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", os.path.join(HERE, "preview.mp4")], check=True)
for f in glob.glob(os.path.join(tmp, "*.png")): os.remove(f)
os.rmdir(tmp)
print("ok")
