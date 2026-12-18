local pilot=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId))
assert(pilot:GetAttribute("State")=="DESK")
local skins=require(script.Parent.SkinShapes)
local fits=require(Root.Shared.SkinFit).shapes
local out={}
local scene=Instance.new("Folder",workspace)
folder=scene
solid.FilterDescendantsInstances={workspace.Arena}

local function test(id)
 local m=Instance.new("Model",scene)
 m.Name="study"
 local root=Instance.new("Part",m)
 root.Transparency=1 root.Anchored=true root.CanCollide=false root.CanQuery=false root.CanTouch=false root.Name="Root"
 root.CFrame=pilot.Root.CFrame+Vector3.new(0,0,170)
 local a=Instance.new("Folder",m) a.Name="Appearance"
 for _,p in pilot.Appearance:GetChildren() do
 if p:IsA("BasePart") and not p:GetAttribute("SkinPiece") and not p.Name:match("^Skin") then
  local q=p:Clone()
  for _,d in q:GetChildren() do if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end end
  q.Anchored=true q.CanCollide=false q.CanQuery=false q.CanTouch=false q.LocalTransparencyModifier=0
  q.CFrame+=Vector3.new(0,0,170) q:SetAttribute("SkinHidden",nil) q.Parent=a
 end end
 m:SetAttribute("LoadoutData",pilot:GetAttribute("LoadoutData"))
 if id~="paper" then m:SetAttribute("Skin",id) assert(skins.wear(m,id),"wear") end
 m:SetAttribute("FoldEquipped","toybox_mint_condition") m:SetAttribute("FoldFinish","toybox_mint_condition")
 Folds.scan(scene,true,os.clock())
 if not out.paper then task.wait(1) end
 Folds.play(m,root.CFrame) Folds.flush()
 local v=Folds.peek(m)
 assert(v,"no state")
 Folds.step(v.start+2.11)
 assert(v.shell and v.card and v.stamp and #v.ship:GetChildren()>0,"missing pieces")
 assert(v.group:GetAttribute("Profile")==id,"wrong skin")
 assert(v.shell.p.Transparency<.05 and v.stamp.Transparency==0,"unfinished")
 for _,part in v.ship:GetChildren() do
  assert(not part.Name:find("Mount") and not part.Name:find("Skin%-Paw"),"weapon in package")
 end
 local lo,hi=999,-999
 for _,node in v.shell.nodes do
    local pos=v.shell.mesh:GetPosition(node.id)
    assert(pos.Magnitude<13 and pos.Magnitude==pos.Magnitude)
    lo=math.min(lo,pos.Z) hi=math.max(hi,pos.Z)
 end
 assert(hi-lo>1 and hi-lo<=6.52)
 assert(v.len>=10.5 and v.span>=8 and v.span<11.05,"Unexpected size for "..id)
 if id=="rocket" then assert(math.abs(hi-lo-5.53)<.1,"Rocket fit includes a helper") end
 out[id]=string.format("%.2f",hi-lo)
 Folds.step(v.start+3)
 assert(m:GetAttribute("FoldVisualDone"))
 m:Destroy()
end
local ok,msg=pcall(function()
 test("paper")
 for id in fits do test(id) end
end)
Folds.step(os.clock()+5)
Folds.scan(scene,false,os.clock()+6)
assert(Folds.inspect().pooled==0 and Folds.inspect().loaded==0)
scene:Destroy()
Deaths.Stuffing.clearBench()
assert(ok,msg)
return out
