-- Cut to Pieces. Two banks of counter-rotating blades snap onto the
-- defeated plane, compress its visible parts and spit out the torn print.
local F={needsPlane=true}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local amber,black,steel=Color3.fromRGB(255,184,10),Color3.fromRGB(34,29,36),Color3.fromRGB(175,163,144)
local feed=require(Root.Trial.Shredder)
local ready={}
local retired=false
local function ease(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
function F.prepare()
    task.spawn(function()
        for _,name in {"Front","Rear"} do
            if retired then return end
            local ok,p=pcall(function()
                return game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri(feed.library[name]),{CollisionFidelity=Enum.CollisionFidelity.Box})
            end)
            if ok then
                if retired then p:Destroy() return end
                p.TextureID=feed.stock
                p.Color=Color3.new(1,1,1)
                ready[name]=p
            end
        end
    end)
end
function F.release()
    retired=true
    for _,p in ready do p:Destroy() end
    table.clear(ready)
end
function F.keep(p)
    return p.Transparency<.98 and not p:GetAttribute("Mount") and not p.Name:find("Paw")
end
local function prop(v,name,template)
    local p=props.take(name,template,v.group)
    p.Transparency=1
    table.insert(v.bits,p)
    return p
end
local function block(v,cf,size,c,glow)
    local p=prop(v,"ShearPlate")
    p.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
    p.Color=c
    table.insert(v.shell,{p,cf,size})
end
local function jaws(v)
    local width=v.width
    local k=width/5.46
    for _,side in {-1,1} do
        local key=if side>0 then "Front" else "Rear"
        local template=not v.cheap and ready[key]
        local p=prop(v,if template then "Shear"..key else "ShearDrum",template)
        if not template then p.Shape=Enum.PartType.Cylinder p.Material=Enum.Material.Metal p.Color=steel end
        table.insert(v.drums,{p,side,if template then template.Size*k else V(width,k*.80,k*.80)})
        block(v,C(0,-.31*k,side*k*.996),V(width,.73*k,.24*k),black)
        block(v,C(0,.095*k,side*k*.996),V(width,.085*k,.28*k),amber)
        block(v,C(side*.526*width,0,0),V(.067*width,1.05*k,2.27*k),amber)
        block(v,C(side*.528*width,.53*k,0),V(.048*width,.055*k,1.72*k),black)
        if not v.cheap then
            for i=-3,3 do
                block(v,C(width*i*.136,-.312*k,side*k*1.12)*R(0,0,-.48),V(.071*width,.758*k,.04*k),amber)
            end
        end
    end
