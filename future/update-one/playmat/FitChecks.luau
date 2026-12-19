-- Run on the Play client. Only creates an invisible viewport for this check.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local r=game.ReplicatedStorage.FlyFightPaper
local pl=game.Players.LocalPlayer
local module=require(pl.PlayerScripts.FlyFightPaper.PlaneLooks)
local v=Instance.new("ViewportFrame")
v.Visible=false
v.Name="PlaymatFit"
v.Parent=pl.PlayerGui
local result={}
local ok,err=pcall(function()
local model=Instance.new("Model",v) model.Name="PlaymatTest"
local holder=Instance.new("Model",model) holder.Name="Appearance"
local templates=r.Assets.AircraftPieces
local key="toybox_playmat"
local n=0
for name in require(r.Generated.SkinPieces).pieces do
 local p=templates:FindFirstChild(name,true):Clone()
 p.Name="Sample-"..name p.Parent=holder
 n+=1
end
assert(module.dressPreview(model,key),"sheet could not load")
local painted,animated,markers=0,0,0
for _,p in holder:GetChildren() do
 if p:GetAttribute("Region")=="sticker" then markers+=1 assert(p.Transparency==1) continue end
 assert(p.TextureID==require(r.Shared.LooksRules).item("toybox_playmat").picture and p:GetAttribute("Skin")==key,p.Name)
 painted+=1
 if p.Name:find("wings") and p.Name:find("paper") then
  local count=0
  for _,i in p:GetChildren() do if i.Name=="SkinLayer" then count+=1 end end
  assert(count==2,p.Name)
  animated+=1
 end
end
assert(animated==12 and painted==93)
assert(module.dressPreview(model,nil))
for _,p in holder:GetChildren() do
 assert(not p:FindFirstChild("SkinLayer") and p.TextureID~=require(r.Shared.LooksRules).item("toybox_playmat").picture,p.Name)
end
result={total=n,printed=painted,wings=animated,team=markers}
end)
v:Destroy()
assert(ok,err)
return result
