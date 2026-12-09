-- Only fit the approved skin. The trail is drawn by the game itself.
local p=_G.PXTest
local rs=game:GetService("RunService")
local player=game.Players.LocalPlayer
local id=tostring(player.UserId)
local C,V=CFrame.new,Vector3.new
if p.modules then
 local renderer=p.modules.PlaneTrails
 local dependency='require(Root:WaitForChild("Generated"):WaitForChild("Trails"))'
 local first,last=assert(renderer.Source:find(dependency,1,true))
 renderer.Source=renderer.Source:sub(1,first-1).."require(script.Parent.Trails)"..renderer.Source:sub(last+1)
 assert(require(p.modules.Trails).trails[p.trail])
 -- Capture the temporary connection so changing skins cannot leave two
 -- renderers drawing the next trail. All drawing and timing stay in the game.
 local hook="RunService.RenderStepped:Connect(step)"
 first,last=assert(renderer.Source:find(hook,1,true))
 renderer.Source=renderer.Source:sub(1,first-1)..[[
 local connection=RunService.RenderStepped:Connect(step)
 function PlaneTrails.stopReview()
  connection:Disconnect()
  for plane in worn do dress(plane,nil) end
  folder:Destroy()
 end
 ]]..renderer.Source:sub(last+1)
 p.renderer=require(renderer)
 p.renderer.start()
end
local previous=player:GetAttribute("DevTrail")
player:SetAttribute("DevTrail",p.trail)
local folder=Instance.new("Folder",workspace)
folder.Name="SkinTrailLocalReview"
local pieces=if p.print then {} elseif p.body then {p.body,p.stones} elseif p.phantom then {p.phantom,p.flames} elseif p.pirate then {p.pirate} else {p.bee,p.forewingR,p.forewingL,p.hindwingR,p.hindwingL}
if p.pirate then p.cloth=p.motion.new(p.pirate.em,p.groups) end
if p.body then
 p.drive=p.flight.new()
 p.panel=p.panels.new(p.kind,p.body,p.groups,p.stones)
end
for _,m in pieces do
 m.ship.Color=Color3.new(1,1,1)
 m.ship.TextureContent=Content.fromObject(((m==p.stones or m==p.flames) and m or pieces[1]).img)
 m.ship.Transparency=1 m.ship.Parent=folder
end
local hidden={}
local function restore()
 for o,v in hidden do if o.Parent then o.LocalTransparencyModifier=v end end
 table.clear(hidden)
end
-- Printed skins already exist in the game. Let its normal skin listener
-- apply the art and animate both sides. Restore the local attribute on exit.
local dressed, original
local function printOn(plane)
 if plane==dressed then return end
 if dressed and dressed.Parent and dressed:GetAttribute("Skin")==p.print then
  dressed:SetAttribute("Skin",original)
 end
 dressed=plane
 if plane then
  original=plane:GetAttribute("Skin")
  plane:SetAttribute("Skin",p.print)
 end
end
local mode=0
local key=game:GetService("UserInputService").InputBegan:Connect(function(i,processed)
 if not processed and i.KeyCode==Enum.KeyCode.J then mode=(mode+1)%(p.cloth and 4 or 3) end
end)
p.setView=function(v) mode=v end
p.stop=function()
 rs:UnbindFromRenderStep("SkinTrailLocalReview")
 key:Disconnect() restore() printOn(nil)
 if p.clothModule then p.clothModule:Destroy() end
 if p.renderer then p.renderer.stopReview() p.modules:Destroy() p.renderer=nil end
 if player:GetAttribute("DevTrail")==p.trail then player:SetAttribute("DevTrail",previous) end
 folder:Destroy()
end
local function step(dt)
 local planes=workspace:FindFirstChild("Planes")
 local plane=planes and planes:FindFirstChild(id)
 local root=plane and plane:FindFirstChild("Root")
 local app=plane and plane:FindFirstChild("Appearance")
 local state=plane and plane:GetAttribute("State")
 local visible=root and app and not plane:GetAttribute("InHand") and (state=="DESK" or state=="FLYING" or state=="TAKEOFF")
 if p.print then printOn(plane) elseif visible then
  for _,o in app:GetDescendants() do
   if o:IsA("BasePart") or o:IsA("Decal") then
    if hidden[o]==nil then hidden[o]=o.LocalTransparencyModifier end
    o.LocalTransparencyModifier=1
   end
  end
 elseif next(hidden) then restore() end
 if p.phantom then
  for _,m in pieces do
   m.ship.Transparency=visible and 0 or 1
   if visible then m.ship.CFrame=root.CFrame end
  end
 elseif p.panel then
  folder.Parent=visible and workspace or nil
  if visible then
   p.flight.sample(p.drive,root.CFrame,dt,state=="FLYING" or state=="TAKEOFF")
   local height=({rocket=.04,pixel=.04,ufo=.006,mech=.06,crystal=.005})[p.kind]
   local frame=root.CFrame*C(0,-height*16.83,root.Size.Z/2-8.38)
   frame=p.panels.step(p.panel,p.drive,frame,dt,state=="FLYING" and plane:GetAttribute("Braking"))
   for _,m in pieces do m.ship.Transparency=0 m.ship.CFrame=frame end
  end
 else
  for i,m in pieces do
   m.ship.Transparency=visible and (i==1 and 0 or .4) or 1
   if visible then
    -- Place the game trail at the stern below the deck, or at the stinger.
    local height = if p.pirate then .064 else .08333334
    local aft = if p.pirate then .92644483-.486667 else .49814815
    m.ship.CFrame=root.CFrame*C(0,-height*16.83,root.Size.Z/2-aft*16.83)
   end
  end
 end
 if p.beat and visible then
  p.flight.sample(p.beat,root.CFrame,dt,state=="FLYING" or state=="TAKEOFF")
  p.flight.bee(p.beat,p,p.bee.ship.CFrame,16.83,dt)
 end
 if p.cloth and visible then p.motion.step(p.cloth,root.CFrame,dt,state=="FLYING" or state=="TAKEOFF") end
 if visible and state=="FLYING" and mode>0 then
  local cam=workspace.CurrentCamera
  local aim,back=root.Position,root.CFrame.ZVector
  if mode==1 then cam.CFrame=C(aim+back*30+V(0,4.5,0),aim)
  elseif mode==3 then
   local focus=root.CFrame*V(0,2.8,1)
   cam.CFrame=CFrame.lookAt(focus+root.CFrame:VectorToWorldSpace(V(7,2.4,6)),focus,root.CFrame.UpVector)
  else
   local mid=aim+back*32
   cam.CFrame=C(mid+root.CFrame.RightVector*32+V(0,16,0)+back*10,mid)
  end
 end
 p.status={state=state,mode=mode,trail=player:GetAttribute("DevTrail")}
end
local function update(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.error=tostring(err) end
end
rs:BindToRenderStep("SkinTrailLocalReview",Enum.RenderPriority.Last.Value-1,update)
return "ready"
