local p=game.Players.LocalPlayer
local tour=_G.MotionTour
local order={"race_car","shark_jet","origami_crane","bee","crystal","mech","ufo","pixel","rocket"}
local event=p.PlayerScripts:WaitForChild("ReviewHull",5)
assert(event)
local index,active,busy=1,nil,false
local function release()
 if not active then return end
 if active.stop then active.stop() end
 for _,m in active do
  if type(m)=="table" and m.nv then
   if m.ship then m.ship:Destroy() end
   if m.em then m.em:Destroy() end
   if m.img then m.img:Destroy() end
  end
 end
 active=nil
 _G.PXTest=nil
end
local function selectSkin(i)
 release()
 index=(i-1)%#order+1
 local name=order[index]
 local data=tour[name]
 event:Fire(if data then "" else name)
 if data then
  active=table.clone(data)
  _G.PXTest=active
  if active.beat then active.beat=active.flight.new() end
  -- Keep only the packed source in the carousel. Editable objects share a
  -- small device budget with the hangar and are released on every switch.
  task.wait(.15)
  for key,m in data do
   if type(m)=="table" and m.nv then
    active[key]=table.clone(m)
    active.loading=active[key]
    tour.build()
   end
  end
  active.loading=nil
  tour.dress()
 end
 tour.current=name
end
function tour.show(i)
 if busy then return end
 busy=true
 local ok,err=pcall(selectSkin,i)
 busy=false
 if not ok then release() error(err) end
end
tour.key=game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.RightBracket then tour.show(index+1)
 elseif input.KeyCode==Enum.KeyCode.LeftBracket then tour.show(index-1) end
end)
tour.show(1)
