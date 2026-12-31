"""Adapt the reviewed ThreeMaps source to FFP UPD 1. Never target First Fold."""
import re
from pathlib import Path
from runpy import run_path
from types import SimpleNamespace

snow_adapt=run_path(str(Path(__file__).resolve().parents[1]/'light-snow/install.py'))
winter=SimpleNamespace(SNOW=snow_adapt['SNOW'],adapt=snow_adapt['adapt'])
from mirror import inspect_place
from parity import short

UNIVERSE = 10797881360
PLACE_ID = 133648410552438
GATE = 'require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper"):WaitForChild("Shared"):WaitForChild("ServiceRules")).updateOne'
LOCAL = 'game.PlaceId==0 and game:GetService("RunService"):IsStudio()'
RULES = f"""-- A published test place must match both IDs. This grants no developer privileges.
function Rules.acceptsUpdateOne(placeId, universeId, studio)
    return (placeId=={PLACE_ID} and universeId=={UNIVERSE})
        or (placeId==0 and studio==true)
end
Rules.updateOne=Rules.acceptsUpdateOne(game.PlaceId,game.GameId,game:GetService("RunService"):IsStudio())
"""

def light_lab(text):
    from pathlib import Path
    import json
    if 'local labSpec=' in text:
        return text
    root = Path(__file__).resolve().parents[1]/'light-lab'
    spec=json.loads((root/'layout.json').read_bytes())
    ids=json.loads((root/'meshes.json').read_bytes())
    assert len(ids)==len(spec["pieces"])==len(set(ids))==14
    for mesh,asset in zip(spec["pieces"],ids):
        mesh['id']=asset
    code=(root/'Select.luau').read_text(encoding='utf8')+(root/'Runtime.luau').read_text(encoding='utf8')
    code=code.replace('LAB_CONFIG',json.dumps(spec,separators=(',',':')))
    for before,after in (
        ('local function wanted()',code+'\nlocal function wanted()'),
        ('local function room()','local function room()\n    task.spawn(lab.request)'),
        ('ending = up','ending = up\n    if up then for _,desk in lab.desks do setDesk(desk,false) end end'),
        ('kidsAt = os.clock()','kidsAt = os.clock()\n    lab.tick(eye)'),
        ('if on or shown then step()', 'if on or shown or lab.shown then step()'),
        ('if child.Name=="CityToys" or child.Name=="ClassroomDecor"', 'if child.Name=="CityToys" or child.Name=="Clear tubes" or child.Name=="ClassroomDecor"'),
    ):
        assert text.count(before)==1,before
        text=text.replace(before,after)
    return text


def adapt(name, text):
    if name in winter.SNOW:
        text=winter.adapt(name,text)
    if name == 'client/LightMode':
        return light_lab(text)
    if name == 'shared/ServiceRules':
        if 'function Rules.acceptsUpdateOne(' not in text:
            assert text.endswith('return Rules')
            text = text.removesuffix('return Rules') + RULES + 'return Rules'
        return text
    if name == 'server/Bootstrap':
        if 'Local FlightTest only' in text:
            assert text.startswith('assert('+LOCAL)
            text = text.split('\n',1)[1].replace('Players.CharacterAutoLoads = false\n','')
            text = '''local PlayersService=game:GetService("Players")
local scope='''+GATE+'''
assert(scope,"Use FFP UPD 1 for this test build")
PlayersService.CharacterAutoLoads=false
local catalog=require(game.ReplicatedStorage.FlyFightPaper.Generated.Commerce)
assert(catalog.mode=="mock" and catalog.live_sales_authorized==false,"Test shop only")
if not game:GetService("RunService"):IsStudio() then workspace:SetAttribute("DevMute",nil) end
'''+text
        return text
    # Gameplay and mock progression need to run for private Roblox joins.
    if name in ('trial/FlightBadge','trial/FlightProgress','trial/MapRotation',
                'trial/PassEndpoint','shared/LooksRules','shared/SkinFit'):
        text = text.replace(LOCAL,GATE)
    if name == 'starter/SnowStudy':
        text = text.replace('if not Run:IsStudio() or game.PlaceId~=0 then return end',
                            'if not '+GATE+' then return end')
    if name == 'starter/SnowHeaters':
        text = text.replace('game:GetService("RunService"):IsStudio() and game.PlaceId == 0',GATE)
    if name == 'trial/FlightEconomy':
        text = text.replace('not game:GetService("RunService"):IsStudio()\n        or game.PlaceId~=0 or op.rev',
                            'not '+GATE+'\n        or op.rev')
    if name == 'server/ProfileRuntime':
        text = text.replace('local mock=Run:IsStudio()', 'local mock='+GATE)
        text = text.replace('self.mock and "Studio session only"', 'self.mock and "Test session only"')
    if name == 'server/ProfileService':
        text = text.replace('mock=Run:IsStudio() and options.mock==true','mock='+GATE+' and options.mock==true')
    if name == 'server/RoundRuntime':
        text = text.replace('action=="wearFold" and Run:IsStudio() and game.PlaceId==0 and self.profiles.mock',
                            'action=="wearFold" and '+GATE+' and self.profiles.mock')
        text = text.replace('require(script.Parent.Matchmaking).new(profiles)',
                            'require(script.Parent.Matchmaking).new(profiles,{mock=profiles.mock})')
        # Keep the published AimSkill MemoryStore. Roblox isolates it per experience.
        # Temporary profiles do not require assistance to restart at each join.
    # Retain the existing Studio tools when editing a cloud-backed place.
    # Never grant a remote player Studio rights.
    if name.startswith(('client/','server/','trial/')) and name not in (
            'server/Matchmaking','server/Packages/ProfileStore','server/MatchmakingAdapter'):
        text = re.sub(r'game\.PlaceId==0 and (?=(?:Run|RunService|game:GetService\("RunService"\)):IsStudio\(\))',
                      GATE+' and ',text)
        text = text.replace('and game.PlaceId==0','and '+GATE)
        text = text.replace('game.PlaceId~=0 or not Run:IsStudio()', 'not '+GATE+' or not Run:IsStudio()')
        text = text.replace('game.PlaceId~=0 or not game:GetService("RunService"):IsStudio()',
                            'not '+GATE+' or not game:GetService("RunService"):IsStudio()')
        text = text.replace('not studio or game.PlaceId~=0','not studio or not '+GATE)
    if GATE in text and 'local updateOnePlace=' not in text:
        text = 'local updateOnePlace='+GATE+'\n'+text.replace(GATE,'updateOnePlace')
    return text


