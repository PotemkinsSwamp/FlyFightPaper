"""The leaderboard as seen from far off, for the light town (tools/studio/light_town.lua): title, column words, and plain chalk marks where names
and numbers stand (never a real or made-up name). python tools/light_board.py OUT.lua [PREVIEW.png]: writes the picture as Luau, _G.LIGHT_BOARD."""
import random, sys
from PIL import Image, ImageDraw, ImageFont
W, H, S = 900, 300, 3  # pixels; drawn S times bigger, then shrunk
U = W / 952 * S  # one unit of the real board (src/client/ChalkLeaderboard.luau: DESIGN, COLUMNS, ROWS)
INK = [(244, 242, 232), (250, 222, 92), (248, 152, 192), (142, 210, 246), (164, 230, 124), (246, 243, 236), (150, 176, 200)]
rnd = random.Random(20261223)
layers = [Image.new("L", (W * S, H * S), 0) for _ in INK]
pens = [ImageDraw.Draw(l) for l in layers]
def words(pen, text, x, y, w, h):
    f = ImageFont.truetype("C:/Windows/Fonts/segoeprb.ttf", int(h * U))
    a, b, c, d = pens[pen].textbbox((0, 0), text, font=f)
    pens[pen].text((x * U + (w * U - (c - a)) / 2 - a, y * U + (h * U - (d - b)) / 2 - b), text, font=f, fill=255, stroke_width=S // 2, stroke_fill=255)
def mark(x, y, w, h):  # a written word seen from too far to read
    at = x
    while at < x + w - 4:
        n = min(rnd.uniform(9, 15), x + w - at)
        t = rnd.uniform(0.25, 0.45) * h
        pens[0].rounded_rectangle((at * U, (y + h * 0.3 - rnd.uniform(0, 3)) * U, (at + n - 3) * U, (y + h * 0.3 + t) * U), radius=3 * U, fill=205)
        at += n
words(0, "TOP PILOTS", 250, 4, 452, 44)
cw = (952 - 44 - 48) / 4
for c, word in enumerate(("WINS", "FOLDS", "PAPER", "LEVEL")):
    x = 22 + c * (cw + 16)
    words(c + 1, word, x, 56, cw, 28)
    if c:
        for y in range(56, 306, 14): pens[0].line((( x - 8) * U, y * U, (x - 8) * U, (y + 7) * U), fill=140, width=int(1.8 * U))
    for r, y in enumerate((94, 132, 164, 196, 228)):
        h = 38 if r == 0 else 32
        words(0, str(r + 1), x, y + 5, 20, h * 0.62)
        s = h * 0.82
        pens[5].rectangle(((x + 28) * U, (y + 3) * U, (x + 28 + s) * U, (y + 3 + s) * U), fill=255)
        pens[6].rectangle(((x + 31) * U, (y + 6) * U, (x + 25 + s) * U, (y + s) * U), fill=255)
        mark(x + 68, y + 4, rnd.uniform(62, 92), h - 8)
        mark(x + cw - 34, y + 4, 32, h - 8)
    pens[0].line((x * U, 266 * U, (x + cw) * U, 267 * U), fill=200, width=int(2 * U))
    mark(x + 40, 276, 70, 28)
small = [l.resize((W, H), Image.LANCZOS) for l in layers]
px = [l.load() for l in small]
if len(sys.argv) > 2:
    im = Image.new("RGB", (W, H), (17, 64, 40))
    for i, l in enumerate(small): im.paste(INK[i], (0, 0), l)
    im.save(sys.argv[2])
# run lengths: one letter for ink and strength (7 inks x 7 strengths; "a" = bare board), then the count
A = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
def cell(x, y):
    i = max(range(len(px) - 1, -1, -1), key=lambda k: (px[k][x, y] > 90, k in (5, 6) and k or 0, px[k][x, y]))
    v = round(px[i][x, y] / 255 * 7)
    return A[1 + i * 7 + v - 1] if v else "a"
out, last, n = [], None, 0
for y in range(H):
    for x in range(W):
        k = cell(x, y)
        if k == last: n += 1
        else:
            if last: out.append(last + (str(n) if n > 1 else ""))
            last, n = k, 1
out.append(last + str(n))
text = "".join(out)
inks = ",".join("{%d,%d,%d}" % c for c in INK)
open(sys.argv[1], "w").write('_G.LIGHT_BOARD={w=%d,h=%d,inks={%s},runs=[[%s]]}\n' % (W, H, inks, text))
print(len(text), "characters")
