-- Mint Condition. Local-only review, using the existing fold admission budget.
local Mint={needsPlane=true}
local asset=game:GetService("AssetService")
local uri="rbxasset://textures/mint_review/"
local fitTable=game:GetService("HttpService"):JSONDecode([==[MINT_WIDTHS]==])
local heights=game:GetService("HttpService"):JSONDecode([==[MINT_HEIGHTS]==])
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local function ease(t,a,b)
    local u=math.clamp((t-a)/(b-a),0,1)
    return u*u*(3-2*u)
end
local function kick(t)
    return if t>0 and t<.53 then math.sin(36*t)*math.exp(-9*t) else 0
end
local function lock(p,name)
    p.Name=name
    p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false
    p.Material=Enum.Material.SmoothPlastic
    p.Color=Color3.new(1,1,1)
    return p
end
local cache={}
local slots={}
local busy,closed,wanted=false,false,1
local function dispose(s)
    if s.p then s.p:Destroy() end
    if s.mesh then s.mesh:Destroy() end
end
-- Each slot keeps one reusable sheet. Its rest coordinates encode the 17
-- forming stations and the rolled edge. Never allocate a mesh per skin.
local function make(s)
    local mesh=assert(asset:CreateEditableMeshAsync(Content.fromUri(uri.."Shell.mesh"),{FixedSize=true}),"plastic unavailable")
    if closed then mesh:Destroy() return end
    s.mesh=mesh
    local nodes={}
    for _,id in mesh:GetVertices() do
        local v=mesh:GetPosition(id)
        local u=math.clamp(v.X/16,-.5,.5)
        local endX=(v.X/16-u)/.06
        local j=math.round((v.Z+2.2)/.4)+1
        local k=(u+.5)*16
        local i=math.min(16,1+math.floor(k))
        table.insert(nodes,{id=id,u=u,x=endX,y=v.Y/6,j=j,i=i,mix=k+1-i})
    end
    s.nodes=nodes
    local p=asset:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    if closed then p:Destroy() return end
    s.p=lock(p,"Blister")
    p.TextureID=uri.."Shine.png"
    p.DoubleSided=true
    p.Reflectance=.025
end
local function fill(count)
    wanted=math.min(3,math.max(wanted,count))
    if busy or closed then return end
    busy=true
    task.spawn(function()
        local ok,msg=pcall(function()
            for _,d in {{"Card","Stock"},{"Foil"},{"Stamp","Label"}} do
                if closed then return end
                if not cache[d[1]] then
                    local p=asset:CreateMeshPartAsync(Content.fromUri(uri..d[1]..".mesh"),{CollisionFidelity=Enum.CollisionFidelity.Box})
                    if closed then p:Destroy() return end
                    if d[2] then p.TextureID=uri..d[2]..".png" end
                    cache[d[1]]=lock(p,d[1])
                end
            end
            while not closed and #slots<wanted do
                local s={}
                local success,why=pcall(make,s)
                if not success or closed then dispose(s) if not closed then error(why) end return end
                table.insert(slots,s)
            end
        end)
        busy=false
        if not ok and not closed then warn("Mint Condition",msg) end
    end)
end
function Mint.prepare() fill(1) end
function Mint.release()
    closed=true
    for _,s in slots do dispose(s) end
    for _,p in cache do p:Destroy() end
    table.clear(slots)
    table.clear(cache)
end
function Mint.keep(p)
    local n=p.Name
    -- A running engine can own luminous helper parts outside the hull.
    -- Never let those helpers or gun mounts enlarge the package.
    if p.Transparency>=1 then return false end
    if n:match("^Skin%-") then
        return not (n:match("^Skin%-gun") or n:match("^Skin%-orb") or n:match("^Skin%-Paw"))
    end
    return n:match("^body%-") or n:match("^nose%-") or n:match("^wings%-") or n:match("^tail%-")
