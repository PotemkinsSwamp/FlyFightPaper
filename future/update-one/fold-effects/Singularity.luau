-- The same pooled renderer runs in Looks, the victim view and nearby clients.
local lens=script.Parent.HorizonParts
local C,R,V,rgb=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local charge,impact=1.06,1.46
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function stage(cf,preview,solid)
    local cam=workspace.CurrentCamera
    local pos=cf.Position
    local eye=if preview or not cam then pos+V(0,11,26) else cam.CFrame.Position
    local dir=eye-pos
    if dir.Magnitude<.5 then dir=cf.ZVector end
    local face=CFrame.lookAt(pos,pos-dir,if math.abs(dir.Unit.Y)>.95 then cf.RightVector else Vector3.yAxis)
    if preview then return face,1 end
    -- Fit in the visible space between contact and viewer, including the rim.
    local test=OverlapParams.new()
    test.FilterType=Enum.RaycastFilterType.Include
    test.FilterDescendantsInstances=solid.FilterDescendantsInstances
    test.RespectCanCollide=true
    test.MaxParts=1
    local reach=math.min(18,dir.Magnitude*.63)
    for _,scale in {1,.76,.5} do
        for i=0,3 do
            local probe=face*C(0,0,reach*i/3)
            if #workspace:GetPartBoundsInBox(probe,V(17,14,10)*scale,test)==0 then return probe,scale end
        end
    end
    return face*C(0,0,reach*.71),.47
