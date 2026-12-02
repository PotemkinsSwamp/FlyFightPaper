# Mock-up of the tally-mark help, from the game's own pieces (report card mock, sticky note, tutorial arrow and frame,
# green button). Three 1920x1080 screens + one sheet for Alan.
import glob, math, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

R = r"D:\FlyFightPaper"
OUT = os.path.dirname(os.path.abspath(__file__))
INK = (40, 30, 24)
FONT = glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\content\fonts\Kalam-Regular.ttf"))[0]
def font(size): return ImageFont.truetype(FONT, size)
def art(p): return Image.open(os.path.join(R, p)).convert("RGBA")

# --- the game behind: the real end-of-match shot's classroom, stretched as a stand-in, and its jar card
shot = Image.open(os.path.join(R, ".planning/report-card-jar.jpg")).convert("RGBA")
room = shot.crop((0, 44, 285, 465)).resize((1920, 1080)).filter(ImageFilter.GaussianBlur(6))  # (above the jar card)
jar = shot.crop((55, 470, 270, 645))
jar = jar.resize((int(jar.width * 1.47), int(jar.height * 1.47)))
# --- the report card (page 680x900), from the approved tally-box mock; box frame at page (503,43)-(644,166)
card = Image.open(os.path.join(R, ".planning/tally-marks/1-report-card.jpg")).convert("RGBA").crop((11, 12, 525, 692)).resize((680, 900))
SOLO = (1220, 40)  # the card's usual spot (RoundEnd LAYOUT.solo)
HELP = (40, 40)  # first game: the card slides left so the note and arrow have room beside its tally box

def box(at):
    return (at[0] + 503, at[1] + 43, at[0] + 644, at[1] + 166)
def centre(b): return ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2)

def base(jar_at=(882, 660)):
    s = room.copy()
    if jar_at: s.alpha_composite(jar, jar_at)
    return s

def dim(s, a=0.55):
    s.alpha_composite(Image.new("RGBA", s.size, (20, 14, 8, int(255 * a))))

def words(d, xy, text, size, fill=INK, anchor="mm", edge=None):
    f = font(size)
    if edge:
        d.text(xy, text, font=f, fill=fill, anchor=anchor, stroke_width=max(2, size // 12), stroke_fill=edge)
    else:
        d.text(xy, text, font=f, fill=fill, anchor=anchor, stroke_width=1, stroke_fill=fill)  # Kalam Bold stand-in

LINES = ["Play a match: 1 mark.", "Finish in the top half: 2 marks.", "Every mark: 1% more Paper (up to 20%).",
         "Leave for 15 minutes and they rub out."]

def note(w, h):
    """The wide sticky note, sliced as InviteWelcome does: tape and peeled corner kept, the middle taller."""
    src = art("assets/ui/ingame/ready/sticky-wide.png")
    src = src.resize((w, int(src.height * w / src.width)))
    top, bottom = int(src.height * 0.40), int(src.height * 0.25)
    out = Image.new("RGBA", (w, h))
    out.alpha_composite(src.crop((0, 0, w, top)), (0, 0))
    out.alpha_composite(src.crop((0, top, w, src.height - bottom)).resize((w, h - top - bottom)), (0, top))
    out.alpha_composite(src.crop((0, src.height - bottom, w, src.height)), (0, h - bottom))
    d = ImageDraw.Draw(out)
    words(d, (w / 2, 135), "Tally marks", 64)
    for i, line in enumerate(LINES):
        words(d, (w / 2, 215 + i * 56), line, 40)
    btn = art("assets/ui/hangar/ready/button-green.png").resize((280, 92))
    words(ImageDraw.Draw(btn), (140, 44), "Got it!", 48, fill=(255, 255, 255), edge=INK)
    out.alpha_composite(btn, (int(w / 2 - 140), h - 150))
    return out

def frame(s, b):
    """The tutorial crayon frame, its band on the box's own printed border."""
    x0, y0, x1, y1 = int(b[0] - 10), int(b[1] - 18), int(b[2] + 18), int(b[3] + 18)  # (left: clear of "REPORT CARD")
    src, k, S = art("assets/ui/tutorial/ready/frame-box.png"), 64, 0.42  # 9-slice as the game's ScaleType.Slice
    w, h, c = x1 - x0, y1 - y0, int(64 * S)
    out = Image.new("RGBA", (w, h))
    xs, ys = [(0, k, 0, c), (k, 512 - k, c, w - c), (512 - k, 512, w - c, w)], [(0, k, 0, c), (k, 256 - k, c, h - c), (256 - k, 256, h - c, h)]
    for sx0, sx1, dx0, dx1 in xs:
        for sy0, sy1, dy0, dy1 in ys:
            out.alpha_composite(src.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0)), (dx0, dy0))
    s.alpha_composite(out, (x0, y0))
    return w / 2, h / 2

