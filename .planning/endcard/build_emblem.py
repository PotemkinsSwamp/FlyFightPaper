"""Builds the end card emblem ("Fully loaded" school-supply arsenal, Alan 2026-12-15) from separate 2D pieces:
Codex's cut-out pieces (pieces/, from cut_sheets.py), the game's real logo and real paper plane.
Positions are written in the concept picture's pixels (concept-x.png, 941 x 1672) for the LEFT half; every
mirrored piece gets its twin on the right, red pieces swapped for blue. Layers are laid back to front, each
with a soft shadow that falls only on the pieces under it (the background stays see-through).
Run: python build_emblem.py   -> emblem.png (see-through), emblem-over-game.jpg, emblem-vs-concept.jpg"""
import math, os
from PIL import Image, ImageFilter, ImageChops

D = os.path.dirname(os.path.abspath(__file__))
A = "D:/FlyFightPaper/assets/ui/mainmenu/ready/"
CW, CH = 941, 1672                      # the concept's size
W, H = 1080, 1920                       # the emblem's canvas (the tall clip)
K = W / CW * 0.93                       # concept pixel -> canvas pixel (a little smaller: room round the edge)
OX, OY = W / 2 - 470.5 * K, H / 2 - 820 * K
SWAP = {"red": "blue", "yellow": "yellow"}
_cache = {}


def load(name):
    if name not in _cache:
        path = {"plane_white": A + "plane.png", "logo": A + "title.png"}.get(name, f"{D}/pieces/{name}.png")
        _cache[name] = Image.open(path).convert("RGBA")
        if name == "burst_blue": _cache[name] = _cache[name].transpose(Image.FLIP_LEFT_RIGHT)   # drawn mirrored
    return _cache[name]


def twin(name, swap):
    if not swap: return name
    for a, b in (("_red", "_blue"), ("_blue", "_red")):
        if name.endswith(a): return name[:-len(a)] + b
    return swap if isinstance(swap, str) else name


canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))


def lay(im, cx, cy, lift):
    """Puts a picture's centre at canvas (cx, cy); its shadow falls on what is already there."""
    global canvas
    x, y = round(cx - im.width / 2), round(cy - im.height / 2)
    if lift:
        sh = Image.new("L", (W, H), 0); sh.paste(im.getchannel("A"), (x + round(lift * .5), y + lift))
        sh = sh.filter(ImageFilter.GaussianBlur(lift * .9))
        sh = ImageChops.multiply(sh, canvas.getchannel("A")).point(lambda v: v * 0.5)
        dark = Image.new("RGBA", (W, H), (25, 14, 8, 0)); dark.putalpha(sh)
        canvas = Image.alpha_composite(canvas, dark)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0)); layer.paste(im, (x, y))
    canvas = Image.alpha_composite(canvas, layer)


def put(name, cx, cy, size, rot=0, mirror=True, swap=True, lift=7, flip=False, tip=None):
    """size: the piece's longest side, in concept pixels. rot: turn, degrees anticlockwise. tip: 'head' or 'tail' ->
    (cx, cy) is that END of a long piece drawn pointing right, not its middle. flip: mirror the piece itself first."""
    for side in ((0, 1) if mirror else (0,)):
        im = load(twin(name, swap) if side else name)
        if flip: im = im.transpose(Image.FLIP_LEFT_RIGHT)
        s = size * K / max(im.size)
        im = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
        L = max(im.size)
        im = im.rotate(rot, expand=True, resample=Image.BICUBIC)
        x, y = cx, cy
        if tip:                                           # walk from the end to the middle along the piece
            d = (-1 if tip == "head" else 1) * (L / 2) / K
            x, y = cx + d * math.cos(math.radians(rot)), cy - d * math.sin(math.radians(rot))
        if side: im = im.transpose(Image.FLIP_LEFT_RIGHT); x = CW - x
        lay(im, OX + x * K, OY + y * K, lift)


