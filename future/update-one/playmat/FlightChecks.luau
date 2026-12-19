-- After a launch or a refold, check the real local plane without touching its parts.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer
local r=game.ReplicatedStorage.FlyFightPaper
local plane=assert(workspace.Planes:FindFirstChild(tostring(p.UserId)))
local a=plane.Appearance
local sheet=0 local moving={} local preview=0
for _,part in a:GetChildren() do
 if part:GetAttribute("Skin")=="toybox_playmat" then
  assert(part.TextureID==require(r.Shared.LooksRules).item("toybox_playmat").picture and not part:FindFirstChildOfClass("SurfaceAppearance"),part.Name.." covered")
  sheet+=1
  for _,d in part:GetChildren() do if d:IsA("Decal") and d.Name=="SkinLayer" then moving[d]=d.UVOffset end end
 end
end
for _,item in a:GetDescendants() do if item.Name=="PaperPrint" and item:IsA("MeshPart") and item.TextureID==require(r.Shared.LooksRules).item("toybox_playmat").picture then preview+=1 end end
task.wait(.45)
local count=0
for d,pos in moving do assert(d.Parent and d.UVOffset~=pos) count+=1 end
assert(count==4 and sheet>=12)
return {pieces=sheet,moving=count,prints=preview,trail=plane:GetAttribute("Trail") or "",state=plane:GetAttribute("State"),players=#workspace.Planes:GetChildren()}
