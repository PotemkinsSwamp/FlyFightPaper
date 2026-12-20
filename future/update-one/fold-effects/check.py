"""Run a temporary, client-only fold stress test against the saved ThreeMaps renderer."""
import html
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
PLACE = REPO.parents[1] / "science-lab/FlightTest/ThreeMaps-FlightTest.rbxlx"


def studio(tool, args):
    run = subprocess.run(
        [sys.executable, "-B", str(REPO / "tools/studio_cli.py"), tool, json.dumps(args)],
        cwd=REPO, env={**os.environ, "PYTHONUTF8": "1"}, capture_output=True,
        encoding="utf8", check=True, timeout=95)
    return run.stdout.strip()


def harness():
    data = PLACE.read_bytes()
    i = data.index(b'<string name="Name">PlaneDeaths</string>')
    item = data[data.rindex(b"<Item class=", 0, i):data.index(b"</Properties>", i)]
    source = re.search(rb'<ProtectedString name="Source">(.*?)</ProtectedString>', item, re.S)[1].decode()
    source = source[9:-3] if source.startswith("<![CDATA[") else html.unescape(source)
    source = source[:source.index("function Deaths.start()")]
    # The bench never starts the normal event listeners. Mute just this isolated copy.
    source = source.replace("local snd=a.play(cue[1],v.cf.Position,155)", "local snd=nil")
    source = source.replace("local snd=not props.preview and a.play(cue[1],v.ball.pos,155)", "local snd=nil")
    source = source.replace("function Stuffing.isPlush(model)",
                            "function Stuffing.clearBench() container:Destroy() end\nfunction Stuffing.isPlush(model)")
    source = source.replace("local snd=require(script.Parent.Audio).play(q[2],v.cf.Position,155,nil,q[4])", "local snd=nil")
    source = source.replace("local snd=require(script.Parent.Audio).play(cue[2],v.at,155,nil,cue[4])", "local snd=nil")
    if '--oof' in sys.argv:
        source = source.replace('if v.mine then audio.play("oof") else audio.play("oof",v.at,155) end', 'do end')
    if '--oof' in sys.argv or '--snare' in sys.argv or '--dragon' in sys.argv or '--crane' in sys.argv or '--pixel' in sys.argv or '--ufo' in sys.argv or '--crystal' in sys.argv:
        source = source.replace('if v.mine then\n        v.grade=', 'if false then\n        v.grade=')
        source = source.replace('if mine then\n        v.grade=', 'if false then\n        v.grade=')
    if '--shredder' in sys.argv or '--royal' in sys.argv:
        source=source.replace('if model.Name==myId and not props.preview then','if false then')
    if '--low' in sys.argv:
        # Exercise reduced geometry without changing the player's graphics settings.
        source = source.replace('local low=Root:GetAttribute("Quality")=="Low"', 'local low=true')
    # The fixture roster drives its own scans, independent of what the bots wear.
    source = source.replace('Effects.scan(workspace.Planes,me:GetAttribute("InMatch")==true,now)', 'do end')
    assert "local snd=nil" in source and "return Effects" in source
    source = source.replace("return Effects\n", """function Effects.peek(model) return slots[model].state end
function Effects.benchCatalog()
    local metrics={starts=0,loaded=0}
    for i=1,50 do
        factories["fixture"..i]=function()
            return {
                prepare=function() metrics.starts+=1 metrics.loaded+=1 end,
                release=function() metrics.loaded-=1 end
            }
        end
    end
    return metrics
end
return Effects
""", 1)
    return ('assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())\n'
            'local script=game.Players.LocalPlayer.PlayerScripts.FlyFightPaper.PlaneDeaths\n'
            + source + '\nlocal benchCatalog=Folds.benchCatalog\n'
            + ('local benchRoyal=true\n' if '--royal' in sys.argv else 'local benchRoyal=false\n')
            + ('local benchShredder=true\n' if '--shredder' in sys.argv else 'local benchShredder=false\n')
            + ('local benchOof=true\n' if '--oof' in sys.argv else 'local benchOof=false\n')
            + ('local benchSnare=true\n' if '--snare' in sys.argv else 'local benchSnare=false\n')
            + ('local benchCrystal=true\n' if '--crystal' in sys.argv else 'local benchCrystal=false\n')
            + ('local benchUfo=true\n' if '--ufo' in sys.argv else 'local benchUfo=false\n')
            + ('local benchPixel=true\n' if '--pixel' in sys.argv else 'local benchPixel=false\n')
            + ('local benchCrane=true\n' if '--crane' in sys.argv else 'local benchCrane=false\n')
            + ('local benchDragon=true\n' if '--dragon' in sys.argv else 'local benchDragon=false\n')
            + ('local benchMint=true\n' if '--mint' in sys.argv else 'local benchMint=false\n')
            + ('local benchJack=true\n' if '--jack' in sys.argv else 'local benchJack=false\n')
            + ('local benchPlush=true\n' if '--plush' in sys.argv else 'local benchPlush=false\n')
            + ('local benchLow=true\n' if '--low' in sys.argv else 'local benchLow=false\n')
            + (HERE / ("MintCheck.luau" if "--fits" in sys.argv else
                        "WallCheck.luau" if "--walls" in sys.argv else "LoadCheck.luau")).read_text(encoding="utf8"))


if __name__ == "__main__":
    assert REPO.parent.name == "update-one"
    sessions = json.loads(studio("list_roblox_studios", {}))["studios"]
    target, = [s for s in sessions if s.get("file")==PLACE.name and not s.get("placeId")
               and not s.get("persistedToCloud") and s.get("mode")=="Play"]
    with tempfile.TemporaryDirectory() as scratch:
        test = Path(scratch) / "fold-check.luau"
        test.write_text(harness(), encoding="utf8")
        result = studio("execute_luau", dict(studio_id=target["id"], datamodel_type="Client", code=str(test)))
        if not result.startswith("{"):
            sys.exit(result)
        print(json.dumps(json.loads(result), sort_keys=True))
