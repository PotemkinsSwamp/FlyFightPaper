# Stubby Crayon ball: as first shown (1.3 studs) beside half size (0.65), from behind and from the front.
import sys
from PIL import Image, ImageDraw, ImageFont

src = sys.argv[1]  # folder holding the four Studio captures
shots = [("old_chase", "As shown before - from behind"), ("new_chase", "Half size - from behind"),
         ("old_front", "As shown before - from the front"), ("new_front", "Half size - from the front")]
ids = dict(zip([s[0] for s in shots], sys.argv[2:6]))
W, H, PAD, CAP = 720, 400, 16, 44
sheet = Image.new("RGB", (2 * W + 3 * PAD, 2 * (H + CAP) + 3 * PAD), "white")
font = ImageFont.truetype("arial.ttf", 26)
draw = ImageDraw.Draw(sheet)
for i, (key, label) in enumerate(shots):
    im = Image.open(f"{src}/mcp-Roblox_Studio-blob-{ids[key]}.jpg").crop((600, 180, 1320, 580))
    x, y = PAD + (i % 2) * (W + PAD), PAD + (i // 2) * (H + CAP + PAD)
    draw.text((x, y + 6), label, fill="black", font=font)
    sheet.paste(im, (x, y + CAP))
sheet.save("D:/FlyFightPaper/.planning/secret-skins/guns/crayon-size.jpg", quality=92)
