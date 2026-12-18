-- Rigid toy mechanics in units of one box width. No assets per skin or physics joints.
local Jack={needsPlane=true}
local W,pi=8.4,math.pi
local V,R=Vector3.new,CFrame.Angles
local function at(x,y,z) return CFrame.new(x*W,y*W,z*W) end
local function ease(t,a,b)
    local s=math.clamp((t-a)/(b-a),0,1)
    return s*s*(3-2*s)
end
local red,blue,gold,yellow=Color3.fromHex("F51F33"),Color3.fromHex("114BCB"),Color3.fromHex("F7A51D"),Color3.fromHex("FFDA16")
local steel,ink=Color3.fromHex("BECDE5"),Color3.fromHex("421907")
local metal,wood=Enum.Material.Metal,Enum.Material.Wood
local ball,cyl=Enum.PartType.Ball,Enum.PartType.Cylinder
local function part(v,key,col,size,shape,mat)
    local p=props.take(key,nil,v.group,shape=="wedge" and "WedgePart" or "Part")
    if p:IsA("Part") then p.Shape=shape or Enum.PartType.Block end
    p.Size=size*W
    p.Color=col
    p.Material=mat or Enum.Material.SmoothPlastic
    p.Reflectance=if mat==metal then .19 else .025
    table.insert(v.list,p)
    return p
end
local function add(rig,p,offset)
    table.insert(rig,{p,offset})
end
local function pose(rig,base)
    for _,pair in rig do pair[1].CFrame=base*pair[2] end
end
local function star(v,rig,cf,r)
    add(rig,part(v,"Medallion",yellow,V(.22,1,1)*r,cyl),cf*R(0,pi/2,0))
    for j=0,4 do
        for sign=-1,1,2 do
            local f=cf*R(0,0,j*pi*.4)*at(.16*r*sign,.68*r,0)*R(0,-sign*pi/2,0)
            add(rig,part(v,"Point",sign==1 and yellow or Color3.fromHex("FFC213"),V(.20,.67,.32)*r,"wedge"),f)
        end
    end
end
-- The classroom uses this grain across an entire desk. The same paint needs
-- its own scale here, without changing the shared room material.
local grain
function Jack.prepare()
    local materials=game:GetService("MaterialService")
    local source=materials:FindFirstChild("FFP Wood")
    if source and source:IsA("MaterialVariant") and source.BaseMaterial==wood then
        grain=source:Clone()
        grain.Name="JackPaint"..game:GetService("HttpService"):GenerateGUID(false)
        grain.StudsPerTile=1.38*W
        grain.Parent=materials
    end
end
function Jack.release()
    if grain then grain:Destroy() grain=nil end
end
local navy=Color3.fromHex("061942")
local function timber(v,key,col,size)
    local p=part(v,key,col,size,nil,wood)
    p.MaterialVariant=if grain then grain.Name else ""
    return p
end
local function panel(v,n)
    local rig={}
    local h=n==5 and 1 or .82
    local trim=not v.cheap or n==1 or n==5
    local showFront=n==1 or n==2 or n==5
    local inset=not v.cheap and showFront
    add(rig,timber(v,"Paint",inset and navy or blue,V(.945,h-.035,.046)),at(0,h/2,0))
    if inset then
        -- Three painted boards set back inside the red rails. Leave the
        -- darker backing visible in the joints and along the routed edge.
        for j=-1,1 do
            local pitch=(h-.197)/3
            local tint=if j==0 then Color3.fromHex("1859CB") elseif j<0 then Color3.fromHex("154CBC") else Color3.fromHex("2065D9")
            local face=timber(v,"Slat",tint,V(.811,pitch-.009,.018))
            add(rig,face,at(0,h/2+j*pitch,.031))
        end
        if n==5 then
            add(rig,timber(v,"Lining",blue,V(.805,h-.20,.015)),at(0,h/2,-.03))
        end
    end
    if trim then
        for side=-1,1,2 do
            add(rig,timber(v,"Rails",red,V(.08,h-.142,.106)),at(.46*side,h/2,0))
            add(rig,timber(v,"Rails",red,V(1,.08,.108)),at(0,h/2+side*(h/2-.04),0))
            if not v.cheap and showFront then
                local edge=h/2+side*(h/2-.04)
                add(rig,part(v,"Bead",Color3.fromHex("FA3841"),V(.982,.056,.056),cyl),at(0,edge,.038))
                for x=-1,1,2 do
                    add(rig,part(v,"Stud",gold,V(.047,.047,.047),ball,metal),at(.455*x,edge,.064))
                end
            end
        end
    end
    if n==1 then star(v,rig,at(0,h/2,.067),.284) end
    if n==5 then
        for sign=-1,1,2 do
            add(rig,part(v,"Hinge",gold,V(.184,.082,.082),cyl,metal),at(sign*.31,.005,-.04))
            add(rig,part(v,"Brass",gold,V(.16,.09,.014),nil,metal),at(sign*.31,.08,-.05))
        end
    end
    return rig
