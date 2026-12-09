-- Run on the solo Studio client at the desk after preview.py tour.
-- Exercise the same switch as the bracket keys. Return to Race Car on success.
local tour=assert(_G.MotionTour)
local player=game.Players.LocalPlayer
local plane=workspace.Planes[tostring(player.UserId)]
assert(plane:GetAttribute("State")=="DESK")
local function signal(name,p)
 if name=="bee" then return p.forewingR.ship.CFrame.RightVector.Y end
 if name=="pirate" then return p.pirate.em:GetPosition(p.cloth.flag[7].a).X end
 if name=="phantom" then return assert(p.motion,p.motionError).tip end
 local w=p.panel
 if name=="crystal" then return w.stones:GetPosition(next(w.groups[1].points)).Y end
 if name=="mech" then return w.mesh:GetPosition(next(w.groups.Lram.points)).Z end
 if name=="rocket" then return w.flame.Size.Y end
 return w.mesh:GetColor(w.colors[name=="ufo" and "L" or "left"]).R
end
local checked={}
for i=1,11 do
 tour.show(i)
 local name=tour.current
 local p=_G.PXTest
 local deadline=os.clock()+15
 repeat task.wait(.1) until plane:GetAttribute("Skin")== (p and "" or name)
  or (p and not plane:GetAttribute("Skin")) or os.clock()>deadline
 if p then
  assert(player:GetAttribute("DevTrail")==p.trail,name)
  local ship=(p.body or p.bee or p.pirate or p.phantom).ship
  assert(ship:IsDescendantOf(workspace) and ship.Transparency<1,name)
  local lo,hi=math.huge,-math.huge
  repeat
   assert(not p.error,p.error)
   local v=signal(name,p)
   lo,hi=math.min(lo,v),math.max(hi,v)
   task.wait(.07)
  until hi-lo>1e-4 or os.clock()>deadline
  assert(hi-lo>1e-4,name.." stayed still")
 else
  assert(plane:GetAttribute("Skin")==name,name)
  -- The replicated selection can rebuild the short-lived local preview.
  task.wait(1)
  local body=plane.Appearance:WaitForChild("Skin-body",5)
  assert(body and body.LocalTransparencyModifier<1,name)
  if name=="origami_crane" then
   local wing=plane.Appearance:WaitForChild("Skin-wingR",5)
   local y=wing.Weld.C0.RightVector.Y
   task.wait(.25)
   assert(math.abs(wing.Weld.C0.RightVector.Y-y)>1e-5,"Wing stayed still")
  else
   repeat
    task.wait(.1)
    body=plane.Appearance:FindFirstChild("Skin-body")
   until (body and body.MeshContent.Object) or os.clock()>deadline
   assert(body and body.MeshContent.Object,name.." editable hull missing")
  end
 end
 table.insert(checked,name)
end
tour.show(1)
return table.concat(checked,", ")
