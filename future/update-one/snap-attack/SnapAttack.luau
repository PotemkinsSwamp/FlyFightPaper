-- Snap Attack. One rolling lime current carries all the clockwork.
-- All drawing is local. The same renderer runs in the binder's WorldModel.
local Snap = {}
local service=game:GetService("AssetService")
local uri="rbxasset://textures/firstfold_vault_paper/SnapAttack/"
local tau=2*math.pi
local N=44
local reach=39
local lime=Color3.fromRGB(84,198,46)
local yellow=Color3.fromRGB(176,236,36)
local gold=Color3.fromRGB(255,155,15)
local hot=Color3.fromRGB(255,248,124)
local function fx(p,name,parent)
    p.Name=name
    p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false
    p.Transparency=1
    p.Parent=parent
    return p
end

-- One cached mesh per shape per client. Never load or create pieces on the frame loop.
local cached={}
local function template(name)
    while cached[name]==false do task.wait() end
    if not cached[name] then
        cached[name]=false
        local ok,p=pcall(function()
            local item=service:CreateMeshPartAsync(Content.fromUri(uri..name..".mesh"),
                {CollisionFidelity=Enum.CollisionFidelity.Box})
            item.Color=WHITE
            item.TextureID=uri.."Brass.png"
            item.Material=Enum.Material.SmoothPlastic
            item.Reflectance=.07
            return item
        end)
        if not ok then cached[name]=nil warn("Snap Attack "..name,tostring(p)) return end
        cached[name]=p
    end
    return cached[name]
end

local function fill(s,name,count)
    local base=template(name)
    if not base or s.ended or not s.anchor.Parent then return end
    local spring=name=="Spring"
    for i=1,count do
        local p=fx(base:Clone(),name,s.anchor)
        local scale=if spring then 1.75 else 1.39
        local phase=(i-1+(if spring then .81 else .21)+.10*math.sin(i*2.8))/count
        table.insert(s.clockwork,{p=p,spring=spring,phase=phase,
            turn=i*2.4+(spring and 2 or 0),size=base.MeshSize*(scale/math.max(base.MeshSize.X,base.MeshSize.Z))})
    end
end

-- The wide soft cross sections overlap around the centre. Gold ridges
-- wander around the lime field, getting brighter and fainter as they roll.
local layers={
    {0,1.18,0,.21,lime,yellow,.215},
    {1.56,1.16,0,.24,lime,yellow,.19},
    {.54,1.01,.32,.53,lime,yellow,.29},
    {3.59,1.02,.47,.55,lime,yellow,.245},
    {1.73,.48,.57,.25,gold,hot,.65},
    {4.81,.31,.67,.24,gold,hot,.60},
}
local spans={-1,-.65,-.26,0,.26,.65,1}
local function plume(s)
    local mesh=assert(service:CreateEditableMesh(),"editable mesh budget")
    s.cloudMesh=mesh
    local sheets={}
    for b,spec in layers do
        local sheet={}
        sheets[b]=sheet
        for i=0,N do
            local row={}
            sheet[i]=row
            for j,x in spans do
                local amount=1-math.abs(x)
                local id=mesh:AddVertex(Vector3.new(x*3,b/2-1.75,(i/N-.5)*reach))
                local tint=mesh:AddColor(spec[5]:Lerp(spec[6],amount^2),0)
                row[j]={v=id,c=tint,opacity=spec[7]*amount^(b>4 and 2.2 or 1.15)}
                if j>1 and i>0 then
                    local a,d=sheet[i-1][j-1],sheet[i-1][j]
                    local h,k=row[j-1],row[j]
                    local t=mesh:AddTriangle(a.v,d.v,k.v)
                    mesh:SetFaceColors(t,{a.c,d.c,k.c})
                    t=mesh:AddTriangle(a.v,k.v,h.v)
                    mesh:SetFaceColors(t,{a.c,k.c,h.c})
                end
            end
        end
    end
    s.cloudMesh=nil
    mesh=Compact(mesh)
    if s.ended or not s.anchor.Parent then mesh:Destroy() return end
    s.cloudMesh=mesh
    local part=service:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    if s.ended or not s.anchor.Parent then part:Destroy() return end
    part.DoubleSided,part.Material,part.Color=true,Enum.Material.Neon,WHITE
    s.sheets=sheets
    s.plume=fx(part,"LimeCurrent",s.anchor)
end

local glintColors=ColorSequence.new({ColorSequenceKeypoint.new(0,gold),
    ColorSequenceKeypoint.new(.58,hot),ColorSequenceKeypoint.new(1,gold)})
local glintAlpha=NumberSequence.new({NumberSequenceKeypoint.new(0,1),
    NumberSequenceKeypoint.new(.59,.07),NumberSequenceKeypoint.new(1,1)})