end
local function box(v)
    v.panels={}
    for i=1,5 do v.panels[i]=panel(v,i) end
    v.base=timber(v,"Base",red,V(1,.065,1))
    if not v.cheap then
        v.rays={}
        for i=1,6 do
            v.rays[i]=part(v,"Strike",i%3==2 and Color3.fromHex("FFF9BC") or yellow,V(.05,.18,.025),nil,Enum.Material.Neon)
        end
        v.flash=Instance.new("PointLight")
        v.flash.Enabled=false
        v.flash.Color=Color3.fromHex("FFB642")
        v.flash.Range=1.68*W
        v.flash.Parent=v.base
    end
    for _,panelRig in v.panels do
        for _,pair in panelRig do pair[1].Transparency=1 end
    end
    v.handle={}
    for _,d in {{.03,.065,.26},{.136,.19,.068}} do
        add(v.handle,part(v,"Hub",gold,V(d[2],d[3],d[3]),cyl,metal),at(d[1],0,0))
    end
    add(v.handle,part(v,"Lever",gold,V(.061,.3,.061),nil,metal),at(.219,.145,0))
    add(v.handle,part(v,"Hub",gold,V(.205,.063,.063),cyl,metal),at(.30,.29,0))
    add(v.handle,part(v,"Knob",red,V(.28,.28,.28),ball),at(.453,.29,0))
    if not v.cheap then
        for i=1,4 do
            add(v.handle,part(v,"Rivet",ink,V(.009,.026,.026),cyl,metal),R(i*pi/2,0,0)*at(.064,.092,0))
        end
    end
end
-- The camera reads the same damped rebounds that move the toy.
local slam,latched,pop=.65,.785,1.65
local function recoil(t,hz,decay)
    if t<=0 or t>.42 then return 0 end
    return math.exp(-decay*t)*math.sin(t*hz)
end
local function accents(v,t)
    if not v.rays then return end
    local opening=t>=pop
    local phase=math.clamp((t-(opening and pop or slam))/(opening and .255 or .20),0,1)
    local fade=1-ease(phase,.41,1)
    local arc=math.sin(pi*phase)^.59
    v.flash.Brightness=(opening and 4 or 1.5)*arc*fade
    v.flash.Enabled=v.flash.Brightness>.01
    for i,p in v.rays do
        local side=i<=3 and -1 or 1
        local j=(i-1)%3-1
        local theta=-side*(.91+j*.45)
        local len=(j==0 and .31 or .19)*arc
        p.Size=V(.055,.015+len,.028)*W
        p.Transparency=if phase<=0 then 1 else 1-fade
        p.CFrame=v.baseCF*at(side*.49,opening and .86 or .74,.39)
            *R(0,0,theta)*at(0,.1+.44*phase+len/2,0)
    end
