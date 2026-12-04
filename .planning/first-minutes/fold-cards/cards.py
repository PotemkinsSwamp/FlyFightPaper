"""Fold cam box, Alan's notes 2026-12-03: skin and trail cards wear the look as printed paper, the name on a paper label
on top, and the weapon's Buy sits under its card. `bake` makes one printed card (reused for the real pictures);
run with `mock` to draw the before/after preview over frames of fold-cam-v2.mp4.
  python cards.py mock <scratch folder holding clean.png and before.png>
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


def skin(name, box=None, turn=0):
    picture = Image.open(SKINS / (name + ".png")).convert("RGB")
    if turn: picture = picture.rotate(turn, expand=True)
    return picture.crop(box or (0, 0, 1024, 468))


def sheet(path, index, cols=2, rows=3):
    """One rectangle of a Codex page of printed papers (white gaps between them), trimmed a little inside its edge."""
    page = Image.open(path).convert("RGB")
    ink = page.convert("L").point(lambda p: 255 if p < 236 else 0)
    def runs(counts, least):
        out, start = [], None
        for i, n in enumerate(list(counts) + [0]):
            if n >= least and start is None: start = i
            elif n < least and start is not None:
                if i - start > 40: out.append((start, i))
                start = None
        return out
    small = ink.resize((page.width, 1), Image.BOX), ink.resize((1, page.height), Image.BOX)
    xs, ys = runs(small[0].getdata(), 100), runs(small[1].getdata(), 100)
    assert len(xs) == cols and len(ys) == rows, (xs, ys)
    (x0, x1), (y0, y1) = xs[index % cols], ys[index // cols]
    return page.crop((x0 + 6, y0 + 6, x1 - 6, y1 - 6))


# ---- the mock-up ----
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


def look_card(texture, kind, name, tier, flip):
    """A skin's or trail's card, 350x192: the printed paper with what it is written across its top, and a smaller torn
    plate (the binder's card, in the rarity's tint) with the name, an even rim of print left round it. A name too
    long for one line gets a taller, wider plate and two lines."""
    card = bake(texture, flip).resize((350, 192), Image.LANCZOS)
    words(card, kind, 175, 34, 32, (255, 255, 255), weight=0.09)
    font = ImageFont.truetype(str(FONT), 46)
    two = font.getlength(name) > 232
    w, h = (306, 112) if two else (286, 86)
    plate = tinted(CARD.transpose(Image.FLIP_TOP_BOTTOM if flip else Image.ROTATE_180), TINT[tier]).resize((w, h), Image.LANCZOS)
    words(plate, name, w / 2, h / 2 - 2, 46, (255, 255, 255), box=w - 54, two=40)
    put(card, plate, (350 - w) / 2, 176 - h, turn=(1.2 if flip else -1.2), shadow=4)
    return card


def box(picture, x0, y0, skin_card, trail_card, gun, gun_name, under, who, rank):
    put(picture, skin_card, x0, y0, shadow=4)
    put(picture, trail_card, x0 + 818, y0, shadow=4)
    card = tinted(CARD, TINT["common"]).resize((420, 192), Image.LANCZOS)
    if gun: card.alpha_composite(gun, (34, 26))
    words(card, "Weapon", 273, 38, 38, (40, 30, 24), edge=(255, 248, 232), weight=0.05, fade=0.7)
    words(card, gun_name, 273, 114, 52, (40, 30, 24), edge=(255, 248, 232), box=230, two=52)
    put(picture, card, x0 + 374, y0, shadow=4)
    cx = x0 + 584
    if under[0] == "have": words(picture, under[1], cx, y0 + 236, 36, (255, 255, 255))
    else:
        strip = Image.open(ROOT / "assets/ui/mainmenu/ready/strip-green.png").convert("RGBA").resize((300, 75), Image.LANCZOS)
        put(picture, strip, cx - 150, y0 + 199, shadow=3)
        words(picture, under[1], cx, y0 + 236, 32, (255, 255, 255))
    words(picture, who, cx, y0 + 317, 68, (255, 222, 40))
    words(picture, rank, cx, y0 + 377, 42, (255, 255, 255))
    words(picture, "Tap to refold", cx, y0 + 430, 48, (255, 255, 255))


def mock(scratch):
    scratch = Path(scratch)
    clean = Image.open(scratch / "clean.png").convert("RGBA")
    clean = clean.resize((clean.width * 3 // 2, clean.height * 3 // 2), Image.LANCZOS)  # the game's 1080-high sheet
    before = Image.open(scratch / "before.png").convert("RGBA")
    before = before.resize(clean.size, Image.LANCZOS)
    x0, y0 = (clean.width - 1168) // 2, clean.height - 14 - 458
    view = (x0 - 70, y0 - 60, x0 + 1168 + 70, clean.height)
    gun = before.crop((x0 + 374 + 34, y0 + 70 + 26, x0 + 374 + 34 + 140, y0 + 70 + 26 + 140))  # the weapon's picture, off the frame
    a = clean.copy()
    box(a, x0, y0, look_card(skin("racing_stripe", (0, 0, 1024, 562)), "Skin", "Racing Stripe", "common", False),
        look_card(sheet(HERE / "trails-1.png", 0), "Trail", "Chalk Dust", "common", True),
        gun, "Paper Pellet Gun", ("have", "You have it"), "xxNOAHxx", "Dart")
    c = clean.copy()
    box(c, x0, y0, look_card(skin("comic_book", (0, 0, 1024, 562)), "Skin", "Comic Book", "rare", False),
        look_card(sheet(HERE / "trails-1.png", 3), "Trail", "Mini Paper Planes", "common", True),
        gun, "Paper Pellet Gun", ("have", "Yours at level 6"), "xxNOAHxx", "Dart")
    b = clean.copy()
    box(b, x0, y0, look_card(skin("galaxy", (0, 200, 1024, 762)), "Skin", "Galaxy", "rare", False),
        look_card(sheet(HERE / "trails-1.png", 5), "Trail", "Stardust", "rare", True),
        gun, "Paper Pellet Gun", ("buy", "Buy: 1,200 Paper"), "xxNOAHxx", "Dart")
    rows = [("NOW", before), ("NEW: yours already", a), ("NEW: a weapon you can buy, rare skin and trail", b), ("NEW: a long trail name", c)]
    w, h = view[2] - view[0], view[3] - view[1]
    page = Image.new("RGBA", (w, (h + 56) * len(rows)), (255, 255, 255, 255))
    for i, (title, shot) in enumerate(rows):
        ImageDraw.Draw(page).text((16, i * (h + 56) + 8), title, font=ImageFont.truetype("arialbd.ttf", 32), fill=(20, 20, 20))
        page.paste(shot.crop(view), (0, i * (h + 56) + 56))
    page.convert("RGB").save(HERE / "preview.jpg", quality=92)
    a.crop(view).convert("RGB").save(HERE / "preview-a.png")
    b.crop(view).convert("RGB").save(HERE / "preview-b.png")
    print("wrote", HERE / "preview.jpg", page.size)


if __name__ == "__main__":
    if sys.argv[1:2] == ["mock"]: mock(sys.argv[2])