-- Stagger distant mesh updates so a full lobby never rebuilds on one beat.
local phase=0
function Snap.start(s,plane)
    phase=(phase+.618033989)%1
    s.meshPhase=phase
    s.clockwork,s.curve,s.dust,s.spark={}, {}, {}, {}
    s.plane=plane
    for i=0,N do s.curve[i]={} end
    for i=1,34 do
        local dot=Instance.new("Part")
        dot.Material=Enum.Material.Neon
        dot.Color=(i%3==0 and hot or gold)
        s.dust[i]=fx(dot,"Glimmer",s.anchor)
        if i<=12 and not s.previewSpeed then
            s.spark[i]={tail=makeBeam(s,"SunFlash",glintColors,glintAlpha)}
            if i%2==0 then
                s.spark[i].cross=makeBeam(s,"SunCross",glintColors,glintAlpha)
            end
        end
    end
    task.spawn(fill,s,"Cog",6)
    task.spawn(fill,s,"Spring",4)
    task.spawn(function()
        local ok,err=pcall(plume,s)
        if ok or s.ended or not s.anchor.Parent then return end
        if s.cloudMesh then s.cloudMesh:Destroy() s.cloudMesh=nil end
        warn("Snap Attack using connected strokes",err)
        s.backup={}
        local color=ColorSequence.new(lime,yellow)
        for i=1,N do s.backup[i]=makeBeam(s,"Lime",color,NumberSequence.new(.51)) end
    end)
end

-- Sample by distance, not by time since emission. A pilot braking, changing
-- speed or banking still sees one continuous trail with the same spacing.
local function path(s,frame,t,eye,scale)
    local h=s.history
    local j=#h
    local length=if s.previewSpeed then s.previewSpeed else 0
    if not s.previewSpeed then
        for i=j,2,-1 do
            length+=(h[i].frame.Position-h[i-1].frame.Position).Magnitude
            if length>=reach then break end
        end
    end
    length=math.min(reach,length)
    local walked=0
    for i=0,N do
        local u=i/N
        local d=u*length
        local f=frame
        if s.previewSpeed then
            f=frame*CFrame.new(0,0,d)
        else
            while j>1 do
                local a,b=h[j].frame,h[j-1].frame
                local step=(b.Position-a.Position).Magnitude
                if walked+step>=d or j==2 then
                    f=a:Lerp(b,math.clamp((d-walked)/math.max(step,.001),0,1))
                    break
                end
                walked+=step
                j-=1
            end
        end
        local row=s.curve[i]
        local v=d/reach
        local bend=1.66*t-d*.416
        local a=smooth(d/5.1)
        local dx=(1.23+1.15*v)*math.sin(bend)*a
        local dy=(.55*math.cos(bend)-.54)*a
        row.f=f*CFrame.new(dx*scale,dy*scale,0)
        row.r=(.31+1.52*smooth(d/5.3)+1.13*v)*scale
        row.roll=2.66*t-d*.56
        row.alpha=(1-smooth((u-.51)/.49))*(1-.37*u)*smooth(length/2)
        if eye then
            local near=(row.f.Position-eye).Magnitude
            row.alpha*=smooth((near-4.2)/6.8)
        end
    end
    return length
end

local function draw(s,t,frame)
    local mesh=s.cloudMesh
    local centre=s.curve[N/2].f
    if s.plume then s.plume.CFrame=centre end
    for i=0,N do
        local row=s.curve[i]
        if s.plume then
            local f=centre:ToObjectSpace(row.f)
            for j,spec in layers do
                local angle=row.roll+spec[1]+.22*math.sin(j+.21*i-t*1.1)
                local right=f.RightVector*math.cos(angle)+f.UpVector*math.sin(angle)
                local up=f.UpVector*math.cos(angle)-f.RightVector*math.sin(angle)
                local amp=.5+.5*math.sin(t*3.8-i*.49+j*2.4)
                local gain=row.alpha*(1+.8*(1-smooth(i/5)))*(if j>4 then .29+.71*amp else .78+.22*amp)
                local width=row.r*spec[2]
                local lift=row.r*spec[3]*(.76+.32*amp)
                for k,q in s.sheets[j][i] do
                    local x=spans[k]
                    mesh:SetPosition(q.v,f.Position+right*(x*width)+up*(lift-row.r*spec[4]*x*x))
                    mesh:SetColorAlpha(q.c,q.opacity*gain)
                end
            end
        elseif i>0 and s.backup then
            local prev=s.curve[i-1]
            stroke(s.backup[i],prev.f.Position,row.f.Position,prev.r*prev.alpha,row.r*row.alpha,1,.54)
        end
    end
    if s.plume then s.plume.Transparency=.16 end
end