end
local function profile(v,model,parts,cf)
    local ship=Instance.new("Model",v.group)
    ship.Name="Pilot"
    local low,high=V(1,1,1)*1e5,V(-1,-1,-1)*1e5
    local shapes={}
    for _,p in parts do
        local c=cf:ToObjectSpace(p.CFrame)
        local h=p.Size*.5
        local r=c.XVector:Abs()*h.X+c.YVector:Abs()*h.Y+c.ZVector:Abs()*h.Z
        low,high=low:Min(c.Position-r),high:Max(c.Position+r)
        p.Parent=ship
        for _,d in p:GetChildren() do
            if d:IsA("Decal") then d.LocalTransparencyModifier=0 end
        end
        table.insert(shapes,{name=p.Name,c=c.Position,r=r,part=p})
    end
    if low.X>=high.X or low.Z>=high.Z then return false end
    local size=high-low
    local mid=(low+high)/2
    v.mount=cf*C(mid)
    v.ship=ship
    ship.WorldPivot=v.mount
    local scale=math.min(14.40/size.Z,11.04/size.X,5.5/math.max(.01,size.Y))
    v.scale=scale
    v.len,v.span,v.thick=size.Z*scale,size.X*scale,size.Y*scale
    v.depth=v.thick+1.01
    local id=model:GetAttribute("Skin")
    local w=fitTable[id] or fitTable.paper
    v.widths={}
    local standard=not fitTable[id]
    local kit=model:GetAttribute("LoadoutData") or ""
    local changed=standard and not (kit:find('"wings":"wings_0"',1,true) and kit:find('"nose":"nose_0"',1,true)
        and kit:find('"body":"body_standard"',1,true) and kit:find('"tail":"tail_0"',1,true))
    v.roof=if changed then nil else heights[id or "paper"] or (standard and heights.paper or nil)
    -- The starter's separate paper panels can buckle at the real wing root.
    -- One-piece skins keep their original, recognizable silhouette.
    if standard and not changed then
        v.folds={}
        for _,item in shapes do
            if item.name:match("^wings") and math.abs(item.c.X)>.08 then
                local side=math.sign(item.c.X)
                local hinge=C((V(0,.96,0)-mid)*scale)
                local rel=v.mount:ToObjectSpace(item.part.CFrame)
                local target=C(rel.Position*scale)*rel.Rotation
                table.insert(v.folds,{p=item.part,hinge=hinge,base=hinge:ToObjectSpace(target),side=side})
            end
        end
    end
    for i=1,17 do
        local half=math.max(.14,w[i]*v.span*.5)
        local z=low.Z+size.Z*(i-1)/16
        for _,piece in shapes do
            -- Fins, rider and moving pieces can extend beyond a resting silhouette.
            if (changed or piece.name:match("^Skin%-rider") or piece.name:match("^Skin%-ear") or piece.name:match("^Skin%-stone"))
                and math.abs(z-piece.c.Z)<=piece.r.Z+size.Z/16 then
                half=math.max(half,(math.abs(piece.c.X-mid.X)+piece.r.X)*scale)
            end
        end
        if id=="phantom" and i>=3 and i<=6 then half=math.max(half,v.span*.262) end
        v.widths[i]=half
    end
    v.group:SetAttribute("Profile",fitTable[id] and id or "paper")
    v.group:SetAttribute("Depth",v.depth)
    v.group:SetAttribute("Span",v.span)
    return true
end

-- Outward clearance and relative height around a rounded PET shoulder.
local lip={.865,.792,.69,.572,.52,.48,.45,.412,.346,.214,.09,.034}
local height={0,.012,.008,.024,.06,.19,.76,.87,.939,.977,.993,1}
local function form(v,s,spread)
    for _,d in s.nodes do
        local a,b=v.widths[d.i],v.widths[d.i+1]
        local half=a+(b-a)*d.mix
        -- Bridge deep notches in the outer film without shrinking the measured opening.
        local l=v.widths[math.max(1,d.i-1)]
        local r=v.widths[math.min(17,d.i+2)]
        local smooth=(l+2*a+b)*(1-d.mix)*.25+(a+2*b+r)*d.mix*.25
        half=math.max(half,smooth)
        half+=spread*(v.span*.51-half)
        local gap=lip[d.j]
        local h=v.depth
        if v.roof then
            local c,e=v.roof[d.i],v.roof[d.i+1]
            local peak=c[1]+(e[1]-c[1])*d.mix
            local side=c[2]+(e[2]-c[2])*d.mix
            local across=ease(math.abs(d.y)*half,.62*half+.045,.91*half+.065)
            local roof=peak+(side-peak)*across
            h-=v.thick*(1-math.clamp(roof/100+.045,.38,1))*(1-spread)
        end
        local z=height[d.j]*h
        s.mesh:SetPosition(d.id,V(d.u*v.len+d.x*gap,d.y*(half+gap),z-v.depth/2))
    end
