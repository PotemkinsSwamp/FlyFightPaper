-- Local cosmetic fragments. Motion is in world space, independent of the viewing angle.
-- The cotton and enamel come from the same approved art as the skin and trail.
local Burst={}
local active,pool={},{}
local buttons
local white=Color3.fromRGB(255,251,232)
local red=Color3.fromRGB(238,35,54)
local fabric={red,Color3.fromRGB(255,182,10),Color3.fromRGB(244,42,149),Color3.fromRGB(34,94,193)}
local axis=CFrame.lookAlong(Vector3.zero,Vector3.new(.39,.72,-1).Unit).Rotation:Inverse()
local finishes={BUTTON_FINISHES}
local localId=tostring(game.Players.LocalPlayer.UserId)
local seconds=2.53
local popAt=.19
local vec=Vector3.new
local function clamp(t) return math.clamp(t,0,1) end
local function ease(x) return 1-(1-clamp(x))^3 end
local function prepare()
    if buttons~=nil then return end
    buttons=false
    task.spawn(function()
        local ok,mesh=pcall(function()
            return game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("BUTTON_MESH"),
                {CollisionFidelity=Enum.CollisionFidelity.Box})
        end)
        if not ok then buttons=nil return end
        buttons=mesh
        local previews={}
        for _,id in finishes do
            local sample=mesh:Clone()
            sample.TextureID=id
            table.insert(previews,sample)
        end
        game:GetService("ContentProvider"):PreloadAsync(previews)
        for _,sample in previews do sample:Destroy() end
    end)
end
local function get(kind,template,group,class)
    local bucket=pool[kind]
    local p=bucket and table.remove(bucket)
    if not p then
        p=template and template:Clone() or Instance.new(class or "Part")
        p.Name=kind
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    end
    p.Transparency=0
    p.Parent=group
    return p
end
local function put(p)
    local bucket=pool[p.Name]
    if not bucket then bucket={} pool[p.Name]=bucket end
    if #bucket>=72 then p:Destroy() else p.Parent=nil table.insert(bucket,p) end
end
local function piece(group,kind,color,size)
    local p=get(kind,nil,group)
    p.Color,p.Size,p.Material=color,size,Enum.Material.SmoothPlastic
    return p
end
local function patch(group,n,s,cheap)
    local blocks={}
    local function stitch(col,x,y,w,h,d,angle)
        local p=piece(group,"Patch",col,vec(w,h,d)*s)
        table.insert(blocks,{p,CFrame.new(x*s,y*s,0)*CFrame.Angles(0,0,angle)})
    end
    local hue=fabric[n]
    stitch(hue,0,0,1,.86,.078,0)
    if not cheap then
        if n==1 or n==2 then
            for _,i in {-.23,.23} do
                stitch(hue:Lerp(white,.52),i,0,.18,.86,.139,0)
                stitch(hue:Lerp(white,.37),0,i,.99,.14,.107,0)
            end
        end
        for _,side in {-1,1} do
            for j=-1,1 do
                stitch(white,side*.478,.25*j,.19,.043,.135,.28*side)
                stitch(white,.3*j,side*.415,.046,.18,.091,-.32*side)
            end
        end
    end
    return blocks
end
-- Five gold points around a solid hub. The two halves of each point are
-- mirrored wedge prisms, so the stars have an edge when they turn.
local function star(group,s)
    local parts={}
    local gold=Color3.fromRGB(255,183,21)
    local hub=piece(group,"Gold",gold,vec(.24,1,1)*s)
    hub.Shape=Enum.PartType.Cylinder
    table.insert(parts,{hub,CFrame.Angles(0,math.pi/2,0)})
    for j=0,4 do
        local rot=CFrame.Angles(0,0,j*math.pi*.4)
        for side=-1,1,2 do
            local w=get("Foil",nil,group,"WedgePart")
            w.Color=side==1 and gold or Color3.fromRGB(255,211,44)
            w.Size=vec(.21,.67,.32)*s
            table.insert(parts,{w,rot*CFrame.new(.16*s*side,.68*s,0)*CFrame.Angles(0,-side*math.pi/2,0)})
        end
    end
    return parts
