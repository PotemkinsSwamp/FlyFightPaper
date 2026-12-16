"""Three pictures of the match scoreboard for Alan's pick (docs/decisions/2026-12-16-scoreboard-of-its-own.md).
    python make.py a b c     runs Codex once per letter, one at a time, and saves a.png, b.png, c.png here."""
import os, shutil, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
MADE = Path.home() / ".codex/generated_images"

SAME = """Use the built-in image tool to make ONE picture, 1536x1024 or the widest landscape size you have. Do not run commands, do not write files.

It is a concept picture of the SCOREBOARD of a Roblox paper-plane dogfight game, opened in the middle of a match by holding Tab on a PC.
Picture 1 (air) is the game behind it: keep that scene as the background, slightly dimmed, with the purple pencil strip "FFA 6:48" at the top. Nothing else from the game's screen: no plane in front of the board, no health or weapon bars.
Picture 2 (card) shows the game's materials and lettering, which the board must be made of: thick cream torn paper with a rough torn edge on EVERY side, smaller coloured torn-paper strips held by round push pins (blue title strip, green, yellow and red buttons), chunky hand-lettered marker words, black with a soft light edge on light paper and white with a dark edge on blue. Soft shadows, paper laid on paper in layers.
Picture 3 (live) is the OLD scoreboard that this replaces. Its names are far too small. Do not copy it: no report card, no school form, no grades, no teacher's note, no printed table grid.

The new one is LARGE: it fills about 85 percent of the picture's height and is the one thing you look at. Names are the biggest words in each row and easy to read from across a room. Everything sits inside its paper with even room around it, nothing overlaps, no words hang over an edge, no sticky notes, no strips of sticky tape, no notebook slips with holes, no cardboard. No glow, no neon, no plastic Roblox buttons. A white mouse pointer arrow is visible on the board.

The twelve pilots, best first. Spell every name exactly, show every row once, and keep the numbers. Each row: place, a small round rank badge, NAME, then Folds, Crashes, Points.
1 sogoonixbo 14 3 1,480 (small red tag: WANTED)
2 You 11 5 1,215 (this row stands out: it is the player's own, on yellow paper)
3 itsella 9 6 1,020 (small purple tag: RIVAL)
4 realmax17 8 4 910
5 void_rat 7 7 845 (small gold tag: BOUNTY 300)
6 xxNOAHxx 6 5 720
7 sleepyfrog 6 8 655
8 jxke 5 6 590
9 pilotunix 4 7 480
10 itsfinn 3 9 365
11 xxELLAxx 2 8 240
12 mangoplane 1 10 130
The column words "Folds", "Crashes", "Points" stand once above their numbers.
"""
LAYOUT = {
    "a": """LAYOUT: one tall wide board in the middle of the screen. A blue pinned title strip on its top edge says "SCOREBOARD". Under it all twelve pilots in ONE column, one wide row each, rows alternating between two very close cream papers so they are easy to follow. The mouse points at row 3, itsella: that row is lifted a little, like a strip of paper picked up, and at its right end, after the numbers, it shows three small pinned paper buttons side by side: green "Challenge", yellow "Bounty", red "Mute". Only that row has buttons. At the bottom of the board one line on its own small paper strip: "Point at a pilot to challenge them".""",
    "b": """LAYOUT: two papers side by side. On the LEFT, taking about 62 percent of the width, the list: a blue pinned title strip "SCOREBOARD" on its top edge and all twelve pilots in ONE column, one row each. Row 3, itsella, is picked: its row sits on a purple paper strip that points to the right. On the RIGHT, taking the rest, the picked pilot's own card, a separate sheet of cream torn paper: the name "itsella" on a blue pinned strip, under it a picture of her red and white paper plane on a light blue paper square, under that two lines on their own small paper strips, "Swift, level 24" and "You 2 - 4 itsella", and then three BIG pinned paper buttons stacked one under the other: green "Challenge", yellow "Bounty", red "Mute". The mouse points at "Challenge".""",
    "c": """LAYOUT: one wide board with the pilots in TWO columns of six: places 1 to 6 on the left half, 7 to 12 on the right half. A blue pinned title strip "SCOREBOARD" on its top edge. Every pilot is a big separate torn paper strip of its own lying on the board, tall enough for a really large name, with clear gaps between the strips; the column words stand above both halves. The strip of itsella, number 3, is clicked: it is pulled out a little, and right under it, laid over the strip below, hangs a small sheet of cream paper with three pinned paper buttons side by side: green "Challenge", yellow "Bounty", red "Mute". At the bottom of the board one line on its own small paper strip: "Click a pilot".""",
}


def newest():
    files = [f for f in MADE.rglob("*.png")]
    return max(files, key=lambda f: f.stat().st_mtime) if files else None


for letter in sys.argv[1:]:
    before = newest()
    began = time.time()
    refs = [a for n in ("air", "card", "live") for a in ("-i", str(HERE / f"ref-{n}.jpg"))]
    log = open(HERE / f"{letter}-log.txt", "w", encoding="utf8")
    codex = shutil.which("codex") or shutil.which("codex.cmd")
    subprocess.run([codex, "exec", "--skip-git-repo-check", "-C", str(HERE), *refs, "-"], input=SAME + "\n" + LAYOUT[letter], text=True,
                   encoding="utf8", stdout=log, stderr=log, timeout=900)
    got = newest()
    if got and got != before and got.stat().st_mtime > began:
        shutil.copy(got, HERE / f"{letter}.png")
        print(letter, "saved", round(time.time() - began), "s")
    else: print(letter, "NO PICTURE, see the log")
