-- Shared by the wing study and the local full-aircraft rehearsal.
local assets=game:GetService("AssetService")
local root=game.ReplicatedStorage.FlyFightPaper
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local library=SHREDDER_MESHES
local stock=SHREDDER_STOCK
local data=game:GetService("HttpService"):JSONDecode([==[SHREDDER_INDEX]==])
local period,rate=4.15,1.18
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
        table.insert(bend,{id=id,x=pt.X,h=pt.Y,z=pt.Z,cut=bite})
    end
    return {mesh=mesh,sheet=sheet,points=bend,paperUV=paperUV}
end
local axle=-.317
local alignment=C(0,axle,0)*R(0,0,.092)
local cutRadius=.49
local contact=math.asin(.42/cutRadius)
local meet=axle+cutRadius*math.cos(contact)
local ramp=.36
local function smooth(x)
    x=math.clamp(x,0,1)
    return x*x*(3-2*x)
end
local function route(item,tick,center,mirror)
    local enter=1-smooth(tick/.92)
    local feed=math.max(0,tick-1.34)*rate-math.max(0,1.34-tick)*.78
    local mesh=item.mesh
    local approach=if center<0 then .63 else ramp
    local contactLength=(contact-approach)*cutRadius
    for _,v in item.points do
        local s=v.z-feed
        local x,y,z=v.x,0,0
        if s>=0 then
            local a=contact-math.min(s,contactLength)/cutRadius
            local d=math.max(0,s-contactLength)
            local h=smooth(s/.54)*v.h
            y=axle+(cutRadius+h)*math.cos(a)+d*math.sin(approach)
            z=.42-(cutRadius+h)*math.sin(a)+d*math.cos(approach)
            y+=enter*(.44+v.z*.22)
            x-=enter*(.30+v.z*.17)
        else
            local d=-s
            local bend=math.min(math.pi*.5,math.max(0,d-.61)/.28)
            local travel=math.max(0,d-.61-.28*math.pi*.5)
            -- Turn inward below the blades, into the sealed return channel.
            -- Retire each length as it passes the internal transfer point.
            y=meet-math.min(d,.61)-.28*math.sin(bend)
            z=v.cut*(if center%1==0 then .084 else -.084)*smooth(d/.18)
            z-=.28*(1-math.cos(bend))+math.min(.48,travel)*.87
            x+=math.min(.48,travel)*.49
        end
        if mirror then x=2*v.x-x end
        mesh:SetPosition(v.id,V(x,y,z))
    end
    item.pose=if mirror then C(0,axle,0)*R(0,0,-.092)*C(-center,-axle,0) else alignment*C(center,-axle,0)
    item.sheet.Transparency=math.max(1-smooth(tick/.3),smooth((tick-3.89)/.25))
end

return {data=data,library=library,stock=stock,rate=rate,period=period,alignment=alignment,
    pick=pick,printFor=printFor,ink=ink,loadPaper=loadPaper,smooth=smooth,route=route}
