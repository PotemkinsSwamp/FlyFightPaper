-- Isolated client fixture. Sample support distances of visible moving parts
-- every 20 ms for Mint and 50 ms for Jack. The incoming hull can already be in contact during its lift.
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
 if benchMint then
    m:SetAttribute("LoadoutData",pilot:GetAttribute("LoadoutData"))
    m:SetAttribute("Skin",pilot:GetAttribute("Skin"))
    m:SetAttribute("FoldEquipped","toybox_mint_condition")
    Folds.scan(scene,true,os.clock())
    if not out.wall then task.wait(.85) end
 end
 m:SetAttribute("FoldFinish",benchMint and "toybox_mint_condition" or "toybox_jack_in_the_box")
 Folds.play(m,view) Folds.flush()
 local v=Folds.peek(m)
 assert(v and v.home and not v.empty,"Missing costume")
 local gap=100 local offender=""
 local dt=benchMint and .02 or .05
 for i=0,(benchMint and 134 or 54) do
    Folds.step(v.start+i*dt)
    if benchMint then
        assert(v.shell and v.card,"Missing mold")
        if v.shell.p.Transparency<1 then
            -- A deforming sheet's box is its rest shape. Check the moving vertices.
            for _,test in tests do
                local cf=v.shell.p.CFrame
                local dist=(cf.Position-test[1]):Dot(test[2])
                local normal=cf:VectorToObjectSpace(test[2])
                for _,node in v.shell.nodes do
                    local g=dist+normal:Dot(v.shell.mesh:GetPosition(node.id))
                    if g<gap then gap=g offender="plastic@"..i end
                end
            end
        end
    elseif i>35 then assert(v.nose and v.coils,"Missing pop") end
    for _,p in v.group:GetDescendants() do
     if not p:IsA("BasePart") or p.Name=="Blister" or p.Name=="Ticket" or p.Name=="Strike" or p.Transparency>=1 or (p.Parent==v.ship and i<5) then continue end
     for _,test in tests do
        local n=p.CFrame:VectorToObjectSpace(test[2])
        local g=(p.Position-test[1]):Dot(test[2])-n:Abs():Dot(p.Size)*.5
        if g<gap then gap=g offender=p.Name.."@"..i end
     end
    end
 end
 assert(gap>=0,name.." clips "..offender.." by "..tostring(-gap))
 out[name]=string.format("clear %.1f %s shift %.1f",gap,offender,(v.home.Position-(benchMint and view or view*CFrame.new(0,-.83*8.4,0)).Position).Magnitude)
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