end
local cues={{.05,"flickThrow",.68,.7},{.87,"aPlusFlap",.78,.73},{impact,"comboSlam",1,.68},{impact+.055,"chestMetal",.48,.84}}
return function(props,Root,myId,solid,remains,client)
    local F={needsPlane=true}
    function F.prepare() end
    function F.release() end
    function F.keep(p)
        return p.Transparency<.98 and not p:GetAttribute("Mount") and not p.Name:find("Paw")
    end
    function F.finish(model,v)
        if v.closed then return end
        v.closed=true
        if v.grade then v.grade:Destroy() end
        for _,p in v.props do props.put(p) end
        v.group:Destroy()
    end
    function F.advance(model,v,now)
        local t=now-v.start
        if t>=2.58 or not model.Parent then F.finish(model,v) return true end
        while cues[v.index] and t>=cues[v.index][1] do
            local q=cues[v.index]
            if not props.preview and (not v.cheap or model.Name==myId) and t-q[1]<.16 then
                local snd=require(client.Audio).play(q[2],v.stage.Position,155,nil,q[4])
                if snd then snd.Volume*=q[3] end
            end
            v.index+=1
        end
        local k=v.k
        local seat=ease(t/.42)
        local pull=ease((t-.21)/.91)
        local open=ease(t/.45)
        local squeeze=ease((t-charge)/.27)
        local age=t-impact
        local after=math.max(0,age)
        local fly=1-(1-math.min(1,after/1.09))^3
        local hit=if age>=0 then math.exp(-7.4*after) else 0
        local base=v.stage*R(0,0,.34+.19*pull)
        local center=base*C(0,k*2.45*(1-pull),-k*2.3*(1-pull))
        local radius=(.04+open*(.81+.34*pull))*(1-.98*squeeze)*k
        local spin=t*2.6+pull*3.7+squeeze*2.4
        local disk=center*R(.44+.22*pull,0,0)
        v.core.Size=Vector3.one*6.45*radius
        v.core.CFrame=center
        v.core.Transparency=if age<0 then 1-open else 1
        for i,p in v.lenses do
            local pose=disk*R(0,spin*(if i==1 then 1 else -1.45),0)
            local size=if i==1 then 4.65 else 4.64
            if i==3 then pose*=C(0,1.68*radius,0) size=3.53 end
            p.CFrame=pose
            p.Size=v.sizes[i]*(size*radius)
            p.Transparency=v.core.Transparency
        end
        if t<1.15 then
            local turn=pull^2*5.1
            local pose=v.cf:Lerp(center*C(math.sin(turn)*3*k*(1-pull),-2.94*k*(1-pull),5.2*k*(1-pull))
                *R(-.56+pull*2,.69+turn*.3,-.6+turn),seat)
            local size=(1+(v.fit-1)*seat)*(1-.985*pull)
            local shear=V(1-.61*pull,1-.32*pull,1+1.3*pull)*size
            for _,b in v.plane do
                b.p.CFrame=pose*C((b.rel.Position-v.center*seat)*shear)*b.rel.Rotation
                b.p.Size=b.size*shear
                b.p.Transparency=b.alpha+(1-b.alpha)*ease((pull-.78)/.215)
            end
        elseif not v.hidden then
            v.hidden=true
            for _,b in v.plane do b.p.Transparency=1 end
        end
        local shock=v.shock
        shock.Size=lens.Disk.Size*V(1,.65,1)*k*(.08+7.5*fly)
        shock.CFrame=base*R(1.08,-.23,0)*R(0,t*4,0)
        shock.Transparency=if age<0 then 1 else ease((after-.08)/.81)
        v.spark.Size=Vector3.one*k*(.45+hit*7.5)
        v.spark.CFrame=center
        v.spark.Transparency=1-math.max(squeeze*.88*(if age<0 then 1 else 0),hit)
        for i,p in v.stars do
            local a=i*2.39996+spin*(1+i%3*.08)
            local u=ease((t-(i%7)*.042)/1.01)
            local r=(10+i%6)*(if age<0 then 1-u else fly)
            local theta=if age<0 then a else i*2.39996
            p.CFrame=center*R(0,0,theta)*R((i%7-3)*.24,0,0)*C(0,r*k,0)*R(0,0,if age<0 then .98*(1-u) else 0)
            p.Size=V(.138,.41+(if age<0 then 3.2*u else 5*hit),.138)*k
            p.Transparency=if age<0 then 1-open*(1-u^6) else ease((after-.13)/.92)
        end
        local reduced=Root:GetAttribute("ReducedShake")
        v.kick=if reduced then 0 else 1.12*hit*math.cos(37*age)
        if v.grade then
            v.grade.Brightness=(.23*hit-.16*squeeze*(if age<0 then 1 else 0))*(if reduced then .38 else 1)
            v.grade.Contrast=.16*hit
            v.grade.TintColor=Color3.new(1,1,1):Lerp(rgb(218,187,255),open*(1-fly))
        end
        v.focus=v.cf.Position:Lerp(v.stage.Position,seat)
        remains[model]=v.focus
    end
    function F.start(model,cf,parts,parent,cheap)
        local frame,k=stage(cf,props.preview,solid)
        local v={cf=cf,stage=frame,k=k,cheap=cheap,index=1,start=os.clock(),group=Instance.new("Folder",parent),
            plane={},props={},lenses={},sizes={},stars={}}
        v.group.Name="Singularity"
        local lo,hi=Vector3.one*1e5,-Vector3.one*1e5
        for _,p in parts do
            p.Parent=v.group
            local f=cf:ToObjectSpace(p.CFrame)
            local ext=(f.XVector:Abs()*p.Size.X+f.YVector:Abs()*p.Size.Y+f.ZVector:Abs()*p.Size.Z)*.5
            lo,hi=lo:Min(f.Position-ext),hi:Max(f.Position+ext)
            table.insert(v.plane,{p=p,rel=f,size=p.Size,alpha=p.Transparency})
        end
        if #parts==0 then lo,hi=Vector3.zero,Vector3.zero end
        v.center=(lo+hi)*.5
        local span=hi-lo
        v.fit=11.4*k/math.max(1,span.X,span.Y,span.Z)
        local function borrow(key,template)
            local p=props.take("Abyss"..key,template,v.group)
            table.insert(v.props,p)
            return p
        end
        v.core=borrow("Core",lens.Core)
        for i,source in {lens.Disk,lens.Iris,lens.Arc} do
            v.lenses[i]=borrow(source.Name,source)
            v.sizes[i]=source.Size
        end
        v.shock=borrow("Disk",lens.Disk)
        v.spark=borrow("Flash")
        v.spark.Material,v.spark.Shape,v.spark.Color=Enum.Material.Neon,Enum.PartType.Ball,rgb(246,211,255)
        for i=1,(if cheap then 12 else 33) do
            local p=borrow("Star")
            p.Material=Enum.Material.Neon
            p.Color=if i%3==0 then rgb(102,232,255) elseif i%3==1 then rgb(234,75,255) else rgb(229,204,255)
            v.stars[i]=p
        end
        if model.Name==myId and not props.preview then
            v.grade=Instance.new("ColorCorrectionEffect",workspace.CurrentCamera)
            v.grade.Name="Collapse"
        end
        model:SetAttribute("FoldVisualStart",v.start)
        F.advance(model,v,v.start)
        return v
    end
    return F
end
