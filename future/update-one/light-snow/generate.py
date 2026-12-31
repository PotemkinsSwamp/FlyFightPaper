"""Build lightweight display meshes in FFP UPD 1 Edit from the approved model and snow surfaces."""
from pathlib import Path
import subprocess

HERE=Path(__file__).resolve().parent
PUBLIC="9c2e771d69feac523ea384bd81bf3454011ada4a"

def build():
    gen=subprocess.check_output(["git","-C","D:/FlyFightPaper","show",PUBLIC+":tools/studio/light_town.lua"]).decode()
    def cut(a,b):
        i=gen.index(a)
        return gen[i:gen.index(b,i)]
    setup=cut("local AS =", "-- 1. the pieces").replace("local FAR = _G.LIGHT_FAR","local FAR = false")
    setup=setup.replace("FAR and 30 or 5","0").replace("FAR and 4 or 1.3","0.20")
    geometry=cut("-- 4. what hides","draw(pieces)")
    geometry=geometry.replace("r > 30 and (FAR and 10 or 16) or r > 8 and (FAR and 6 or 10) or r > 2 and not FAR and 6 or 4",
                              "r>18 and 24 or r>7 and 12 or 8").replace("r > 2.5 and n - 2 or 0","n - 2")
    geometry=geometry.replace("if n.Y < -0.9 and mid.Y < 1.5 then return end","")
    return "\n".join([
        'assert(game:GetService("RunService"):IsEdit() and game.GameId==10797881360 and game.PlaceId==133648410552438)',
        setup, 'local pieces={} local function colourOf(d) return d.Color end',
        geometry,cut('local folder = Instance.new("Folder")','-- The town fits in one box'),
        (HERE/'Bake.luau').read_text(encoding='utf8'),
    ])
