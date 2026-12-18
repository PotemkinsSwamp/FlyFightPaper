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
local function form(v,s,progress)
    -- Advance the vacuum from the nose toward the tail. The flange
    -- draws in before the roof, leaving a traveling pocket of air.
    for _,d in s.nodes do
        local start=.48*(d.u+.5)+.12*height[d.j]
        local close=math.clamp((progress-start)/.4,0,1)
        local spread=1-close*close*close
        local a,b=v.widths[d.i],v.widths[d.i+1]
        local half=a+(b-a)*d.mix
        -- Bridge deep notches in the outer film without shrinking the measured opening.
        local l=v.widths[math.max(1,d.i-1)]
        local r=v.widths[math.min(17,d.i+2)]
        local smooth=(l+2*a+b)*(1-d.mix)*.25+(a+2*b+r)*d.mix*.25
        half=math.max(half,smooth)
        half+=spread*(v.span*.5+.47-half)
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
        local z=height[d.j]*(h+spread*(1.25+1.14*close))
        local x=d.u*(v.len+1.53*spread)+d.x*gap
        s.mesh:SetPosition(d.id,V(x,d.y*(half+gap),z-v.depth/2))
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
            form(v,s,0)
            v.step=0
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
    local rise=15
    for _,d in {stage.XVector,-stage.XVector,stage.YVector,-stage.YVector,stage.LookVector,-stage.LookVector} do
        local hit=workspace:Raycast(cf.Position-d*1.4,d*17,solid)
        if hit then
            local n=stage:VectorToObjectSpace(hit.Normal):Abs()
            -- Allow the off-center windup and the deepest recoil, including
            -- the stamp. Near the ground, shorten the backing's entrance.
            local space=n:Dot(V(14.5,12.4,9.15))
            if d.Y<-.9 then rise=math.clamp(hit.Distance-12,0,15) end
            center+=hit.Normal*math.max(0,space-(center.Position-hit.Position):Dot(hit.Normal))
        end
    end
    return center,rise
end
local impact,pin,drawTime=.48,.865,.264
-- Sharp onset with a short hold to stay legible at lower frame rates.
local function shock(t)
    if t<0 or t>.31 then return 0 end
    local dt=math.max(0,t-.045)
    return math.cos(43*dt)*math.exp(-12*dt)
end
local function crush(t)
    return if t<0 then 0 else 1-ease(t,.04,.14)
end
local cues={{.025,"aPlusFlap",.76,1.24},{.265,"flickThrow",.49,1.3},
    {impact,"kickThud",.85,1.18},{impact,"fold",.48,1.32},
    {.65,"gumPeel",.44,1.6},{pin,"gumPop",.58,1.18},{pin,"throwThump",.8,1.22},
    {pin+.092,"foldToss",.78,1.32},{pin+drawTime,"gumSnap",.98,1.24},
    {pin+drawTime,"chestMetal",.75,1.24},{1.41,"aPlusFlap",.7,1.32},
    {1.62,"aPlusSlap",.74,1.1},{1.65,"comboSlam",.4,1.23},{1.83,"purchase",.68,1.44}}
function Mint.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="MintCondition"
    local home,rise=locate(cf)
    local v={group=group,start=os.clock(),cheap=cheap,home=home,rise=rise,cf=cf,cue=1}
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
    local hit=t-impact
    local seal=t-pin
    local drive=math.clamp((t-.285)/(impact-.285),0,1)
    local shove=drive*drive*drive
    local slam=shock(hit)
    local clamp=shock(seal)
    local stamp=kick(t-1.62)
    v.kick=1.12*slam-.94*clamp+.56*shock(seal-drawTime)+1.22*stamp

    -- Snap the board up as the plane is pulled back. At contact the
    -- backing gives way, then springs back underneath the loose plane.
    local arrive=1-(1-math.clamp((t-.035)/.245,0,1))^3
    local drop=ease(t,2.64,2.81)
    local lean=1-ease(t,.28,impact)
    local recoil=kick(hit)+.74*kick(seal)
    local card=v.home*C(.26*math.sin(3*t)+.9*recoil,-v.rise*(1-arrive)+.31*math.sin(2.7*t)-drop*4-.54*recoil,
        -2.2-1.4*(1-arrive)-1.5*lean-2.12*recoil-.65*stamp)
        *R(-.105+.11*math.sin(t*3.2)-.46*drop+.15*recoil,
            .17*math.sin(t*3-.6)-.29*(1-arrive)-.08*stamp+.17*lean-.21*recoil,
            .106+.048*math.cos(t*3)-.25*(1-arrive)-.08*lean-.101*recoil-.043*stamp)
    remains[model]=v.home.Position

    -- Keep the aircraft large for the windup. Drive it diagonally into
    -- the board, hold for two frames at 30 Hz, then catch its rebound.
    local turn=1-(1-math.clamp(t/.23,0,1))^2
    local loose=1-shove
    local rebound=math.clamp((hit-.056)/.43,0,1)
    local lift=4*rebound*(1-rebound)*(1-math.clamp((seal+.094)/.094,0,1)^2)
    local squash=.136*crush(hit)+.115*crush(seal)
    local size=1+.135*loose+.064*lift-squash
    local scale=1+(v.scale*size-1)*turn
    if math.abs(scale-v.ship:GetScale())>.0001 then v.ship:ScaleTo(scale) end
    local push=loose*(.68+.32*ease(t,.13,.3))
    local center=C(-1.16-4.42*push+.62*lift,-.52+2.21*push-.37*lift,
        .38+v.thick*.5*size+5.85*push+2.15*lift)
    local attitude=R(-.26*push+.115*lift,.39*push-.142*lift,-.33*push+.087*lift)
    -- Pull the visual copy clear of a collision before it turns broadside.
    local free=v.mount+(v.home.Position-v.cf.Position)*ease(t,0,.098)
    v.ship:PivotTo(free:Lerp(card*center*attitude*pilotAxes,turn))
    if not v.card then return end
    v.card.CFrame=card
    for i,p in v.stars do p.CFrame=card*stars[i] end
    if v.folds and hit>=0 then
        local bend=.083*ease(t,impact,pin)+.205*crush(hit)+.16*crush(seal)
        local pivot=v.ship:GetPivot()
        for _,joint in v.folds do
            local hinge=C(joint.hinge.Position*size)
            local base=C(joint.base.Position*size)*joint.base.Rotation
            joint.p.CFrame=pivot*hinge*R(0,0,-bend*joint.side)*base
        end
    end
    if v.shell then
        local p=v.shell.p
        local press=math.clamp((t-.651)/(pin-.651),0,1)^3
        local step=math.floor(math.clamp(seal/drawTime,0,1)*16+.5)
        if step~=v.step then
            v.step=step
            form(v,v.shell,step/16)
        end
        p.Transparency=1-.985*ease(t,.62,.724)
        -- Once the lip touches it stays put. Only the loose plastic moves.
        p.CFrame=card*C(-1.16,-.52,.117+v.depth/2+7.45*(1-press))*R(.13*(1-press),-.14*(1-press),0)
    end
    local punch=ease(t,1.36,1.62)
    v.stamp.Transparency=1-ease(t,1.34,1.46)
    v.stamp.CFrame=card*C(7.95-1.32*(1-punch),-5.81+2.31*(1-punch),.144+8.6*(1-punch)+.12*math.abs(stamp))
        *R(.16*(1-punch),0,.186+.18*(1-punch)+.043*stamp)
end
return Mint