end
local function wind(v,t)
    local turn=ease(t,.92,1.48)
    local hit=recoil(t-slam,51,12)
    local snap=recoil(t-latched,64,20)
    local jump=recoil(t-pop,30,8)
    local tension=ease(t,1.46,1.62)*(1-ease(t,pop,pop+.06))
    local load=ease(t,.39,slam)
    local opening=ease(t,pop,pop+.135)
    local kick=.042*math.sin(6*pi*turn)+.112*hit-.075*snap+.13*jump
    local frame=v.baseCF*at(0,.074*math.abs(hit)+.091*math.abs(jump),0)
        *R(.04*hit-.115*jump,-.52-.06*load,kick+.052*opening-.04*tension)
    v.base.CFrame=frame
    -- From flat to vertical with accelerating contact, then a short physical rebound.
    local pack=ease(t,.045,.16)
    if not v.unfolded then
        for _,panelRig in v.panels do
            for _,pair in panelRig do pair[1].Transparency=1-pack end
        end
        v.unfolded=pack>=1
    end
    for i=1,4 do
        local delay=(i%2==0 and .033 or 0)
        local endAt=slam-delay
        local f=math.clamp((t-.37)/(endAt-.37),0,1)
        local angle=(1-f*f)*pi/2+.154*math.max(0,recoil(t-endAt,48,17))
        local wall=frame*R(0,(i-1)*pi/2,0)*at(0,.028-.126*(1-pack),.462)*R(angle,0,0)
        pose(v.panels[i],wall)
        if i==3 then
            local close=math.clamp((t-slam)/(latched-slam),0,1)
            local open=(1-close^2)*pi/2+.16*math.max(0,snap)+math.rad(112)*opening
                +.37*recoil(t-pop-.135,31,9)+.035*tension
            pose(v.panels[5],wall*at(0,.825,0)*R(open-pi/2,0,0))
        end
    end
    local show=ease(t,.69,.812)
    for _,pair in v.handle do pair[1].Transparency=if show==0 then 1 else 0 end
    pose(v.handle,frame*at(.50-(1-show)*.61,.423,0)*R(2*pi*turn-.48,0,0))
    v.kick=hit+.55*snap-1.18*recoil(t-pop,46,12)
    accents(v,t)
    return frame
end

-- Fractions of the dressed hull bounds. Nose height, crown station, crown
-- seating height and rear spring socket. Prints share the paper pattern.
local fits={
    paper={.52,.52,.665,.82},
    bumblebee={.44,.42,.83,.82}, crystal_jet={.42,.43,.77,.84},
    dragon={.49,.36,.76,.81}, hot_rod={.34,.47,.74,.8},
    mech={.47,.40,.78,.81}, ninja={.48,.48,.73,.82},
    noob_blade={.34,.50,.91,.79}, origami_crane={.23,.36,.48,.73},
    phantom={.45,.35,.78,.70}, pirate={.38,.49,.87,.8},
    pixel_invader={.45,.41,.75,.81}, race_car={.31,.44,.73,.81},
    rocket={.53,.44,.86,.83}, shark_jet={.45,.40,.77,.82},
    stealth={.46,.39,.73,.8}, toybox_cursed_plush={.39,.46,.89,.77},
    toybox_wind_up_rex={.28,.38,.73,.77}, ufo={.37,.38,.76,.81},
}
function Jack.keep(p)
    local name=p.Name
    return p.Transparency<1 and not (name:match("^Mount") or name:match("^SkinMount") or name:match("^Skin%-gun")
        or name:match("^Skin%-orb") or name:match("^SkinBooster") or name:match("^Skin%-Paw"))
end
local function costume(v,model,cf,parts)
    local min,max=V(1,1,1)*1e4,V(-1,-1,-1)*1e4
    local ship=Instance.new("Model")
    ship.Name="Pilot"
    ship.Parent=v.group
    v.ship=ship
    for _,p in parts do
        local c=cf:ToObjectSpace(p.CFrame)
        local h=p.Size*.5
        local radius=c.XVector:Abs()*h.X+c.YVector:Abs()*h.Y+c.ZVector:Abs()*h.Z
        min=min:Min(c.Position-radius)
        max=max:Max(c.Position+radius)
        p.Parent=ship
    end
    if min.X>max.X then return false end
    local mid=(min+max)*.5
    ship.WorldPivot=cf*CFrame.new(mid)
    v.scale=1.91*W/math.max(max.X-min.X,max.Z-min.Z,.1)
    local f=fits[model:GetAttribute("Skin")] or fits.paper
    local h,d=(max.Y-min.Y)*v.scale/W,(max.Z-min.Z)*v.scale/W
    v.tip=at(0,h*(f[1]-.5),-d*.5)
    v.cap=at(0,h*(f[3]-.5)-.02,d*(f[2]-.5))
    v.socket=at(0,-.05,d*(f[4]-.5))
    v.mount=cf*CFrame.new(mid)
    return true
