"""The reviewer's faults put right in the three scoreboard pictures: python fix.py a b c (a.png -> a-first.png, the new one is a.png)."""
import shutil, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
MADE = Path.home() / ".codex/generated_images"
SAME = """Use the built-in image tool to EDIT the attached picture. Do not run commands, do not write files. Keep the same size, background, board, title strip, lettering, colours, rows, names and numbers. Change ONLY this:
- Row 12's name becomes sophiepeachy2017, in the same lettering, a little smaller so that it fits with clear room before the next thing in its row.
- A small square red torn-paper button with a white X in the top right corner INSIDE the main board, clear of the title strip.
- A small red pinned paper button "Mute all" in the top left corner INSIDE the main board, clear of the title strip.
"""
FIX = {
    "a": """- The strip "Point at a pilot to challenge them" lies completely INSIDE the board, under row 12, with cream paper showing on all its sides. Make the board a little taller or the rows a little closer if it needs room.
- Row 3 (itsella) stays the picked-up one but no longer covers any of row 4: clear gaps above and under it.
- Its three buttons: the pin sits in the corner, off the letters; even gaps between them, and clear room between "Mute" and the end of the strip.""",
    "b": """- The purple row ends well inside the board, with a torn right edge instead of an arrow tip, and there is a small clear gap between the yellow row and the purple row.
- The two strips "Swift, level 24" and "You 2 - 4 itsella" are plain cream torn paper, without any ruled lines.""",
    "c": """- The strip "Click a pilot" lies completely INSIDE the board, under the rows, with cream paper showing on all its sides.
- The tags WANTED, RIVAL and BOUNTY 300 stand to the RIGHT of the name on the same line, level with it, with clear room between name, tag and the Folds number. Nothing under the names.
- The small sheet with Challenge, Bounty and Mute lies between row 3 and row 4 with a clear gap to both, and its three buttons are bigger, with the pins off the letters.""",
}


def newest():
    files = list(MADE.rglob("*.png"))
    return max(files, key=lambda f: f.stat().st_mtime) if files else None


for letter in sys.argv[1:]:
    began = time.time()
    with open(HERE / f"{letter}-fix-log.txt", "w", encoding="utf8") as log:
        subprocess.run([shutil.which("codex") or "codex.cmd", "exec", "--skip-git-repo-check", "-C", str(HERE), "-i", str(HERE / f"{letter}.png"), "-"],
                       input=SAME + FIX[letter], text=True, encoding="utf8", stdout=log, stderr=log, timeout=900)
    got = newest()
    if got and got.stat().st_mtime > began:
        shutil.copy(HERE / f"{letter}.png", HERE / f"{letter}-first.png")
        shutil.copy(got, HERE / f"{letter}.png")
        print(letter, "fixed", round(time.time() - began), "s")
    else: print(letter, "NO PICTURE, see the log")
