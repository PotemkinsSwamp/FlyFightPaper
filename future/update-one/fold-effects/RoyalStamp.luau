-- Royal Stamp uses the existing Checkmate mesh pieces and the victim's visual copy.
local F={needsPlane=true}
local C,R,V,rgb=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local source=Root.Trial.Checkmate.CheckmateParts
local gold,ink,ivory,green=rgb(255,183,24),rgb(30,26,37),rgb(255,236,182),rgb(15,239,145)
local strike=1.13
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
function F.prepare() end
function F.release() end
function F.keep(p)
    return p.Transparency<.98 and not p:GetAttribute("Mount") and not p.Name:find("Paw")
end
local function prop(v,name,template)
    local p=props.take(name,template,v.group)
    p.Transparency=1
    table.insert(v.bits,p)
    return p
end
-- Aim the board at this viewer. Solve for the entire tilted board and the
-- queen's descent once, so the props stay planted together after contact.
local function stage(cf,mine)
    local pos=cf.Position
    local cam=workspace.CurrentCamera
    local eye=if props.preview or not cam then pos+V(0,11,26) else cam.CFrame.Position
    local delta=eye-pos
    local toward=if delta.Magnitude>.1 then delta.Unit else cf.ZVector
    -- The victim's death camera rises above its flight line during the reveal.
    -- Aim for its settled pitch. Spectators and the book keep their own view.
    local view=toward
    if mine and not props.preview then
        local back=cam and cam.CFrame.ZVector or toward
        local flat=V(back.X,0,back.Z)
        if flat.Magnitude>.01 then view=(flat.Unit+Vector3.yAxis*.66).Unit end
    end
    local up=if math.abs(view.Y)>.96 then cf.RightVector else Vector3.yAxis
    if math.abs(view:Dot(up))>.96 then up=Vector3.zAxis end
    local face=CFrame.lookAlong(Vector3.zero,-view,up)
    local bank=if cf.RightVector:Dot(toward)>.05 then -1 else 1
    local function angle(sign)
        return face*R(0,0,sign*.32)*R(.585,sign*.21,0)
    end
    local first=C(pos)*angle(bank)
    if props.preview then return first,1 end
    local check=OverlapParams.new()
    check.FilterType=Enum.RaycastFilterType.Include
    check.FilterDescendantsInstances=solid.FilterDescendantsInstances
    check.RespectCanCollide=true
    check.MaxParts=6
    local function blocked(frame,offset,dims,k)
        return workspace:GetPartBoundsInBox(frame*C(0,offset*k,0),dims*k,check)
    end
    local deck,head=V(19,8,19),V(6.5,13.6,6.5)
    local function visible(frame)
        local d=frame.Position-eye
        return d.Magnitude<.01 or not workspace:Raycast(eye,d,solid)
    end
    local function clear(frame,k)
        return #blocked(frame,-1.6,deck,k)==0 and #blocked(frame,8.35,head,k)==0 and visible(frame)
    end
    if clear(first,1) then return first,1 end
    -- A ray from the camera still finds the front face if the hit point is
    -- already inside the wall. Slide both volumes out along each contact normal.
    local planes={}
    local function record(hit)
        if not hit then return end
        for _,other in planes do
            if other.Normal:Dot(hit.Normal)>.999 and math.abs((hit.Position-other.Position):Dot(hit.Normal))<.1 then return end
        end
        table.insert(planes,hit)
    end
    if delta.Magnitude>.1 then record(workspace:Raycast(eye,-delta,solid)) end
    for _,axis in {face.XVector,face.YVector,toward,Vector3.yAxis,first.UpVector} do
        record(workspace:Raycast(pos-axis,axis*18,solid))
        record(workspace:Raycast(pos+axis,-axis*18,solid))
    end
    local function shift(frame,k)
        for pass=1,2 do
            for _,hit in planes do
                local n=frame:VectorToObjectSpace(hit.Normal)
                local reach=math.max(n:Abs():Dot(deck)*.5+1.6*n.Y,n:Abs():Dot(head)*.5-8.35*n.Y)
                local push=k*reach+.32-hit.Normal:Dot(frame.Position-hit.Position)
                if push>0 then frame+=hit.Normal*push end
            end
        end
        return frame
    end
    for _,k in {1,.77,.54} do
        local best,cost=nil,math.huge
        for _,sign in {bank,-bank} do
            local frame=shift(C(pos)*angle(sign),k)
            local dist=(frame.Position-pos).Magnitude
            if dist<cost and dist<=18 and clear(frame,k) then best,cost=frame,dist end
        end
        if best then return best,k end
        -- Overhangs and corners can miss every centre ray.
        for _,d in {toward,face.YVector,face.XVector,-face.XVector,-face.YVector} do
            local f=first+d*(12*k)
            if clear(f,k) then return f,k end
        end
    end
    -- Cramped corridor. Use the visible segment between pilot and camera.
    local contact=workspace:Raycast(eye,-delta,solid)
    local reach=if contact then contact.Distance else delta.Magnitude
    return C(eye-toward*math.max(2,reach*.55))*angle(bank),math.clamp(reach/40,.18,.46)