def arrow(s, b, half, toward):
    """As PaperUI.pointArrow: just outside the frame on the side facing the note, pointing in."""
    a = art("assets/ui/tutorial/ready/arrow-big.png").resize((150, 94))
    c = centre(b)
    ax, ay = toward[0] - c[0], toward[1] - c[1]
    n = math.hypot(ax, ay); ax, ay = ax / n, ay / n
    edge = min(half[0] / abs(ax) if abs(ax) > 1e-3 else 1e9, half[1] / abs(ay) if abs(ay) > 1e-3 else 1e9)
    tip = (c[0] + ax * (edge + 70), c[1] + ay * (edge + 70))
    r = a.rotate(math.degrees(math.atan2(ay, -ax)), expand=True, resample=Image.BICUBIC)
    s.alpha_composite(r, (int(tip[0] - r.width / 2), int(tip[1] - r.height / 2)))

def ask(s, b):
    q = art("assets/ui/ingame/ready/sticky-note.png").resize((36, 38)).rotate(-7, expand=True, resample=Image.BICUBIC)
    words(ImageDraw.Draw(q), (q.width / 2, q.height / 2 + 3), "?", 34)
    s.alpha_composite(q, (int(b[2] - 4 - q.width / 2), int(b[3] - 4 - q.height / 2)))  # on the corner, clear of "+8% Paper" and the table

# 1. First game: everything else dimmed, the card held (slid left), the arrow points at its box from the note.
a = base(jar_at=None); dim(a); a.alpha_composite(card, HELP)
b1 = box(HELP); half = frame(a, b1)
n = note(900, 600); NX, NY = 830, 30
a.alpha_composite(n, (NX, NY)); arrow(a, b1, half, (NX, centre(b1)[1] + 20))
# 2. Every game after: a small "?" in the box's corner; the whole box is the button.
b = base(); b.alpha_composite(card, SOLO); ask(b, box(SOLO))
# 3. A tap on the box: the same note in the middle of the screen.
c = base(); c.alpha_composite(card, SOLO); ask(c, box(SOLO)); dim(c)
c.alpha_composite(n, (960 - 450, 540 - 300))

for name, im in (("tally-help-1-first-game", a), ("tally-help-2-later", b), ("tally-help-3-tapped", c)):
    im.convert("RGB").save(os.path.join(OUT, name + ".png"))

# Sheet for Alan: three screens + a close-up of the "?".
W = 960
sheet = Image.new("RGB", (W * 2 + 30, 2 * (540 + 56) + 20), (30, 30, 30))
d = ImageDraw.Draw(sheet)
lab = ImageFont.truetype("arial.ttf", 30)
cells = [("1. First game: card slides left, the rest dimmed", a), ("2. Every game after: a small ? on the box", b),
         ("3. A tap on the box: the same note", c), ("Close-up: the ? in the box's corner", None)]
for i, (title, im) in enumerate(cells):
    x, y = 10 + (i % 2) * (W + 10), 10 + (i // 2) * (540 + 56)
    d.text((x, y), title, font=lab, fill=(255, 255, 255))
    if im is None:
        bx = box(SOLO)
        im = b.crop((int(bx[0] - 260), int(bx[1] - 40), int(bx[2] + 40), int(bx[1] - 40 + 270))).resize((W, int(270 * W / 444)))
        im = im.crop((0, 0, W, 540))
    else:
        im = im.resize((W, 540))
    sheet.paste(im.convert("RGB"), (x, y + 46))
sheet.save(os.path.join(R, ".planning/tally-marks/help-mockup.jpg"), quality=90)
print("ok")
