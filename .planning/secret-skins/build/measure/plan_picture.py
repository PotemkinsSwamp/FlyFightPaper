"""The plain picture for Alan: the concept with lettered arrows, and one plain sentence a letter underneath."""
from PIL import Image, ImageDraw, ImageFont

SRC = ".planning/secret-skins/idea-4-noob-blade.png"
OUT = ".planning/secret-skins/build/measure/noob-blade-plan-for-alan.jpg"
F = lambda n, b=False: ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf" % ("b" if b else ""), n)
INK, PAPER, DOT = (28, 30, 36), (246, 242, 232), (255, 255, 255)

# letter, dot centre (in free sky), arrow tip (on the piece), sentence
ROWS = [
    ("A", (150, 520), (330, 640), "Blade (the nose): about as long as the wings are wide. A wide flat diamond with a ridge down the middle, the same on top and underneath."),
    ("B", (140, 760), (205, 742), "Glowing edges: separate strips that really glow in the game, not paint."),
    ("C", (600, 90), (560, 205), "Wings: flat, 2 rows of 8 square studs each (32 on top), like old Roblox bricks. I follow this big view; the small one draws about 7 and a slight droop."),
    ("D", (170, 80), (270, 120), "Horn tips: curl up and inward, about a tenth of the wingspan tall."),
    ("E", (1010, 60), (1060, 205), "Handle: black with 5 rings, short. With the pommel it is about a third of the wingspan."),
    ("F", (1290, 300), (1150, 215), "Pommel (the engine): eight-sided gold nut; its back face is a glow piece. The pink sparkles are the trail, made later in the game."),
    ("G", (700, 60), (840, 110), "The noob is Roblox's own blocky body, added in the game. My Blender pictures will show a stand-in so you can compare."),
    ("H", (1130, 560), (1230, 470), "Underside: the picture never shows it. This is my question to you in the chat."),
]

src = Image.open(SRC).convert("RGB"); W, H = src.size
M, LH = 40, 46
font, bold = F(27), F(30, True)
probe = ImageDraw.Draw(Image.new("RGB", (10, 10)))


def wrap(text, width):
    lines, line = [], ""
    for w in text.split():
        t = (line + " " + w).strip()
        if probe.textlength(t, font=font) <= width: line = t
        else: lines.append(line); line = w
    return lines + [line]


wrapped = [wrap(t, W - 2 * M - 70) for _, _, _, t in ROWS]
panel = 70 + sum(len(w) * LH + 14 for w in wrapped) + 60
im = Image.new("RGB", (W, H + panel), PAPER); im.paste(src, (0, 0)); d = ImageDraw.Draw(im)
for letter, c, tip, _ in ROWS:
    d.line([c, tip], fill=INK, width=7); d.line([c, tip], fill=DOT, width=3)
    d.ellipse([tip[0] - 7, tip[1] - 7, tip[0] + 7, tip[1] + 7], fill=DOT, outline=INK, width=2)
    d.ellipse([c[0] - 26, c[1] - 26, c[0] + 26, c[1] + 26], fill=DOT, outline=INK, width=3)
    d.text(c, letter, font=bold, fill=INK, anchor="mm")
y = H + 24
d.text((M, y), "What I read off this picture, before building", font=F(34, True), fill=INK); y += 62
for (letter, _, _, _), lines in zip(ROWS, wrapped):
    d.ellipse([M, y + 2, M + 44, y + 46], fill=DOT, outline=INK, width=3); d.text((M + 22, y + 24), letter, font=bold, fill=INK, anchor="mm")
    for ln in lines: d.text((M + 70, y + 4), ln, font=font, fill=INK); y += LH
    y += 14
d.text((M, y + 4), "Size in the game: about 9 studs long and 7 wide, close to the UFO (8.4 by 7.3). The final size is measured on the chase view.", font=F(25), fill=(90, 90, 96))
im.save(OUT, quality=92); print(OUT, im.size)
