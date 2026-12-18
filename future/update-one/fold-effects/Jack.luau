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
local function panel(v,n)
    local rig={}
    local h=n==5 and 1 or .82
    local trim=not v.cheap or n==1 or n==5
    add(rig,part(v,"Paint",blue,V(.945,h-.035,.055),nil,wood),at(0,h/2,0))
    if trim then
        for side=-1,1,2 do
            add(rig,part(v,"Rails",red,V(.08,h-.14,.091)),at(.46*side,h/2,0))
            add(rig,part(v,"Rails",red,V(1,.08,.092)),at(0,h/2+side*(h/2-.04),0))
            if not v.cheap then
                add(rig,part(v,"Bead",red,V(.982,.061,.061),cyl),at(0,h/2+side*(h/2-.04),.026))
            end
        end
    end
    if n==1 then star(v,rig,at(0,h/2,.055),.284) end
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
    v.base=part(v,"Base",red,V(1,.065,1))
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
local function wind(v,t)
    local windup=ease(t,.81,1.25)
    local kick=math.sin(6*pi*windup)*.052+math.sin(10*pi*ease(t,1.25,1.4))*.021
    local pop=ease(t,1.39,1.61)
    local frame=v.baseCF*R(0,-.52,kick+.055*pop)
    v.base.CFrame=frame
    for i=1,4 do
        local delay=(i%2==0 and .04 or 0)
        local fold=ease(t,.18+delay,.59+delay)
        local wall=frame*R(0,(i-1)*pi/2,0)*at(0,.028,.462)*R((1-fold)*pi/2,0,0)
        pose(v.panels[i],wall)
        if i==3 then
            local open=(1-ease(t,.60,.81))*pi/2+math.rad(112)*pop
            if t>1.61 then open+=.16*math.exp(-6*(t-1.61))*math.sin((t-1.61)*22) end
            pose(v.panels[5],wall*at(0,.825,0)*R(open-pi/2,0,0))
        end
    end
    local show=ease(t,.61,.79)
    for _,pair in v.handle do pair[1].Transparency=1-show end
    pose(v.handle,frame*at(.50-(1-show)*.65,.423,0)*R(2*pi*windup-.48,0,0))
    -- Shaft points out of the right panel. Crank turns in its YZ plane.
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

local cues={{.17,"aPlusFlap",.5,1.15},{.61,"kickLand",.66,1.2},{.8,"aPlusSlap",.52,1.1},
    {.87,"labClick",1,1},{.98,"labClick",1,1.16},{1.08,"labClick",1,1.38},{1.19,"labClick",1,1.5},
    {1.25,"purchase",.79,1.4},{1.4,"old_crayon",.84,1.06}}
function Jack.prepare() end
function Jack.release() end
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
    local ground=workspace:Raycast(cf.Position,-Vector3.yAxis*W,solid)
    local floorY=if ground then math.max(-.83,.06-ground.Distance/W) else -.83
    local v={stage=stage,baseCF=stage*at(0,floorY,0),group=group,cf=cf,start=now,list={},cheap=cheap,cue=1}
    model:SetAttribute("FoldVisualStart",now)
    if not costume(v,model,cf,parts) then v.empty=true return v end
    box(v)
    Jack.advance(model,v,now)
    return v
end
function Jack.finish(model,v)
    for _,p in v.list do props.put(p) end
    v.ship:Destroy()
    v.group:Destroy()
end
function Jack.advance(model,v,now)
    local t=now-v.start
    if v.empty or t>=2.60 or not model.Parent then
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
    local frame=wind(v,t)
    local pull=ease(t,1.42,1.91)
    remains[model]=(v.baseCF*at(-.89*pull,.58+.6*pull,0)).Position
    if t<1.48 then
        local pack=ease(t,.10,.62)
        local scale=1+(v.scale*.307-1)*pack
        if v.ship:GetScale()~=scale then v.ship:ScaleTo(scale) end
        v.ship:PivotTo(v.mount:Lerp(v.baseCF*at(0,.415,0)*R(0,pi*.5,0),pack))
        return
    end
    if not v.coils then reveal(v) end
    local u=t-1.48
    local rise=ease(t,1.48,1.78)
    local out=ease(t,1.53,1.87)
    local bounce=math.max(0,t-1.78)
    local swing=math.exp(-4*bounce)*math.sin(17*bounce)
    local scale=v.scale*(.307+.693*rise)
    if v.ship:GetScale()~=scale then v.ship:ScaleTo(scale) end
    local plane=v.baseCF*at(-1.91*out-.14*swing,.43+1.02*rise+.3*swing+.21*(rise-out),.25*out)
        *R(0,pi*.5+.22*out,0)*R(.035+.145*swing,0,.25*out)
    v.ship:PivotTo(plane)
    coil(v,frame,plane)
    dress(v,plane,u)
    for i,rig in v.sprinkles do
        local a=math.min(1,u*1.64)
        local x=if i==11 then -.57 elseif i==12 then -2.37 else -.82+1.85*math.cos(i*2.4)
        local y=if i==11 then 2.19 elseif i==12 then .61 else 1.2+.92*math.sin(i*2.4)
        pose(rig,v.baseCF*at(x*a,.79+(y-.79)*a+1.1*a*(1-a)-math.max(0,u-.61)^2*2.3,.14+.24*math.sin(i))
            *R(.3*math.cos(i+u*9),.49*math.sin(i+u*5),i+u*(i>10 and 1 or 3)))
    end
end
return Jack
