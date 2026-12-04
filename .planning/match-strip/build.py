# Cuts the pencil match strip's pieces from Codex's sheet (pieces-sheet.png, cut by its own see-through background)
# and makes the game's pictures: ends.png (tip, paper left end, paper right end, eraser) and middle.png (a plain
# stretch that repeats without a seam). Then preview-*.png: the strip put together over the game at three lengths.
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

H = 184          # the paper's height in the game pictures (the cut edge, top to bottom)
M = 8            # rows kept above and below it for the torn edges
sheet = np.array(Image.open("pieces-sheet.png").convert("RGBA"))

def edge_rows(x, y0, y1):
    a = np.where(sheet[y0:y1, x, 3] > 128)[0]
    return y0 + a.min(), y0 + a.max()

def paper(x0, x1, cut_x, y0, y1):
    """A paper piece cropped so the paper at its cut edge spans rows M..M+H after scaling."""
    top, bot = edge_rows(cut_x, y0, y1)
    s = H / (bot - top)
    m = round(M / s)
    piece = Image.fromarray(sheet[top - m: bot + m + 1, x0:x1])
    return piece.resize((round((x1 - x0) * s), H + 2 * M), Image.LANCZOS)

def solid(x0, x1, y0, y1, height):
    """A pencil end scaled to `height`, centred on a canvas as tall as the paper pieces."""
    piece = Image.fromarray(sheet[y0:y1, x0:x1])
    w = round(piece.width * height / piece.height)
    piece = piece.resize((w, height), Image.LANCZOS)
    canvas = Image.new("RGBA", (w, H + 2 * M), (0, 0, 0, 0))
    canvas.alpha_composite(piece, (0, (H + 2 * M - height) // 2))
    return canvas

cap_l = paper(455, 704, 700, 200, 480)
cap_r = paper(837, 1084, 840, 200, 480)
mid = paper(156, 1380, 160, 570, 840)
# The ends match the middle's paper colour (Codex shaded them a little apart) and fade into it over their inner FADE
# columns: in the game each end overlaps the middle by FADE, so no join line shows.
FADE = 48
def plain_mean(img):
    a = np.array(img).astype(float)
    sel = a[M + 40: M + H - 40, :, :3][a[M + 40: M + H - 40, :, 3] > 250]
    return sel.mean(0)
target = plain_mean(mid)
def match(img, inner_right):
    a = np.array(img).astype(float)
    gain = target / plain_mean(img)
    a[:, :, :3] = np.clip(a[:, :, :3] * gain, 0, 255)
    ramp = np.linspace(1, 0, FADE) if inner_right else np.linspace(0, 1, FADE)
    if inner_right: a[:, -FADE:, 3] *= ramp[None, :]
    else: a[:, :FADE, 3] *= ramp[None, :]
    return Image.fromarray(a.round().astype(np.uint8))
cap_l, cap_r = match(cap_l, True), match(cap_r, False)
tip = solid(106, 340, 226, 458, round(H * 0.52))       # the concept: the tip's base is 0.52 of the paper's height
eraser = solid(1198, 1434, 251, 445, round(H * 0.475))  # band and eraser 0.475

# The middle repeats: its last F columns fade into its first, so the right side runs on into the left.
F = 60
m = np.array(mid).astype(float)
w = m.shape[1] - F
tile = m[:, :w].copy()
ramp = np.linspace(0, 1, F)[None, :, None]
tile[:, :F] = m[:, w:] * (1 - ramp) + m[:, :F] * ramp
middle = Image.fromarray(tile.round().astype(np.uint8))

# The ends on one picture, 8 px apart (the game's rects: ends.txt).
pieces = [("tip", tip), ("left", cap_l), ("right", cap_r), ("eraser", eraser)]
x, rects = 0, []
ends = Image.new("RGBA", (sum(p.width for _, p in pieces) + 8 * (len(pieces) - 1), H + 2 * M), (0, 0, 0, 0))
for name, p in pieces:
    ends.alpha_composite(p, (x, 0))
    rects.append(f"{name} {x} 0 {p.width} {p.height}")
    x += p.width + 8
ends.save("ends.png")
middle.save("middle.png")
open("ends.txt", "w").write("\n".join(rects) + "\n")
print("ends", ends.size, "middle", middle.size, rects)

# --- Preview: the strip as the game would build it (words on the plain paper, the middle repeated). ---
FONT = r"C:\Program Files\Roblox\Versions\version-8d7a1009c17e4ff8\content\fonts\Kalam-Regular.ttf"
RED, BLUE, PURPLE, INK = (215, 40, 47), (31, 91, 200), (123, 63, 184), (20, 16, 14)

def strip(parts, scale, star=False):
    size = round(H * 0.5 * scale)
    font = ImageFont.truetype(FONT, size)
    gap = round(size * 0.55)
    widths = [font.getbbox(t)[2] for t, _ in parts]
    words_w = sum(widths) + gap * (len(parts) - 1) + (round(size * 1.1) if star else 0)
    h = round((H + 2 * M) * scale)
    t, l, r, e = (p.resize((round(p.width * scale), h), Image.LANCZOS) for _, p in pieces)
    mid_s = middle.resize((round(middle.width * scale), h), Image.LANCZOS)
    inner = max(0, words_w - (l.width - round(40 * scale)) - (r.width - round(40 * scale)) + round(30 * scale))
    W = t.width + l.width + inner + r.width + e.width
    out = Image.new("RGBA", (W, h), (0, 0, 0, 0))
    over = round(10 * scale)  # the tip and eraser tuck under the paper
    out.alpha_composite(t, (over, 0))
    out.alpha_composite(e, (W - e.width - over, 0))
    x = t.width
    fade = round(FADE * scale)
    run = Image.new("RGBA", (inner + 2 * fade + mid_s.width, h), (0, 0, 0, 0))
    for k in range(0, run.width, mid_s.width):
        run.alpha_composite(mid_s, (k, 0))
    out.alpha_composite(run.crop((0, 0, inner + 2 * fade, h)), (x + l.width - fade, 0))
    out.alpha_composite(l, (x, 0))
    out.alpha_composite(r, (x + l.width + inner, 0))
    d = ImageDraw.Draw(out)
    cx = t.width + (l.width + inner + r.width) / 2
    x0, y = cx - words_w / 2, h / 2 - size * 0.62
    edge = max(2, round(size * 0.07))
    for (text, colour), wdt in zip(parts, widths):
        d.text((x0, y), text, font=font, fill=colour, stroke_width=edge, stroke_fill=INK)
        d.text((x0, y), text, font=font, fill=colour, stroke_width=max(1, edge // 3), stroke_fill=colour)
        x0 += wdt + gap
    if star:
        sx, sy, rr = x0 - gap + size * 0.6, h / 2, size * 0.42
        pts = []
        for i in range(10):
            ang = -np.pi / 2 + i * np.pi / 5
            rad = rr if i % 2 == 0 else rr * 0.45
            pts.append((sx + rad * np.cos(ang), sy + rad * np.sin(ang)))
        star_img = Image.open("../../assets/ui/results/ready/gold-star.png").convert("RGBA")
        side = round(size * 1.15)  # the game's own gold star sticker (FlightHUD's Star), not a drawn one
        star_img = star_img.resize((side, round(star_img.height * side / star_img.width)), Image.LANCZOS)
        out.alpha_composite(star_img, (round(sx - side / 2), round(sy - star_img.height / 2)))
    return out

lines = {
    "ffa": ([("FFA", RED), ("7:53", BLUE), ("0 pts", RED), ("1st", PURPLE)], True),
    "airspace": ([("AIRSPACE", RED), ("7:53", BLUE), ("Red 12", RED), ("-", INK), ("Blue 9", BLUE)], False),
    "vote": ([("VOTE", RED), ("0:12", BLUE)], False),
}
game = Image.open("game-view.png").convert("RGBA")
full_h = game.height
game = game.crop((0, 0, game.width, 380))  # (the top of Alan's screenshot: his red marks are lower down)
scale = 92 / (H + 2 * M) * full_h / 1080   # the strip is 92 points tall at 1080p
shots = []
for key, (parts, star) in lines.items():
    shot = game.copy()
    s = strip(parts, scale, star)
    shot.alpha_composite(s, ((shot.width - s.width) // 2, round(8 * full_h / 1080)))
    shots.append(shot)
# One sheet: the three over the game, and the three close up (full size pictures) under them.
close = [strip(p, 0.5, st) for p, st in lines.values()]
cw = max(c.width for c in close)
W = max(game.width, cw + 40)
sheet_out = Image.new("RGBA", (W, game.height * 3 + 30 * 3 + sum(c.height + 20 for c in close) + 20), (120, 120, 120, 255))
y = 0
for shot in shots:
    sheet_out.alpha_composite(shot, (0, y)); y += shot.height + 30
y += 10
for c in close:
    sheet_out.alpha_composite(c, ((W - c.width) // 2, y)); y += c.height + 20
sheet_out.convert("RGB").save("preview-pencil.png")
for key, shot in zip(lines, shots):
    shot.convert("RGB").save(f"preview-{key}.png")
