-- Play on either city layout. Native tape and cardboard are the visible walls.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local arena=workspace.Arena
assert(not arena:FindFirstChild("TapeRollContact"))
local center=workspace.SpeedPickups.SpeedPickup14.Position
assert((center-Vector3.new(-638.6,227.6,-225.9)).Magnitude<.05)
local filter=RaycastParams.new()
filter.FilterType=Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances={arena}
filter.RespectCanCollide=true
local segments=0
for _,p in arena.CityToys:GetChildren() do
    if p.Name=="tape-roll-tower/TapeRoll-Core" or p.Name=="tape-roll-tower/TapeRoll-Tape" then
        assert(p.CanCollide and p.CanQuery and p.Transparency<1)
        segments+=1
    end
end
assert(segments==64)
local clear,solid,inner,outer=0,0,math.huge,0
for i=0,179 do
    local a=math.rad(i*2)
    local outward=Vector3.new(math.cos(a),math.sin(a),0)
    for _,z in {-12.1,-11,-10,-9,-8,-4,0,4,8,9,10,11,12.1} do
        local hit=workspace:Raycast(center+Vector3.zAxis*z,outward*36,filter)
        assert(hit and hit.Instance.Name=="tape-roll-tower/TapeRoll-Core","missing liner")
        assert(hit.Distance>22 and hit.Distance<24,"unexpected liner radius")
        inner,outer=math.min(inner,hit.Distance),math.max(outer,hit.Distance)
    end
    for _,sign in {-1,1} do
        for _,radius in {0,12,20,22,26,30,36,41} do
            local pos=center+outward*radius+Vector3.zAxis*sign*60
            local hit=workspace:Raycast(pos,Vector3.zAxis*sign*-120,filter)
            if radius<=22 then
                assert(not hit,"blocked opening")
                clear+=1
            else
                assert(hit,"gap through tape")
                solid+=1
            end
        end
    end
end
return {clear=clear,solid=solid,inner=inner,outer=outer}
