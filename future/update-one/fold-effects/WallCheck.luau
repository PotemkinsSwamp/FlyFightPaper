-- Isolated client fixture. Sample support distances of visible moving parts
-- every 50 ms. The incoming hull can already be in contact during its lift.
local pilot=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId))
assert(pilot:GetAttribute("State")=="DESK")
local scene=Instance.new("Folder",workspace)
folder=scene
local walls=Instance.new("Folder",scene)
solid.FilterDescendantsInstances={walls}
local out={}
local eye=workspace.CurrentCamera.CFrame.LookVector
local point=Vector3.new(0,8000,0)
local view=CFrame.lookAt(point,point+Vector3.new(eye.X,0,eye.Z))
local function check(name,blocks)
 walls:ClearAllChildren()
 local tests={}
 for _,d in blocks do
    local wall=Instance.new("Part")
    wall.Size=Vector3.new(220,220,6)
    local axis=view:VectorToWorldSpace(d.Unit)
    local normal=-axis
    local wp=point+d.Magnitude*axis
    wall.CFrame=CFrame.lookAt(wp+axis*3,wp)
    wall.Anchored=true
    wall.Parent=walls
    table.insert(tests,{wp,normal})
 end
 local m=Instance.new("Model",scene)
 m.Name=pilot.Name
 local a=Instance.new("Folder",m) a.Name="Appearance"
 for _,p in pieces(pilot) do p.CFrame=view*pilot.Root.CFrame:ToObjectSpace(p.CFrame) p.Parent=a end
 m:SetAttribute("FoldFinish","toybox_jack_in_the_box")
 Folds.play(m,view) Folds.flush()
 local v=Folds.peek(m)
 assert(v and v.home and not v.empty,"Missing costume")
 local gap=100 local offender=""
 for i=0,54 do
    Folds.step(v.start+i*.05)
    if i>35 then assert(v.nose and v.coils,"Missing pop") end
    for _,p in v.group:GetDescendants() do
     if not p:IsA("BasePart") or p.Name=="Ticket" or p.Name=="Strike" or p.Transparency>=1 or (p.Parent==v.ship and i<5) then continue end
     for _,test in tests do
        local n=p.CFrame:VectorToObjectSpace(test[2])
        local g=(p.Position-test[1]):Dot(test[2])-n:Abs():Dot(p.Size)*.5
        if g<gap then gap=g offender=p.Name.."@"..i end
     end
    end
 end
 assert(gap>=0,name.." clips "..offender.." by "..tostring(-gap))
 out[name]=string.format("clear %.1f %s shift %.1f",gap,offender,(v.home.Position-(view*CFrame.new(0,-.83*8.4,0)).Position).Magnitude)
 Folds.step(v.start+3) m:Destroy()
end
local function run()
 local x,y,z=Vector3.xAxis,Vector3.yAxis,Vector3.zAxis
 check("wall",{-z}) check("left",{-x}) check("right",{x})
 check("angled",{(x-z).Unit}) check("floor",{-y}) check("ceiling",{y})
 check("corner",{-x,-z,-y}) check("roof",{x,-z,y}) check("side",{(x+z).Unit})
end
local ok,msg=pcall(run)
Folds.step(os.clock()+6)
Folds.scan(walls,false,os.clock()+6)
scene:Destroy() Deaths.Stuffing.clearBench()
assert(ok,msg)
return out
