-- Shared by the wing study and the local full-aircraft rehearsal.
local assets=game:GetService("AssetService")
local root=game.ReplicatedStorage.FlyFightPaper
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local library=SHREDDER_MESHES
local stock=SHREDDER_STOCK
local data=game:GetService("HttpService"):JSONDecode([==[SHREDDER_INDEX]==])
local rate=1.18
-- Eight bites per revolution. A print reaches the tail one tooth later.
local period=2*math.pi*.47/rate
local exitDelay=period/8
local function printFor(skin,team)
    local Looks=require(root.Shared.LooksRules)
    local shapes=require(root.Shared.SkinFit).shapes
    local look=skin and Looks.item(skin)
    local shape=skin and shapes[skin]
    local print=look and look.picture
    local image=print or (shape and shape.pictures and shape.pictures.color) or data.shaped[skin]
    if image and image~="" then
        local uri=tostring(image)
        if uri:match("^%d+$") then uri="rbxassetid://"..uri end
        return {id=skin,texture=uri,name=look and look.name or skin,atlas=not print}
    end
    local name=if team=="team:1" then "Red" elseif team=="team:2" then "Blue" else "Red & blue"
    return {id=name,texture=stock,name=name,team=team or ""}
end
-- One replicated value pairs the victim's print and team at the instant of credit.
local function creditedPrint(key)
    if not key then return nil end
    local skin,team=key:match("^([^|]*)|(.*)$")
    if not skin then return nil end
    return printFor(if skin~="" then skin else nil,team)
