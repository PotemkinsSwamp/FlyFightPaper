"""Roblox product pictures (the icon in Roblox's buy box), one 512x512 PNG per picture, from art Alan already approved
(docs/plan/SHOP-LIVE-PLAN.md):
- a skin or trail: its fold cam print (.planning/first-minutes/fold-cards/cards.py), cut square, printed on the shop's
  torn cream square;
- everything else: the shop's own picture (weapons, chests, packs, clocks, jar; plane parts drawn by Codex from the game's
  renders, assets/ui/parts/; emotes drawn by Codex from a plain avatar's capture, assets/ui/emotes/pictures/) on its
  mint circle, on the torn cream square.
  python tools/art/product_icons.py   -> assets/ui/products/<picture>.png, .planning/products/icons-sheet.jpg
`PICTURE[product key]` names each product's picture; gifts and skip products reuse their item's."""
import importlib.util, json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
_spec = importlib.util.spec_from_file_location("cards", ROOT / ".planning/first-minutes/fold-cards/cards.py")
cards = importlib.util.module_from_spec(_spec); _spec.loader.exec_module(cards)  # ponytail: the approved prints' own code
OUT, SHEET = ROOT / "assets/ui/products", ROOT / ".planning/products"
UI = ROOT / "assets/ui"
SIZE = 512
SQUARE = Image.open(UI / "shop/ready/item-square.png").convert("RGBA")
CIRCLE = cards.tinted(Image.open(UI / "shop/ready/circle-pale.png").convert("RGBA"), (96, 170, 153))  # the shop's mint
LOOKS = json.load(open(ROOT / "config/looks.json", encoding="utf-8"))
COMMERCE = json.load(open(ROOT / "config/commerce.json", encoding="utf-8"))