end

-- Short alternating cylinders form a round thread. Its free end trails the
-- moving knot, unwinds and droops as the velocity reverses.
local function twine(group,count)
    local links={}
    for i=1,count do
        local p=piece(group,"Twine",i%2==0 and white or red,vec(.3,.3,.3))
        p.Shape=Enum.PartType.Cylinder
        links[i]=p
    end
    return links
end
local function drawThread(q,age,grow,fade)
    local spin=math.min(age,1.94)*2+q.phase
    local axis=q.strand
    local cross=q.cross
    local prev=q.pos
    local count=#q.links
    local bend=math.min(age*2.8,1)
    for i,p in q.links do
        local u=i/count
        local theta=math.pi*2.4*u+spin
        local sag=u*u*bend*2
        local point=q.pos+grow*(axis*(u*9.6+1.64*math.sin(theta)*math.sin(math.pi*u))
            +cross*(math.sin(theta)*1.42*u)
            +Vector3.yAxis*(2.1*(math.cos(theta)-math.cos(spin))*(1-.6*u)-sag))
        if q.ground then point=vec(point.X,math.max(q.ground+.13,point.Y),point.Z) end
        local d=point-prev
        if d.Magnitude>.02 then
            p.Size=vec(d.Magnitude+.075,.265,.265)
            p.CFrame=CFrame.lookAlong((prev+point)*.5,d)*CFrame.Angles(0,math.pi/2,0)
            p.Transparency=fade
        else p.Transparency=1 end
        prev=point
    end
end

-- Integrate gravity with linear air resistance. Sweep to the next position
-- against the existing arena, never against pilots or other cosmetic debris.
local function fly(q,dt)
    if dt<=0 or q.rest then return end
    local horizontal=math.exp(-q.drag*dt)
    local vertical=math.exp(-q.air*dt)
    local diff=q.velocity-q.terminal
    local xz=(1-horizontal)/q.drag
    local delta=q.terminal*dt+diff*vec(xz,(1-vertical)/q.air,xz)
    q.velocity=q.terminal+diff*vec(horizontal,vertical,horizontal)
    q.turn+=dt*q.spin
    local hit=delta.Magnitude>.001 and workspace:Spherecast(q.pos,q.radius,delta,solid)
    if not hit then
        q.pos+=delta
        return
    end
    local n=hit.Normal
    q.pos=hit.Position+n*(q.radius+.025)
    local inward=math.min(0,q.velocity:Dot(n))
    local tangent=q.velocity-inward*n
    q.velocity=tangent*.56-inward*n*q.rebound
    q.spin*=.55
    if n.Y>.62 then
        q.ground=hit.Position.Y
        if -inward*q.rebound<3.6 or q.bounced then
            q.rest=true
            q.velocity=Vector3.zero
        end
        q.bounced=true
    end
end

local function finish(model,v)
    for _,entry in v.plane do entry[1]:Destroy() end
    for _,q in v.loose do
        if q.blocks then
            for _,b in q.blocks do put(b[1]) end
        elseif q.links then
            for _,p in q.links do put(p) end
        else put(q.part) end
    end
    v.group:Destroy()
    active[model]=nil
    if model.Parent then model:SetAttribute("FoldVisualDone",true) end