end
local samples={{false,"team:1"},{false,"team:2"},{"tie_dye"},{"toybox_playmat"},{false,""},{"jungle_camo"},{"hazard_stripes"}}
local function pick(planes,selfKey,cycle)
    local choices={}
    for _,plane in planes do
        if plane.Name~=selfKey and plane:GetAttribute("State")=="FLYING" and not plane:GetAttribute("InHand") then
            table.insert(choices,plane)
        end
    end
    if #choices>0 then
        table.sort(choices,function(a,b) return a.Name<b.Name end)
        local distinct,seen={},{}
        for _,plane in choices do
            local style=printFor(plane:GetAttribute("Skin"),plane:GetAttribute("Team"))
            if not seen[style.id] then
                seen[style.id]=true
                table.insert(distinct,style)
            end
        end
        return distinct[cycle%#distinct+1],false
    end
    local row=samples[cycle%#samples+1]
    return printFor(row[1],row[2]),true
end
local function ink(item,print)
    if item.ink==print.id then return end
    item.ink=print.id
    for id,p in item.paperUV do
        local x,y=p.X*1024,p.Y*1024
        local accent=y>750
        if accent then y=(y-772)/.32 end
        if print.team then
            local blue=print.team=="team:2" or (print.team~="team:1" and x>=365.634)
            x=(if blue then 422 else 282)+(x-365.634)*7.4/40.42
            y=917+(y-400.25)*10/40.42
            if accent then x,y=944,890 end
        elseif print.atlas then
            -- A shaped skin's own material, sampled as printed paper.
            x,y=512+(x-365.634)*.76,512+(y-400.25)*.76
        end
        item.mesh:SetUV(id,Vector2.new(x/1024,y/1024))
    end
    item.sheet.TextureID=print.texture
    item.sheet:SetAttribute("Print",print.id)
end
local function smooth(x)
    x=math.clamp(x,0,1)
    return x*x*(3-2*x)
end

-- Two independent chips per original strip. The two quads between
-- them have zero width at BOTH ends, so they can never draw a bridge.
local function fragment(v,lane)
    local row=math.clamp(math.round(v.z*10),0,10)
    local index=lane*2+(if row>5 then 2 else 1)
    local edge=if v.x-lane>.42 then 1 else -1
    local t=math.clamp((if row>5 then row-6 else row)/4,0,1)
    local seed=index*2.399963
    -- Triangle fans end at a common point to separate adjacent pieces.
    -- Square off the shoulders instead of tapering every scrap like a leaf.
    local width=.125+.085*(.5+.5*math.cos(seed*3))
    local length=.9+.43*math.sin(seed*1.7)
    local x,y,z=0,0,(t-.5)*length
    if t>0 and t<1 then
        x=edge*width
        if t==.5 then
            x*=if edge==1 then .83 else 1
            y=width*(.65+.42*math.sin(seed))
            z=length*(.055*edge-.075)
        else
            z=length*((t-.5)*1.78+edge*.055*math.sin(seed))
        end
    end
    v.chip=index
    v.shape=V(x,y,z)
    -- A torn dart wing with a diagonal folded ridge on unprinted paper.
    if index%4==1 then
        local span=if t==1 then 0 else t*1.09
        local reach=if edge==1 then span else -.18*span
        local height=if t==.5 then .24 else -.09*reach
        v.wing=V(reach-.28,height,(t-.5)*1.68-.33*reach)
    end
end

-- One phase drives the teeth and both optional feeds, even at low FPS.
local function loadPaper(name,parent)
    local mesh=assert(assets:CreateEditableMeshAsync(Content.fromUri(library[name]),{FixedSize=true}),"Paper mesh unavailable: "..name)
    for _,id in mesh:GetNormals() do mesh:ResetNormal(id) end
    local sheet=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    sheet.Name=name
    sheet.TextureID=stock
    sheet.Material=Enum.Material.SmoothPlastic
    sheet.CanCollide=false sheet.CanTouch=false sheet.CanQuery=false sheet.Anchored=true
    sheet.Color=Color3.new(1,1,1)
    sheet.DoubleSided=true
    sheet.Parent=parent
    local paperUV={}
    for _,id in mesh:GetUVs() do paperUV[id]=mesh:GetUV(id) end
    local bend={}
    local paperCenter=V(unpack(data.parts[name].center))
    for _,id in mesh:GetVertices() do
        local pt=mesh:GetPosition(id)+paperCenter
        local edge=math.abs(pt.X)
        local sign=if pt.X>0 then 1 else -1
        local bite=if edge<.125 or (edge>.375 and edge<.625) then 0 elseif edge<.375 then sign else -sign
        local v={id=id,x=pt.X,h=pt.Y,z=pt.Z,cut=bite}
        local lane=math.floor(pt.X+.03)
        if name=="TrailSample" then fragment(v,lane) end
        table.insert(bend,v)
    end
    return {mesh=mesh,sheet=sheet,points=bend,paperUV=paperUV}
end
local axle=-.317
local alignment=C(0,axle,0)*R(0,0,.092)
local cutRadius=.49
local contact=math.asin(.42/cutRadius)
local meet=axle+cutRadius*math.cos(contact)

-- The nose stays in the nip. Roll the folded wings over the crown of the
-- cutter, then split adjacent strips toward opposite sides of the throat.
local function route(item,tick,center,mirror)
    local scrap=center<0
    local phase=tick/period
    local bite=phase*math.pi*16
    local open=smooth(phase/.088)
    local consumed=.10+phase*(.76+1.65*phase)-.024*math.sin(bite)
    local mesh=item.mesh
    for _,v in item.points do
        local lane=if center%1==0 then v.cut else -v.cut
        local s=v.z-consumed+.046*lane*math.sin(bite)
        local x,y,z=v.x,0,0
        if s>=0 then
            -- Fold up from inside the teeth. There is no trajectory across the wing.
            local arc=math.min(.78,s*open*(if scrap then .39 else .54))
            local a=contact-arc/cutRadius
            local ridge=smooth(arc/.44)
            local radius=cutRadius+ridge*(.74*v.h+.032*lane*math.cos(bite))
            y=axle+radius*math.cos(a)
            z=.42-radius*math.sin(a)
            if not scrap then z=-z end
        else
            local d=-s
            local bend=math.min(math.pi*.5,math.max(0,d-.61)/.28)
            local travel=math.max(0,d-.61-.28*math.pi*.5)
            -- Turn inward below the blades, into the sealed return channel.
            y=meet-math.min(d,.61)-.28*math.sin(bend)
            z=lane*.084*smooth(d/.18)
            z-=.28*(1-math.cos(bend))+math.min(.48,travel)*.87
            x+=math.min(.48,travel)*.49
        end
        if mirror then x=2*v.x-x end
        mesh:SetPosition(v.id,V(x,y,z))
    end
    item.pose=if mirror then C(0,axle,0)*R(0,0,-.092)*C(-center,-axle,0) else alignment*C(center,-axle,0)
    item.sheet.Transparency=if phase==0 or consumed>2.25 then 1 else 0
end

-- The trail uses the same nozzle and recipe in Looks and in flight.
-- Each bit travels with the exhaust briefly, then spins out into the wake.
local prints=setmetatable({},{__mode="k"})
local function motion()
    local path,poses={},{}
    local scale=1
    local function track(cf,dt,size)
        scale=size
        if not path[1] or dt>.23 or (path[1].Position-cf.Position).Magnitude>27*scale then table.clear(path) end
        if not path[1] or (cf.Position-path[1].Position).Magnitude>.48*scale then
            table.insert(path,1,cf)
            path[60]=nil
        end
        local inverse,prev,walked,index=cf:Inverse(),cf,0,1
        for j=0,24 do
            local wanted=scale*j
            while path[index] and walked+(prev.Position-path[index].Position).Magnitude<=wanted do
                walked+=(prev.Position-path[index].Position).Magnitude
                prev=path[index]
                index+=1
            end
            local nextCF=path[index]
            local pose=if nextCF then prev:Lerp(nextCF,(wanted-walked)/math.max(.00001,(prev.Position-nextCF.Position).Magnitude))
                else prev*C(0,0,wanted-walked)
            poses[j]=inverse*pose
        end
    end
    local function draw(side,time,mouth,old)
        local item=if old then side.previous else side.plume
        if old and (not side.changed or time-side.changed>1.1) then item.sheet.Transparency=1 return end
        local sign=side.side
        local frames=side.frames
        if not frames then frames={} side.frames=frames end
        local any=false
        local plain=not item.ink
        for j=1,18 do
            local seed=j*2.399963+sign*1.07
            local life=.81+.20*math.sin(seed*2.1)
            local age=(time/life+seed*.618)%1
            local born=time-age*life
            local prior=side.changed~=nil and born<side.changed
            if prior~=old then frames[j]=nil continue end
            -- Fast ejection, then drag. Vary the launch direction each cycle.
            local phase=seed+math.floor(time/life+seed*.618)*1.77
            local a=age*(1.72-.72*age)
            local z=.32+a*(17.6+3.1*math.sin(seed))
            local k=math.floor(z)
            local bend=poses[k]:Lerp(poses[k+1],z-k)
            local spin=phase+sign*(a*3.8+age*2.6)*(if plain then .72 else 1)
            local spread=.14+a*(1.15+1.0*math.cos(seed*1.3))+age*age*2.45
            local x=sign*.32+spread*math.cos(spin)+a*.74*math.sin(phase)
            local y=.72*spread*math.sin(spin)+a*.59*math.cos(phase*3)-2.5*age*age
            frames[j]=bend*C(x*scale,y*scale,0)*R(phase+age*(6+3*math.cos(seed)),age*4.8,spin+age*8)
            side.sizes[j]=scale*smooth(age*28)*(1-smooth((age-.64)/.36))*(1+.27*math.sin(phase))
            any=true
        end
        item.sheet.Transparency=if any then 0 else 1
        if not any then return end
        item.sheet.CFrame=mouth
        for _,v in item.points do
            local frame=frames[v.chip]
            local shape=if plain and v.wing then v.wing else v.shape
            item.mesh:SetPosition(v.id,if frame then frame*(shape*side.sizes[v.chip]) else Vector3.zero)
        end
    end
    return track,draw
end

local function startTrail(state,plane)
    local track,draw=motion()
    local sides={}
    local last,closed
    local function release(item)
        if item then item.sheet:Destroy() item.mesh:Destroy() end
    end
    function state.closePaper()
        if closed then return end
        closed=true
        for _,s in sides do release(s.plume) release(s.previous) end
        table.clear(sides)
    end
    local function prepare(s,old)
        local ok,item=pcall(loadPaper,"TrailSample",nil)
        if not ok then
            if not closed then warn("Paper Scraps: "..tostring(item)) end
            return
        end
        if closed or not state.anchor.Parent then release(item) return end
        item.sheet.TextureID=""
        item.sheet.Color=Color3.fromRGB(253,251,241)
        item.sheet.CastShadow=false
        item.sheet:SetAttribute("Print","Plain")
        item.sheet.Transparency=1
        item.sheet.Parent=state.anchor
        if old then s.previous=item else s.plume=item end
    end
    function state.drawPaper(now,cf)
        local paired=plane and plane:GetAttribute("Skin")=="skin_ink"
        local current=paired and prints[plane]
        local scale=1
        if paired then
            local look=plane:FindFirstChild("Appearance")
            local body=look and look:FindFirstChild("Skin-body")
            if body then scale=body.Size.Z/data.hull.length end
        end
        if state.previewSpeed then scale*=.82 end
        track(cf,now-(last or now),scale)
        last=now
        for i,s in sides do
            if not s.plume then continue end
            local style=current and current[i]
            if style and s.plume.ink~=style.id then
                if s.previous and s.plume.ink then
                    s.plume,s.previous=s.previous,s.plume
                    s.changed=now
                end
                ink(s.plume,style)
                if not s.previous and not s.reserving then
                    s.reserving=true
                    task.defer(prepare,s,true)
                end
            elseif not paired and s.plume.ink then
                s.plume.ink=nil
                s.plume.sheet.TextureID=""
                s.plume.sheet:SetAttribute("Print","Plain")
                release(s.previous)
                s.previous,s.changed,s.reserving=nil,nil,nil
            end
            draw(s,now,cf,false)
            if s.previous then draw(s,now,cf,true) end
        end
    end
    task.defer(function()
        for i,sign in {-1,1} do
            if closed then return end
            local side={side=sign,sizes={}}
            sides[i]=side
            prepare(side,false)
        end
    end)
end

local function finish(part)
    local surface=script:FindFirstChild("ShredderMaterial")
    if surface then
        part.TextureID=""
        surface:Clone().Parent=part
    else
        part.TextureID=stock
    end
end

return {motion=motion,startTrail=startTrail,prints=prints,data=data,library=library,stock=stock,finish=finish,rate=rate,period=period,exitDelay=exitDelay,alignment=alignment,
    creditedPrint=creditedPrint,pick=pick,printFor=printFor,ink=ink,loadPaper=loadPaper,smooth=smooth,route=route}
