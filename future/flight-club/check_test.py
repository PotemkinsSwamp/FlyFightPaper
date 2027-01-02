"""Compare the private Test editor to the source snapshot. Never writes Studio."""
from build import trial_suite, tempfile, Path
from mirror import digest, key
from sync_test import archive, REV

def check():
    studio,=[s for s in trial_suite.tool("list_roblox_studios",{})["studios"]
             if s.get("placeId")==134748327517583 and s.get("universeId")==10793011117 and s.get("mode")=="Edit"]
    expected={}
    for file,text in archive(REV).items():
        if file.startswith("tests/"):continue
        path=key(file).replace("/RivalCard","/PilotCard")
        expected[path]=digest(text)
    assert len(expected)==327
    with tempfile.TemporaryDirectory() as temp:
        script=Path(temp)/"read.luau"
        script.write_bytes(r'''assert(game.PlaceId==134748327517583 and game.GameId==10793011117 and not game:GetService("RunService"):IsRunning())
local ed=game:GetService("ScriptEditorService")
local enc=game:GetService("EncodingService")
local hashes={}
for _,v in game:GetDescendants() do
    if v:IsA("LuaSourceContainer") and (v:GetFullName():find("FlyFightPaper") or v.Parent==game.ServerScriptService or v.Parent==game.StarterPlayer.StarterPlayerScripts) and not v:IsDescendantOf(game.ServerStorage) then
        local src=ed:GetEditorSource(v):gsub("\r",""):gsub("^\n+",""):gsub("\n+$","")
        local path=v.Name
        local p=v.Parent
        while p~=game do path=p.Name.."/"..path;p=p.Parent end
        assert(not hashes[path],path)
        hashes[path]=enc:ComputeStringHash(src,Enum.HashAlgorithm.Sha256):gsub(".",function(c) return string.format("%02x",c:byte()) end)
    end
end
return {version=game.PlaceVersion,hashes=hashes}'''.encode())
        result=trial_suite.tool('execute_luau',dict(studio_id=studio['id'],datamodel_type="Edit",code=str(script)))
    actual=result["hashes"]
    drift=sorted(k for k in set(actual)|set(expected) if expected.get(k)!=actual.get(k))
    if drift:raise ValueError(drift)
    print("FFP Test",result['version'],len(expected),"runtime sources match the input snapshot")

if __name__=='__main__':check()
