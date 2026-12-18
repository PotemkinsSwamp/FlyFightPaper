local pilot=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId))
assert(pilot:GetAttribute("State")=="DESK")
local skins=require(script.Parent.SkinShapes)
local fits=require(Root.Shared.SkinFit).shapes
local out={}
local scene=Instance.new("Folder",workspace)
folder=scene
solid.FilterDescendantsInstances={workspace.Arena}

local function test(id,detailed)
 local m=Instance.new("Model",scene)
 m.Name=if benchOof then tostring(game.Players.LocalPlayer.UserId) else "study"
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
 local effect=benchOof and "oof" or benchCrystal and "crystallized" or "toybox_mint_condition"
 if detailed then m:SetAttribute("FoldOwner",tostring(game.Players.LocalPlayer.UserId)) end
 m:SetAttribute("FoldEquipped",effect) m:SetAttribute("FoldFinish",effect)
 Folds.scan(scene,true,os.clock())
 if benchOof then
  -- Leave one second at the desk for the local appearance to prepare.
  task.wait(1)
 elseif not out.paper then task.wait(1) end
 Folds.play(m,root.CFrame) Folds.flush()
 local v=Folds.peek(m)
 assert(v,"no state")
 if benchOof then
  Folds.step(v.start+.29)
  assert(not v.popped and #v.hull>0,id.." missing windup")
  for _,entry in v.refs do assert(entry.ready,id.." still loading after desk warmup") end
  Folds.step(v.start+.76)
  assert(v.popped and #v.bits>=3 and #v.blocks==0,id.." did not separate with original parts")
  if id=="noob_blade" then
   assert(v.rider==6 and v.panels==6 and #v.bits==12,id.." wrong parts")
  elseif id=="paper" then
   assert(v.rider==0 and #v.blocks==0,id.." unexpected replacement parts")
  end
  local before=v.bits[1].p.CFrame
  Folds.step(v.start+1.16)
  assert(not before:FuzzyEq(v.bits[1].p.CFrame,.001),id.." no tumble")
  out[id]={total=#v.bits,panels=v.panels,blocks=#v.blocks}
  Folds.step(v.start+2.5)
  assert(m:GetAttribute("FoldVisualDone") and not v.group.Parent)
  m:Destroy()
  return
 end
 if benchCrystal then
  assert(#v.hull>0 and v.len>2 and v.half>1,id.." missing silhouette")
  local original={}
  for _,b in v.hull do
   local p=b.p
   original[p]={color=p.Color,mat=p.Material,alpha=p.Transparency,
    tex=p:IsA("MeshPart") and p.TextureID,children=p:GetChildren()}
  end
  Folds.step(v.start+.09)
  local fault=v.lines[1]
  local width=fault.p.Size.X
  local bank=fault.banks[1].p
  local front=v.fronts[1].p
  assert(fault.p.Transparency==0 and front.Transparency==1,id.." missing first split")
  assert(#fault.banks==(v.cheap and 1 or 2),id.." missing bank")
  Folds.step(v.start+.30)
  assert(fault.p.Material==Enum.Material.Neon and fault.p.Size.X>width*2,id.." split did not open")
  assert(bank.Size.Y>.15*v.unit and bank.Transparency<.5,id.." flat crystal lip")
  local reach,opacity=front.Size.X,1-front.Transparency
  assert(opacity>0 and opacity<.45,id.." opaque crystal front")
  for _,q in v.gems do assert(q.p.Transparency==1,id.." grew before the opening") end
  local sample=.42
  Folds.step(v.start+sample)
  local partial=0
  for _,q in v.gems do if q.p.Transparency<.95 then partial+=1 end end
  assert(partial>0 and partial<#v.gems,"Unstaggered growth")
  local highest,side,below,longest,shortest=0,0,0,0,math.huge
  for _,q in v.gems do
   local axis=q.offset.Unit
   highest=math.max(highest,axis.Y)
   if q.main and math.abs(axis.Y)<.40 then side+=1 end
   if q.main and axis.Y<0 then below+=1 end
   longest=math.max(longest,q.sz.Z)
   shortest=math.min(shortest,q.sz.Z)
   if q.main and q.p.Transparency<.95 then
    local center=v.startFrame:Lerp(v.locked,(sample/.62)^2*(3-2*sample/.62)):PointToObjectSpace(q.p.Position)
    assert((center-q.root):FuzzyEq(q.offset*(q.p.Size.Z/q.sz.Z),.003),id.." detached growth")
   end
  end
  assert(highest>.85 and side>=2 and (v.cheap or below>=3),id.." uniform growth axes")
  assert(longest>3*shortest and #v.gems<=(v.cheap and 35 or 95),id.." crystal sizes or budget")
  Folds.step(v.start+1.18)
  local pose=v.hull[1].p.CFrame
  for _,q in v.gems do assert(q.p.Transparency<.2,id.." missing facet") end
  Folds.step(v.start+1.36)
  assert(pose:FuzzyEq(v.hull[1].p.CFrame,.001),id.." moved during hold")
  assert(fault.p.Transparency<.1 and not v.broken)
  assert(front.Size.X>reach*2 and 1-front.Transparency>opacity,id.." growth stopped at split")
  for _,q in v.fronts do
   assert(q.p.Transparency>.25 and q.p.Transparency<.85 and q.p.Size.Y>.35*v.unit,id.." missing translucent crystal")
  end
  for p,saved in original do
   assert(p.Color==saved.color and p.Material==saved.mat and p.Transparency==saved.alpha,id.." changed finish")
   if saved.tex then assert(saved.tex==p.TextureID,id.." removed paint") end
   for _,child in saved.children do assert(child.Parent==p,id.." stripped artwork") end
  end
  Folds.step(v.start+1.6)
  assert(v.broken and #v.hull==0)
  for _,q in v.lines do
   assert(q.p.Transparency==1)
   for _,edge in q.banks do assert(edge.p.Transparency==1) end
  end
  for _,q in v.fronts do assert(q.p.Transparency==1) end
  if detailed then
   assert(not v.cheap,id.." full check needs normal quality")
   out[id]={reduced=out[id],full=#v.gems}
  else
   out[id]=#v.gems
  end
  Folds.step(v.start+3)
  assert(m:GetAttribute("FoldVisualDone"))
  m:Destroy()
  return
 end
 -- Measure relative to the moving board, so camera motion alone cannot pass.
 local function pose(t)
  Folds.step(v.start+t)
  return v.card.CFrame:PointToObjectSpace(v.ship:GetPivot().Position)
 end
 local a,b,c=pose(.28),pose(.38),pose(.49)
 assert((b-c).Magnitude>4*(a-b).Magnitude and (a-c).Magnitude>7,"Slow approach")
 assert(v.ship:GetScale()<.90*v.scale and math.abs(v.kick)>.8,"No impact on "..id.." size "..v.ship:GetScale()/v.scale.." kick "..v.kick)
 local bounce=pose(.69)
 local pressed=pose(.88)
 assert(bounce.Z-pressed.Z>2 and math.abs(v.kick)>.75,"Missing pin")
 assert(math.abs(v.card.CFrame:PointToObjectSpace(v.shell.p.Position).Z-.117-v.depth/2)<.01,"Floating lip")
 local function width(at)
  local result=0
  for _,node in v.shell.nodes do
   if node.j==1 and math.abs(node.u-at)<.001 then
    result=math.max(result,math.abs(v.shell.mesh:GetPosition(node.id).Y))
   end
  end
  return result
 end
 local front,rear=width(-.4375),width(.50)
 pose(1.008)
 assert(width(-.4375)<front-.2 and width(.50)>rear-.24,"Seal must travel nose to tail")
 pose(1.15)
 assert(width(.50)<rear-.2,"Loose tail")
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
 test("paper",benchOof)
 for id in fits do test(id,benchOof) end
 if benchCrystal and Root:GetAttribute("Quality")~="Low" then
  test("paper",true)
  for id in fits do test(id,true) end
 end
end)
Folds.step(os.clock()+5)
Folds.scan(scene,false,os.clock()+6)
assert(Folds.inspect().pooled==0 and Folds.inspect().loaded==0)
scene:Destroy()
Deaths.Stuffing.clearBench()
assert(ok,msg)
return out
