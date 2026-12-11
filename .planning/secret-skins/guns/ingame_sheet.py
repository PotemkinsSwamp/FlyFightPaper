# The ten guns as the game itself hangs them on the Noob Blade (Play, 2026-12-11): six close shots, labelled.
import sys
from PIL import Image, ImageDraw, ImageFont

src = sys.argv[1]  # folder holding the Studio captures
shots = [("1797031676780-9tkr9f", "Staple Burst Gun (red laser) and Paper Pellet Gun"),
         ("1797031678181-3n3crf", "Thumbtack Shooter (slingshot) and Point Popper (trowel)"),
         ("1797031673263-f630a4", "Spitball Straw (paintball gun) and Precision Paperclip (blue laser)"),
         ("1797031675435-5rwnmf", "Stubby Crayon (superball) and Rubber Band Repeater"),
         ("1797031657291-gvssft", "Guided Eraser (two of them) with a Pencil Launcher beside"),
         ("1797031655921-ww799s", "Pencil Launcher (two of them)")]
W, H, PAD, CAP = 900, 400, 16, 44
sheet = Image.new("RGB", (2 * W + 3 * PAD, 3 * (H + CAP) + 4 * PAD), "white")
font = ImageFont.truetype("arial.ttf", 26)
draw = ImageDraw.Draw(sheet)
for i, (blob, label) in enumerate(shots):
    im = Image.open(f"{src}/mcp-Roblox_Studio-blob-{blob}.jpg").crop((300, 110, 1650, 710)).resize((W, H), Image.LANCZOS)
    x, y = PAD + (i % 2) * (W + PAD), PAD + (i // 2) * (H + CAP + PAD)
    draw.text((x, y + 6), label, fill="black", font=font)
    sheet.paste(im, (x, y + CAP))
sheet.save("D:/FlyFightPaper/.planning/secret-skins/guns/guns-in-game.jpg", quality=90)
