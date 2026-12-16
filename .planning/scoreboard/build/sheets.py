"""The scoreboard's paper pieces, redrawn alone on see-through sheets by Codex from Alan's pick (../c.png).
    python sheets.py board rows bits     one Codex run per sheet, saves sheet-<name>.png here"""
import shutil, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
MADE = Path.home() / ".codex/generated_images"
SAME = """Use your image generation / image editing tool only. The picture you generate is collected by hand afterwards: do NOT run shell commands, do NOT write files. One generated picture is the whole job.

The attached picture is the approved scoreboard of a paper-craft game. Redraw some of its paper pieces, EMPTY and alone, in exactly the same papers: same colours, same fibre texture and faint creases, same photographed paper-craft look, soft even light from the top left.

ONE picture, 1536x1024, fully TRANSPARENT background. Every piece lies flat and level, facing the viewer, complete, alone, at least 24 pixels from every other piece and from the edges. No drop shadows under the pieces, no words, letters, numbers, icons or arrows anywhere, nothing else in the picture.
EVERY piece is torn by hand on ALL four sides: an irregular wobbly outline with a thin lighter fibrous torn rim all the way round, little bites and bumps; NO straight edge, NO cut edge, NO flat side; every piece a different outline. The middle stays a calm, plain, even surface because words are printed over it later.
"""
WANT = {
    "board": """The only piece: the big cream board itself, with nothing on it: no strips, no title, no buttons, no pins. As wide as fits, about 1.85 times as wide as tall. Plain warm cream paper, the same cream as in the picture, calm all over.""",
    "rows": """Six very long strips stacked one under the other, all the same size, each about 9 times as wide as tall and about 1200 pixels wide. From top to bottom: five of the cream strips the pilots' names stand on (a touch lighter than the board), each with its own different torn outline, and last the player's own yellow strip. No pins on them.""",
    "bits": """Four rows of pieces.
Row 1: one wide blue title strip, 6 times as wide as tall, about 900 pixels wide, with a round shiny blue push pin in its top left and its top right corner; beside it a plain cream strip 6.5 times as wide as tall, about 440 pixels wide, with a small round blue push pin in each top corner.
Row 2: four button strips, each 3 times as wide as tall and about 330 pixels wide, each with ONE small round push pin of its own colour right in its top left corner: green, yellow, red, blue.
Row 3: one long cream sheet, 6.6 times as wide as tall, about 900 pixels wide, no pins; beside it a grey paper button strip, 3 times as wide as tall, about 330 pixels wide, without a pin.
Row 4: four small plain tags, each 3.4 times as wide as tall and about 300 pixels wide, no pins: red, purple, golden yellow, light grey.""",
}


def newest():
    files = list(MADE.rglob("*.png"))
    return max(files, key=lambda f: f.stat().st_mtime) if files else None


for name in sys.argv[1:]:
    began = time.time()
    with open(HERE / f"log-{name}.txt", "w", encoding="utf8") as log:
        subprocess.run([shutil.which("codex") or "codex.cmd", "exec", "--skip-git-repo-check", "-C", str(HERE), "-i", str(HERE.parent / "c.png"), "-"],
                       input=SAME + "\n" + WANT[name], text=True, encoding="utf8", stdout=log, stderr=log, timeout=900)
    got = newest()
    if got and got.stat().st_mtime > began:
        shutil.copy(got, HERE / f"sheet-{name}.png")
        print(name, "saved", round(time.time() - began), "s", flush=True)
    else: print(name, "NO PICTURE, see the log", flush=True)
