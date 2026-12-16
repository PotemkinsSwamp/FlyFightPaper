-- Rush Hour runs on the client in both the binder and the real flight trail.
local RushHour = {}
local service = game:GetService("AssetService")
local tile = "rbxasset://textures/firstfold_vault_paper/RushHour/Road.png"
local count, length, radius = 54, 38, 1.98
local colors = {Color3.fromRGB(255,93,46), Color3.fromRGB(255,230,157)}
local function finish(s, part, name)
    part.Name = name
    part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true,false,false,false,false
    part.Transparency, part.Parent = 1, s.anchor
    return part
end

local function accent(s, name, tint)
    local p = Instance.new("Part")
    p.Material, p.Color = Enum.Material.Neon,tint
    p.Size = Vector3.one * .189
    return finish(s,p,name)
end

-- Additive wheel streaks use the same endpoints as the small 3D highlight.
-- A short vertical flare over each lamp keeps the red readable against a red body.
local function glow(s, lamp)
    if s.previewSpeed then return end
    local a,b=Instance.new("Attachment"),Instance.new("Attachment")
    a.Parent,b.Parent=s.anchor,s.anchor
    local beam=Instance.new("Beam")
    beam.Attachment0,beam.Attachment1=a,b
    beam.Enabled=false
    beam.FaceCamera,beam.LightEmission,beam.LightInfluence=true,1,0
    beam.Color=ColorSequence.new(if lamp then Color3.fromRGB(255,46,9) else Color3.fromRGB(255,166,43),
        if lamp then Color3.fromRGB(255,46,9) else Color3.fromRGB(255,225,132))
    beam.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.48,.22),NumberSequenceKeypoint.new(1,1)
    })
    beam.Width0,beam.Width1,beam.Segments=if lamp then .26 else .015,if lamp then .26 else .14,3
    beam.Name,beam.Parent=if lamp then "Lamp" else "Gold",s.anchor
    return {a=a,b=b,beam=beam}
end

local function flash(glint,a,b,strength)
    if not glint then return end
    glint.a.WorldPosition,glint.b.WorldPosition=a,b
    glint.beam.Brightness,glint.beam.Enabled=strength,strength>.01
end

-- The lab also has a CityToys folder. Look for actual cars, then check the shelved city.
local function traffic(s)
    local shelf = game.ReplicatedStorage:FindFirstChild("MapShelf")
    for _,place in {workspace, shelf and shelf:FindFirstChild("Town")} do
        local arena = place:FindFirstChild("Arena")
        local toys = arena and arena:FindFirstChild("CityToys")
        if not toys or not toys:FindFirstChild("car-taxi") then continue end
        for i,model in {"car-taxi","car-sedan","car-hatchback"} do
            local src = toys:FindFirstChild(model)
            if not src or s.cars[i] then continue end
            local car = src:Clone()
            for _,ch in car:GetChildren() do
                if not ch:IsA("SurfaceAppearance") then ch:Destroy() end
            end
            car.Size *= Vector3.new(1.23,1.08,1) * (2.34 / car.Size.Z)
            local row = {body=finish(s,car,model),lights={},sparks={},lamps={},gold={}}
            for j=1,2 do
                local bulb = accent(s,"TailLight",colors[1])
                bulb.Shape = Enum.PartType.Ball
                row.lights[j]=bulb
                row.lamps[j]=glow(s,true)
                row.gold[j]=glow(s,false)
                row.sparks[j]=accent(s,"WheelSpark",colors[2])
            end
            s.cars[i]=row
        end
        if s.cars[1] and s.cars[2] and s.cars[3] then break end
    end
    s.nextTraffic = s.cars[1] and s.cars[2] and s.cars[3] and math.huge or s.start+2
end

