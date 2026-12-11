# Stubby Crayon ball from behind at three sizes: half (0.65 studs), the real hit size (1.0), as first shown (1.3).
import sys
from PIL import Image, ImageDraw, ImageFont

src = sys.argv[1]  # folder holding the three Studio captures, then their ids in the order below
labels = ["Half size (0.65)", "Same size as the real hit (1.0)", "As first shown (1.3)"]
W, H, PAD, CAP = 640, 380, 16, 44
sheet = Image.new("RGB", (3 * W + 4 * PAD, H + CAP + 2 * PAD), "white")
font = ImageFont.truetype("arial.ttf", 26)
draw = ImageDraw.Draw(sheet)
for i, (blob, label) in enumerate(zip(sys.argv[2:5], labels)):
    im = Image.open(f"{src}/mcp-Roblox_Studio-blob-{blob}.jpg").crop((640, 190, 1280, 570))
    x = PAD + i * (W + PAD)
    draw.text((x, PAD + 6), label, fill="black", font=font)
    sheet.paste(im, (x, PAD + CAP))
sheet.save("D:/FlyFightPaper/.planning/secret-skins/guns/crayon-size.jpg", quality=92)
