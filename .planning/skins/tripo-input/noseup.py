"""Tripo's multi-view set for one skin, nose-up (lessons.md: "Tripo multi-view with a flat flyer: feed it nose-up").

usage: noseup.py <skin folder holding <id>-top.png etc.> <id>
Tripo's four slots are all level, so a flat plane fed level views is seen edge-on and its wings are guessed. Standing the
plane on its tail, the slots get: front = the top view, left = the plane's right side, back = the bottom view,
right = the plane's left side. Every picture has the nose pointing up, on plain light grey. A drawn sheet's views can
differ in size, so every view is brought to the top view's nose-to-tail length.
"""
import os
import sys

from PIL import Image

folder, sid = sys.argv[1], sys.argv[2]
out = os.path.join(folder, "for-tripo")
os.makedirs(out, exist_ok=True)
GREY = (220, 224, 232)
CW, CCW = Image.ROTATE_270, Image.ROTATE_90  # PIL counts anticlockwise

slots = {
    "1-FRONT-slot": ("top", CW),
    "2-LEFT-slot": ("right", CCW),
    "3-BACK-slot": ("bottom", CW),
    "4-RIGHT-slot": ("left", CW),
}


def nose_up(view, turn):
    return Image.open(os.path.join(folder, f"{sid}-{view}.png")).convert("RGBA").transpose(turn)


def nose_to_tail(im):
    box = im.getchannel("A").getbbox()
    return box[3] - box[1]


length = nose_to_tail(nose_up("top", CW))
for slot, (view, turn) in slots.items():
    im = nose_up(view, turn)
    side = im.width
    k = length / nose_to_tail(im)
    im = im.convert("RGBa").resize((round(side * k), round(side * k)), Image.LANCZOS).convert("RGBA")
    bg = Image.new("RGB", (side, side), GREY)
    bg.paste(im, ((side - im.width) // 2, (side - im.height) // 2), im)  # PIL clips a picture larger than the canvas
    bg.save(os.path.join(out, f"{sid}-{slot}.png"))
    print(sid, slot, "<-", view, f"x{k:.2f}")