-- Each section crosses both curb walls and the recessed tarmac, then closes underneath.
local rim = {
    {-1,-.11,.004},{-1,.085,.03},{-.807,.085,.09},{-.79,0,.123},
    {.79,0,.877},{.807,.085,.91},{1,.085,.97},{1,-.11,.996},
}
local function build(s)
    local mesh = assert(service:CreateEditableMesh(),"No editable road memory")
    s.asphalt=mesh
    local nodes={}
    local function face(a,b,c)
        local f=mesh:AddTriangle(a.id,b.id,c.id)
        mesh:SetFaceUVs(f,{a.uv,b.uv,c.uv})
        mesh:SetFaceColors(f,{a.tint,b.tint,c.tint})
    end
    for i=0,count do
        local row={}
        local z=i/count
        local tint=mesh:AddColor(WHITE,1-smooth((z-.66)/.34))
        for j,r in rim do
            local id=mesh:AddVertex(Vector3.new(r[1]*radius,r[2],(z-.5)*length))
            row[j]={id=id,uv=mesh:AddUV(Vector2.new(r[3],z*6)),tint=tint}
        end
        if i>0 then
            local prev=nodes[i-1]
            for j=1,#rim do
                local k=j%#rim+1
                face(prev[j],row[j],row[k])
                face(prev[j],row[k],prev[k])
            end
        end
        nodes[i]=row
    end
    local part=service:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    if s.closed or not s.anchor.Parent then part:Destroy() return end
    -- Closed section with outward winding. Drawing the back faces again
    -- makes the lower curb show through the top during the fade.
    part.DoubleSided,part.TextureID=false,tile
    s.nodes=nodes
    s.road=finish(s,part,"Rush Hour")
end

function RushHour.start(s)
    s.cars,s.flecks,s.track,s.positions,s.roofs={},{},{},{},{}
    traffic(s)
    for i=1,14 do
        s.flecks[i]=accent(s,"FastLane",if i%4==0 then colors[1] else colors[2])
    end
    task.spawn(function()
        local ok,why=pcall(build,s)
        if not ok and not s.closed then
            if s.asphalt then s.asphalt:Destroy() s.asphalt=nil end
            warn("Rush Hour using low memory road",why)
            s.segments={}
            for i=1,24 do
                local p=Instance.new("Part")
                p.Color=Color3.fromRGB(80,75,87)
                local paint=Instance.new("Texture")
                paint.Face,paint.Texture=Enum.NormalId.Top,tile
                paint.StudsPerTileU,paint.StudsPerTileV=radius*2,6.3
                paint.Parent=p
                s.segments[i]=finish(s,p,"Road")
            end
        end
    end)
end

-- Walk the recorded flight by distance. Brakes and boosts never spread the cars apart.
local function course(s,frame,t)
    local h=s.history
    local idx,used=#h,0
    local total=if s.previewSpeed then math.min(length,s.previewSpeed) else 0
    for i=idx,2,-1 do
        total+=(h[i].frame.Position-h[i-1].frame.Position).Magnitude
        if total>=length then total=length break end
    end
    if total<.25 then return 0 end
    for i=0,count do
        local d=total*i/count
        local base=frame
        if s.previewSpeed then
            base=frame*CFrame.new(0,0,d)
        else
            while idx>1 do
                local a,b=h[idx].frame,h[idx-1].frame
                local span=(b.Position-a.Position).Magnitude
                if d<=used+span or idx==2 then
                    base=a:Lerp(b,math.clamp((d-used)/math.max(span,.0001),0,1))
                    break
                end
                used+=span
                idx-=1
            end
        end
        local wave=.313*d+1.65+.58*math.sin(t*1.22)
        local strength=smooth(d/5)
        local x=math.sin(wave)*strength*(1.9+1.1*smooth(d/16))
        local y=(.52*math.sin(d*.39+t*.82)-.52)*strength
        s.positions[i]=base*Vector3.new(x,y,0)
        s.roofs[i]=base.UpVector+base.RightVector*(.18*strength*math.sin(wave))
    end
    for i=0,count do
        local tangent=s.positions[math.min(count,i+1)]-s.positions[math.max(0,i-1)]
        local right=s.roofs[i]:Cross(tangent)
        if right.Magnitude<.00001 then
            s.track[i]=CFrame.new(s.positions[i])*frame.Rotation
        else
            local r=right.Unit
            s.track[i]=CFrame.fromMatrix(s.positions[i],r,tangent.Unit:Cross(r),tangent.Unit)
        end
    end
    return total
end

