"""The real 2008 Roblox tools, photographed in Studio, laid out for Alan: python real_sheet.py  ->  real-2008-tools.jpg"""
import os, shutil
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); REAL = os.path.join(HERE, "real"); os.makedirs(REAL, exist_ok=True)
SRC = "C:/Users/gutie/.claude/projects/D--FlyFightPaper/e528c611-319b-485c-887d-c325f5ea0863/tool-results/mcp-Roblox_Studio-blob-%s.jpg"
PAPER, INK, SOFT = (246, 242, 232), (28, 30, 36), (90, 92, 100)
F = lambda n, b=True: ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf" % ("b" if b else ""), n)
# file, the real tool, the weapon it would stand for, what it fires
ROWS = [("rocket-launcher", "1797020785193-33x2qv", "Rocket Launcher (2008)", "10  Pencil Launcher", "the classic big rocket, old round explosion"),
        ("slingshot", "1797020785379-qkgqa0", "Slingshot (2008)", "4  Thumbtack Shooter", "slingshot pellets"),
        ("paintball-gun", "1797020774494-jya7hf", "Paintball Gun (2008)", "5  Spitball Straw", "paintballs that splat and stick"),
        ("superball", "1797020806347-8qxjqf", "Superball (2008)", "8  Stubby Crayon", "one big slow superball"),
        ("trowel", "1797020785749-d9zbpp", "Trowel (2008, the brick-wall tool)", "2  Point Popper", "a burst of tiny studded bricks"),
        ("hyperlaser-blue", "1797020786226-uozuuz", "Hyperlaser Gun (blue; 2013, not 2008)", "7  Precision Paperclip", "one long thin blue laser"),
        ("hyperlaser-red", "1797020785688-48znjn", "Red Hyperlaser Gun (2013, not 2008)", "3  Staple Burst Gun", "three short red laser bolts"),
        ("timebomb", "1797020785964-3a4m7i", "Timebomb (2008)", "no weapon yet", "nothing: a real 2008 tool with no job in the list")]
W, H, M, T = 860, 520, 26, 132
cards = []
for name, blob, tool, weapon, fires in ROWS:
    dst = os.path.join(REAL, name + ".jpg")
    if os.path.exists(SRC % blob): shutil.copyfile(SRC % blob, dst)
    im = Image.open(dst).convert("RGB"); cx, cy = im.width // 2, im.height // 2; side = min(im.height, 640)
    im = im.crop((cx - side * W // H // 2, cy - side // 2, cx + side * W // H // 2, cy + side // 2)).resize((W, H), Image.LANCZOS); cards.append((tool, weapon, fires, im))
cols = 2; rows = (len(cards) + 1) // 2
page = Image.new("RGB", (M + cols * (W + M), 100 + rows * (T + H + M)), PAPER); dr = ImageDraw.Draw(page)
dr.text((M, 22), "The real old Roblox tools (Roblox's own models, photographed in Studio)", font=F(42), fill=INK)
for i, (tool, weapon, fires, im) in enumerate(cards):
    x = M + (i % cols) * (W + M); y = 100 + (i // cols) * (T + H + M)
    dr.text((x, y), weapon, font=F(34), fill=INK); dr.text((x, y + 44), tool, font=F(28), fill=(150, 60, 30)); dr.text((x, y + 84), ("" if weapon.startswith("no ") else "fires: ") + fires, font=F(26, False), fill=SOFT)
    page.paste(im, (x, y + T))
out = os.path.join(HERE, "real-2008-tools.jpg"); page.save(out, quality=90); print(out, page.size)
