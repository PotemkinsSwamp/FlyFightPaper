-- Upload only merged geometry from the private Lab. Keep the receipts across batches.
local run=game:GetService("RunService")
assert(run:IsEdit() and game.PlaceId==133648410552438 and game.GameId==10797881360)
local d=assert(_G.FFP_LAB_DRAFT)
local service=game:GetService("AssetService")
local clock=os.clock()
d.ids=d.ids or {}
local err
local n=0
for i,row in d.made do
    if d.ids[i] then continue end
    if os.clock()-clock>34 or n>=4 then break end
    local ok,result,id=pcall(function()
        return service:CreateAssetAsync(row.mesh,Enum.AssetType.Mesh,{
            Name="Flight Lab scenery "..i,
            Description="Fly Fight Paper low detail classroom scenery"
        })
    end)
    if not ok or result~=Enum.CreateAssetResult.Success then
        err=tostring(result).." "..tostring(id)
        break
    end
    d.ids[i]=tostring(id)
    n+=1
end
return {done=#d.ids,total=#d.made,error=err,ids=table.concat(d.ids,",")}