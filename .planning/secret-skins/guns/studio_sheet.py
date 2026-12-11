"""The ten Noob Blade guns as built in Studio from the real old Roblox tools plus plain bricks: python studio_sheet.py
Copies the Studio captures into studio/ (so the sheets can be rebuilt) and writes guns-studio.jpg and guns-on-sword-studio.jpg."""
import os, shutil
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); KEEP = os.path.join(HERE, "studio"); os.makedirs(KEEP, exist_ok=True)
SRC = "C:/Users/gutie/.claude/projects/D--FlyFightPaper/e528c611-319b-485c-887d-c325f5ea0863/tool-results/mcp-Roblox_Studio-blob-%s.jpg"
PAPER, INK, SOFT, RUST = (246, 242, 232), (28, 30, 36), (90, 92, 100), (150, 60, 30)
F = lambda n, b=True: ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf" % ("b" if b else ""), n)


def shot(name, blob, box, size):
    dst = os.path.join(KEEP, name + ".jpg")
    if os.path.exists(SRC % blob): shutil.copyfile(SRC % blob, dst)
    return Image.open(dst).convert("RGB").crop(box).resize(size, Image.LANCZOS)


def page(title, cards, out, W, H, T=132, M=26, cols=2):
    rows = (len(cards) + cols - 1) // cols
    pg = Image.new("RGB", (M + cols * (W + M), 100 + rows * (T + H + M)), PAPER); dr = ImageDraw.Draw(pg); dr.text((M, 22), title, font=F(42), fill=INK)
    for i, (a, b, c, im) in enumerate(cards):
        x = M + (i % cols) * (W + M); y = 100 + (i // cols) * (T + H + M)
        dr.text((x, y), a, font=F(34), fill=INK); dr.text((x, y + 44), b, font=F(28), fill=RUST); dr.text((x, y + 84), c, font=F(26, False), fill=SOFT); pg.paste(im, (x, y + T))
    pg.save(out, quality=90); print(out, pg.size)


CARD = (610, 148, 1310, 568)
GUNS = [("pellet", "1797021683619-qcg7ef", "1  Paper Pellet Gun", "Plain bricks: a tube of little superballs", "fires: round bright balls"),
        ("popper", "1797021662794-eihe6n", "2  Point Popper", "Real Trowel, carrying tiny bricks", "fires: a burst of tiny studded bricks"),
        ("staple", "1797021663249-4d8h4r", "3  Staple Burst Gun", "Real Red Hyperlaser Gun", "fires: three short red laser bolts"),
        ("thumbtack", "1797021663663-6l2hpc", "4  Thumbtack Shooter", "Real Slingshot, hung fork down", "fires: slingshot pellets"),
        ("spitball", "1797021663878-id0a0d", "5  Spitball Straw", "Real Paintball Gun", "fires: paintballs that splat and stick"),
        ("rubber_band", "1797021523897-s5cw37", "6  Rubber Band Repeater", "Plain bricks: a stack of flat plates and a slot", "fires: a stream of spinning flat plates"),
        ("paperclip", "1797021524132-ogjsn5", "7  Precision Paperclip", "Real Hyperlaser Gun + a long barrel, glowing tip", "fires: one long thin blue laser"),
        ("crayon", "1797021524520-gu2o2u", "8  Stubby Crayon", "Real Superball in a brick socket", "fires: one big slow superball"),
        ("eraser", "1797021524736-mqqikj", "9  Guided Eraser", "Two small real launcher tubes + the Timebomb as a seeker eye", "fires: a small chasing rocket"),
        ("pencil", "1797021664104-xra4d7", "10  Pencil Launcher", "Real Rocket Launcher, made fatter", "fires: the classic big rocket, old round explosion")]
page("Noob Blade guns, built in Studio from the real old tools (all at one scale)",
     [(a, b, c, shot("card-" + k, blob, CARD, (860, 516))) for k, blob, a, b, c in GUNS], os.path.join(HERE, "guns-studio.jpg"), 860, 516)

CHASE, FRONT = (600, 200, 1320, 600), (600, 130, 1400, 575)
ON = [("a-chase", "1797021663477-o3mhtp", CHASE, "From the chase camera (what you see flying)", "Left to right: Paperclip, Pencil, Crayon, Thumbtack", ""),
      ("a-front", "1797021550022-giusn9", FRONT, "The same four, from the front and low", "Left to right: Thumbtack, Crayon, Pencil, Paperclip", ""),
      ("b-chase", "1797021550552-b5u88q", CHASE, "Four more, from the chase camera", "Left to right: Spitball, Eraser, Popper, Staple", ""),
      ("b-front", "1797021550866-o1vz7g", FRONT, "The same four, from the front and low", "Left to right: Staple, Popper, Eraser, Spitball", ""),
      ("c-chase", "1797021663027-d1mr65", CHASE, "The last two, from the chase camera", "Left: Rubber Band. Right: Pellet", ""),
      ("c-front", "1797021550349-n1s7hk", FRONT, "The same two, from the front and low", "Left: Pellet. Right: Rubber Band", "")]
page("Noob Blade: the guns hung under the sword, in Studio",
     [(a, b, c, shot("sword-" + k, blob, box, (900, 500))) for k, blob, box, a, b, c in ON], os.path.join(HERE, "guns-on-sword-studio.jpg"), 900, 500, T=96)