# ---- back to front --------------------------------------------------------------------------------------------
# crayon rays: the outermost marks, top and bottom
put("ray_yellow", 470, 250, 162, 90, mirror=False, tip="tail", lift=0)
put("ray_red", 432, 262, 135, 103, swap=False, tip="tail", lift=0)
put("ray_blue", 392, 285, 122, 118, swap=False, tip="tail", lift=0)
put("ray_yellow", 470, 1380, 162, -90, mirror=False, tip="tail", lift=0)
put("ray_red", 428, 1368, 135, -104, swap=False, tip="tail", lift=0)
put("ray_blue", 384, 1350, 128, -118, swap=False, tip="tail", lift=0)
put("ray_yellow", 338, 1325, 115, -132, swap=False, tip="tail", lift=0)
put("ray_yellow", 62, 470, 81, 152, swap=False, tip="tail", lift=0)
put("ray_yellow", 52, 1120, 81, 205, swap=False, tip="tail", lift=0)
# the big paper bursts: three overlapping halves a side, then the yellow one on the centre line
put("burst_red", 262, 560, 600, -28, lift=0)
put("burst_red", 262, 1105, 600, 28, lift=5)
put("burst_red", 236, 832, 760, 0, lift=5)
put("burst_yellow", 470, 825, 1150, 0, mirror=False, lift=6)
# protractors and ruler pieces
put("protractor", 300, 372, 200, 14, swap=False)
put("ruler_short", 345, 408, 135, 8, swap=False)
put("ruler_long", 300, 1300, 235, 200, swap=False)
# pencils and crayons splayed out at the sides
put("crayon_red", 58, 628, 350, 157, tip="head")
put("pencil_red", 50, 582, 500, 148, tip="head")
put("pencil_red", 95, 552, 500, 138, tip="head")
put("pencil_yellow", 28, 668, 500, -24, swap=False, tip="tail")
put("crayon_red", 36, 1030, 350, 203, tip="head")
put("pencil_yellow", 14, 995, 500, 192, swap=False, tip="head")
# brushes on the centre line, glue sticks
put("brush_red", 412, 322, 270, 100, tip="head")
put("brush_wide", 470, 268, 330, 90, mirror=False, tip="head")
put("pencil_yellow", 470, 1322, 500, -90, mirror=False, tip="head")
put("glue", 436, 545, 160, 8, swap=False)
# small things
put("tape", 66, 886, 100, 0, swap=False)
put("pot_red", 272, 640, 86)
put("clip_yellow", 350, 648, 78, 62, swap=False, lift=4)
put("clip_red", 402, 618, 96, 38, lift=4)
put("tack", 385, 522, 56, 10, swap=False, lift=4)
put("dashes_red", 405, 1010, 175, -62, lift=0)
put("scissors_red", 380, 1165, 225, -29)
put("eraser", 250, 1335, 92, -14, swap=False)
put("pot_yellow", 390, 1246, 82, swap="pot_green")
put("tack", 428, 1184, 54, -20, swap=False, lift=4)
for x, y, c, r in [(236, 312, "yellow", 12), (362, 440, "red", -8), (200, 636, "yellow", 6), (36, 764, "red", -5),
                   (76, 790, "purple", 9), (36, 816, "yellow", -12), (196, 956, "green", 4), (240, 957, "yellow", -7),
                   (170, 996, "purple", 11), (404, 1052, "yellow", -9), (440, 1026, "green", 7), (286, 1130, "blue", -6),
                   (316, 1146, "yellow", 10), (76, 1100, "red", -11), (190, 1282, "yellow", 8), (150, 1290, "purple", -10)]:
    put("tile_" + c, x, y, 38, r, lift=4)
# the four planes: ours at the top (white, blue stars), red and blue paper ones diving at the bottom
put("plane_white", 218, 462, 360, 0, swap=False, flip=True, lift=12)
put("plane_red", 205, 1128, 350, 180, lift=12)
# the real logo, on top of everything
put("logo", 470.5, 815, 745, 0, mirror=False, lift=14)

canvas.save(D + "/emblem.png")
frame = Image.open(D + "/frame-tall.png").convert("RGB").filter(ImageFilter.GaussianBlur(22)).point(lambda v: v * .8).convert("RGBA")
frame.alpha_composite(canvas); over = frame.convert("RGB"); over.save(D + "/emblem-over-game.jpg", quality=92)
con = Image.open(D + "/concept-x.png").convert("RGB").resize((W, H), Image.LANCZOS)
both = Image.new("RGB", (W * 2 + 30, H), (30, 30, 30)); both.paste(con, (0, 0)); both.paste(over, (W + 30, 0))
both.save(D + "/emblem-vs-concept.jpg", quality=88)
print("ok", canvas.getbbox())
