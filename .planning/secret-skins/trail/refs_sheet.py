# One sheet of the real Roblox items found for the Noob Blade's trail (crops of two Studio captures).
# usage: python refs_sheet.py <closeup.jpg> <lineup.jpg> <out.jpg>
import sys
from PIL import Image, ImageDraw, ImageFont

close, line = Image.open(sys.argv[1]).convert("RGB"), Image.open(sys.argv[2]).convert("RGB")
CELLS = [  # source, box, name, note
    (close, (820, 190, 1120, 560), "Tix Bling", "Roblox's own Tix item (2016)"),
    (close, (400, 250, 520, 450), "Tickets Tie", "Roblox's, printed with Tix"),
    (line, (730, 290, 910, 420), "Builderman's hat", "Builders Club Hard Hat"),
    (line, (1040, 280, 1160, 430), "Bloxy Cola", "classic gear"),
    (line, (1260, 270, 1550, 440), "Gravity Coil", "classic gear"),
    (line, (1580, 300, 1770, 410), "Cheezburger", "classic gear"),
]
W, H = 300, 300
sheet = Image.new("RGB", (W * len(CELLS), H + 70), (46, 48, 56))
d = ImageDraw.Draw(sheet)
bold, small = ImageFont.truetype("arialbd.ttf", 22), ImageFont.truetype("arial.ttf", 17)
for i, (src, box, name, note) in enumerate(CELLS):
    crop = src.crop(box)
    k = min((W - 30) / crop.width, (H - 30) / crop.height)
    crop = crop.resize((int(crop.width * k), int(crop.height * k)), Image.LANCZOS)
    sheet.paste(crop, (i * W + (W - crop.width) // 2, (H - crop.height) // 2))
    for text, f, y in ((name, bold, H + 6), (note, small, H + 36)):
        d.text((i * W + (W - d.textlength(text, font=f)) / 2, y), text, font=f, fill="white")
sheet.save(sys.argv[3], quality=92)