end
local cues={{.04,"aPlusFlap",.77,.91},{.37,"chestKnock",1.1,1.32},
    {.86,"flickThrow",.74,.81},{strike,"comboSlam",.9,.78},{strike+.05,"chestKnock",1.35,.72},
    {strike+.25,"chestMetal",.64,1.28}}
function F.finish(model,v)
    if v.closed then return end
    v.closed=true
    if v.grade then v.grade:Destroy() end
    for _,p in v.bits do props.put(p) end
    v.group:Destroy()
end
function F.advance(model,v,now)
    local t=now-v.start
    if t>=2.66 or not model.Parent then F.finish(model,v) return true end
    while cues[v.cue] and t>=cues[v.cue][1] do
        local q=cues[v.cue]
        if not props.preview and (not v.cheap or model.Name==myId) and t-q[1]<.14 then
            local snd=require(script.Parent.Audio).play(q[2],v.cf.Position,155,nil,q[4])
            if snd then snd.Volume*=q[3] end
        end
        v.cue+=1
    end
    local a=t-strike
    local hit=if a>=0 then math.exp(-9*a) else 0
    local open=ease(t/.31)
    local fade=ease((t-2.15)/.49)
    local load=ease((t-.25)/.37)
    local drop=math.clamp((a+.24)/.24,0,1)^3
    local press=ease((a+.036)/.045)
    local k=v.k
    local width=16*(.12+.88*open)*k
    local base=v.stage*C(0,(-2-3*(1-open)-.76*hit+.17*hit*math.sin(31*a)-2*fade)*k,0)
        *R(.12*(1-open),.22*(1-open),.065*hit*math.sin(a*35))
    for _,b in v.rim do
        b.p.CFrame=base*C(0,b.y*k,0)
        b.p.Size=V(width*b.scale,b.depth*k,width*b.scale)
        b.p.Transparency=math.max(1-open,fade)
    end
    for _,b in v.tiles do
        local age=a-b.distance*.085
        local flash=if age>=0 then math.exp(-5.3*age) else 0
        local y=if age>0 then math.sin(math.clamp(age/.29,0,1)*math.pi)*b.distance*.42 else 0
        local emerge=ease((t-.05-b.distance*.023)/.23)
        b.p.CFrame=base*C(b.x*width/5,(y-.10-1.4*(1-emerge))*k,b.z*width/5)
            *R(y*b.z*.045,0,-y*b.x*.045)
        b.p.Size=V(width*.196,.2*k,width*.196)
        b.p.Material=if flash>.22 then Enum.Material.Neon else Enum.Material.SmoothPlastic
        b.p.Color=b.color:Lerp(if b.pale then gold else green,flash)
        b.p.Transparency=math.max(1-emerge,fade)
    end

    -- Preserve the skin while pinning its centre under the queen's base.
    local seat=ease(t/.46)
    local s=1+(v.fit-1)*seat
    local upper=base*C(0,(.12+(1-press)*v.halfY)*k,0)*R(0,-.36,0)
    local pose=v.cf:Lerp(upper,seat)
    local squash=V(1+.09*press,1-.965*press,1+.09*press)*s
    for _,b in v.plane do
        local pos=b.rel.Position-v.center*seat
        b.p.CFrame=pose*C(pos*squash)*b.rel.Rotation
        b.p.Size=b.size*squash
        b.p.Transparency=b.alpha+(1-b.alpha)*fade
    end
    -- Pull up, hang above the plane and accelerate straight through the final stroke.
    local lift=(6.1+1.45*ease((t-.62)/.265))*(1-drop)
    local bounce=if a>0 then .29*math.exp(-9*a)*math.abs(math.sin(22*a)) else 0
    local height=(.19+lift+bounce)*k
    local size=(.05+.95*load)*k*3.28
    local queen=base*C(0,height,0)*R(0,math.pi*ease((t-.25)/.68),0)
    for _,b in v.queen do
        b.p.Size=b.size*size
        b.p.CFrame=queen*C(b.offset*size)
        b.p.Transparency=math.max(1-load,fade)
    end
    for _,b in v.rays do
        local elapsed=a-b.delay
        if elapsed<0 or elapsed>.75 then b.p.Transparency=1 continue end
        local u=elapsed/.75
        local fly=1-(1-u)^2
        local r=1.6+b.distance*fly
        b.p.CFrame=base*R(0,b.angle,0)*C(0,(.38+b.height*4*u*(1-u))*k,r*k)*R(u*7,b.angle+u*4,u*3)
        b.p.Size=b.size*k*(1-.56*u)
        b.p.Transparency=ease((u-.48)/.52)
    end
    v.kick=if Root:GetAttribute("ReducedShake") then 0 else 1.13*hit*math.cos(39*a)
    if v.grade then
        v.grade.Brightness=.25*hit
        v.grade.Contrast=.27*hit
        v.grade.TintColor=Color3.new(1,1,1):Lerp(rgb(255,235,174),hit)
    end
    v.focus=v.cf.Position:Lerp(v.stage*V(0,(3.35*load-2.55*drop-.7*fade)*k,0),seat)
    remains[model]=v.focus