end
local function beam(p,a,b,diam)
    local diff=b-a
    local x=diff.Unit
    local y=if math.abs(x.Y)<.96 then Vector3.yAxis else Vector3.zAxis
    local z=x:Cross(y).Unit
    p.CFrame=CFrame.fromMatrix((a+b)*.5,x,z:Cross(x),z)
    p.Size=V(diff.Magnitude+diam*.36,diam,diam)
end
local function reveal(v)
    v.coils={}
    for i=1,v.cheap and 26 or 55 do
        v.coils[i]=part(v,"Wire",steel,V(.08,.07,.07),cyl,metal)
    end
    v.nose=part(v,"Cherry",red,V(.305,.305,.305),ball)
    v.band=part(v,"Band",yellow,V(.103,.82,.82),cyl)
    v.hat={}
    for side=-1,1,2 do
        local lobe={}
        v.hat[side]=lobe
        local n=v.cheap and 4 or 9
        for j=1,n do
            local w=1-(j-1)/n
            local r=.04+.44*w^.85
            lobe[j]=part(v,"Velvet",side<0 and red or yellow,V(r,.33*w+.155,r*.92),ball,Enum.Material.SmoothPlastic)
        end
        lobe.bell=part(v,"Bell",gold,V(.244,.244,.244),ball,metal)
        if not v.cheap then
            lobe.lip=part(v,"Band",yellow,V(.267,.045,.267),ball,metal)
            lobe.hole=part(v,"Slot",ink,V(.039,.041,.026),ball)
            lobe.slit=part(v,"Seam",ink,V(.014,.073,.016))
        end
    end
    v.sprinkles={}
    if v.cheap then return end
    for i=1,12 do
        local rig={}
        if i>10 then star(v,rig,CFrame.identity,.15)
        else
            add(rig,part(v,"Ticket",({yellow,red,blue})[1+i%3],V(.09,.169,.014)),CFrame.identity)
        end
        table.insert(v.sprinkles,rig)
    end
