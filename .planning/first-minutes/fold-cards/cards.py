"""Fold cam cards (Alan's ruling 2026-12-04, docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md): a skin's or
trail's card is the torn card printed with a picture that stands for the look, with two small brown plates on top
("Skin" or "Trail", then the name). `bake` makes one printed card; a skin's print is a rectangle of its own flat
texture (`SKIN_PRINTS`); a trail's is drawn by Codex from a picture of the real trail (codex-trails-N.txt,
trail-refs-N.png, made with tools/art/trail_preview.py and TRAIL_CARD=<folder>).
  python cards.py skins | trails | all   -> skin-cards.jpg, trail-cards.jpg, all-cards.jpg (all 41 together)
  python cards.py box                    -> cards-in-box.jpg, two cards on a capture of the fold cam box
"""
import sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
CARD = Image.open(ROOT / "assets/ui/hangar/ready/card-wide.png").convert("RGBA")  # the binder's torn kraft card
SKINS = ROOT / "assets/models/planes/skins"
CREAM = (246, 240, 226)
TINT = {"common": (236, 235, 213), "rare": (155, 218, 250), "legendary": (255, 195, 105), "mythical": (219, 169, 246)}


def bake(texture, flip=False):
    """`texture` (any size, about 2.2:1) printed on the torn card: the card's own creases and torn outline, a pale
    fibre rim where the print stops at the tear. `flip`: the tear mirrored, so two cards side by side differ."""
    card = CARD.transpose(Image.FLIP_LEFT_RIGHT) if flip else CARD
    w, h = card.size
    print_ = texture.convert("RGB").resize((w, h), Image.LANCZOS)
    alpha = card.getchannel("A")
    grey = card.convert("L")
    inside = [p for p, a in zip(grey.getdata(), alpha.getdata()) if a > 250]
    middle = sorted(inside)[len(inside) // 2]
    # the creases: the card's light and dark round its middle grey, at 70% strength
    shade = grey.point(lambda p: max(0, min(255, round(128 * (1 + 0.7 * (p / middle - 1))))))
    lit = ImageChops.multiply(print_, Image.merge("RGB", [shade.point(lambda p: min(255, p * 2))] * 3))
    extra = Image.merge("RGB", [shade.point(lambda p: max(0, (p - 128) * 2))] * 3)
    lit = ImageChops.screen(lit, extra.point(lambda p: p // 3))
    # the tear: within about 4 px of the outline the print gives way to pale paper fibre
    core = alpha.point(lambda a: 255 if a > 200 else 0).filter(ImageFilter.MinFilter(9)).filter(ImageFilter.GaussianBlur(1.6))
    rim = ImageChops.subtract(alpha, core)
    out = Image.composite(Image.new("RGB", (w, h), CREAM), lit, rim.point(lambda p: round(p * 0.85)))
    out.putalpha(alpha)
    return out


def sheet(path, index, cols=2, rows=3, least=100, white=236):
    """One rectangle of a Codex page of printed papers (white gaps between them), trimmed a little inside its edge."""
    page = Image.open(path).convert("RGB")
    ink = page.convert("L").point(lambda p: 255 if p < white else 0)  # (`white`: higher for a page with a cream sheet on it)
    def runs(counts, least):
        out, start = [], None
        for i, n in enumerate(list(counts) + [0]):
            if n >= least and start is None: start = i
            elif n < least and start is not None:
                if i - start > 40: out.append((start, i))
                start = None
        return out
    small = ink.resize((page.width, 1), Image.BOX), ink.resize((1, page.height), Image.BOX)
    xs, ys = runs(small[0].getdata(), least), runs(small[1].getdata(), 100)  # (`least`: lower for a page whose rectangles fill less of its height)
    assert len(xs) == cols and len(ys) == rows, (xs, ys)
    (x0, x1), (y0, y1) = xs[index % cols], ys[index // cols]
    return page.crop((x0 + 6, y0 + 6, x1 - 6, y1 - 6))


# ---- drawing ----
FONT = next(Path.home().glob("AppData/Local/Roblox/Versions/*/content/fonts/Kalam-Regular.ttf"))


def words(picture, text, cx, cy, size, fill, edge=(0, 0, 0), weight=0.065, fade=1.0, box=None, two=34):
    """Kalam, centred on (cx, cy), with the game's dark edge. The file here is Kalam Regular: a little of the edge is
    drawn in the fill colour to stand in for Bold. `box`: wrap and shrink to this width."""
    def lay(size):
        font = ImageFont.truetype(str(FONT), size)
        lines, line = [], ""
        for word in text.split():
            trial = (line + " " + word).strip()
            if box and line and font.getlength(trial) > box: lines.append(line); line = word
            else: line = trial
        return font, lines + [line]
    font, lines = lay(size)
    while box and two < size and len(lines) > 1 and size > 38: size -= 2; font, lines = lay(size)  # one line down to 38, then two
    while box and (len(lines) > 2 or max(font.getlength(l) for l in lines) > box) and size > 22:
        size -= 2; font, lines = lay(size)
    if box and len(lines) == 2: size = min(size, two); font, lines = lay(size)
    layer = Image.new("RGBA", picture.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    step = size * 0.98
    y = cy - step * (len(lines) - 1) / 2
    for line in lines:
        bold = max(1, round(size * 0.035))
        if edge: draw.text((cx, y), line, font=font, fill=edge, anchor="mm", stroke_width=bold + max(2, round(size * weight)), stroke_fill=edge)
        draw.text((cx, y), line, font=font, fill=fill, anchor="mm", stroke_width=bold, stroke_fill=fill)
        y += step
    if fade < 1: layer.putalpha(layer.getchannel("A").point(lambda a: round(a * fade)))
    picture.alpha_composite(layer)


def tinted(image, tint):
    r, g, b, a = image.split()
    rgb = ImageChops.multiply(Image.merge("RGB", (r, g, b)), Image.new("RGB", image.size, tint))
    rgb.putalpha(a)
    return rgb


def put(picture, piece, x, y, turn=0, shadow=0):
    if turn: piece = piece.rotate(turn, expand=True, resample=Image.BICUBIC)
    if shadow:
        dark = Image.new("RGBA", piece.size, (0, 0, 0, 0))
        dark.putalpha(piece.getchannel("A").point(lambda a: round(a * 0.5)))
        pad = Image.new("RGBA", (piece.width + 40, piece.height + 40), (0, 0, 0, 0))
        pad.paste(dark, (20, 20))
        picture.alpha_composite(pad.filter(ImageFilter.GaussianBlur(shadow)), (round(x) - 20 + 2, round(y) - 20 + 4))
    picture.alpha_composite(piece, (round(x), round(y)))


LOOKS = __import__("json").load(open(ROOT / "config/looks.json"))
PLATE = Image.open(ROOT / "assets/ui/hangarshelf/ready/stat-label.png").convert("RGBA")  # torn white paper, 3.5:1
BROWN = (58, 54, 52)  # charcoal (Alan 2026-12-04, over kraft 206,150,104 and walnut)
# The plates as the game draws them (src/client/FoldCam.luau KIND, NAME, SMALL): top (the name's: its middle), width,
# letter size. Alan 2026-12-04: the words bigger.
KIND, NAME, SMALL = (16, 150, 30), (100, 262, 40), 33
OWN = ROOT / ".planning/skins"


def flat(name): return Image.open(SKINS / (name + ".png")).convert("RGBA")
def over(base, *layers):
    """The skin's own extra layers on its base sheet: (picture, x, y, width, turn) in the base's 1024 pixels."""
    base = base.copy()
    for picture, x, y, width, turn in layers:
        picture = picture.resize((width, round(picture.height * width / picture.width)), Image.LANCZOS)
        if turn: picture = picture.rotate(turn, expand=True, resample=Image.BICUBIC)
        base.alpha_composite(picture, (x, y))
    return base


# Each skin's print: its flat sheet (or its own layers stacked as the game stacks them), the rectangle cut from it
# (as wide as 1.82 times its height: the card's shape on screen), and a quarter turn where the pattern reads better lying down.
def layered(name, box):
    # Krita and GIMP save the visible result alongside the editable layers.
    import io, zipfile
    with zipfile.ZipFile(OWN / "catalog/layers" / (name + ".ora")) as source:
        return Image.open(io.BytesIO(source.read("mergedimage.png"))).convert("RGB"), tuple(box), 0


import json as _json
_crops = _json.loads((OWN / "catalog/layers/crops.json").read_text())
SKIN_PRINTS = {
    **{k: (lambda name=k, box=v: layered(name, box)) for k, v in _crops.items()},
    "hazard_stripes": lambda: (Image.open(OWN / "sheet/test-skin-hazard.png"), (0, 0, 700, 384), 0),
    "carbon_fiber": lambda: (flat("carbon_fiber"), (120, 0, 760, 351), 0),
    "racing_stripe": lambda: (flat("racing_stripe"), (0, 253, 1024, 815), 90),
    "eight_bit": lambda: (flat("eight_bit"), (0, 0, 640, 351), 0),
    "neon_grid": lambda: (flat("neon_grid"), (0, 0, 640, 351), 0),
    "flame_decals": lambda: (flat("flame_decals"), (0, 402, 1024, 964), 180),
    "tie_dye": lambda: (flat("tie_dye"), (0, 120, 720, 515), 0),
    "jungle_camo": lambda: (flat("jungle_camo"), (0, 0, 820, 450), 0),
    "checkered_flag": lambda: (flat("checkered_flag"), (0, 0, 820, 450), 0),
    "tiger_stripes": lambda: (flat("tiger_stripes"), (0, 40, 760, 458), 0),
    "desert_camo": lambda: (flat("desert_camo"), (0, 0, 820, 450), 0),
    "digital_camo": lambda: (flat("digital_camo"), (0, 0, 820, 450), 0),
    "plaid": lambda: (flat("plaid"), (0, 0, 700, 385), 0),
    "denim": lambda: (flat("denim"), (0, 300, 720, 696), 0),  # its pockets, rivets and patch (the sheet's right strip is clipped)
    "notebook_doodles": lambda: (flat("notebook_doodles"), (0, 0, 820, 450), 0),
    "leopard_spots": lambda: (flat("leopard_spots"), (0, 0, 700, 385), 0),
    "lava": lambda: (flat("lava"), (0, 0, 800, 439), 0),
    "galaxy": lambda: (over(flat("galaxy"), (flat("galaxy-stars"), 0, 0, 1024, 0), (flat("galaxy-planets-a"), -10, 310, 700, 0)), (0, 200, 1024, 762), 0),
    "slime": lambda: (flat("slime"), (0, 0, 1024, 562), 0),
    "holographic": lambda: (over(flat("holographic"), (flat("holographic-rainbow"), 0, 0, 1024, 0)), (0, 0, 820, 450), 0),
    "glitch": lambda: (flat("glitch"), (0, 0, 820, 450), 0),
    "thunderstorm": lambda: (over(flat("thunderstorm"), (flat("thunderstorm-bolt"), 640, 0, 560, 0)), (0, 0, 1024, 562), 0),
    "circuit_board": lambda: (flat("circuit_board"), (0, 0, 820, 450), 0),
    "comic_book": lambda: (over(flat("comic_book"), (flat("comic_book-pow"), -17, 270, 460, 8), (flat("comic_book-zap"), 598, 20, 460, -8)), (0, 100, 1024, 662), 0),
    "treasure_map": lambda: (flat("treasure_map"), (0, 215, 725, 613), 0),  # the dotted path, the compass and the X
    "cherry_blossom": lambda: (flat("cherry_blossom"), (0, 0, 720, 395), 0),
    "chrome": lambda: (flat("chrome"), (0, 0, 720, 395), 0),
    "graffiti": lambda: (over(flat("graffiti"), (flat("graffiti-fly-1"), 100, 90, 200, 0), (flat("graffiti-fly-2"), 240, 90, 200, 0),
                              (flat("graffiti-fly-3"), 380, 90, 200, 0)), (0, 0, 720, 395), 0),  # the wall with "Fly" sprayed on it
    "shark_jet": lambda: (Image.open(OWN / "shark/build/chin-13/skin-color.png"), (180, 560, 880, 944), 0),
    "ninja": lambda: (Image.open(OWN / "ninja/build/tail-10/skin-color.png"), (0, 128, 700, 512), 0),
    "hot_rod": lambda: (Image.open(OWN / "hot_rod/build/whole-06/skin-color.png"), (180, 330, 880, 714), 0),
    "stealth": lambda: (Image.open(OWN / "stealth/build/whole-06/skin-color.png"), (300, 620, 1000, 1004), 0),
    "race_car": lambda: (Image.open(OWN / "race_car/build/whole-09/skin-color.png"), (40, 380, 780, 786), 0),
    "dragon": lambda: (Image.open(OWN / "dragon/roblox/game/up/whole-color.png"), (0, 420, 740, 826), 0),
    "origami_crane": lambda: (Image.open(SKINS / "crane/crane-color.png"), (0, 640, 700, 1024), 0),
}


def skin_print(name):
    picture, box, turn = SKIN_PRINTS[name]()
    picture = picture.convert("RGB")
    if turn: picture = picture.rotate(turn, expand=True)
    return picture.crop(box)


def plate(text, w, size, flip, least=None):
    """A small torn paper plate in plain brown, its own shape (never stretched), the words white with the dark edge.
    A long name drops to `least` in size, then the plate grows to fit it: the paper fits its words."""
    font = ImageFont.truetype(str(FONT), size)
    while least and size > least and font.getlength(text) > w - 46: size -= 1; font = ImageFont.truetype(str(FONT), size)
    w = max(w, round(font.getlength(text)) + 44)
    h = round(w * PLATE.height / PLATE.width)
    paper = tinted(PLATE.transpose(Image.ROTATE_180) if flip else PLATE, BROWN).resize((w, h), Image.LANCZOS)
    words(paper, text, w / 2, h / 2 - 2, size, (255, 255, 255))
    return paper


def look_card(texture, kind, name, flip):
    """A skin's or trail's card, 350x192 as the fold cam shows it: the printed paper, and on top two small plates
    (what it is, then its name), centred, leaving most of the print showing (Alan's sketch)."""
    card = bake(texture, flip).resize((350, 192), Image.LANCZOS)
    top, low = plate(kind, KIND[1], KIND[2], flip), plate(name, NAME[1], NAME[2], not flip, least=SMALL)
    put(card, top, (350 - top.width) / 2, KIND[0], turn=(-1.5 if flip else 1.5), shadow=3)
    put(card, low, (350 - low.width) / 2, NAME[0] - low.height / 2, turn=(1.2 if flip else -1.2), shadow=3)
    return card


def page(cards, path, cols=4, ground=(98, 122, 148)):
    """Cards laid out together on a plain ground the colour of the game's sky at a distance."""
    rows = -(-len(cards) // cols)
    out = Image.new("RGBA", (cols * 390 + 30, rows * 232 + 30), ground + (255,))
    for i, card in enumerate(cards):
        if card: put(out, card, 35 + (i % cols) * 390, 35 + (i // cols) * 232, shadow=4)
    out.convert("RGB").save(path, quality=93)
    print("wrote", path, out.size)


REDRAWN = {"storm_sparks": (4, 0), "photo_finish": (4, 1), "confetti": (5, 0), "silver_chaff": (5, 1)}  # Codex's second go at these: page (one row of two), place


def trail_print(index):
    """Trail `index` (in config/looks.json order) off Codex's pages trails-1..3.png (six a page), cut to the card's shape."""
    name = LOOKS["trails"][index]["id"]
    slot = LOOKS["trails"][index]["card"]
    if slot >= 60:
        j = slot - 60
        x = (0,437,873,1310)
        y = (0,240,468,689,914,1200)
        col,row = j%3,j//3
        return Image.open(HERE / "trail-patterns.png").crop((x[col]+5,y[row]+6,x[col+1]-5,y[row+1]-6))
    index = slot - 35
    picture = sheet(HERE / ("trails-%d.png" % REDRAWN[name][0]), REDRAWN[name][1], rows=1, least=60, white=250) if name in REDRAWN else sheet(HERE / ("trails-%d.png" % (index // 6 + 1)), index % 6)
    w, h = picture.size
    keep = min(w, round(h * 350 / 192)); tall = round(keep * 192 / 350)
    return picture.crop(((w - keep) // 2, (h - tall) // 2, (w - keep) // 2 + keep, (h - tall) // 2 + tall))


def skin_cards(): return [look_card(skin_print(s["id"]), "Skin", s["name"], i % 2 == 1) for i, s in enumerate(LOOKS["skins"])]
def trail_cards(): return [look_card(trail_print(i), "Trail", t["name"], i % 2 == 0) for i, t in enumerate(LOOKS["trails"])]


def in_box():
    """Two of the cards laid over a Play capture of the fold cam box (live-3d-cards.png, older and shorter side cards),
    at the box's own scale: how they sit either side of the weapon's card."""
    k = 1 / 0.6652  # the capture's pixels to the box's
    shot = Image.open(HERE / "live-3d-cards.png").convert("RGBA").crop((0, 0, 1040, 436))
    shot = shot.resize((round(1040 * k), round(436 * k)), Image.LANCZOS)
    trail = [t["id"] for t in LOOKS["trails"]].index("confetti")
    put(shot, look_card(skin_print("tie_dye"), "Skin", "Tie-Dye", False), round(127.7 * k), round(102.5 * k), shadow=4)
    put(shot, look_card(trail_print(trail), "Trail", "Confetti", True), round(670.5 * k), round(102.5 * k), shadow=4)
    shot.convert("RGB").save(HERE / "cards-in-box.jpg", quality=92)


def pack():
    """Fixed slots keep existing prints stable when the catalog grows."""
    prints = {}
    for item in LOOKS["skins"]:
        slot = item["card"]
        prints[slot] = bake(skin_print(item["id"]), slot%2 == 1)
    for i,item in enumerate(LOOKS["trails"]):
        slot = item["card"]
        assert slot not in prints
        prints[slot] = bake(trail_print(i), slot%2 == 1)
    for n in range(0, max(prints)+1, 15):
        out = Image.new("RGBA", (1024, 1024))
        for k in range(15):
            if n+k in prints:
                out.paste(prints[n+k].resize((341,187), Image.LANCZOS), (k%3*341,k//3*204))
        out.save(HERE / f"pack-{n // 15 + 1}.png")
        ground = Image.new("RGBA", out.size, (98, 122, 148, 255)); ground.alpha_composite(out)
        ground.convert("RGB").save(HERE / f"pack-{n // 15 + 1}-look.jpg", quality=90)


if __name__ == "__main__":
    if sys.argv[1:2] == ["pack"]: pack()
    if sys.argv[1:2] == ["plates"]:  # the plate colour options, all 41 cards each
        for tag, colour in (("kraft", (206, 150, 104)), ("walnut", (122, 82, 54)), ("charcoal", (58, 54, 52))):
            BROWN = colour
            page(skin_cards() + [None] + trail_cards(), HERE / f"plates-{tag}.jpg", cols=6)
    if sys.argv[1:2] == ["skins"]: page(skin_cards(), HERE / "skin-cards.jpg")
    if sys.argv[1:2] == ["trails"]: page(trail_cards(), HERE / "trail-cards.jpg")
    if sys.argv[1:2] == ["all"]: page(skin_cards() + [None] + trail_cards(), HERE / "all-cards.jpg", cols=6)
    if sys.argv[1:2] == ["box"]: in_box()
