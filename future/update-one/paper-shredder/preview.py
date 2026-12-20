"""Show the approved wing study on the existing local ThreeMaps client."""
from pathlib import Path
import sys, json, subprocess, time
here=Path(__file__).resolve().parent
repo=here.parents[2]
out=repo.parent/'Vault'/'Shredder'
def connect():
    env={'__name__':'studio_link'}
    exec((repo/'tools/studio_cli.py').read_text().split('if sys.argv[1] ==')[0],env)
    counter=iter(range(10,300))
    def ask(tool,**args):
        reply=env['call'](next(counter),'tools/call',dict(name=tool,arguments=args),95)
        if not reply or 'result' not in reply or reply['result'].get('isError'):
            raise RuntimeError(str(reply)[:500])
        return reply['result']['content'][0]['text']
    def local(mode=None):
        for _ in range(45):
            studios=json.loads(ask('list_roblox_studios'))['studios']
            rows=[s for s in studios if s.get('file')=='ThreeMaps-FlightTest.rbxlx'
                  and not s.get('placeId') and not s.get('persistedToCloud')]
            if len(rows)>1: raise RuntimeError('Ambiguous local FlightTest')
            if rows and (not mode or rows[0]['mode']==mode): return rows[0]
            time.sleep(.4)
        raise RuntimeError('Local ThreeMaps FlightTest unavailable')
    def call(tool,**args):
        return ask(tool,studio_id=local()['id'],**args)
    def lua(side,code):
        guard='assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())\n'
        return call('execute_luau',datamodel_type=side,code=guard+code)
    return local,call,lua,env['p']


def review(lua):
    """Preview only in the local Play client until the owner accepts the finish."""
    import hashlib, shutil
    from finish import generate
    folder=generate()
    files={'ColorMap':'Shell.png','MetalnessMap':'Metal.png','RoughnessMap':'Satin.png'}
    revision=hashlib.sha256(b''.join((folder/f).read_bytes() for f in files.values())).hexdigest()[:12]
    sub='firstfold_vault_paper/ShredderStudy/'+revision
    # Studio resolves local textures relative to its installed content folder.
    script=('(Get-Process RobloxStudioBeta | Where-Object {$_.MainWindowTitle -like "*ThreeMaps-FlightTest.rbxlx*"} '
            '| Select-Object -ExpandProperty Path)')
    exe,=subprocess.check_output(['powershell.exe','-NoProfile','-Command',script],text=True).strip().splitlines()
    directory=Path(exe).parent/'content'/'textures'
    assert Path(exe).name=='RobloxStudioBeta.exe' and directory.is_dir()
    dest=directory/sub
    dest.mkdir(parents=True,exist_ok=True)
    for f in files.values():
        if not (dest/f).exists(): shutil.copyfile(folder/f,dest/f)
        assert (dest/f).read_bytes()==(folder/f).read_bytes()
    result=lua('Client','''
local parent=game.ReplicatedStorage.FlyFightPaper.Trial.Shredder
local old=parent:FindFirstChild("ShredderMaterial")
if old and old:GetAttribute("ReviewKey")=="REVISION" then return "REVISION" end
if old then assert(old:GetAttribute("LocalReview")) end
local service=game:GetService("AssetService")
local maps={}
local sizes={}
for role,name in {ColorMap="Shell",MetalnessMap="Metal",RoughnessMap="Satin"} do
    local uri="rbxasset://textures/firstfold_vault_paper/ShredderStudy/REVISION/"..name..".png"
    local image=assert(service:CreateEditableImageAsync(Content.fromUri(uri)),role)
    sizes[role]=tostring(image.Size)
    maps[role]=Content.fromObject(image)
end
local m=assert(service:CreateSurfaceAppearanceAsync(maps))
m.Name="ShredderMaterial"
m:SetAttribute("LocalReview",true)
m:SetAttribute("ReviewKey","REVISION")
if old then old:Destroy() end
m.Parent=parent
return {"REVISION",sizes}
'''.replace('REVISION',revision))
    assert revision in result,result
    print("Review finish",revision)

def main():
    fly='--fly' in sys.argv
    if fly and '--install' in sys.argv:
        subprocess.run([sys.executable,'-B',str(here/'hull.py')],check=True)
    if '--install' in sys.argv:
        subprocess.run([sys.executable,'-B',str(here/'check.py')],check=True)
    local,call,lua,link=connect()
    try:
        if '--finish' in sys.argv:
            if '--install' not in sys.argv and local()['mode']!='Play': raise RuntimeError('Start muted ThreeMaps Play first')
        if '--install' in sys.argv:
            if local()['mode']=='Play':
                call('start_stop_play',is_start=False)
                time.sleep(1.3)
            local('Edit')
            assert lua('Edit','workspace:SetAttribute("DevMute",true) return workspace:GetAttribute("DevMute")').strip()=='true'
            call('start_stop_play',is_start=True)
            time.sleep(5)
        local('Play')
        if '--finish' in sys.argv:
            review(lua)
        if fly:
            reply=lua('Client',"""
local me=game.Players.LocalPlayer
local root=game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local untilTime=os.clock()+20
while not me:GetAttribute("Dev") and os.clock()<untilTime do task.wait(.15) end
assert(me:GetAttribute("Dev"),"Studio dev access required")
if not me:GetAttribute("ShredderTrial") then root.RoundAction:FireServer("devShredder") end
local model=workspace:WaitForChild("PaperShredderFlight",20)
assert(model,"Shredder unavailable")
return model.Name""")
            if 'PaperShredderFlight' not in reply: raise RuntimeError(reply)
            if '--hear' in sys.argv:
                lua('Client','game.ReplicatedStorage.FlyFightPaper:SetAttribute("ListenShredder",true)')
            print(reply)
            return
        source=(here/'show.luau').read_text(encoding='utf8')
        if '--check' in sys.argv:
            checks=(here/'FeedChecks.luau').read_text(encoding='utf8')
            source=source.replace('-- OPTIONAL_FEED_CHECKS',checks)
        reply=lua('Client',source)
        if '--check' in sys.argv and 'Passed feed checks' not in reply:
            raise RuntimeError(reply)
        if str(json.loads((out/'index.json').read_text())['triangles']) not in reply:
            raise RuntimeError(reply)
        print(reply)
    finally:link.kill()
if __name__=='__main__':main()