end
local function dress(v,plane,t)
    v.nose.CFrame=plane*v.tip
    local cap=plane*v.cap*R(0,-pi/2,0)
    v.band.CFrame=cap*R(0,0,pi/2)
    for side,lobe in v.hat do
        local sway=.14*math.exp(-3*t)*math.sin(17*t+side*.7)
        local function point(u)
            return V(side*(.155+.54*u),.15+1.3*u-1.17*u*u+sway*u*u,.024*u)
        end
        for i=1,#lobe do
            local u=(i-1)/(#lobe-.52)
            lobe[i].CFrame=cap*CFrame.new(point(u)*W)*R(0,0,-side*math.atan2(.54,1.22-2.2*u))
        end
        local bell=cap*CFrame.new(point(1)*W)*R(0,0,side*.28+sway)*at(0,-.043,0)
        lobe.bell.CFrame=bell
        if lobe.lip then
            lobe.lip.CFrame=bell
            lobe.hole.CFrame=bell*at(0,-.043,.115)
            lobe.slit.CFrame=bell*at(0,-.078,.092)*R(-.7,0,0)
        end
    end
end
local function coil(v,frame,plane)
    local a=(frame*at(0,.19,0)).Position
    local b=(plane*v.socket).Position
    local control=a+V(0,math.max(.35*W,b.Y-a.Y),0)
    local prior
    for i=0,#v.coils do
        local u=i/#v.coils
        local center=a:Lerp(control,u):Lerp(control:Lerp(b,u),u)
        local theta=u*pi*(v.cheap and 8 or 10)
        local axis=(control-a):Lerp(b-control,u)
        local cross=axis:Cross(v.stage.ZVector)
        local radial=cross.Magnitude>.001 and cross.Unit or v.stage.XVector
        local p=center+((v.stage.ZVector+Vector3.yAxis*.44-v.stage.XVector*.41)*math.cos(theta)+radial*math.sin(theta))*(.17*W)
        if prior then beam(v.coils[i],prior,p,.078*W) end
        prior=p
    end
end

local cues={
    {0,"land",.65,1.3},{.35,"aPlusFlap",.44,1.2},
    {slam-.033,"chestKnock",1.42,1.16},{slam,"comboSlam",.55,1.15},
    {latched,"chestKnock",1.3,.84},{latched,"chestMetal",1.25,1.08},
    {.97,"labClick",1,1},{1.10,"labClick",1,1.14},{1.19,"labClick",1,1.25},
    {1.28,"labClick",1,1.38},{1.43,"labClick",1,1.51},
    {1.49,"purchase",.92,1.36},{pop,"gumPop",.48,1.24},{pop,"old_crayon",1,1.05},
}
-- Swept space in box widths. The unfolded cross, raised lid, handle and
-- extended pilot occupy different heights. Reserve the room once per fold.
local volumes={
    {V(.14,.05,-.25),V(3.74,.86,3.94)},
    {V(.10,.99,-.24),V(2.36,2.52,2.42)},
    {V(-1.55,1.56,.25),V(3.62,2.34,2.88)},
}
local function home(stage)
    local test=OverlapParams.new()
    test.FilterType=Enum.RaycastFilterType.Include
    test.FilterDescendantsInstances=solid.FilterDescendantsInstances
    test.RespectCanCollide=true
    test.MaxParts=1
    local base=stage*at(0,-.83,0)
    local function clear(frame)
        for _,zone in volumes do
            if #workspace:GetPartBoundsInBox(frame*CFrame.new(zone[1]*W),zone[2]*W,test)>0 then return false end
        end
        return true
    end
    local function angled(yaw)
        return base*R(-.105,yaw,.18)
    end
    if clear(angled(0)) then return angled(0) end

    -- Project each volume onto the surface normal. At a corner both walls
    -- matter. Aiming the lid away saves more space than a fixed offset.
    local hits={}
    for _,axis in {stage.ZVector,stage.XVector,Vector3.yAxis} do
        for sign=-1,1,2 do
            local dir=axis*sign
            local hit=workspace:Raycast(stage.Position-dir*1.5,dir*(W*3.6+1.5),solid)
            if hit then table.insert(hits,hit) end
        end
    end
    local best,cost,unblocked=nil,math.huge,false
    for _,yaw in {0,.255,-.255} do
        local frame=angled(yaw)
        for pass=1,2 do
            for _,hit in hits do
                local normal=frame:VectorToObjectSpace(hit.Normal)
                local required=0
                for _,zone in volumes do
                    local reach=normal:Abs():Dot(zone[2])*.5-normal:Dot(zone[1])
                    required=math.max(required,reach*W+.22-(frame.Position-hit.Position):Dot(hit.Normal))
                end
                frame+=hit.Normal*required
            end
        end
        local shift=(frame.Position-base.Position).Magnitude
        local valid=clear(frame)
        local score=shift+math.abs(yaw)+(if valid then 0 else 100)
        if score<cost then best,cost,unblocked=frame,score,valid end
    end
    if unblocked then return best end
    -- Corner of an overhang missed by the center rays. Try the incoming
    -- flight path first, then the two sides of it. Keep the move local.
    for _,step in {.55,1.15,2.05} do
        for _,dir in {V(0,0,1),V(0,1,0),V(1,0,0),V(-1,0,0),V(0,-1,0),V(0,0,-1)} do
            local delta=stage:VectorToWorldSpace(dir*W*step)
            if clear(best+delta) and not workspace:Raycast(best.Position+Vector3.yAxis*W,delta,solid) then
                return best+delta
            end
        end
    end
    return best
end
local function drift(v,t)
    local phase=t*2.25
    local lift=.067*math.sin(phase+.15)
    local yaw=.116*math.sin(phase-.57)
    local tilt=.081*math.cos(phase+.12)
    v.baseCF=v.home*at(.05*math.sin(phase),lift,.043*math.cos(phase))
        *R(.069*math.sin(phase+.57),yaw,tilt)
end
function Jack.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder")
    group.Name="JackInTheBox"
    group.Parent=parent
    local now=os.clock()
    local camera=workspace.CurrentCamera
    local look=if camera then camera.CFrame.LookVector else cf.LookVector
    local dir=V(look.X,0,look.Z)
    if dir.Magnitude<.05 then dir=-Vector3.zAxis end
    local stage=CFrame.lookAt(cf.Position,cf.Position+dir.Unit)
    local v={stage=stage,home=home(stage),group=group,cf=cf,start=now,list={},cheap=cheap,cue=1}
    model:SetAttribute("FoldVisualStart",now)
    if not costume(v,model,cf,parts) then v.empty=true return v end
    box(v)
    Jack.advance(model,v,now)
    return v
end
function Jack.finish(model,v)
    if v.flash then v.flash:Destroy() end
    for _,p in v.list do props.put(p) end
    v.ship:Destroy()
    v.group:Destroy()
end
function Jack.advance(model,v,now)
    local t=now-v.start
    if v.empty or t>=2.80 or not model.Parent then
        Jack.finish(model,v)
        return true
    end
    while cues[v.cue] and t>=cues[v.cue][1] do
        local q=cues[v.cue]
        if (not v.cheap or model.Name==myId) and t-q[1]<.14 then
            local snd=require(script.Parent.Audio).play(q[2],v.cf.Position,155,nil,q[4])
            if snd then snd.Volume*=q[3] end
        end
        v.cue+=1
    end
    drift(v,t)
    local frame=wind(v,t)
    local pull=ease(t,pop,pop+.41)
    -- Leave headroom for the hinged lid and get ahead of the first spring bounce.
    local headroom=.72+.16*ease(t,.30,.58)-.30*ease(t,.68,.91)
        +.63*ease(t,1.51,1.81)+.19*(ease(t,1.67,1.89)-ease(t,1.97,2.32))
    remains[model]=(v.home*at(-.89*pull,headroom,0)).Position
    if t<pop+.06 then
        local pack=ease(t,.24,.596)
        local scale=1+(v.scale*.307-1)*pack
        if v.ship:GetScale()~=scale then v.ship:ScaleTo(scale) end
        local offset=v.home.Position-(v.stage*at(0,-.83,0)).Position
        local lifted=v.mount+offset*ease(t,0,.24)
        v.ship:PivotTo(lifted:Lerp(v.baseCF*at(0,.415,0)*R(0,pi*.5,0),pack))
        return
    end
    if not v.coils then reveal(v) end
    local u=t-pop-.06
    local rise=ease(u,0,.215)
    local out=ease(u,.024,.312)
    local bounce=math.max(0,u-.225)
    local swing=math.exp(-4.6*bounce)*math.sin(20*bounce)
    local scale=v.scale*(.307+.693*rise)
    if v.ship:GetScale()~=scale then v.ship:ScaleTo(scale) end
    local plane=v.baseCF*at(-1.91*out-.245*swing,.43+1.02*rise+.385*swing+.23*(rise-out),.25*out)
        *R(0,pi*.5+.22*out,0)*R(.035+.145*swing,0,.25*out)
    v.ship:PivotTo(plane)
    coil(v,frame,plane)
    dress(v,plane,u)
    for i,rig in v.sprinkles do
        local a=1-(1-math.min(1,u*1.77))^2
        local x=if i==11 then -.57 elseif i==12 then -2.37 else -.82+1.85*math.cos(i*2.4)
        local y=if i==11 then 2.19 elseif i==12 then .61 else 1.2+.92*math.sin(i*2.4)
        pose(rig,v.baseCF*at(x*a,.79+(y-.79)*a+1.1*a*(1-a)-math.max(0,u-.61)^2*2.3,.14+.24*math.sin(i))
            *R(.3*math.cos(i+u*9),.49*math.sin(i+u*5),i+u*(i>10 and 1 or 3)))
    end
end
return Jack
