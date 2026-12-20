-- Paper Shredder uses the usual SkinShapes parts, welds and preview model.
-- Only the rollers and the two bits of paper on each wing move.
local feed=require(script.Parent.Shredder)
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local hull=feed.data.hull
local parts=feed.data.parts
local center=V(unpack(hull.center))
local live={}
local Skin={shape={pieces={}},finish=feed.finish}
local function piece(name,key,box)
    local half=V(unpack(box.size))*.5
    local p=V(unpack(box.center))
    Skin.shape.pieces[name]={mesh=feed.library[key]:match("%d+$"),min={ (p-half).X,(p-half).Y,(p-half).Z },
        max={ (p+half).X,(p+half).Y,(p+half).Z }}
end
piece("body","Hull",hull)
local function scaleAt(cf,k)
    return C(cf.Position*k)*cf.Rotation
end
local sides={}
for i,sign in {-1,1} do
    local a=math.rad(29.5)
    local basis=CFrame.fromMatrix(V(sign*3.2,0,8.13),V(-math.sin(a),0,-sign*math.cos(a)),V(0,1,0))
    local prefix=if sign==1 then "Mirror" else ""
    local p=V(unpack(parts.Wing.center))
    sides[i]={sign=sign,basis=basis,home=C(-sign*p.X,p.Y,p.Z),prefix=prefix}
    for _,key in {"Wing","Front","Rear"} do piece(prefix..key,prefix..key,parts[key]) end
end

local function layout(origin,k)
    local placed={body={origin*C(center*k),V(unpack(hull.size))*k}}
    for _,side in sides do
        local base=origin*scaleAt(side.basis,k)
        placed[side.prefix.."Wing"]={base*scaleAt(side.home,k),V(unpack(parts.Wing.size))*k}
        for _,name in {"Front","Rear"} do
            placed[side.prefix..name]={base*scaleAt(feed.alignment*C(0,0,if name=="Front" then .42 else -.42),k),
                V(unpack(parts[name].size))*k}
        end
    end
    return placed
end

function Skin.fit(o)
    -- Keep the approved footprint and the underlying loadout's weapon positions.
    local k=math.clamp(math.min((o.zT-o.zN)/hull.length,o.xo/8.19),.68,1.25)
    local origin=C(0,o.wy,(o.zN+o.zT-hull.length*k)*.5)
    return {placed=layout(origin,k),wings={},guns={},boosters={},offsets={}}
end

-- Reuse the uploaded pieces and mesh cache for the small Legendary card.
function Skin.card(view,meshOf)
    local camera=Instance.new("Camera")
    camera.FieldOfView=30
    camera.CFrame=CFrame.lookAt(V(12,32,-10),Vector3.zero,Vector3.yAxis)
    camera.Parent=view
    view.CurrentCamera=camera
    view.Ambient=Color3.fromRGB(180,180,195)
    view.LightDirection=V(-.4,-1,.6)
    for name,at in layout(C(-center),1) do
        local src=meshOf(Skin.shape.pieces[name].mesh)
        if not view.Parent or not src then return end
        local part=src:Clone()
        part.CFrame,part.Size=at[1],at[2]
        part.Anchored=true
        part.Color=Color3.new(1,1,1)
        feed.finish(part)
        part.Parent=view
    end
end

function Skin.clear(model)
    local s=live[model]
    if not s then return end
    live[model]=nil
    if s.link then s.link:Disconnect() end
    for _,item in s.paper do
        item.sheet:Destroy()
        item.mesh:Destroy()
    end
    feed.prints[model]=nil
end

local function thread(s,side,key)
    local ok,item=pcall(feed.loadPaper,key,nil)
    if live[s.model]~=s or not s.body.Parent then
        if ok then item.sheet:Destroy() item.mesh:Destroy() end
        return false
    end
    if not ok then warn("Paper Shredder intake: "..tostring(item)) return false end
    table.insert(s.paper,item)
    item.sheet.Name="Skin-"..side.info.prefix..key
    item.sheet:SetAttribute("SkinPiece",true)
    item.sheet.Size*=s.scale
    item.sheet.Transparency=1
    item.weld=s.attach(item.sheet,side.base,true)
    item.sheet.CastShadow=false
    side[key]=item
    side.cycle=nil
    return true