end
function F.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="RoyalStamp"
    local cam=workspace.CurrentCamera
    local inFront=cam and (cf.Position-cam.CFrame.Position):Dot(cam.CFrame.LookVector)>0
    local frame,k=stage(cf,model.Name==myId and inFront)
    local v={group=group,cf=cf,stage=frame,k=k,cheap=cheap,start=os.clock(),cue=1,
        bits={},rim={},tiles={},plane={},queen={},rays={}}
    local lo,hi=V(1,1,1)*1e4,-V(1,1,1)*1e4
    for _,p in parts do
        p.Parent=group
        local rel=cf:ToObjectSpace(p.CFrame)
        local bounds=(rel.RightVector:Abs()*p.Size.X+rel.UpVector:Abs()*p.Size.Y+rel.LookVector:Abs()*p.Size.Z)*.5
        lo=lo:Min(rel.Position-bounds)
        hi=hi:Max(rel.Position+bounds)
        table.insert(v.plane,{p=p,rel=rel,size=p.Size,alpha=p.Transparency})
    end
    if #parts==0 then lo,hi=Vector3.zero,Vector3.zero end
    v.center=(lo+hi)*.5
    local span=hi-lo
    v.fit=k*math.min(13/math.max(1,span.X,span.Z),4.6/math.max(1,span.Y))
    v.halfY=span.Y*v.fit/(2*k)
    for _,layer in {{-.72,.52,1.075,ink},{-.39,.19,1.09,gold},{-.25,.21,1.04,rgb(6,102,66)}} do
        local p=prop(v,"StampEdge")
        p.Color=layer[4]
        p.Material=Enum.Material.SmoothPlastic
        table.insert(v.rim,{p=p,y=layer[1],depth=layer[2],scale=layer[3]})
    end
    for x=-2,2 do for z=-2,2 do
        local pale=(x+z)%2==0
        table.insert(v.tiles,{p=prop(v,"StampSquare"),x=x,z=z,pale=pale,
            distance=math.sqrt(x*x+z*z),color=if pale then ivory else ink})
    end end
    for _,template in source:GetChildren() do
        if template.Name=="Queen1" or template.Name:match("^Jewel") then
            table.insert(v.queen,{p=prop(v,"Stamp"..template.Name,template),size=template.Size,
                offset=template.Position-V(0,.335,11.27)})
        end
    end
    for i=1,(if cheap then 8 else 23) do
        local p=prop(v,"StampShard")
        p.Color=if i%3==0 then green elseif i%2==0 then ivory else gold
        p.Material=Enum.Material.Neon
        table.insert(v.rays,{p=p,angle=i*2.39996,delay=(i%4)*.016,distance=6+i%7,
            height=2.4+i%5,size=if i%3==0 then V(.18,.18,2.6) else V(.81,.81,.11)})
    end
    if model.Name==myId and not props.preview then
        v.grade=Instance.new("ColorCorrectionEffect",workspace.CurrentCamera)
        v.grade.Name="RoyalImpact"
    end
    model:SetAttribute("FoldVisualStart",v.start)
    F.advance(model,v,v.start)
    return v
end
return F