def studio_id(tool, mode):
    matches = [s for s in tool('list_roblox_studios', {})['studios']
               if s.get('placeId') == PLACE_ID and s.get('universeId') == UNIVERSE
               and s.get('persistedToCloud') and s.get('mode') == mode]
    if len(matches) != 1:
        raise RuntimeError('Open only one FFP UPD 1 session in '+mode)
    return matches[0]['id']


def verify(raw, studio, tool):
    """Compare the active editor buffers with the offline baseline plus the private changes."""
    import json
    import tempfile
    from pathlib import Path
    from mirror import digest
    from sync_beta import archive
    from release_2520 import PIN
    public=archive(PIN)
    entries,_ = inspect_place(raw)
    hashes = {}
    for path,entry in entries.items():
        name = short(path)
        target = adapt(name,entry.text)
        assert adapt(name,target) == target, name
        if name in ('shared/FlightRules','server/AimTuner','shared/AimHelp'):
            assert target==public['src/'+name+'.luau'],name
        if name=='server/RoundRuntime':
            read='local kept=not Run:IsStudio() and select'
            assert read in target and 'GetHashMap("AimSkill")' in target
        if name in ('generated/Gameplay','client/FlightController'):
            start,end = (('["wall_help"] =','["menus"] =') if name=='generated/Gameplay'
                         else ('local help = math.clamp','local rolled = false'))
            def wall(s):
                i=s.index(start)
                return s[i:s.index(end,i)]
            assert wall(target)==wall(public['src/'+name+'.luau']),name
        if name in winter.SNOW:
            assert '-- Snow display budget' in target, name
        if name == 'server/FlightService':
            assert 'snowBenchmark' not in target, name
        if name.startswith('tests/') or name in (
            'trial/GiantPose', 'trial/GiantContact', 'trial/GiantSwat',
            'trial/Blizzard', 'trial/Icefall', 'trial/Frost', 'trial/Powder',
        ):
            assert target == entry.text, name
        hashes[path] = digest(target)
    code = f"""assert(game.GameId=={UNIVERSE} and game.PlaceId=={PLACE_ID} and game:GetService("RunService"):IsStudio())
local expect=game.HttpService:JSONDecode([==[{json.dumps(hashes)}]==])
""" + r"""
local ed=game:GetService("ScriptEditorService")
local enc=game:GetService("EncodingService")
local diff={} local n=0
for path,hash in expect do
    local s=game
    for word in path:gmatch("[^/]+") do s=s and s:FindFirstChild(word) end
    if not s then table.insert(diff,path.." missing") continue end
    local text=ed:GetEditorSource(s):gsub("\r",""):gsub("^\n+",""):gsub("\n+$","")
    local hex=enc:ComputeStringHash(text,Enum.HashAlgorithm.Sha256):gsub(".",function(c) return string.format("%02x",c:byte()) end)
    if hex~=hash then table.insert(diff,path) end
    n+=1
end
return {count=n,diff=diff}
"""
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)/'verify.luau'
        p.write_bytes(code.encode())
        result=tool('execute_luau',dict(studio_id=studio,datamodel_type='Edit',code=str(p)))
        if result["diff"] or result["count"]!=len(entries):
            raise ValueError(result)
        print('FFP UPD 1 source checks passed:',result['count'])


if __name__ == '__main__':
    from bind import PLACE, checkpoint
    from parity import audit
    from trial_suite import tool
    raw=PLACE.read_bytes()
    audit(raw,published=True)
    checkpoint(raw)
    verify(raw,studio_id(tool,'Edit'),tool)