end

function Skin.attach(model,pieces,placed,attach,preview)
    local body=pieces.body
    local k=body.Size.Z/hull.length
    local s={model=model,body=body,scale=k,preview=preview,attach=attach,
        base=placed.body[1],sides={},paper={},nextDraw=0,start=os.clock()}
    live[model]=s
    feed.prints[model]={}
    s.link=body.Destroying:Connect(function() Skin.clear(model) end)
    for i,info in sides do
        local front=pieces[info.prefix.."Front"]
        local rear=pieces[info.prefix.."Rear"]
        s.sides[i]={info=info,base=s.base*C(-center*k)*scaleAt(info.basis,k),
            front=front,rear=rear,frontHome=placed[info.prefix.."Front"][1],rearHome=placed[info.prefix.."Rear"][1],
            fw=front:FindFirstChildOfClass("Weld"),rw=rear:FindFirstChildOfClass("Weld")}
    end
end

local function move(relative,part,weld,cf)
    if weld then weld.C0=cf else part.CFrame=relative*cf end
end

local function run(s,time,relative,draw)
    local printKey=s.model:GetAttribute("LastFoldPrint")
    if printKey~=s.lastKey then
        s.lastKey=printKey
        s.lastPrint=feed.creditedPrint(printKey)
        for _,side in s.sides do side.cycle=nil end
    end
    for i,side in s.sides do
        local t=time+(i-1)*feed.period*.5
        local angle=t*feed.rate/.47
        move(relative,side.front,side.fw,side.frontHome*R(-angle,0,0))
        move(relative,side.rear,side.rw,side.rearHome*R(angle+math.pi/8,0,0))
        if not draw then continue end
        local cycle=math.floor(t/feed.period)
        local tick=t%feed.period
        if side.cycle~=cycle then
            side.cycle=cycle
            local choice=s.lastPrint
            if not choice then
                local planes=workspace:FindFirstChild("Planes")
                local picked,demo=feed.pick(if planes then planes:GetChildren() else {},s.model.Name,cycle*2+i-1)
                choice=if demo then feed.printFor(nil,if i==2 then "team:2" else "team:1") else picked
            end
            side.print=choice
            for _,key in {"Paper","Scrap"} do
                if side[key] then feed.ink(side[key],choice) end
            end
        end
        local prints=feed.prints[s.model]
        if not prints[i] or tick>=feed.exitDelay then prints[i]=side.print end
        for _,key in {"Paper","Scrap"} do
            local item=side[key]
            if not item then continue end
            feed.route(item,tick,if key=="Scrap" then -1.5 elseif cycle%2==0 then 1 else .5,i==2)
            move(relative,item.sheet,item.weld,side.base*scaleAt(item.pose,s.scale))
        end
    end
end

function Skin.step(now,eye,near)
    for model,s in live do
        if not model.Parent or not s.body.Parent then Skin.clear(model) continue end
        if s.preview then
            local view=s.body:FindFirstAncestorWhichIsA("ViewportFrame")
            if view and (not view.Visible or view.ImageTransparency>=1) then continue end
        elseif (s.body.Position-eye).Magnitude>near then continue end
        if not s.loading then
            s.loading=true
            task.defer(function()
                for _,side in s.sides do
                    if live[model]~=s or not thread(s,side,"Paper") or not thread(s,side,"Scrap") then return end
                end
            end)
        end
        local draw=now>=s.nextDraw
        if draw then s.nextDraw=now+1/32 end
        run(s,now-s.start,if s.preview then s.body.CFrame*s.base:Inverse() else CFrame.identity,draw)
    end
end
return Skin
