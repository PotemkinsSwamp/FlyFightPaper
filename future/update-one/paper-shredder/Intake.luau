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
local Looks=require(root.Shared.LooksRules)
local shapes=require(root.Shared.SkinFit).shapes
local function printFor(skin,team)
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

-- Six of the existing nine strips can still be read as the two folded
-- halves of a dart. The cuts on adjoining pieces share a ragged edge.
local function cutFold(v,lane)
    local side=if lane<3 then -1 else 1
    local panel=lane%3
    local edge=panel+(if v.x-lane>.42 then 1 else 0)
    local t=math.clamp(math.round(v.z*10)/10,0,1)
    local z=(t-.5)*3.65
    local span=t*(1.78+.1*t)
    local x,y=0,.64*t
    if edge==1 then
        x,y=.31*t,-.16*t
    elseif edge==2 then
        x,y=span*(.60+.065*math.sin(42*t+side)),.04*t
    elseif edge==3 then
        x,y=span,.15*t
        z-=.40*t
    end
    if edge==0 then z-=.57*t end
    v.fold=V(side*x,y,z)
    v.panel=lane+1
end

-- The outer cut tears away first. Keep each folded half together as
-- it rolls, then let the two sides peel away from the center seam.
local function tear(frames,poses,scale,sign,time)
    local age=(time*.69+(if sign<0 then .25 else 0))%1
    local amount=smooth(age*10)*(1-smooth((age-.76)/.24))
    local split=smooth((age-.46)/.46)
    local travel=age*18
    local k=math.floor(travel/1.04)
    local root=poses[k]:Lerp(poses[k+1],travel/1.04-k)
        *C(sign*(.34+age*1.36)*scale,(-.34-1.22*age)*scale,0)
        *R(1.14+.22*math.sin(age*7),sign*(.38+age*.46),sign*(.18+age*.44))
    for half=0,1 do
        local side=if half==0 then -1 else 1
        local wing=root*C(side*(.014+split*1.75)*scale,side*.52*split*scale,0)
            *R(side*split*2.4,side*split*.86,-side*(.08+split*2.72))
        local peel=smooth((age-(if side==sign then .14 else .36))/.5)
        frames[half*3+1]=wing
        frames[half*3+2]=wing
        frames[half*3+3]=wing*C(side*peel*scale,-.65*peel*scale,peel*.8*scale)
            *R(.98*peel,side*peel*.63,side*peel*2.45)
    end
    return scale*amount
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
        if name=="TrailSample" and lane<6 then cutFold(v,lane) end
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

