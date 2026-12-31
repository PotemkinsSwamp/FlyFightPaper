assert(game:GetService("RunService"):IsEdit() and game.GameId==10797881360 and game.PlaceId==133648410552438)
local d=assert(_G.WinterDraft)
local as=game:GetService("AssetService") local out={}
for i,row in d.made do
 local c=Content.fromUri("rbxassetid://"..d.ids[i])
 local p=as:CreateMeshPartAsync(c,{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
 local mesh=as:CreateEditableMeshAsync(c,{FixedSize=true})
 assert((p.Size-row.size).Magnitude<.2 and #mesh:GetFaces()==#row.mesh:GetFaces() and #mesh:GetColors()>0,row.name)
 local at=row.cf.Position
 out[row.name]={id=d.ids[i],at={at.X,at.Y,at.Z},faces=#mesh:GetFaces(),count=d.sizes[tonumber(row.name:match("Powder(%d)"))]}
 p:Destroy();mesh:Destroy()
end return game.HttpService:JSONEncode(out)