end
local function advance(model,v,now)
    local t=now-v.start
    if not model.Parent or t>=seconds then finish(model,v) return end
    local dt=t-v.last
    v.last=t
    fly(v.ball,dt)
    local k=clamp(t/popAt)^1.65
    local fade=clamp((t-.27)/.29)
    for _,entry in v.plane do
        local p,from,sz,twist,alpha=table.unpack(entry)
        if fade>=1 then p:Destroy() else
            p.CFrame=CFrame.new(v.ball.pos)*v.rot*CFrame.new(from.Position*(1-k*.69))
                *twist:Lerp(CFrame.identity,1-k)*from.Rotation
            p.Size=sz*(1-.53*k)
            p.Transparency=alpha+(1-alpha)*fade
        end
    end
    if fade>=1 then table.clear(v.plane) end
    if t>=popAt and not v.pop then
        v.pop=true
        local a=require(script.Parent.Audio)
        for _,cue in {{"gumPop",.22},{"magicFlutter",.25}} do
            local snd=a.play(cue[1],v.ball.pos,155)
            if snd then snd.Volume*=cue[2] end
        end
    end
    local total,count=Vector3.zero,0
    for _,q in v.loose do
        local age=t-q.delay
        if age<=0 then continue end
        if not q.pos then q.pos=v.ball.pos end
        fly(q,math.min(dt,age))
        local grow=ease(age/.105)
        local dissolve=clamp((t-q.fade)/(seconds-q.fade))
        local alpha=math.max(1-grow,dissolve*dissolve)
        local rotation=CFrame.fromAxisAngle(q.axis,q.turn)*q.rot
        if q.rest and q.flat then
            q.settle=clamp((q.settle or 0)+dt*8)
            rotation=rotation:Lerp(q.flat,q.settle)
        end
        local pos=q.pos
        if q.settle then pos-=Vector3.yAxis*q.radius*.51*q.settle end
        local cf=CFrame.new(pos)*rotation
        if q.links then
            drawThread(q,age,grow,alpha)
        elseif q.blocks then
            for _,b in q.blocks do
                b[1].CFrame=cf*b[2]
                b[1].Transparency=alpha
            end
        else
            q.part.CFrame=cf*q.face
            q.part.Transparency=alpha
        end
        total+=q.pos
        count+=1
    end
    local focus=if count==0 then v.ball.pos else total/count
    v.focus=v.focus:Lerp(focus,1-math.exp(-dt*14))
    remains[model]=v.focus
    v.lamp.CFrame=CFrame.new(v.focus+vec(0,5,0))
    v.light.Brightness=(1.45+1.65*math.exp(-math.abs(t-.27)*8))*(1-clamp((t-1.98)/.55))