local function at(s,u)
    local n=math.clamp(u,0,1)*count
    local i=math.min(count-1,math.floor(n))
    return s.track[i]:Lerp(s.track[i+1],n-i)
end
local function width(u,d)
    return radius*(.22+.78*smooth(d/3))*(1-.999*smooth((u-.71)/.29))
end

local function pave(s,total,opacity)
    local origin=s.track[count/2]
    if s.road then
        for i=0,count do
            local localFrame=origin:ToObjectSpace(s.track[i])
            local u=i/count
            local w=width(u,u*total)
            local h=1-smooth((u-.67)/.33)
            for j,r in rim do
                s.asphalt:SetPosition(s.nodes[i][j].id,localFrame*Vector3.new(r[1]*w,r[2]*h,0))
            end
        end
        s.road.CFrame,s.road.Transparency=origin,1-.965*opacity
    elseif s.segments then
        for i,p in s.segments do
            local u=(i-.5)/#s.segments
            local a,b=at(s,(i-1)/#s.segments),at(s,i/#s.segments)
            p.Size=Vector3.new(width(u,total*u)*2,.14,(b.Position-a.Position).Magnitude+.22)
            p.CFrame=at(s,u)*CFrame.new(0,-.07,0)
            p.Texture.OffsetStudsV=-u*total
            p.Transparency=1-opacity*(1-smooth((u-.65)/.35))
            p.Texture.Transparency=p.Transparency
        end
    end
end

function RushHour.step(s,now,frame)
    if s.closed or not (s.road or s.segments) then return end
    if now>s.nextTraffic then
        traffic(s)
        if s.nextTraffic~=math.huge then s.nextTraffic=now+2 end
    end
    local t=now-s.start
    local total=course(s,frame,t)
    if total==0 then return end
    s.anchor.CFrame=frame
    local opacity=smooth(total/3)
    pave(s,total,opacity)
    for i,c in s.cars do
        local d=1.35+((i-1)*4.95+3.2-t*3.7)%14.85
        local u=d/total
        local alpha=smooth((d-1.35)/1.9)*smooth((16.2-d)/1.8)*smooth((.77-u)/.22)
        local f=at(s,u)
        local size=c.body.Size
        local x=.38*math.sin(d*.38+i*1.7)
        local seat=f*CFrame.new(x,size.Y*.486,0)
        c.body.CFrame,c.body.Transparency=seat,1-alpha
        for j,bulb in c.lights do
            local sign=j*2-3
            bulb.CFrame=seat*CFrame.new(sign*size.X*.29,-.105*size.Y,size.Z*.499)
            bulb.Transparency=1-alpha
            flash(c.lamps[j],bulb.Position-f.UpVector*.17,bulb.Position+f.UpVector*.17,alpha*4)
            local spark=c.sparks[j]
            local pulse=.5+.5*math.sin(11*t+j*3+i*4)
            spark.Size=Vector3.new(.046,.036,.43+pulse*.82)
            spark.CFrame=seat*CFrame.new(sign*size.X*.36,-.374*size.Y,size.Z*.44+spark.Size.Z*.5)
            spark.Transparency=1-alpha*(.55+.44*pulse)
            local wheel=seat*Vector3.new(sign*size.X*.36,-.4*size.Y,size.Z*.39)
            flash(c.gold[j],wheel+f.ZVector*(1.75+pulse*.48),wheel,alpha*(1.9+.6*pulse))
        end
    end
    for i,p in s.flecks do
        local u=(.074*i+.29*t)%1
        local sign=i%2==0 and 1 or -1
        local edge=width(u,total*u)+.28+.64*math.sin(i+u*8)^2
        local high=.11+.46*math.sin(6*u+i*2)^2
        p.CFrame=at(s,u)*CFrame.new(sign*edge,high,0)
        p.Size=Vector3.new(if i%4==0 then .13 else .039,.035,.28+.67*math.sin(i*7+t*2)^2)
        p.Transparency=1-opacity*smooth(u/.12)*smooth((1-u)/.25)*(.42+.45*math.sin(i+t*3)^2)
    end
end

function RushHour.stop(s)
    s.closed=true
    if s.asphalt then s.asphalt:Destroy() s.asphalt=nil end
end
return RushHour
