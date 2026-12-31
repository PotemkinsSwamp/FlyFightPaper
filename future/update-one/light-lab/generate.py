"""Bake Lab visuals from existing parts using the same Studio mesher as public release 2520."""
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = Path("D:/FlyFightPaper")
PUBLIC = "9c2e771d69feac523ea384bd81bf3454011ada4a"


def build():
    lib = subprocess.check_output(["git","-C",str(ROOT),"show",PUBLIC+":tools/studio/light_town.lua"]).decode()
    def section(first, end):
        start = lib.index(first)
        return lib[start:lib.index(end,start)]
    setup = section("local AS =", "-- 1. the pieces").replace("local FAR = _G.LIGHT_FAR","local FAR = true")
    setup = setup.replace("FAR and 30 or 5","FAR and 18 or 5").replace("FAR and 4 or 1.3","FAR and 2.6 or 1.3")
    setup = setup.replace('["landing-ring"] = 16','["landing-ring"] = 26')
    return '\n'.join([
        'assert(game:GetService("RunService"):IsEdit() and game.GameId==10797881360 and game.PlaceId==133648410552438)',
        setup,
        (HERE/"Select.luau").read_text(encoding="utf8"),
        (HERE/"Collect.luau").read_text(encoding="utf8"),
        section("-- 2. colours", "-- 3. the pictures"),
        section("-- 4. what hides", "draw(pieces)").replace("if h.X * 2 >= THIN then","if h.X * 2 >= THIN or r > 8 then"),
        section('local folder = Instance.new("Folder")','-- The town fits in one box').replace('"LightTown"', '"LabReview"'),
        (HERE/"Bake.luau").read_text(encoding="utf8"),
    ])
