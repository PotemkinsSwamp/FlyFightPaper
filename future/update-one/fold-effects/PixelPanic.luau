-- Pixel Panic. Quantize the visible airframe into a sparse, layered grid
-- before scattering the cells. Only visual, anchored parts are used.
local Pixel={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local palette={rgb(255,6,166),rgb(0,215,255),rgb(255,197,0),rgb(124,62,255),rgb(136,247,55),rgb(255,83,43)}
local white=rgb(247,251,255)
local random=Random.new()
local impact=.57
local duration=2.27
local function range(a,b) return random:NextNumber(a,b) end
local function ramp(x) return math.clamp(x,0,1) end
local function ease(x) x=ramp(x) return x*x*(3-2*x) end
function Pixel.prepare() end
function Pixel.release() end
function Pixel.keep(p)
    return p.Transparency<.97 and not (p.Name:match("^Mount") or p.Name:match("^SkinMount")
        or p.Name:match("^Skin%-gun") or p.Name:match("^Skin%-Paw") or p.Name:match("^SkinBooster"))
end

local function bounds(cf,p)
    local h=cf:ToObjectSpace(p.CFrame)
    local function span(a)
        return .5*(math.abs(a.X)*p.Size.X+math.abs(a.Y)*p.Size.Y+math.abs(a.Z)*p.Size.Z)
    end
    local rot=h:Inverse()
    local half=V(span(rot.XVector),span(rot.YVector),span(rot.ZVector))
    local name=p.Name:lower()
    return {at=h.Position,half=half,wing=name:find("wing"),nose=name:find("nose"),frame=h}
end

-- Sample sheets in plane coordinates, retaining the rise of folded wings
-- and the spine of tall hulls. Thin paper still gets at least one layer.
local function silhouette(boxes,pitch)
    local grid,rows={},{}
    local function cell(x,y,z)
        local spot=V(x,y,z)
        if grid[spot] then return end
        grid[spot]=true
        table.insert(rows,spot*pitch)
    end
    for _,b in boxes do
        local a,s=b.at/pitch,b.half/pitch
        local function limits(center,extent)
            local l,r=math.ceil(center-extent),math.floor(center+extent)
            if l>r then l,r=math.round(center),math.round(center) end
            return l,r
        end
        local xl,xr=limits(a.X,s.X)
        local zl,zr=limits(a.Z,s.Z)
        for z=zl,zr do
            local depth=ramp((z-a.Z+s.Z)/math.max(.01,2*s.Z))
            for x=xl,xr do
                local side=math.abs(x-a.X)/math.max(.01,s.X)
                local tip=if a.X<0 then (a.X-x) else (x-a.X)
                if b.wing and s.X>1 and math.abs(a.X)>.55 then
                    local across=ramp(.5+.5*tip/s.X)
                    if depth<across*.77-.08 then continue end
                    cell(x,math.round(a.Y+(across-.5)*1.8*s.Y),z)
                else
                    if (b.nose or (s.X>2 and s.Z>2)) and side>.23+depth*1.21 then continue end
                    local low,high=limits(a.Y,math.min(s.Y,1.1))
                    cell(x,high,z)
                    if high>low and side<.82 then cell(x,low,z) end
                end
            end
        end
    end
    return rows
end

local function block(v)
    local p=props.take("PixelCell",nil,v.group)
    p.Shape=Enum.PartType.Block
    p.Material=Enum.Material.SmoothPlastic
    p.Transparency=1
    table.insert(v.parts,p)
    return p
end

local function assemble(v,boxes)
    local span=V(5,1,5)
    for _,b in boxes do
        local pos=b.at
        span=span:Max(V(math.abs(pos.X),math.abs(pos.Y),math.abs(pos.Z))+b.half)
    end
    local budget=v.cheap and 44 or 112
    local pitch=math.max(span.X,span.Z)/(v.cheap and 5.3 or 8.8)
    local cells=silhouette(boxes,pitch)
    for _=1,4 do
        if #cells<=budget then break end
        pitch*=math.sqrt(#cells/budget)*1.018
        cells=silhouette(boxes,pitch)
    end
    if #cells==0 then cells={Vector3.zero} end
    local stride=math.max(1,#cells/budget)
    local n=math.min(#cells,budget)
    v.group:SetAttribute("Pixels",n)
    v.group:SetAttribute("Pitch",pitch)
    for i=1,n do
        local q=cells[math.floor((i-.5)*stride)+1]
        local edge=math.max(math.abs(q.X)/span.X,.65*math.abs(q.Z)/span.Z)
        local color=palette[random:NextInteger(1,#palette)]
        local a=2.39996*i+range(-.21,.21)
        local ray=V(math.cos(a),math.sin(a),range(-.94,.96))
        local dir=(v.basis:VectorToWorldSpace(ray)+v.rot:VectorToWorldSpace(q)*.105).Unit
        local speed=range(10,25)
        if i<=6 and not v.cheap then
            dir=v.basis:VectorToWorldSpace(V(if i%2==0 then .56 else -.56,range(-.52,.48),1)).Unit
            speed=range(27,33)
        end
        local p=block(v)
        local split=i%4==0
        local children={}
        if split then
            for j=1,2 do
                local child=block(v)
                child.Color=if j==1 then color else palette[i%#palette+1]
                child.Material=if j==2 then Enum.Material.Neon else Enum.Material.SmoothPlastic
                table.insert(children,{p=child,off=random:NextUnitVector()*range(2,5)})
            end
        end
        local row=math.round(q.Z/pitch)
        table.insert(v.cells,{p=p,offset=q,from=v.rot:VectorToWorldSpace(q),color=color,children=children,
            scan=if v.instant then 0 else .064+.307*(1-ramp(edge))+range(-.026,.027),
            dir=dir*speed,spin=random:NextUnitVector()*range(2.1,7.9),row=row,lit=i%6==0,
            breakAt=range(.22,.53),size=pitch*.96,scale=range(.52,1.27),life=range(1.04,1.65),delay=range(0,.049)})
    end
end

local function digitize(v,t)
    local fade=ease((t-.10)/.29)
    local twitch=if t<.14 or t>.43 then 0 else math.sin(math.floor(t*28)*4.9)
    for _,b in v.hull do
        local p=b.part
        p.CFrame=v.cf*C(twitch*.28,0,0)*b.frame
        p.Transparency=b.alpha+(1-b.alpha)*fade
        p.Color=b.color:Lerp(palette[2],fade)
    end
    if fade>=1 and #v.hull>0 then
        for _,b in v.hull do b.part:Destroy() end
        table.clear(v.hull)
    end
    for _,q in v.cells do
        local age=t-q.scan
        if age<0 then continue end
        local p=q.p
        local scan=ramp(age/.073)
        local jitter=if q.row%3==0 then -.69 else .39
        p.CFrame=v.cf*C(q.offset+V(twitch*jitter,0,0))
        p.Size=Vector3.one*q.size*(.74+.26*scan)
        p.Color=white:Lerp(q.color,scan)
        p.Transparency=0
        p.Material=if scan<.65 then Enum.Material.Neon else Enum.Material.SmoothPlastic
    end
end

local function shatter(v,t)
    local camera=not props.preview and workspace.CurrentCamera
    local eye=camera and camera.CFrame.Position
    for _,q in v.cells do
        local a=math.max(0,t-q.delay)
        local p=q.p
        local fade=ease((a-q.life+.34)/.34)
        if fade>=1 then
            if not q.done then
                q.done=true
                p.Transparency=1
                for _,d in q.children do d.p.Transparency=1 end
            end
            continue
        end
        local blast=1-math.exp(-4.3*a)
        local turn=q.spin*(a+.14*blast)
        local loc=v.at+q.from+q.dir*blast+V(0,6.4*a-11*a*a,0)
        local cf=C(loc)*v.rot*R(turn.X,turn.Y,turn.Z)
        local cut=if #q.children>0 then ease((a-q.breakAt)/.108) else 0
        local size=q.size*(1+(q.scale-1)*blast)*(1-.51*cut)*(1-.92*fade)
        p.CFrame=cf
        p.Size=Vector3.one*size
        p.Material=if q.lit or a<.046 then Enum.Material.Neon else Enum.Material.SmoothPlastic
        -- Close passes should skim the lens without filling it completely.
        local near=eye and 1-ease(((loc-eye).Magnitude/size-1.2)/2.8) or 0
        p.Transparency=math.max(fade,near)
        p.Color=white:Lerp(q.color,ramp(a/.075))
        if cut>0 then
            for _,d in q.children do
                d.p.CFrame=C(loc+d.off*(cut*.22+math.max(0,a-q.breakAt)))*R(-turn.Z,turn.X,turn.Y)
                d.p.Transparency=math.max(fade,eye and 1-ease(((d.p.Position-eye).Magnitude/size-1.2)/2.8) or 0)
                d.p.Size=Vector3.one*math.max(.035,size*.77*cut)
            end
        end
    end
end

local function sparks(v)
    if props.preview then return end
    for i=1,3 do
        local e=Instance.new("ParticleEmitter")
        e.Enabled=false
        e.Texture="rbxasset://textures/particles/SquareParticle.png"
        e.Color=ColorSequence.new(palette[i])
        e.LightInfluence,e.LightEmission=0,.44
        e.Lifetime=NumberRange.new(.45,1.31)
        e.Speed=NumberRange.new(21,98)
        e.Drag=4
        e.SpreadAngle=Vector2.new(180,180)
        e.Size=NumberSequence.new(.39,.04)
        e.Acceleration=V(0,-19,0)
        e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.71,.1),NumberSequenceKeypoint.new(1,1)})
        e.Parent=v.lamp
        e:Emit(v.cheap and 16 or 54)
    end
end

local cues={{.035,"pixel",.9,1.04},{.168,"pixel",.72,1.36},{.29,"pixel",.77,1.67},
    {impact,"comboSlam",.87,.89},{impact,"kill",1.57,.72},{impact+.08,"pixel",1.24,.68},
    {impact+.26,"pixel",.65,.88},{impact+.37,"pixel",.52,1.23}}
function Pixel.finish(model,v)
    if v.grade then v.grade:Destroy() end
    for _,p in v.parts do props.put(p) end
    v.group:Destroy()
end
function Pixel.advance(model,v,now)
    local t=now-v.start
    if t>=duration or not model.Parent then Pixel.finish(model,v) return true end
    local age=t-impact
    local reduced=Root:GetAttribute("ReducedShake")==true
    local beat=ramp((t-.12)/.38)*(1-ease(age/.27))
    local power=if age>=0 then math.exp(-age*10.4) else 0
    v.kick=if reduced then 0 else power*math.cos(44*age)*1.32
    if v.grade then
        v.grade.TintColor=Color3.new(1-.19*beat,1-.038*beat,1)
        v.grade.Contrast=.18*beat
        v.grade.Saturation=.38*beat
        v.grade.Brightness=(.28*power-.063*beat)*(reduced and .22 or 1)
        v.grade.Enabled=age<.7
    end
    v.light.Color=palette[2]:Lerp(palette[1],ramp(age*5))
    v.light.Brightness=beat*2+power*7
    if age<0 then digitize(v,t) else
        if not v.fired then
            v.fired=true
            digitize(v,impact)
            sparks(v)
        end
        shatter(v,age)
    end
    local a=math.clamp(age,0,1.33)
    v.focus=v.at+V(0,5*a-8*a*a,0)
    remains[model]=v.focus
    while cues[v.cue] and t>=cues[v.cue][1] do
        local cue=cues[v.cue]
        if not props.preview and (not v.cheap or v.mine) and t-cue[1]<.13 then
            local snd=require(script.Parent.Audio).play(cue[2],v.at,155,nil,cue[4])
            if snd then snd.Volume*=cue[3] end
        end
        v.cue+=1
    end
end

function Pixel.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="PixelPanic"
    local flat=cf.LookVector*V(1,0,1)
    local basis=CFrame.lookAt(Vector3.zero,flat.Magnitude>.01 and flat.Unit or -Vector3.zAxis)
    local v={group=group,cf=cf,at=cf.Position,rot=cf.Rotation,basis=basis,parts={},cells={},hull={},
        instant=#parts==0,mine=model.Name==myId and not props.preview,cheap=cheap,cue=1}
    local boxes={}
    for _,p in parts do
        p.Parent=group
        local b=bounds(cf,p)
        table.insert(boxes,b)
        table.insert(v.hull,{part=p,frame=b.frame,color=p.Color,alpha=p.Transparency})
    end
    if v.instant and model:FindFirstChild("Appearance") then
        for _,p in model.Appearance:GetDescendants() do
            if p:IsA("BasePart") and not p:GetAttribute("SkinHidden") and Pixel.keep(p) then
                table.insert(boxes,bounds(cf,p))
            end
        end
    end
    if #boxes==0 then table.insert(boxes,{at=Vector3.zero,half=V(6,.5,7)}) end
    assemble(v,boxes)
    local lamp=Instance.new("Part")
    lamp.Name="PixelFlash"
    lamp.Anchored,lamp.CanTouch,lamp.CanCollide,lamp.CanQuery,lamp.CastShadow=true,false,false,false,false
    lamp.Size=Vector3.one*.1
    lamp.Position=v.at+V(0,2,0)
    lamp.Transparency=1
    lamp.Parent=group
    v.lamp=lamp
    v.light=Instance.new("PointLight",lamp)
    v.light.Range=22
    if v.mine then
        v.grade=Instance.new("ColorCorrectionEffect")
        v.grade.Name="PixelLight"
        v.grade.Parent=workspace.CurrentCamera
    end
    v.start=os.clock()
    model:SetAttribute("FoldVisualStart",v.start)
    Pixel.advance(model,v,v.start)
    return v
end
return Pixel