-- The developer's paired skin, the actual earned trail and its live Looks
-- preview share the same distance history and the same strips.
local function motion(shell)
    local scale=1
    -- A short, distance-sampled outlet history. Transport each cross-section
    -- down the actual flight path, including bank and changes of heading.
    local path={}
    local poses={}
    local frames={}
    local function track(cf,dt,size)
        scale=size
        if not path[1] or dt>.23 or (path[1].Position-cf.Position).Magnitude>27*scale then
            table.clear(path)
        end
        if not path[1] or (cf.Position-path[1].Position).Magnitude>.48*scale then
            table.insert(path,1,cf)
            if #path>70 then path[71]=nil end
        end
        local inverse=cf:Inverse()
        local prev=cf
        local walked,index=0,1
        for j=0,22 do
            local wanted=scale*j*1.04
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
    local function ribbons(side,time,mouth,old)
        local item=if old then side.previous else side.plume
        local advance=if side.changed then (time-side.changed)*17 else 24
        if old and advance>=22 then item.sheet.Transparency=1 return end
        local mesh=item.mesh
        local sign=side.side
        item.sheet.CFrame=mouth
        item.sheet.Transparency=0
        local foldSize=if not shell then tear(frames,poses,scale,sign,time) else 0
        for _,v in item.points do
            if not shell and v.fold then
                mesh:SetPosition(v.id,frames[v.panel]*(v.fold*foldSize))
                continue
            end
            local lane=math.floor(v.x+.03)
            if not shell then lane=(lane-6)*3+1 end
            local width=v.x-lane-.42
            local u=v.z
            local seed=lane*2.39996+sign*.82
            local wave=time*6.35+seed
            local reach=13.3+3.7*math.sin(seed)+1.1*math.cos(wave*.57)
            local d=u*reach
            local cut=1-smooth((u-.74)*3.9)
            local flake=not shell or lane==1 or lane==4 or lane==7
            local drift=0
            if flake then
                -- Plain paper breaks into loose, independently tumbling fragments.
                local age=(time*(.73+.15*math.sin(seed))+.317*lane+.12*sign)%1
                local length=if shell then .83+.71*math.cos(seed*.8) else 1.85+.62*math.cos(seed)
                d=age*18+(u-.5)*length
                drift=age*(if lane==1 then -2.32 elseif lane==7 then 2.32 else sign*1.56)
                cut=smooth(age*9)*(1-smooth((age-.77)*4.4))*(.75+.22*math.sin(u*16+seed))
            end
            if not shell then
                local edge=if lane%2==0 then u else 1-u
                cut*=1.6*(.09+.91*math.min(edge*1.45,1))*(1-.35*smooth((edge-.82)/.18))
            else
                -- A material change travels down the stream rather than
                -- recoloring strips that have already cleared the tail.
                local fresh=smooth((advance-d+.72)/1.44)
                cut*=if old then 1-fresh else fresh
            end
            local amp=math.min(1,math.max(0,d)*.29)
            local curl=(.64+.15*math.cos(seed))*d-wave*.89
            local offset=(lane-4)*.246+sign*.042
            local x=offset*(1+amp*.52)+amp*(.72*math.cos(curl*.82)+.44*math.sin(seed+.31*d))+drift
            local y=sign*.154+.08*math.sin(seed)+amp*(.69*math.sin(curl)+.47*math.cos(seed+.39*d))-.042*d
            if not shell then y+=.19*(1-math.abs(2*u-1))*math.cos(seed+wave) end
            local turn=.22*math.sin(seed)+amp*(1.26*math.sin(curl*.78)+.68*math.cos(seed))
            if flake then turn+=time*6+seed y+=drift*.43 end
            local w=width*(.396+amp*.18)*cut
            local z=math.max(-.22,d-.21)
            local k=math.max(0,math.floor(z/1.04))
            local p=V((x+w*math.cos(turn))*scale,(y+w*math.sin(turn))*scale,math.min(0,z)*scale)
            local bend=poses[k]:Lerp(poses[k+1],math.max(0,z/1.04-k))
            mesh:SetPosition(v.id,bend*p)
        end
    end
    return track,ribbons,function() table.clear(path) end
end

local function startPlain(state)
    local track,draw=motion(false)
    local sides={}
    local last
    local scale=if state.previewSpeed then .8 else 1
    local closed=false
    local function release(item)
        item.sheet:Destroy()
        item.mesh:Destroy()
    end
    function state.closePaper()
        if closed then return end
        closed=true
        for _,s in sides do release(s.plume) end
        table.clear(sides)
    end
    function state.drawPaper(now,cf)
        if not last or now-last>=1/30 then
            track(cf,now-(last or now),scale)
            last=now
            for i,s in sides do draw(s,now+(i-1)*period*.5,cf,false) end
        else
            for _,s in sides do s.plume.sheet.CFrame=cf end
        end
    end
    task.spawn(function()
        for _,sign in {-1,1} do
            if closed then return end
            local ok,item=pcall(loadPaper,"TrailSample",nil)
            if not ok then
                if not closed then warn("Paper Scraps: "..tostring(item)) end
                state.closePaper()
                return
            end
            if closed or not state.anchor.Parent then release(item) return end
            item.sheet.TextureID=""
            item.sheet.Color=Color3.fromRGB(249,246,235)
            item.sheet.CastShadow=false
            item.sheet:SetAttribute("Print","Plain")
            item.sheet.Transparency=1
            item.sheet.Parent=state.anchor
            table.insert(sides,{plume=item,side=sign})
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

return {motion=motion,startPlain=startPlain,data=data,library=library,stock=stock,finish=finish,rate=rate,period=period,exitDelay=exitDelay,alignment=alignment,
    pick=pick,printFor=printFor,ink=ink,loadPaper=loadPaper,smooth=smooth,route=route}
