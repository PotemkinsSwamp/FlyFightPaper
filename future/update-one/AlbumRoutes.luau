-- Server only. The combined builder reads the actual printed shoreline from the rug plan.
local Routes={}
local Rules=require(game.ReplicatedStorage.FlyFightPaper.Shared.FlightRules)
local shore=game:GetService("HttpService"):JSONDecode([==[POND_POLYGON]==])
local function overWater(p)
    local inside=false
    local prev=shore[#shore]
    for _,v in shore do
        if (prev[2]>p.Z)~=(v[2]>p.Z) and p.X<(v[1]-prev[1])*(p.Z-prev[2])/(v[2]-prev[2])+prev[1] then
            inside=not inside
        end
        prev=v
    end
    return inside
end
local function pond(a,b)
    if math.min(a.Y,b.Y)>85 or math.max(a.Y,b.Y)<1 then return false end
    -- Clip to the low flight band before testing the shoreline.
    local d=b-a
    if math.abs(d.Y)>1e-5 then
        local u,v=(1-a.Y)/d.Y,(85-a.Y)/d.Y
        a,b=a+d*math.clamp(math.min(u,v),0,1),a+d*math.clamp(math.max(u,v),0,1)
        d=b-a
    end
    if overWater(a) or overWater(b) then return true end
    for i=2,#shore do
        local u,v=shore[i-1],shore[i]
        local x,z=v[1]-u[1],v[2]-u[2]
        local den=d.X*z-d.Z*x
        if den~=0 then
            local dx,dz=u[1]-a.X,u[2]-a.Z
            local t=(dx*z-dz*x)/den
            local f=(dx*d.Z-dz*d.X)/den
            if t>=0 and t<=1 and f>=0 and f<=1 then return true end
        end
    end
    return false
end
-- Identify the prop, including which of several copies. Tests are in open air
-- over the toy, between the duct floor and roof. No touch parts or collisions.
local vents={{"flashlight",346,-942},{"spiders",-548,-636},{"car",976,826},{"duck",156,844},{"wrench",974,-460}}
function Routes.new(arena)
    local rail=arena:FindFirstChild("Planet cradle")
    local t={town=not rail,planets={},spots={}}
    for _,part in (rail or arena):GetChildren() do
        if part:IsA("BasePart") and (rail and (part.Name=="Planet" or part.Name:match(" Planet$")) or part.Name=="HangingPlanet") then
            table.insert(t.planets,part)
        end
    end
    table.sort(t.planets,function(a,b) return a.Position.X<b.Position.X end)
    if not rail then
        local ducts=arena:FindFirstChild("Ducts")
        for _,part in ducts and ducts:GetChildren() or {} do
            for i,spec in vents do
                if part.Name=="Prop_"..spec[1] and math.abs(part.Position.X-spec[2])<2 and math.abs(part.Position.Z-spec[3])<2 then
                    t.spots[i]=Vector3.new(part.Position.X,698,part.Position.Z)
                end
            end
        end
    end
    return t
end
function Routes.trace(t,history,from,to,hit)
    if (from-to).Magnitude>100 then table.clear(history) return end
    if t.town then
        if pond(from,to) then hit("pond") end
        for i,pos in t.spots do
            if Rules.segmentHitsBox(pos,Vector3.new(104,132,104),from,to) then hit("vent"..i) end
        end
    end
    for i,part in t.planets do
        local center=part.Position
        local start=from-(history[i] or center)
        local delta=to-center-start
        history[i]=center
        local time=math.clamp(-start:Dot(delta)/math.max(1e-6,delta:Dot(delta)),0,1)
        if (start+delta*time).Magnitude<=part.Size.X/2+40 then
            hit((t.town and "town" or "lab")..i)
        end
    end
end
return Routes