end
local function torn(v,model)
    local colors=palette(model)
    local style=feed.printFor(model:GetAttribute("Skin"),model:GetAttribute("Team"))
    local paper=not style.team and style.texture
    local count=if v.cheap then 13 else 42
    for i=1,count do
        local slip=prop(v,"TornStock")
        local angle=i*2.39996
        local f=(i*.618034)%1
        local col=colors[1+i%#colors]
        if i%6==0 then col=amber elseif i%9==0 then col=black end
        slip.Material=Enum.Material.SmoothPlastic
        slip.Color=col
        if paper and i%3~=0 and not v.cheap then
            slip.Color=Color3.new(1,1,1)
            for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
                local d=Instance.new("Decal")
                d.Texture=paper d.Face=face d.Transparency=1
                d.Parent=slip
            end
        end
        table.insert(v.strips,{part=slip,ink=paper and slip:GetChildren(),x=(f-.5)*v.width*.84,delay=.435+math.abs(f-.5)*.55+.24*((i*.38191+i*i*.1721)%1),
            vel=V(math.sin(angle)*7,-6-7*f,math.cos(angle)*9),phase=angle,
            size=V(.23+f*.31,1.68+2.2*math.sin(angle)^2,.059)})
    end
end
function F.finish(model,v)
    if v.closed then return end
    v.closed=true
    if v.grade then v.grade:Destroy() end
    for _,p in v.bits do p:ClearAllChildren() props.put(p) end
    v.group:Destroy()
end
function F.advance(model,v,now)
    local t=now-v.start
    if t>=2.32 or not model.Parent then F.finish(model,v) return true end
    local bite=ease((t-.22)/.21)
    local pull=ease((t-.42)/.71)
    local hit=if t>=.4 then math.exp(-14*(t-.4)) else 0
    local snap=if t>=1.11 then math.exp(-16*(t-1.11)) else 0
    local loaded=ease(t/.205)*(1-ease((t-1.24)/.23))
    local open=1-bite
    local base=v.basis*C(0,-3.6-3*(1-loaded)+.28*hit,0)*R(.37,0,0)
    local k=v.width/5.46
    for _,b in v.shell do
        local p=b[1]
        p.Transparency=1-loaded
        p.Size=b[3]*V(1,math.max(.01,loaded),1)
        p.CFrame=base*b[2]
    end
    for _,b in v.drums do
        local p,side=b[1],b[2]
        p.Transparency=1-loaded
        p.Size=b[3]*math.max(.01,loaded)
        p.CFrame=base*C(0,.18*k,side*k*(.42+.36*open))*R(-side*t*11,0,0)
    end
    -- Rotate around the nose, then feed the length through the nip.
    local aim=v.cf:Lerp(v.basis,bite)*R(-1.18*bite,0,0)
    local dist=v.half*(1-pull)*.84
    local center=aim.Position:Lerp((base*C(0,.18*k+dist,0)).Position,bite)
    local grip=C(center)*aim.Rotation*R(0,0,.042*math.sin(t*77)*(hit+snap))
    local squeeze=V(1-.69*pull,1-.79*bite,(1-.18*bite)*(1-.986*pull))
    for _,b in v.plane do
        local p=b[1]
        p.CFrame=grip*C(b[2].Position*squeeze)*b[2].Rotation
        p.Size=b[3]*squeeze
        p.Transparency=b[4]+(1-b[4])*ease((t-.98)/.13)
    end
    for _,s in v.strips do
        local a=t-s.delay
        local p=s.part
        if a>=0 then
            local f=ease(a/.13)
            local fade=ease((a-.82)/.44)
            local pos=V(s.x,-.3,0)+s.vel*a+V(.65*math.sin(a*7+s.phase)*a,-6.4*a*a,0)
            p.Size=s.size*V(1,.02+.98*f,1)
            p.CFrame=v.basis*C(0,-3.6,0)*C(pos)*R(a*4+s.phase,.16+a*7,a*2.1)
            p.Transparency=fade
            if s.ink then for _,d in s.ink do d.Transparency=fade end end
        end
    end
    v.kick=if Root:GetAttribute("ReducedShake") then 0 else .78*hit+.46*snap
    if v.grade then v.grade.Brightness=.18*v.kick v.grade.Contrast=.22*v.kick end
    v.focus=v.at-V(0,bite*(-.5+pull*4.1)+math.max(0,t-1.2)*3,0)
    remains[model]=v.focus
end
function F.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="CutToPieces"
    local flat=cf.LookVector*V(1,0,1)
    local v={at=cf.Position,group=group,cheap=cheap,cf=cf,width=13,half=7,
        start=os.clock(),shell={},drums={},plane={},bits={},strips={},
        basis=CFrame.lookAt(cf.Position,cf.Position+(if flat.Magnitude>.01 then flat.Unit else -V(0,0,1)))}
    for _,p in parts do
        p.Parent=group
        local rel=cf:ToObjectSpace(p.CFrame)
        v.width=math.min(21,math.max(v.width,2*math.abs(rel.X)+p.Size.X))
        v.half=math.min(11,math.max(v.half,math.abs(rel.Z)+p.Size.Z*.5))
        table.insert(v.plane,{p,rel,p.Size,p.Transparency})
    end
    if model.Name==myId and not props.preview then
        v.grade=Instance.new("ColorCorrectionEffect",workspace.CurrentCamera)
        v.grade.Name="ShredderImpact"
    end
    jaws(v)
    torn(v,model)
    model:SetAttribute("FoldVisualStart",v.start)
    F.advance(model,v,v.start)
    return v
end
return F