local function sample(s,u)
    local n=math.clamp(u,0,1)*N
    local i=math.min(N-1,math.floor(n))
    local a,b=s.curve[i],s.curve[i+1]
    local k=n-i
    return a.f:Lerp(b.f,k),a.r+(b.r-a.r)*k,a.alpha+(b.alpha-a.alpha)*k
end
local function hardware(s,t,length,scale,eye)
    for _,q in s.clockwork do
        local speed=q.spring and 5.85 or 7.725
        local u=(q.phase+t*speed/30)%1
        local d=1+u*30
        local f,r,alpha=sample(s,d/length)
        local spin=q.turn+t*(q.spring and .86 or 1.65)
        local orbit=(q.spring and .94 or .63)*r
        local p=f*CFrame.new(orbit*math.sin(spin),orbit*.62*math.cos(spin)-.12,0)
        local fade=smooth((length-d)/2)*smooth(u/.09)*smooth((1-u)/.21)
        if eye then fade*=smooth(((p.Position-eye).Magnitude-6.6)/4.8) end
        local vis=alpha*fade
        if vis<.015 then
            q.p.Transparency=1
        else
            local rot=if q.spring then CFrame.Angles(0,0,.76*math.sin(spin))*CFrame.Angles(0,1.14+.36*math.cos(spin*.74),spin)
                else CFrame.Angles(.99+.36*math.cos(spin*.7),.62*math.sin(spin*.81),0)*CFrame.Angles(0,spin*1.5,0)
            q.p.Size=q.size*scale*(.46+.54*smooth(d/8))*math.sqrt(fade)
            q.p.CFrame=p*rot
            q.p.Transparency=1-math.min(1,vis*1.25)
        end
    end
end
local function sparkle(s,t,length)
    for i,q in s.dust do
        local u=(i*.618034+t*(.49+.017*(i%9)))%1
        local f,r,alpha=sample(s,u)
        local phase=t*4.25-u*length*.58+i*2.4
        local power=(.5+.5*math.sin(phase*1.64+i))^2
        local radius=r*(.75+.67*((i*7)%13)/13)
        local cf=f*CFrame.Angles(0,0,phase)*CFrame.new(radius,0,0)*CFrame.Angles(.32,0,0)
        local big=i<=12
        local w=(big and .108 or .052)*(.79+power)
        q.CFrame=cf
        q.Size=Vector3.new(w,w,(big and .29 or .08)*(.6+1.3*power))
        q.Transparency=1-alpha*(.47+.53*power)
        local ray=s.spark[i]
        if ray then
            local line=cf.ZVector*(.49+power*.63)+cf.UpVector*(.19+.33*power)
            local glint=alpha*(1.65+power*4.8)
            stroke(ray.tail,cf.Position-line,cf.Position+line,w*1.7,w*.96,glint,0)
            if ray.cross then
                local arm=cf.RightVector*(.14+.28*power)
                stroke(ray.cross,cf.Position-arm,cf.Position+arm,w*.61,w*.48,glint,0)
            end
        end
    end
end

function Snap.step(s,now,frame,eye)
    if s.ended then return end
    local range=if eye and not s.previewSpeed then (frame.Position-eye).Magnitude else 0
    if range>170 then
        local rate=if range>620 then 6 elseif range>320 then 10 else 20
        local tickIndex=math.floor(now*rate+s.meshPhase)
        if s.meshRate==rate and s.meshTick==tickIndex and s.plume and s.curve[0].f then
            -- Keep the nozzle and hardware glued to this frame even between
            -- distant shape updates. Preserve the relative positions of the particles.
            local delta=frame*s.anchor.CFrame:Inverse()
            s.anchor.CFrame=frame
            s.plume.CFrame=delta*s.plume.CFrame
            for _,row in s.curve do row.f=delta*row.f end
            for _,q in s.clockwork do q.p.CFrame=delta*q.p.CFrame end
            for _,dot in s.dust do dot.CFrame=delta*dot.CFrame end
            return
        end
        s.meshRate,s.meshTick=rate,tickIndex
    else
        s.meshRate=nil
    end
    if s.previewSpeed then eye=nil end
    local t=now-s.start
    s.anchor.CFrame=frame
    local scale=math.clamp(s.snapScale or 1,.6,1.4)
    if s.plane and not s.snapScale then
        local hull=s.plane:FindFirstChild("Appearance")
        local body=hull and hull:FindFirstChild("Skin-body")
        if body and s.plane:GetAttribute("Skin")=="toybox_wind_up_rex" then s.snapScale=body.Size.Z/16.83 end
    end
    local length=path(s,frame,t,eye,scale)
    if length<.01 then return end
    draw(s,t,frame)
    hardware(s,t,length,scale,eye)
    sparkle(s,t,length)
end
function Snap.stop(s)
    s.ended=true
    if s.cloudMesh then s.cloudMesh:Destroy() s.cloudMesh=nil end
end
return Snap