def square_crop(picture, box=None):
    """The middle square of `box` (the print's own crop), as tall as the box."""
    x0, y0, x1, y1 = box or (0, 0, *picture.size)
    side = min(x1 - x0, y1 - y0)
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    return picture.crop((cx - side // 2, cy - side // 2, cx - side // 2 + side, cy - side // 2 + side))


def printed(texture):
    """`texture` printed on the torn cream square with its creases (cards.bake on the square paper)."""
    cards.CARD = SQUARE
    return cards.bake(texture).resize((SIZE, SIZE), Image.LANCZOS)


# Where the wide print's signature piece falls outside its middle square: the square's own picture (Alan's Comic Book
# needs both POW and ZAP; Thunderstorm its bolt).
SQUARE_PRINTS = {
    "comic_book": lambda: (cards.over(cards.flat("comic_book"), (cards.flat("comic_book-pow"), -10, 560, 480, 8),
                                      (cards.flat("comic_book-zap"), 560, 0, 480, -8)), (0, 0, 1024, 1024), 0),
    "thunderstorm": lambda: (cards.over(cards.flat("thunderstorm"), (cards.flat("thunderstorm-bolt"), 300, 0, 700, 0)), (0, 0, 1024, 1024), 0),
    "treasure_map": lambda: (cards.flat("treasure_map"), (120, 140, 640, 660), 0),  # the path, the compass and the X in one square
    "graffiti": lambda: (cards.SKIN_PRINTS["graffiti"]()[0], (90, 0, 590, 500), 0),  # the whole word in the square
    "cherry_blossom": lambda: (cards.flat("cherry_blossom"), (30, 20, 530, 520), 0),  # two branches full of blossom (the print's middle square is half bare)
}


def skin_print(name):
    picture, box, turn = (SQUARE_PRINTS.get(name) or cards.SKIN_PRINTS[name])()
    picture = picture.convert("RGB")
    if turn: picture = picture.rotate(turn, expand=True)
    return square_crop(picture, box)


def trail_print(index):
    if LOOKS["trails"][index]["card"] >= 60:
        return square_crop(cards.trail_print(index))
    name = LOOKS["trails"][index]["id"]
    if name in cards.REDRAWN:
        page, place = cards.REDRAWN[name]
        picture = cards.sheet(cards.HERE / f"trails-{page}.png", place, rows=1, least=60, white=250)
    else:
        picture = cards.sheet(cards.HERE / f"trails-{index // 6 + 1}.png", index % 6)
    return square_crop(picture)


def on_circle(*pieces):
    """Pieces (picture, share of the circle's width, x and y offsets as shares) on the mint circle on the cream square."""
    out = SQUARE.resize((SIZE, SIZE), Image.LANCZOS)
    c = round(SIZE * 0.84)
    out.alpha_composite(CIRCLE.resize((c, c), Image.LANCZOS), ((SIZE - c) // 2, (SIZE - c) // 2))
    for picture, share, dx, dy in pieces:
        p = picture.copy(); p.thumbnail((round(c * share * 0.74),) * 2, Image.LANCZOS)  # 0.74: inside the circle's round edge
        out.alpha_composite(p, (round((SIZE - p.width) / 2 + dx * SIZE), round((SIZE - p.height) / 2 + dy * SIZE)))
    return out


def inside(picture, reach=0.39):
    """The share for on_circle that keeps every drawn pixel within `reach` of the circle's width from its middle (the
    emotes' figures and props stayed inside the circle like the parts; review 2026-12-06)."""
    import numpy as np
    a = np.asarray(picture.getchannel("A")) > 40
    ys, xs = np.nonzero(a)
    far = np.sqrt((xs - picture.width / 2) ** 2 + (ys - picture.height / 2) ** 2).max() / max(picture.size)
    return reach / (0.74 * far)


def two_x(icon, text="2x"):
    """The house plate (charcoal, white words) in the corner: "2x" on boosts and passes so they never read as a pack;
    "Skin"/"Trail" on chests and the amount on packs, which look alike otherwise (review, 2026-12-06)."""
    tag = cards.plate(text, 250, 54, False)
    icon.alpha_composite(tag, (SIZE - tag.width - 34, SIZE - tag.height - 40))
    return icon


def quarter(path, i):
    """Chest `i` (0 paper, 1 sticker, 2 blue ribbon, 3 golden star) off a 2x2 chest sheet, trimmed to what's drawn."""
    sheet = Image.open(path).convert("RGBA")
    w, h = sheet.size[0] // 2, sheet.size[1] // 2
    piece = sheet.crop((i % 2 * w, i // 2 * h, i % 2 * w + w, i // 2 * h + h))
    return piece.crop(piece.getchannel("A").getbbox())


def art(name): return Image.open(UI / name).convert("RGBA")


def token():
    """The upgrade token as the game draws it (client/TokenBadge): a white paper arrow on a round blue paper."""
    from PIL import ImageDraw
    out = Image.new("RGBA", (1024, 1024))
    disc = Image.composite(Image.new("RGBA", CIRCLE.size, (52, 160, 240, 255)), Image.new("RGBA", CIRCLE.size), CIRCLE.getchannel("A")).resize((1000, 1000), Image.LANCZOS)
    out.alpha_composite(disc, (12, 12))
    draw = ImageDraw.Draw(out)
    for down, colour in ((46, (18, 78, 134, 255)), (0, (255, 252, 244, 255))):
        draw.polygon([(512, 208 + down), (816, 512 + down), (614, 512 + down), (614, 799 + down), (410, 799 + down), (410, 512 + down), (208, 512 + down)], fill=colour)
    return out


def weekly_deal():
    """One picture for all seven weekly deals (Alan 2026-12-19): the shop's star over its yellow and red strips, "Weekly deal"."""
    out, sheet = on_circle((art("shop/ready/icon-pass-star.png"), 0.62, 0, -0.2)), art("shopdeals/ready/strips.png")
    for text, box, wide, y, size in (("Weekly", (416, 156, 816, 290), 420, 226, 92), ("deal", (0, 298, 406, 434), 330, 338, 92)):
        strip = sheet.crop(box); strip = strip.resize((wide, round(wide * strip.height / strip.width)), Image.LANCZOS)
        out.alpha_composite(strip, ((SIZE - wide) // 2, y))
        cards.words(out, text, SIZE / 2, y + strip.height / 2, size, (255, 255, 255), box=wide - 70)
    return out


def pictures():
    """Picture name -> image."""
    out = {}
    for skin in LOOKS["skins"]: out["look_" + skin["id"]] = lambda s=skin: printed(skin_print(s["id"]))
    for i, trail in enumerate(LOOKS["trails"]):
        if any(p["key"] == "look_" + trail["id"] for p in COMMERCE["products"]):  # a Mythical's trail comes with it
            out["look_" + trail["id"]] = lambda i=i: printed(trail_print(i))
    for weapon in ("crayon", "spitball", "rubber", "paperclip", "eraser", "pencil"):
        out["part_" + weapon] = lambda w=weapon: on_circle((art(f"weapons/{w}.png"), 1, 0, 0))
    for part in sorted(p.stem for p in (UI / "parts").glob("*.png")):  # Codex's drawings of the plane parts (.planning/products/parts)
        out["part_" + part] = lambda part=part: on_circle((art(f"parts/{part}.png"), 1, 0, 0))
    for emote in sorted(p.stem for p in (UI / "emotes/pictures").glob("*.png")):  # Codex's drawings of a plain avatar mid-emote (.planning/products/emotes)
        out["emote_" + emote] = lambda emote=emote: on_circle((art(f"emotes/pictures/{emote}.png"), inside(art(f"emotes/pictures/{emote}.png")), 0, 0))
    out["starter_pack"] = lambda: on_circle((token(), 0.62, 0, -0.14),  # its four things, side by side
                                            (art("shop/ready/icon-paper-small.png"), 0.3, -0.21, 0.13),
                                            (quarter(UI / "hangarshelf/chests/classroom-chests.png", 0), 0.28, 0, 0.14),
                                            (art("shop/ready/icon-clock-star.png"), 0.3, 0.21, 0.13))
    for i, tier in enumerate(("paper", "sticker", "blue_ribbon", "golden_star")):
        out["chest_" + tier] = lambda i=i: two_x(on_circle((quarter(UI / "hangarshelf/chests/classroom-chests.png", i), 0.9, 0, -0.03)), "Skin")
        out["chest_trail_" + tier] = lambda i=i: two_x(on_circle((quarter(UI / "hangarshelf/chests/trail-chests.png", i), 0.9, 0, -0.03)), "Trail")
    for key, icon in (("paper_pack_1500", "icon-paper-small"), ("paper_pack_5000", "icon-stack"), ("paper_pack_7500", "icon-stack"),
                      ("paper_pack_15000", "icon-paper-pile"), ("paper_pack_40000", "icon-paper-box")):
        out[key] = lambda key=key, icon=icon: two_x(on_circle((art(f"shop/ready/{icon}.png"), 1, 0, -0.03)), f"{int(key.rsplit('_', 1)[1]):,}")
    for key, icon in (("paper_jar", "jar-full"),):
        out[key] = lambda icon=icon: on_circle((art(f"shop/ready/{icon}.png"), 1, 0, 0))
    for key, icon in (("paper_boost", "icon-clock-paper"), ("xp_boost", "icon-clock-star"),
                      ("permanent_2x_paper", "icon-pass-paper"), ("permanent_2x_xp", "icon-pass-star")):
        out[key] = lambda icon=icon: two_x(on_circle((art(f"shop/ready/{icon}.png"), 1, 0, -0.03)))
    for days in range(1, 8):  # the streak save: Codex's taped paper chain (.planning/products/streak), its days on the plate
        out[f"streak_save_{days}"] = lambda days=days: two_x(on_circle((art("shop/ready/icon-streak-chain.png"), inside(art("shop/ready/icon-streak-chain.png"), 0.44), 0, 0)),
                                                             f"{days} day" + "s" * (days > 1))
    out["weekly_deal"] = weekly_deal
    out["upgrade_token"] = lambda: on_circle((token(), 1, 0, 0))
    out["unfold"] = lambda: on_circle((token(), 0.62, 0, 0.0), *[(art("shop/ready/icon-paper-small.png"), 0.34, dx, dy) for dx, dy in ((-0.21, 0.19), (0.21, 0.19), (0, -0.28))])
    out["match_double"] = lambda: two_x(on_circle((art("shop/ready/icon-paper-pile.png"), 0.8, -0.06, 0.03), (art("shop/ready/icon-pass-star.png"), 0.45, 0.17, -0.16)))
    return out


def picture_for(product):
    """The picture a product uses: its own, its item's (gifts, and skips once they exist), or its kind's."""
    key = product["key"]
    if key.startswith("gift_"): key = key[5:]
    if key.startswith(("xp_boost", "paper_boost")): return key.rsplit("_", 1)[0]
    if key.startswith("match_double"): return "match_double"
    if key.startswith("deal_"): return "weekly_deal"
    return key


def main():
    OUT.mkdir(parents=True, exist_ok=True); SHEET.mkdir(parents=True, exist_ok=True)
    made = {}
    for name, make in pictures().items():
        made[name] = make(); made[name].save(OUT / f"{name}.png")
    missing = sorted({picture_for(p) for p in COMMERCE["products"]} - set(made))
    print(f"wrote {len(made)} pictures; still to draw: {len(missing)}: {', '.join(missing)}")
    names = {"look_" + l["id"]: l["name"] for l in LOOKS["skins"] + LOOKS["trails"]}
    catalog = json.load(open(ROOT / "config/catalog.json"))
    def walk(o):
        if isinstance(o, dict):
            if "id" in o and "name" in o and "paper_price" in o: names["part_" + o["id"]] = o["name"]
            for v in o.values(): walk(v)
        elif isinstance(o, list):
            for v in o: walk(v)
    walk(catalog)
    cols, cell, label = 10, 200, 34
    rows = -(-len(made) // cols)
    page = Image.new("RGBA", (cols * cell, rows * (cell + label)), (43, 45, 49, 255))  # about the buy box's dark grey
    for i, (name, im) in enumerate(made.items()):
        x, y = i % cols * cell, i // cols * (cell + label)
        page.alpha_composite(im.resize((cell - 16, cell - 16), Image.LANCZOS), (x + 8, y + 8))
        text = names.get(name, name.replace("_", " ").replace("chest trail", "trail chest").capitalize())
        cards.words(page, text, x + cell / 2, y + cell + label / 2 - 4, 22, (255, 255, 255), box=cell - 10)  # review only
    page.convert("RGB").save(SHEET / "icons-sheet.jpg", quality=92)


if __name__ == "__main__":
    main()