end
local function borrow(v)
    if not v.card and cache.Stamp then
        v.card=props.take("Stock",cache.Card,v.group)
        v.stamp=props.take("Folded",cache.Stamp,v.group)
        v.stamp.Transparency=1
        v.stars={}
        for i,size in {2.18,1.12,1.42,.98} do
            local p=props.take("Star",cache.Foil,v.group)
            p.Size=V(size,size*.98,.22)
            p.Color=if i%2==0 then Color3.fromHex("FF2837") else Color3.fromHex("FFCC12")
            v.stars[i]=p
        end
    end
    if v.shell or not v.card then return end
    for _,s in slots do
        if not s.used then
            s.used=true
            v.shell=s
            form(v,s,1)
            s.p.Transparency=1
            s.p.Parent=v.group
            return
        end
    end
    -- Another simultaneous fold can claim the next sheet first. Keep
    -- requesting capacity until this presentation also holds a sheet.
    if #slots<3 and v.requested~=#slots then
        v.requested=#slots
        fill(#slots+1)
    end
end

local function locate(cf)
    local cam=workspace.CurrentCamera
    local aim=cam and cam.CFrame.LookVector or cf.LookVector
    local dir=V(aim.X,0,aim.Z)
    if dir.Magnitude<.05 then dir=-Vector3.zAxis end
    local stage=CFrame.lookAt(cf.Position,cf.Position+dir.Unit)
    local center=stage
    for _,d in {stage.XVector,-stage.XVector,stage.YVector,-stage.YVector,stage.LookVector,-stage.LookVector} do
        local hit=workspace:Raycast(cf.Position-d*1.4,d*17,solid)
        if hit then
            local n=stage:VectorToObjectSpace(hit.Normal):Abs()
            local space=n:Dot(V(13.4,10.5,6.25))
            center+=hit.Normal*math.max(0,space-(center.Position-hit.Position):Dot(hit.Normal))
        end
    end
    return center
end
local cues={{.1,"aPlusFlap",.7,1.05},{.47,"chestKnock",.65,1.1},{.79,"foldToss",.6,.93},
    {1.02,"gumSnap",.88,1.11},{1.05,"chestMetal",.9,1.18},{1.41,"aPlusFlap",.7,1.32},
    {1.62,"aPlusSlap",.74,1.1},{1.65,"comboSlam",.4,1.23},{1.83,"purchase",.68,1.44}}
function Mint.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="MintCondition"
    local v={group=group,start=os.clock(),cheap=cheap,home=locate(cf),cf=cf,cue=1}
    model:SetAttribute("FoldVisualStart",v.start)
    if not profile(v,model,parts,cf) then v.empty=true return v end
    Mint.advance(model,v,v.start)
    return v
end
function Mint.finish(model,v)
    if v.shell then
        v.shell.p.Parent=nil
        v.shell.used=false
    end
    if v.card then
        props.put(v.card)
        props.put(v.stamp)
        for _,p in v.stars do props.put(p) end
    end
    v.group:Destroy()
end
local pilotAxes=CFrame.fromMatrix(Vector3.zero,Vector3.yAxis,Vector3.zAxis,Vector3.xAxis)
local stars={C(-9.22,5.58,.23)*R(0,0,-.15),C(-7.42,4.48,.23)*R(0,0,.19),
    C(9.93,4.54,.23)*R(0,0,.15),C(8.61,3.41,.23)*R(0,0,-.12)}
function Mint.advance(model,v,now)
    local t=now-v.start
    if v.empty or t>=2.81 or not model.Parent then Mint.finish(model,v) return true end
    if not v.shell then borrow(v) end
    while cues[v.cue] and t>=cues[v.cue][1] do
        local q=cues[v.cue]
        if (not v.cheap or model.Name==myId) and t-q[1]<.14 then
            local snd=require(script.Parent.Audio).play(q[2],v.cf.Position,155,nil,q[4])
            if snd then snd.Volume*=q[3] end
        end
        v.cue+=1
    end
    local arrive=ease(t,.06,.465)
    local pack=ease(t,.16,.72)
    local pressure=kick(t-1.02)
    local stamp=kick(t-1.62)
    v.kick=.39*kick(t-.465)+pressure+1.22*stamp
    local drop=ease(t,2.64,2.81)
    local card=v.home*C(.26*math.sin(3*t),-12*(1-arrive)+.31*math.sin(2.7*t)-drop*4,-2.2-3*(1-arrive)-v.kick*.65)
        *R(-.105+.11*math.sin(t*3.2)-.46*drop,.17*math.sin(t*3-.6)-.46*(1-arrive)-.08*stamp,.106+.048*math.cos(t*3)-.25*(1-arrive)-.043*v.kick)
    remains[model]=v.home.Position
    local pressureFit=ease(t,.73,1.025)
    local scale=1+(v.scale-1)*pack
    scale*=1+.085*pack*(1-pressureFit)-.06*pressure
    if math.abs(scale-v.ship:GetScale())>.0001 then v.ship:ScaleTo(scale) end
    local center=C(-1.16-1.3*(1-pressureFit),-.52,.38+v.thick*.5+.92*(1-pressureFit))
    v.ship:PivotTo(v.mount:Lerp(card*center*R(0,.08*(1-pressureFit),0)*pilotAxes,pack))
    if not v.card then return end
    v.card.CFrame=card
    for i,p in v.stars do p.CFrame=card*stars[i] end
    if v.folds and t>=.75 then
        local bend=math.max(0,pressure)*.21+.083*pressureFit
        for _,joint in v.folds do
            joint.p.CFrame=v.ship:GetPivot()*joint.hinge*R(0,0,-bend*joint.side)*joint.base
        end
    end
    if v.shell then
        local p=v.shell.p
        local press=ease(t,.68,1.02)
        local spread=math.floor((1-ease(t,.69,1.04))*10+.5)
        if spread~=v.spread then
            v.spread=spread
            form(v,v.shell,spread*.1)
        end
        p.Transparency=1-.985*ease(t,.59,.815)
        p.CFrame=card*C(-1.16,-.52,.117+v.depth/2+6.8*(1-press)+.115*math.abs(pressure))*R(.15*(1-press),-.145*(1-press),0)
    end
    local punch=ease(t,1.36,1.62)
    v.stamp.Transparency=1-ease(t,1.34,1.46)
    v.stamp.CFrame=card*C(7.95-1.32*(1-punch),-5.81+2.31*(1-punch),.144+8.6*(1-punch)+.12*math.abs(stamp))
        *R(.16*(1-punch),0,.186+.18*(1-punch)+.043*stamp)
end
return Mint
