"""The shop's papers (src/client/PaperPieces.luau): cuts the seven drawings in assets/ui/shopdeals (Codex's, shared with the
Steam version's shop) into pieces and packs them on two sheets, the big paper as 2x2 tiles and the frame as its corners.

    python tools/art/shop_papers.py    -> assets/ui/shopdeals/ready/*.png, and prints PaperPieces's PIECES table
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parents[2] / "assets/ui/shopdeals"
OUT = HERE / "ready"


def piece(name, box=None, scale=1, size=None):
    im = Image.open(HERE / f"{name}.png").convert("RGBA")
    if box: im = im.crop(box)
    im = im.crop(im.getchannel("A").point(lambda a: 255 * (a > 40)).getbbox())
    size = size or (round(im.width * scale), round(im.height * scale))
    return im if size == im.size else im.resize(size, Image.LANCZOS)


def bleed(im):
    """Clear dots take the colour of the drawn dots beside them, so a scaled edge has no dark or white line."""
    solid = im.copy()
    for r in (2, 6, 16):
        blur = im.filter(ImageFilter.GaussianBlur(r))
        a = blur.getchannel("A")
        rgb = [Image.composite(c.point(lambda v: v), Image.new("L", im.size), a.point(lambda v: 255 * (v > 0))) for c in blur.split()[:3]]
        under = Image.merge("RGBA", rgb + [a.point(lambda v: 255 * (v > 0))])
        under.alpha_composite(solid)
        solid = under
    return Image.merge("RGBA", solid.split()[:3] + (im.getchannel("A"),))


def pack(name, pieces, width=1024, gap=8):
    x = y = row = 0
    places = {}
    for key, im in pieces:
        if x + im.width > width: x, y, row = 0, y + row + gap, 0
        places[key] = (x, y, im.width, im.height)
        x, row = x + im.width + gap, max(row, im.height)
    sheet = Image.new("RGBA", (width, y + row))
    for key, im in pieces: sheet.paste(im, places[key][:2])
    assert sheet.height <= 1024, (name, sheet.size)
    bleed(sheet).save(OUT / f"{name}.png")
    for key, (x, y, w, h) in places.items(): print(f"\t{key} = {{ \"{name}\", {x}, {y}, {w}, {h} }},")


strips = []
ROWS = ((135, 320), (355, 545), (575, 765), (808, 995))
NAMES = ("cream", "cream2", "cream3", "yellow", "red", "green", "mythical", "legendary", "rare", "common", "tan", "price")
for n, key in enumerate(NAMES):
    y0, y1 = ROWS[n // 3]
    x0, x1 = ((0, 492, 1190, 1536) if n > 8 else (0, 507, 1020, 1536))[n % 3:n % 3 + 2]
    strips.append((key, piece("strips", (x0, y0, x1, y1), 0.84)))
strips.sort(key=lambda p: p[0] in ("common", "tan", "price"))  # (the wide tan one with the small price patch)
strips[-3:] = [strips[-2], strips[-1], strips[-3]]
pack("strips", strips)

S = 0.74  # (a card's corner is drawn at about 0.65 of this on a 1080p screen)
cards = [(f"card{n + 1}", piece("cards", box, S)) for n, box in enumerate(((60, 105, 765, 660), (765, 105, 1480, 660), (45, 670, 622, 950), (622, 670, 1490, 950)))]
lines = [(key + "Line", piece("marks", (0, y0, 1536, y1), size=(1016, 12))) for key, (y0, y1) in zip(("mythical", "legendary", "rare", "common"), ((38, 100), (130, 196), (224, 284), (318, 380)))]
crosses = [(f"cross{n + 1}", piece("marks", (x0, 400, x1, 506), 0.55)) for n, (x0, x1) in enumerate(((50, 480), (538, 982), (1022, 1485)))]
soft = Image.new("L", (256, 96), 0)
ImageDraw.Draw(soft).ellipse((35, 30, 221, 66), fill=255)
soft = soft.filter(ImageFilter.GaussianBlur(12))
shadow = Image.merge("RGBA", [Image.new("L", soft.size, 255)] * 3 + [soft])
pack("cards", cards + [("outline", piece("marks", (180, 526, 1357, 1010), 0.6))] + [("soft", shadow)] + crosses + lines)

sky = piece("sky")
sky = sky.resize((1024, round(1024 * sky.height / sky.width)), Image.LANCZOS)
bleed(sky).save(OUT / "sky.png")
frame = Image.open(HERE / "frame.png").convert("RGBA")
frame.paste((0, 0, 0, 0), (42, 38, 1632, 903))  # (a breath of white was left inside)
small = Image.new("RGBA", (800, 800))  # the four corners as drawn; the game stretches what is between them
for x, y in ((0, 0), (1, 0), (0, 1), (1, 1)):
    small.paste(frame.crop((x * (frame.width - 400), y * (frame.height - 400), x * (frame.width - 400) + 400, y * (frame.height - 400) + 400)), (x * 400, y * 400))
small.save(OUT / "frame.png")
sheet = bleed(piece("sheet", size=(1920, 1080)))
for n in range(4):
    x, y = n % 2 * 960, n // 2 * 540
    sheet.crop((x, y, x + 960, y + 540)).save(OUT / f"sheet{n + 1}.png")
Image.open(HERE / "cork.png").resize((1024, 576), Image.LANCZOS).save(OUT / "cork.png")
print("sky", sky.size)
