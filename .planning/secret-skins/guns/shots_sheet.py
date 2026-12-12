# Labels the Play capture of the Noob Blade's ten shots (staged still, FireShot's "old" looks) for Alan.
# usage: python shots_sheet.py <capture.jpg> <out.jpg>
import sys
from PIL import Image, ImageDraw, ImageFont

src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGB")
d = ImageDraw.Draw(im)
font = ImageFont.truetype("arialbd.ttf", 24)
small = ImageFont.truetype("arial.ttf", 19)
LABELS = [  # x centre, y top, name, note
    (265, 96, "Paper Pellet", "the tube's balls"),
    (610, 96, "Popper", "tiny bricks"),
    (872, 96, "Staple", "short red laser"),
    (1306, 96, "Thumbtack", "slingshot pellet"),
    (1655, 96, "Spitball", "paintballs + splat"),
    (262, 296, "Rubber Band", "flat plates, spinning"),
    (612, 296, "Stubby Crayon", "the red ball, 1 stud"),
    (875, 296, "Eraser", "small rocket"),
    (1175, 276, "Pencil", "big rocket + old explosion"),
    (890, 600, "Paperclip", "one long blue laser"),
]
for x, y, name, note in LABELS:
    for text, f, dy in ((name, font, 0), (note, small, 28)):
        w = d.textlength(text, font=f)
        d.text((x - w / 2, y + dy), text, font=f, fill="white", stroke_width=3, stroke_fill="black")
im.save(out, quality=92)
