"""Preview of the board's chest (Alan 2026-12-04): the fused chest pinned where he circled, a Chests strip under it and a
count badge; a still, a close-up and an MP4 of its hop. Board sheet pixels map onto his screenshot as
screen = (174, -3) + 0.756 * sheet (measured from the Settings and Training strips and the plane)."""
import math, subprocess, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
FONT = os.path.join(HERE, "..", "profile-sheet", "fonts", "Kalam-Bold.ttf")
INK, CREAM = (40, 30, 24), (255, 246, 226)
S, OX, OY = 0.756, 174, -3
def sx(x): return OX + S * x
def sy(y): return OY + S * y

base = Image.open(os.path.join(HERE, "menu-now.webp")).convert("RGBA")
# cover Alan's red pen mark with cork from the empty board right of the strips
patch = base.crop((1625, 530, 1829, 748))
from PIL import ImageStat
src, dst = ImageStat.Stat(patch.convert("RGB")).mean, ImageStat.Stat(base.crop((1080, 740, 1280, 812)).convert("RGB")).mean
patch = Image.merge("RGB", [c.point(lambda v, k=d / s: min(255, round(v * k))) for c, s, d in zip(patch.convert("RGB").split(), src, dst)]).convert("RGBA")
feather = Image.new("L", patch.size, 0); ImageDraw.Draw(feather).rectangle((10, 10, patch.width - 11, patch.height - 11), fill=255)
patch.putalpha(feather.filter(ImageFilter.GaussianBlur(5)))
base.alpha_composite(patch, (1076, 528))
shut = Image.open(os.path.join(HERE, "chest-shut.png"))
bump = Image.open(os.path.join(HERE, "chest-bump.png"))
strip = Image.open(os.path.join(HERE, "..", "..", "assets", "ui", "mainmenu", "ready", "strip-yellow.png"))

CHEST = (1232, 728, 200)  # sheet x, y, width (the 740 x 692 frame)
STRIP = (1236, 908, 196)

def shadow_of(im, blur=5, strength=0.6):
    pad = blur * 3
    m = Image.new("L", (im.width + 2 * pad, im.height + 2 * pad), 0)
    m.paste(im.getchannel("A"), (pad, pad))
    m = m.filter(ImageFilter.GaussianBlur(blur)).point(lambda v: round(v * strength))
    sh = Image.new("RGBA", m.size, (35, 22, 12, 0)); sh.putalpha(m)
    return sh, pad

def loud(d, text, centre, size):
    font = ImageFont.truetype(FONT, size)
    l, t, r, b = font.getbbox(text)
    x, y = centre[0] - (r - l) / 2 - l, centre[1] - (b - t) / 2 - t
    d.text((x, y), text, font=font, fill=INK, stroke_width=max(2, round(size * 0.11)), stroke_fill=CREAM)
    d.text((x, y), text, font=font, fill=INK, stroke_width=max(1, round(size * 0.035)), stroke_fill=INK)

def frame(lift=0.0, squash=0.0, turn=0.0, lid=False, badge=2):
    out = base.copy()
    # the strip, under the chest's feet
    w = round(S * STRIP[2]); st = strip.resize((w, round(w * strip.height / strip.width)), Image.LANCZOS).rotate(2, expand=True, resample=Image.BICUBIC)
    sh, pad = shadow_of(st, 3, 0.55); out.alpha_composite(sh, (round(sx(STRIP[0])) - pad + 3, round(sy(STRIP[1])) - pad + 4))
    out.alpha_composite(st, (round(sx(STRIP[0])), round(sy(STRIP[1]))))
    loud(ImageDraw.Draw(out), "Chests", (sx(STRIP[0]) + st.width / 2, sy(STRIP[1]) + st.height / 2 - 1), round(S * 34))
    # the chest: hops (lift, sheet px), squashes on landing, turns a little, its lid bumps up at the thud
    w = S * CHEST[2] * (1 + 0.07 * squash); h = S * CHEST[2] * 692 / 740 * (1 - 0.12 * squash)
    pic = (bump if lid else shut).resize((round(w), round(h)), Image.LANCZOS).rotate(turn, expand=True, resample=Image.BICUBIC)
    foot_x, foot_y = sx(CHEST[0] + CHEST[2] / 2), sy(CHEST[1] + CHEST[2] * 692 / 740)
    # its shadow on the board stays put and fades as it rises
    sh, pad = shadow_of(pic, 6, 0.55 * (1 - min(lift, 30) / 60))
    out.alpha_composite(sh, (round(foot_x - pic.width / 2) - pad + 5, round(foot_y - pic.height) - pad + 7))
    out.alpha_composite(pic, (round(foot_x - pic.width / 2), round(foot_y - pic.height - S * lift)))
    if badge:
        d = ImageDraw.Draw(out); cx, cy, r = sx(CHEST[0] + CHEST[2] - 4), sy(CHEST[1] + 26) - S * lift, S * 19
        d.ellipse((cx - r - 3, cy - r - 3, cx + r + 3, cy + r + 3), fill=CREAM)
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(214, 60, 52))
        font = ImageFont.truetype(FONT, round(S * 30)); l, t, rr, b = font.getbbox(str(badge))
        d.text((cx - (rr - l) / 2 - l, cy - (b - t) / 2 - t), str(badge), font=font, fill=(255, 255, 255), stroke_width=2, stroke_fill=INK)
    return out

def hop(t, start, height):
    """One hop from `start`: up 0.14 s, down 0.12 s, a thud (squash, lid bump, shake) for 0.16 s."""
    t -= start
    if t < 0 or t > 0.45: return 0, 0, 0, False
    if t < 0.14: u = t / 0.14; return height * (1 - (1 - u) ** 2), 0, 0, False
    if t < 0.26: u = (t - 0.14) / 0.12; return height * (1 - u * u), 0, 0, False
    u = (t - 0.26) / 0.19
    return 0, (1 - u), 3 * math.sin(u * math.pi * 3) * (1 - u), u < 0.6

def at(t):
    t %= 4.0  # two hops, then a rest: something inside wants out
    for start, height in ((0.0, 26), (0.5, 14)):
        lift, squash, turn, lid = hop(t, start, height)
        if lift or squash: return frame(lift, squash, turn, lid)
    return frame()

if __name__ == "__main__":
    still = frame()
    still.convert("RGB").save(os.path.join(HERE, "preview-board.jpg"), quality=92)
    box = (1030, 470, 1330, 790)
    zoom = still.crop(box).resize((900, 960), Image.LANCZOS)
    lidshot = frame(0, 1, 0, True).crop(box).resize((900, 960), Image.LANCZOS)
    pair = Image.new("RGB", (1820, 960), (255, 255, 255)); pair.paste(zoom, (0, 0)); pair.paste(lidshot, (920, 0))
    pair.save(os.path.join(HERE, "preview-close.jpg"), quality=92)
    frames = os.path.join(HERE, "frames"); os.makedirs(frames, exist_ok=True)
    for i in range(240):  # 8 s at 30 fps
        at(i / 30).crop(box).resize((600, 640), Image.LANCZOS).convert("RGB").save(os.path.join(frames, f"{i:03d}.png"))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "30", "-i", os.path.join(frames, "%03d.png"),
                    "-c:v", "libx264", "-pix_fmt", "yuv420p", os.path.join(HERE, "preview-hop.mp4")], check=True)
    print("ok")
