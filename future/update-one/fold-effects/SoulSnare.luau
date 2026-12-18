-- Soul Snare. Only the display copy can fall into the rift.
local Snare={needsPlane=true}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local rgb=Color3.fromRGB
local night,deep,sea,mint,white=rgb(5,9,19),rgb(5,55,49),rgb(8,150,85),rgb(63,239,127),rgb(190,255,189)
local iron,steel=rgb(43,68,74),rgb(91,126,129)
local latch,yank,swallow,seal,finish=1.08,1.56,2.01,2.32,2.72
local function ramp(x) return math.clamp(x,0,1) end
local function ease(x) x=ramp(x) return x*x*(3-2*x) end
local function pulse(t) return t>=0 and math.exp(-t*11)*math.cos(t*38) or 0 end
-- As in Spirit Wake, animate a continuous field with interpolated color.
-- Share one compact flow surface across overlapping folds in this renderer.
local shapes,flow
local services=game:GetService("AssetService")
local function destroyFlow(f)
    if f.part then f.part:Destroy() end
    if f.mesh then f.mesh:Destroy() end
end
local function buildFlow(f)
    local compact=require(script.Parent:FindFirstChild("CompactMesh") or script.Parent.Parent:FindFirstChild("CompactMesh"))
    local mesh=assert(services:CreateEditableMesh(),"no flow memory")
    f.mesh=mesh
    local n,m=16,48
    local prev
    local function tri(a,b,c)
        local face=mesh:AddTriangle(a.id,b.id,c.id)
        mesh:SetFaceColors(face,{a.tint,b.tint,c.tint})
    end
    for i=0,n do
        local u=i/n
        local row={}
        for j=1,m do
            local a=j*2*pi/m
            local r=9.18*math.exp(-1.135*u)
            local curl=3*a+12*u+math.cos(a*6+5*u)*.42
            local stripe=(.5+.5*math.sin(curl))^2
            local lip=(1-u)^4
            local pos=V(math.cos(a)*r,2.39-5*u+.22*math.sin(curl)*(1-u),math.sin(a)*r)
            local color=night:Lerp(rgb(23,121,94),ramp((1-u^.98)*(.62+.51*stripe)))
                :Lerp(rgb(55,169,119),lip*(.35+.60*stripe))
            local q={id=mesh:AddVertex(pos),tint=mesh:AddColor(color,1),pos=pos,u=u,phase=curl}
            row[j]=q
            table.insert(f.points,q)
        end
        if prev then
            for j=1,m do
                local k=j%m+1
                tri(prev[j],prev[k],row[k])
                tri(prev[j],row[k],row[j])
            end
        end
        prev=row
    end
    local core={id=mesh:AddVertex(V(0,-2.98,0)),tint=mesh:AddColor(night,1)}
    for j=1,m do tri(prev[j],prev[j%m+1],core) end
    f.mesh=compact(mesh)
    if flow~=f then return end
    local p=services:CreateMeshPartAsync(Content.fromObject(f.mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    f.part=p
    p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    p.DoubleSided=true
    p.Material=Enum.Material.Neon
    p.Color=Color3.new(1,1,1)
    f.size=p.Size
end
function Snare.prepare()
    shapes=require(script.Parent.PlaneTrails).meshShapes
    local f={points={},tick=0,building=true}
    flow=f
    task.spawn(function()
        local ok,reason=pcall(buildFlow,f)
        f.building=false
        if not ok or flow~=f then
            destroyFlow(f)
            if flow==f then flow=nil warn("Soul Snare using layered mist",reason) end
        end
    end)
end
function Snare.release()
    local f=flow
    flow,shapes=nil,nil
    if f and not f.building then destroyFlow(f) end
end
local function ripple(f)
    local now=os.clock()
    if now-f.tick<1/25 then return end
    f.tick=now
    for _,q in f.points do
        local k=q.phase+now*4.8
        local w=math.sin(k)*(.37-.34*q.u)
        local r=1+.038*math.sin(k+.66)
        f.mesh:SetPosition(q.id,V(q.pos.X*r,q.pos.Y+w,q.pos.Z*r))
    end
end
function Snare.keep(p)
    return p.Transparency<.98 and not (p.Name:match("^Mount") or p.Name:match("^SkinMount")
        or p.Name:match("^Skin%-gun") or p.Name:match("^Skin%-Paw") or p.Name:match("^SkinBooster"))
end

local soulSize=V(153.665,167.246,103.263)
local originalSize={spirit_soul=soulSize,beam_ring=V(150,9.51056,150),spirit_wisp=V(33.9623,30.9872,100),
    forked_flame=V(1.23,.43002,.52540)}
local function part(v,key,color,mesh,shape)
    local template=mesh and shapes[mesh]
    local p=props.take(template and key or key.."Basic",template and template.part,v.group)
    table.insert(v.parts,p)
    if shape then p.Shape=shape end
    if template and mesh~="spirit_soul" and p.TextureID~="" then p.TextureID="" end
    if mesh and not template then
        -- A binder can open before the shared trail templates finish loading.
        local m=p:FindFirstChildOfClass("SpecialMesh")
        if not m then
            m=Instance.new("SpecialMesh")
            m.MeshType=Enum.MeshType.FileMesh
            m.MeshId="rbxassetid://"..require(Root.Generated.Trails).meshes[mesh]
            m.Parent=p
        end
        v.loading[p]={m,originalSize[mesh]}
    end
    p.Transparency=1
    p.Color=color
    p.Material=Enum.Material.Neon
    return p
end

local function place(v,p,cf,size,alpha)
    if alpha<=.001 then p.Transparency=1 return end
    p.CFrame=cf
    p.Size=size
    local pending=v.loading[p]
    if pending then pending[1].Scale=size/pending[2] end
    p.Transparency=1-math.min(1,alpha)
end

-- Pick a local patch of air. Raise the copy on a floor hit and move
-- away from a wall before the mouth reaches full diameter.
local function stage(cf)
    local dir=cf.LookVector*V(1,0,1)
    if dir.Magnitude<.01 then dir=-Vector3.zAxis end
    local basis=CFrame.lookAlong(Vector3.zero,dir.Unit)
    local center=cf.Position
    local s=1
    if not props.preview then
        local up=Vector3.yAxis
        local function clearance(o,d)
            local h=workspace:Raycast(o-d,d*25,solid)
            return h and math.max(0,h.Distance-1) or 24
        end
        for _,axis in {basis.LookVector,basis.RightVector} do
            local front,back=clearance(center,axis),clearance(center,-axis)
            s=math.clamp(math.min(s,(front+back)/21),.42,1)
            local room=math.min(10.5*s,(front+back)/2)
            center+=axis*math.max(room-back,math.min(0,front-room))
        end
        local above,below=clearance(center,up),clearance(center,-up)
        s=math.clamp(math.min(s,(above+below)/21),.42,1)
        center+=up*math.min(above-7*s,math.max(0,13.7*s-below))
    end
    return C(center)*basis,s
end

local function fit(v,parts,cf)
    local ship=Instance.new("Model",v.group)
    ship.Name="Captive"
    local lo,hi=Vector3.one*1e5,-Vector3.one*1e5
    for _,p in parts do
        local rel=cf:ToObjectSpace(p.CFrame)
        local h=p.Size*.5
        local d=rel.XVector:Abs()*h.X+rel.YVector:Abs()*h.Y+rel.ZVector:Abs()*h.Z
        lo=lo:Min(rel.Position-d)
        hi=hi:Max(rel.Position+d)
        p.Parent=ship
    end
    if #parts==0 then lo,hi=V(-7,-1,-7),V(7,1,7) end
    v.ship=ship
    v.mount=cf*C((lo+hi)*.5)
    ship.WorldPivot=v.mount
    local dim=hi-lo
    v.fit=math.min(1.24,14/math.max(1,dim.X,dim.Z),6/math.max(1,dim.Y))
    v.top=math.clamp(dim.Y*v.fit*.41,.78,2.48)
    v.half=math.clamp(dim.X*v.fit*.5,3,7)
end

local function rig(v)
    v.pit=part(v,"Void",night,nil,Enum.PartType.Cylinder)
    v.pit.Material=Enum.Material.Neon
    v.lamp=Instance.new("PointLight",v.pit)
    v.lamp.Color=mint
    v.lamp.Range=19*v.s
    if flow and not flow.building and flow.part then
        v.wall=props.take("Whirlpool",flow.part,v.group)
        v.wall.Transparency=1
        table.insert(v.parts,v.wall)
    else
        for i=1,(v.cheap and 15 or 20) do
            v.rims[i]=part(v,"Vortex",deep,"beam_ring")
        end
    end
    for i=1,(v.cheap and 4 or 8) do
        v.souls[i]=part(v,"EscapingSoul",rgb(100,222,149),"spirit_soul")
    end
    v.outer=v.cheap and 11 or 23
    for i=1,v.outer+(v.cheap and 12 or 24) do
        if i<=v.outer and i%4==1 then
            v.wisps[i]=part(v,"Tendril",white,"spirit_wisp")
        else
            v.wisps[i]=part(v,"SpectralFire",sea,"forked_flame")
        end
    end
    for i=1,(v.cheap and 5 or 13) do
        v.embers[i]=part(v,"SpiritSpark",i%3==0 and mint or white,nil,Enum.PartType.Ball)
    end
    for i=1,4 do
        local leg={x=i%2==0 and 1 or -1,z=i<=2 and -1 or 1,links={}}
        for j=1,(v.cheap and 11 or 20) do
            local p=part(v,"Shackle",iron,"beam_ring")
            p.Material=Enum.Material.Metal
            p.Reflectance=.05
            leg.links[j]=p
        end
        v.chains[i]=leg
    end
    v.ripple=part(v,"Echo",white,"beam_ring")
end

-- The center of the vortex curves away from the lip. Overlapping animated
-- trail rings form the inside and outside wall, including the view from below.
local function current(u,spin)
    local a=spin+u*3.58
    local radius=9.15*math.exp(-1.1*u)
    local axis=V(math.cos(a)*u*.86,-4.95*u,math.sin(a)*u*.86)
    return axis,radius
end

local function portal(v,t,hole)
    local open=ease(t/.43)*(1-ease((t-2.02)/.30))
    local hit=pulse(t-latch)+pulse(t-swallow)
    local s=math.max(.001,open*(1+.048*hit))*v.s
    local spin=t*2.5+ease((t-yank)/.8)*3
    local tip=if v.wall then V(0,-4.95,0) else current(1,spin)
    place(v,v.pit,hole*C(tip*s)*R(0,0,pi/2),V(1.03,6.67,6.67)*s,open*6)
    v.lamp.Brightness=math.max(0,open*(2.24+hit*3+math.sin(t*12)*.28))
    if v.wall then
        if open>0 then ripple(flow) end
        place(v,v.wall,hole*C(0,-2.39*s,0)*R(0,spin,0),flow.size*s,open*5)
    end
    for i,p in v.rims do
        local u=(i-1)/(#v.rims-1)
        local axis,r=current(u,spin)
        local a=spin+u*4
        local cf=hole*C(axis*s)*R(0,a,.046*(1-u))
        local d=r*2
        p.Color=deep:Lerp(night,ease(u)):Lerp(sea,(1-u)^3*.64)
        place(v,p,cf,V(d,1.17-.30*u,d*(.97+.048*u))*s,open*5)
    end
    -- Fire curls over the lip. The inner strands follow the shrinking
    -- circumference and descend, so the near wall hides their lower tips.
    local outer=v.outer
    local segments=(#v.wisps-outer)/3
    for i,p in v.wisps do
        if i<=outer then
            local a=i*2*pi/outer+spin
            local h=.5+.5*math.sin(i*4.73+t*7.1)
            local flare=(i%4==1)
            local radius=8.96+.39*math.sin(i*3.67+t*5)
            local y=.39*math.cos(a-spin)+.16+(flare and .84 or .23)*h
            local cf=hole*R(0,a,0)*C(radius*s,y*s,0)
            local bright=if v.cheap then i%2==0 else i%3==0
            p.Color=sea:Lerp(mint,.35+.57*h):Lerp(white,bright and .76 or 0)
            p.Material=if bright then Enum.Material.Neon else Enum.Material.SmoothPlastic
            if flare then
                place(v,p,cf*R(.36+.46*h,.21,.53),V(.94,.75,4.1+h*3.56)*s,open*(.52+.32*h))
            else
                local rot=R(.04+.32*h,.14,.22+.45*h)*R(0,-pi/2,0)
                place(v,p,cf*rot,V(5.33+h*3.27,1.36+h*.77,1.95)*s,open*(.76+.22*h))
            end
        else
            local j=i-outer-1
            local arm=math.floor(j/segments)
            local u=(j%segments+.42)/segments
            local a=arm*2*pi/3+spin+3.94*u
            local axis,r=current(u,spin)
            if v.wall then axis=V(0,-4.95*u,0) end
            local cf=hole*C(axis*s)*R(0,a,0)*C((r-.55)*s,.09*s,0)
            p.Color=sea:Lerp(mint,.15):Lerp(night,u^.68)
            place(v,p,cf*R(-.24,-.31,.64)*R(0,-pi/2,0),V(7.57-5*u,1.44,2.33-1.03*u)*s,open*(.61-u*.43))
        end
    end
    for i,p in v.embers do
        local f=(i*.382+t*(.70+.065*(i%4)))%1
        local a=i*2.4+spin+2*f
        local radius=8.6-7.3*f
        local cf=hole*R(0,a,0)*C(radius*s,(3.7-7.6*f)*s,0)
        place(v,p,cf*R(.52,.39,0),V(.12,.30+i%3*.095,.13)*s,open*math.sin(f*pi))
    end
    local wave=ramp((t-seal+.03)/.36)
    local d=(.5+wave*19)*v.s
    place(v,v.ripple,hole,V(d,.21*v.s,d),math.sin(wave*pi)^.7*(1-wave))
end

-- Spirit Wake faces along +X, with its crown along +Y. The camera
-- follows a different path in the binder so use that viewport's eye there.
local function escape(v,t,hole)
    local camera=props.camera or workspace.CurrentCamera
    local eye=camera.CFrame.Position
    for i,p in v.souls do
        local delay=.22+(i-1)*(v.cheap and .34 or .183)
        local age=(t-delay)/(1.02+.14*math.sin(i*4))
        if age<=0 or age>=1 then p.Transparency=1 continue end
        local peel=ease((age-.25)/.73)
        local a=i*2.4+age*(1.01+.36*math.sin(i))
        local radius=1.43+10.84*peel+.53*math.sin(age*9+i)
        local y=-4.14+age*14.65+1.14*math.sin(5*age+i)*peel
        local out=hole:VectorToWorldSpace(V(math.cos(a),0,math.sin(a)))
        local pos=hole.Position+(out*radius+Vector3.yAxis*y)*v.s
        local crown=(Vector3.yAxis+out*(.46+.29*math.sin(age*7+i))+.18*Vector3.yAxis:Cross(out)).Unit
        local delta=eye-pos
        local face=if delta.Magnitude>.01 then delta.Unit else Vector3.zAxis
        local upright=crown-face*crown:Dot(face)
        if upright.Magnitude<.03 then upright=face:Cross(Vector3.xAxis) end
        local cf=CFrame.fromMatrix(pos,face,upright.Unit)
        local grow=ease(age/.43)
        local tall=(if props.preview then 2.46 else 1.94)*(.48+.52*grow)*v.s
        local alpha=ease(age/.21)*(1-ease((age-.74)/.26))
        place(v,p,cf,soulSize*(tall/soulSize.Y),alpha*(props.preview and .92 or .65))
    end
end

-- Four ends race up from the rim, vault the wing edges and cross at the
-- center. Sample by distance so the links alternate without piling up at bends.
local function bind(v,t,hole,height,scale,turn)
    local s=v.s
    local cinch=ease((t-.91)/.19)
    local snap=pulse(t-latch)
    local top=height+scale*(v.top+.16)
    local knot=V(0,top,0)
    local cargo=C(0,height,0)*turn
    for i,leg in v.chains do
        local sx,sz=leg.x,leg.z
        local reach=ease((t-.24-(i%2)*.12-(i>2 and .045 or 0))/.65)
        local root=V(sx*1.04,-4.96,sz*.79)
        local outside=v.half*(1.02-.24*cinch)
        local lift=(1-cinch)*1.82
        local elbow=cargo:PointToWorldSpace(V(sx*(outside+lift),.35+lift,sz*2.34)*scale)
        local crest=cargo:PointToWorldSpace(V(sx*outside*.60,v.top*.68+.21+lift,sz*1.84)*scale)
        local tip=knot+V(-sx*.24,sz*sx*.15,-sz*.13)*scale
        local a,b,c=(root-elbow).Magnitude,(elbow-crest).Magnitude,(crest-tip).Magnitude
        local length=a+b+c
        local count=#leg.links
        local function along(u)
            if u<a then return root:Lerp(elbow,u/a) end
            if u<a+b then return elbow:Lerp(crest,(u-a)/b) end
            return crest:Lerp(tip,math.clamp((u-a-b)/math.max(.001,c),0,1))
        end
        for j,p in leg.links do
            local n=reach*count-j+1
            if n<=0 or scale<.02 then p.Transparency=1 continue end
            -- A shallow change in pitch tapers the links into the hole.
            local u0,u1=(j-1)/count,j/count
            local a0=along(length*u0*(.66+.34*u0))
            local b0=along(length*u1*(.66+.34*u1))
            local pivot=(a0+b0)*.5
            local rot=CFrame.lookAt(pivot,b0,Vector3.zAxis)*R(0,0,j*pi/2+sx*.50+.22*math.sin(t*7+j*.22))
            local spark=math.max(0,1-math.abs(n-1)*.58,1-math.abs((t-1.01)*54-(count-j))*.42)
            local shadow=ramp(-pivot.Y/5.14)
            p.Color=(j%2==0 and steel or iron):Lerp(mint,.09*cinch):Lerp(white,math.max(spark,math.max(0,snap)*.8)):Lerp(night,shadow)
            p.Material=if spark>.17 or snap>.36 then Enum.Material.Neon else Enum.Material.SmoothPlastic
            local w=(v.cheap and 1.17 or .79)*scale*(1-shadow*.5)
            place(v,p,hole*C(pivot*s)*rot.Rotation,V(w,.255*scale,(b0-a0).Magnitude*1.42)*s,ramp(n*2)*(1-shadow^3))
        end
    end
end

local cues={{.01,"wisp",1.48,.78},{.24,"chestMetal",1.14,.68},{.41,"chestMetal",1.25,.88},
    {.65,"chestMetal",1.34,1.08},{.84,"chestMetal",1.2,1.32},{latch,"comboSlam",.73,.88},
    {latch+.01,"chestMetal",1.7,.61},{1.40,"wisp",1.6,1.23},{yank,"throwSlam",.96,1.20},
    {swallow,"comboSlam",.85,.70},{seal-.05,"wisp",1.6,.92},{seal,"chestMetal",1.2,.74}}

function Snare.finish(model,v)
    if v.grade then v.grade:Destroy() end
    v.lamp:Destroy()
    for _,p in v.parts do props.put(p) end
    v.group:Destroy()
end

function Snare.advance(model,v,now)
    local t=now-v.start
    if t>=finish or not model.Parent then Snare.finish(model,v) return true end
    local set=ease(t/.40)
    local tight=ease((t-.91)/.18)
    local snap=pulse(t-latch)
    local wind=ease((t-1.22)/.32)
    local fall=ramp((t-yank)/(swallow-yank))
    local scale=1-ease((fall-.48)/.52)
    local height=(7.05+1.04*math.sin(set*pi)-.94*tight-.60*snap+1.18*wind)*(1-fall^1.78)-4.68*fall^2
    local turn=R(.085*set+.06*snap-.57*fall,-.56*set-.36*fall,.15*set+.11*snap-.28*fall)
    local hole=v.stage*C(0,-7.05*v.s,0)
    if v.ship then
        if t>=swallow then
            v.ship:Destroy()
            v.ship=nil
        else
            local target=hole*C(0,height*v.s,0)*turn
            local factor=(1+(v.fit*v.s-1)*set)*scale
            if not v.last or math.abs(v.last-factor)>.0007 then
                v.ship:ScaleTo(math.max(.008,factor))
                v.last=factor
            end
            v.ship:PivotTo(v.mount:Lerp(target,set))
        end
    end
    portal(v,t,hole)
    escape(v,t,hole)
    bind(v,t,hole,height,scale,turn)
    v.focus=v.mount.Position:Lerp(hole.Position+Vector3.yAxis*(math.max(-.40,height*.45)*v.s),set)
    remains[model]=v.focus
    local reduced=Root:GetAttribute("ReducedShake")
    local hit=.84*snap-.67*pulse(t-yank)+1.03*pulse(t-swallow)+.63*pulse(t-seal)
    v.kick=reduced and 0 or hit
    if v.grade then
        local dark=set*(1-ease((t-2.28)/.40))
        v.grade.TintColor=Color3.new(1-dark*.19,1,1-dark*.09)
        v.grade.Contrast=.045*dark
        v.grade.Brightness=-.012*dark+math.max(0,hit)*(reduced and .06 or .32)
    end
    while cues[v.cue] and t>=cues[v.cue][1] do
        local cue=cues[v.cue]
        if not props.preview and (not v.cheap or v.mine) and t-cue[1]<.145 then
            local snd=require(script.Parent.Audio).play(cue[2],v.at,155,nil,cue[4])
            if snd then snd.Volume*=cue[3] end
        end
        v.cue+=1
    end
end

function Snare.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="SoulSnare"
    local pose,s=stage(cf)
    local v={group=group,s=s,stage=pose,at=cf.Position,cheap=cheap,cue=1,
        mine=model.Name==myId and not props.preview,parts={},loading={},chains={},rims={},wisps={},embers={},souls={}}
    fit(v,parts,cf)
    rig(v)
    if v.mine then
        v.grade=Instance.new("ColorCorrectionEffect")
        v.grade.Name="Haunting"
        v.grade.Parent=workspace.CurrentCamera
    end
    v.start=os.clock()
    model:SetAttribute("FoldVisualStart",v.start)
    Snare.advance(model,v,v.start)
    return v
end
return Snare