end
function Burst.start(model,cf,parts,parent,tuft)
    local mine=model.Name==localId
    local camera=workspace.CurrentCamera
    local distance=camera and (camera.CFrame.Position-cf.Position).Magnitude or 0
    local cheap=Root:GetAttribute("Quality")=="Low" or not mine and (distance>90 or next(active)~=nil)
    local scale=math.clamp((model:GetAttribute("ContactSize") or vec(16,6,16)).X/16,.86,1.16)
    local group=Instance.new("Folder")
    group.Name="StuffingBurst"
    group.Parent=parent
    local forward=cf.LookVector*vec(1,0,1)
    if forward.Magnitude<.05 then forward=Vector3.zAxis end
    local frame=CFrame.lookAlong(cf.Position,forward.Unit)
    local rng=Random.new(math.floor(cf.X*9+cf.Z*5+cf.Y*3)+(model:GetAttribute("Life") or 0)*97)
    local function rand(a,b) return rng:NextNumber(a,b) end
    local v={group=group,rot=frame.Rotation,plane={},loose={},focus=cf.Position,last=0,
        ball={pos=cf.Position,velocity=frame.LookVector*6,drag=1,air=1,terminal=vec(0,-69,0),
            radius=.64,spin=0,turn=0,rebound=0}}
    active[model]=v
    for _,part in parts do
        part.CastShadow=false
        table.insert(v.plane,{part,frame:ToObjectSpace(part.CFrame),part.Size,
            CFrame.Angles(rand(-.85,.85),rand(-.65,.65),rand(-1.6,1.6)),part.Transparency})
    end
    -- Vary the speeds and inclinations independently. Every launch shares
    -- the same origin and all world-space acceleration points down.
    -- Give a low fold a softer arc, and allow a full drop from desk height.
    -- Horizontal drag keeps the effect compact as its center of mass falls.
    local floor=workspace:Raycast(cf.Position,vec(0,-300,0),solid)
    local gravity=math.clamp(49+.86*(floor and floor.Distance or 180),78,196)
    local function item(angle,speed,lift,drag,air,radius,bounce)
        local radial=frame:VectorToWorldSpace(vec(math.cos(angle),0,math.sin(angle)))
        local vel=radial*speed*scale+Vector3.yAxis*lift*math.sqrt(gravity/155)+frame.LookVector*3
        local q={velocity=vel,delay=popAt+rand(0,.052),drag=drag,air=air,terminal=vec(0,-gravity/air,0),
            radius=radius,rebound=bounce,turn=0,spin=rand(3.6,7.7),axis=rng:NextUnitVector(),
            phase=rand(0,6.28),rot=CFrame.Angles(rand(-.63,.63),rand(-.85,.85),angle),
            face=CFrame.identity,fade=rand(2.12,2.33)}
        table.insert(v.loose,q)
        return q
    end
    v.lamp=piece(group,"Glow",white,vec(.1,.1,.1))
    v.lamp.Transparency=1
    local light=Instance.new("PointLight")
    light.Range=29
    light.Color=Color3.fromRGB(255,249,240)
    light.Parent=v.lamp
    v.light=light

    for i=1,cheap and 14 or 41 do
        local size=rand(.50,2.30)*scale
        local q=item(i*2.4,rand(9,48),rand(15,47),rand(2.12,3.21),rand(.85,1.12),size*.38,.06)
        local p=get(tuft and "Fluff" or "Tuft",tuft,group)
        if tuft then p.TextureID="" else p.Shape=Enum.PartType.Ball end
        p.Material=Enum.Material.SmoothPlastic
        p.Color=white
        p.Size=vec(size,.86*size,size)
        q.part=p
    end
    local shift=rand(0,.7)
    for i=1,cheap and 4 or 7 do
        local a=math.pi*2*i/(cheap and 4 or 7)+shift
        local d=rand(2.52,3.38)*scale
        local q=item(a,rand(30,43),rand(37,60),1.9,.55,d*.24,.245)
        local p=get(buttons and "Enamel" or "Disc",buttons,group)
        q.part=p
        q.flat=CFrame.Angles(0,a,0)*CFrame.Angles(math.pi/2,0,0)
        if buttons then
            p.Color=Color3.new(1,1,1)
            p.TextureID=finishes[(i-1)%#finishes+1]
            p.Material=Enum.Material.SmoothPlastic
            q.face=axis
            local sz=buttons.MeshSize
            p.Size=sz*(d/math.max(sz.X,sz.Y,sz.Z))
        else
            p.Shape=Enum.PartType.Cylinder
            p.Color=fabric[(i-1)%4+1]
            q.face=CFrame.Angles(0,math.pi/2,0)
            p.Size=vec(.32,d,d)
        end
    end
    for i=1,cheap and 2 or 4 do
        local a=i*math.pi/2+shift+.42
        local q=item(a,rand(38,52),rand(33,56),2.35,.78,.66,.115)
        q.blocks=patch(group,i,rand(2.9,3.64)*scale,cheap)
        q.flat=CFrame.Angles(0,a,0)*CFrame.Angles(math.pi/2,0,0)
        q.spin=rand(3.1,5.2)
    end
    for i=1,cheap and 2 or 4 do
        local a=i*math.pi/2+shift-.31
        local q=item(a,rand(35,47),rand(32,51),2.14,.70,.24,.07)
        q.links=twine(group,cheap and 10 or 18)
        q.strand=frame:VectorToWorldSpace(vec(-math.cos(a),0,-math.sin(a)))
        q.cross=q.strand:Cross(Vector3.yAxis)
    end
    if not cheap then
        for i=1,5 do
            local q=item(i*2.4+.86,rand(19,43),rand(26,56),2,.64,.40,.17)
            q.blocks=star(group,rand(.44,.86))
            q.flat=CFrame.Angles(0,q.phase,0)*CFrame.Angles(math.pi/2,0,0)
        end
    end
    for _,p in group:GetChildren() do p.Transparency=1 end
    v.start=os.clock()
    model:SetAttribute("FoldVisualStart",v.start)
    advance(model,v,v.start)
end
function Burst.step(now)
    for model,v in active do advance(model,v,now) end
end
function Burst.prepare() prepare() end
return Burst
