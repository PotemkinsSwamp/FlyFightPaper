-- Loose Threads runs inside LegendaryTrailEffects. All layers share the flight
-- history, including the cotton and buttons when the pilot doubles back.
local Threads={}
local assets=game:GetService("AssetService")
local uri="rbxasset://textures/firstfold_vault_paper/LooseThreads/"
local felt="rbxasset://textures/firstfold_vault_paper/CursedPlush/SET/"
local N,reach=80,36
local simpleStrands={1,7,8}
local pink=Color3.fromRGB(255,63,151)
local blue=Color3.fromRGB(52,227,245)
local lilac=Color3.fromRGB(206,109,255)
local axis=Vector3.new(.39,.72,-1).Unit
local buttonFace=CFrame.lookAlong(Vector3.zero,axis).Rotation:Inverse()
local cache={}
local function part(p,name,parent)
    p.Name=name
    p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false
    p.Transparency=1
    p.Parent=parent
    return p
end

local function sew(s,cotton)
    local name=cotton and "Cotton" or "Button"
    while cache[name]==false and not s.ended do task.wait() end
    if s.ended then return end
    if not cache[name] then
        cache[name]=false
        local ok,p=pcall(function()
            return assets:CreateMeshPartAsync(Content.fromUri(cotton and felt.."tuft.mesh" or uri.."Button.mesh"),
                {CollisionFidelity=Enum.CollisionFidelity.Box})
        end)
        if not ok then cache[name]=nil warn("Loose Threads "..name,p) return end
        p.Material=Enum.Material.SmoothPlastic
        if cotton then p.TextureID=felt.."Plush.png" end
        cache[name]=p
    end
    if s.ended or not s.anchor.Parent then return end
    local base=cache[name]
    local count=cotton and 5 or 6
    for i=1,count do
        local bit=part(base:Clone(),name,s.anchor)
        bit.Color=WHITE
        if not cotton then bit.TextureID=uri.."Polish"..tostring((i-1)%3+1)..".png" end
        local width=if cotton then 1.06+.22*math.sin(i*2.2) else 1.38+.15*math.sin(i*2.6)
        local size=base.MeshSize*(width/math.max(base.MeshSize.X,base.MeshSize.Y,base.MeshSize.Z))
        table.insert(s.bits,{p=bit,size=size,cotton=cotton,turn=i*2.4,
            phase=(i-1+(cotton and .65 or .16)+.11*math.sin(i*2.8))/count})
    end
end

-- The rest mesh encodes one tube per strand. Its X lane, Z station and
-- offset from the lane center identify each vertex, independent of ID order.
local layouts={}
local function topology(mesh,cord,meshName,remote)
    local key=meshName
    local layout=layouts[key]
    local middle=if cord then 7.5 elseif remote then 5.5 else 8.5
    local ids=mesh:GetVertices()
    local colors=mesh:GetColors()
    assert(mesh.FixedSize and #ids==#colors,"Missing yarn vertex colors")
    if layout and #ids==#layout.ids and ids[1]==layout.ids[1] and ids[#ids]==layout.ids[#ids] then
        return layout
    end
    local groups={}
    local data={ids=ids,colors=colors,groups=groups}
    for k=1,16 do groups[k]={} end
    for index,id in ids do
        local pos=mesh:GetPosition(id)
        local k=math.round(pos.X+middle)
        local i=math.round((pos.Z/reach+.5)*N)
        local ring=groups[k][i]
        if not ring then
            ring={}
            groups[k][i]=ring
        end
        table.insert(ring,index)
        data[index]=Vector3.new((pos.X+middle-k)*4,pos.Y*4,0)
    end
    layouts[key]=data
    return data
end

local function surface(s,cord)
    local file=if cord then "Cord.mesh" else "Roving.mesh"
    if s.remote then file="Far"..file end
    local mesh=assert(assets:CreateEditableMeshAsync(Content.fromUri(uri..file),{FixedSize=true}),
        "No memory for the fixed yarn mesh")
    if s.ended or not s.anchor.Parent then mesh:Destroy() return end
    local fabric={mesh=mesh}
    if cord then s.cord=fabric else s.wool=fabric end
    local pattern=topology(mesh,cord,file,s.remote)
    local p=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    if s.ended or not s.anchor.Parent then p:Destroy() return end
    p.DoubleSided,p.Material,p.Color=false,Enum.Material.SmoothPlastic,WHITE
    p.TextureID=uri.."Wool.png"
    fabric.pattern=pattern
    fabric.positions=table.create(#pattern.ids)
    fabric.alpha=table.create(#pattern.ids)
    fabric.part=part(p,cord and "TwistedYarn" or "LooseThreads",s.anchor)
    return fabric
end

local function release(s)
    local function dispose(fabric)
        if fabric then
            if fabric.part then fabric.part:Destroy() end
            fabric.mesh:Destroy()
        end
    end
    dispose(s.cord)
    dispose(s.wool)
    s.cord,s.wool,s.yarn,s.loom=nil,nil,nil,nil
end

local function weave(s)
    local wool=surface(s,false)
    if not wool then return end
    local cord=surface(s,true)
    if not cord then return end
    s.lit=nil
    s.loom=wool.mesh
    s.yarn=wool.part
    if s.simple then
        for _,set in s.simple do
            for _,q in set do for _,piece in q do piece:Destroy() end end
        end
        s.simple=nil
    end
end

local function request(s)
    s.loading=true
    task.spawn(function()
        local ok,err=pcall(weave,s)
        s.loading=false
        if ok or s.ended or not s.anchor.Parent then return end
        release(s)
        s.remote=true
        s.retry=os.clock()+(s.simple and 5 or 1.5)+s.phase*.25
        if s.simple then return end
        warn("Loose Threads retrying the weave",err)
        s.simple={}
        for j=1,3 do
            local color=ColorSequence.new(({lilac,pink,blue})[j])
            s.simple[j]={}
            for i=1,N,2 do
                s.simple[j][i]=makeBeam(s,"Yarn",color,NumberSequence.new(.27))
            end
        end
    end)
end

local pilot=game.Players.LocalPlayer
local pilotId=pilot and tostring(pilot.UserId)
function Threads.start(s,plane)
    s.remote=not s.previewSpeed and (not plane or plane.Name~=pilotId)
    s.plane,s.bits,s.spine,s.centers=plane,{},{},{}
    for i=0,N do s.spine[i]={} end
    task.spawn(sew,s,false)
    task.spawn(sew,s,true)
    request(s)
end

-- Only the last 36 studs matter. Step through the samples once by distance
-- so braking doesn't fling a button off a bend or pull the yarn off the cuffs.
-- Match the Plush heart's double beat. Each crest travels from the cuffs
-- out along the flown path, with a softer second beat behind it.
local function heartbeat(age)
    local phase=age%.67
    return math.exp(-((phase-.095)/.084)^2)+.76*math.exp(-((phase-.294)/.093)^2)
end
local function wind(s,frame,t,eye,scale,power,elapsed)
    local h=s.history
    local j=#h
    local length=s.previewSpeed or 0
    if not s.previewSpeed then
        for i=j,2,-1 do
            length+=(h[i].frame.Position-h[i-1].frame.Position).Magnitude
            if length>=reach then break end
        end
    end
    length=math.min(reach,length)
    local walked=0
    for i=0,N do
        local u=i/N
        local d=u*length
        local f=frame
        if s.previewSpeed then
            f=frame*CFrame.new(0,0,d)
        else
            while j>1 do
                local a,b=h[j].frame,h[j-1].frame
                local step=(b.Position-a.Position).Magnitude
                if walked+step>=d or j==2 then
                    f=a:Lerp(b,math.clamp((d-walked)/math.max(step,.001),0,1))
                    break
                end
                walked+=step
                j-=1
            end
        end
        local row=s.spine[i]
        local grow=smooth(d/5)
        local phase=d*.33-t*1.48
        local dx=(1.17+1.28*u)*math.sin(phase)*grow
        local dy=(.36*math.cos(phase)-.76)*grow
        row.f=f*CFrame.new(dx*scale,dy*scale,0)
        row.r=(.45+1.19*grow+.24*math.sin(phase+.6)*grow)*scale*(1-.75*smooth((u-.56)/.44))
        row.a=(1-smooth((u-.59)/.41))*smooth(length/2)
        if eye then row.a*=smooth(((row.f.Position-eye).Magnitude-4.5)/6.5) end
        local age=elapsed-d/26
        local surge=power>0 and power*smooth(age/.18) or 0
        local beat=surge>0 and heartbeat(age) or 0
        row.flash=surge*beat
        row.open=surge*smooth(d/3.5)
        row.twist=d*.46-t*1.92+.23*math.sin(phase)
            +row.open*(.54*math.sin(d*.39-t*4.5)+.3*math.sin(d*.34-t*3.1))
        row.d=d
    end
    return length
end

-- Sweep circular cross sections along each strand, keeping the seam on
-- the same side through a turn. The camera only controls the near fade.
local function draw(s,t,power,eye)
    local rows=s.spine
    local origin=rows[N/2].f
    local camera=origin:PointToObjectSpace(eye)
    if not s.yarn and not s.simple then return end
    if s.yarn then
        s.yarn.CFrame=origin
        s.cord.part.CFrame=origin
        local lit=power>.015
        if s.lit~=lit then
            s.lit=lit
            s.yarn.TextureID=uri..(lit and "Curse.png" or "Wool.png")
            s.yarn.Material=lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
            s.cord.part.Material=s.yarn.Material
        end
        if lit and not s.wool.tint then s.wool.tint=table.create(#s.wool.pattern.ids,WHITE) end
    end
    for i=0,N do
        local row=rows[i]
        row.localFrame=origin:ToObjectSpace(row.f)
    end
    local centers=s.centers
    local stride=if s.yarn and s.remote then 2 else 1
    for j=1,(s.yarn and (s.remote and 10 or 16) or 3) do
        local k=if s.yarn then j else simpleStrands[j]
        local cord=(k==7 or k==8)
        local fabric=if cord then s.cord else s.wool
        local width
        local last
        local lane=(k-1)%3
        local side=(k%2==0 and 1 or -1)
        if k>=4 and k<=6 then side=-side end
        for i=0,N,stride do
            local row=rows[i]
            local d,r=row.d,row.r
            local angle,orbit
            if k<=6 then
                angle=row.twist*.82+lane*2.0944+.18*math.sin(d*.65-lane-t*1.75)
                orbit=(.34+.08*math.cos(d*.76-lane*2-t*2.8))*r
                if k>3 then orbit+=r*(.08+.09*math.sin(d*1.4+lane*2-t*2)) end
                if row.open>0 then
                    -- A bright heart stays in the middle. The other plies split away.
                    if k==1 or k==4 then
                        orbit*=1-.93*row.open
                    else
                        orbit+=r*row.open*(.46+.09*row.flash)
                        angle+=row.open*((lane==1 and .54 or -.54)+.26*math.sin(t*5.3-d*.56))
                    end
                end
            elseif k<=8 then
                angle=row.twist+(k==8 and 3.44 or 0)+side*.21*math.sin(d*.48-t*1.64)
                orbit=(1.18+.15*math.cos(d*.52-t*2.15+k)+row.open*(.48+.16*row.flash))*r
                angle+=row.open*side*.43*math.sin(d*.36-t*4.7)
            else
                local flutter=math.sin(d*(.36+.016*k)-t*2.4+k)
                angle=.83*row.twist+k*2.4+.49*flutter+.17*math.sin(k*d*.05-t*3.7)
                orbit=(1.14+.51*math.sin(d*.4+k*1.7-t*1.66)+.12*flutter+row.open*(.55+.36*math.cos(k+t*5-d*.37)))*r
                angle+=row.open*.56*math.sin(k*2.1+t*6-d*.74)
            end
            local point=Vector3.new(orbit*math.cos(angle),orbit*math.sin(angle),0)
            if d<3.6 then
                point=Vector3.new(side*.595*(s.threadScale or 1),0,0):Lerp(point,smooth(d/3.6))
            end
            centers[i]=row.localFrame*point
        end
        for i=0,N,stride do
            local row=rows[i]
            local center=centers[i]
            local d,r=row.d,row.r
            local weight=if k<=3 then .56 elseif k<=6 then .93 elseif k<=8 then .118 else .021
            local alpha=row.a
            if k<=6 then
                weight*=1+.13*math.cos(d*.88-t*2.3+lane*2.09)
                alpha*=if k<=3 then 1 else .69
            elseif k>8 then
                local phase=.5+.5*math.sin(d*.61-t*2.07+k*2.67)
                weight*=.36+phase
                alpha*=.3+phase*.7
            end
            local tint
            if s.lit and not cord then
                local heat=row.flash
                if k==1 then
                    tint=Color3.new(.55+.45*heat,.18+.78*heat,1)
                    weight*=1+.26*heat
                elseif k<=6 then
                    tint=Color3.new(.26+.42*heat,.045+.3*heat,.88+.12*heat)
                    if k>3 then alpha*=1.1+.3*heat end
                else
                    tint=WHITE
                    weight*=1+row.open*(.78+.62*heat)
                    alpha=math.min(1,alpha*(1+row.open))
                end
            end
            local radius=r*weight*(1-.65*smooth((i/N-.65)/.35))
            if s.yarn then
                local pattern=fabric.pattern
                local ring=pattern.groups[k][i]
                local dir=centers[math.min(N,i+stride)]-centers[math.max(0,i-stride)]
                local cf=row.localFrame
                local z=if dir.Magnitude>.0001 then dir.Unit else cf.ZVector
                local right=cf.RightVector
                local sum=z+cf.ZVector
                local denom=1+z:Dot(cf.ZVector)
                local x=if denom>.001 then right-sum*(right:Dot(z)/denom) else right
                local y=z:Cross(x)
                -- Reduce density towards grazing angles to feather the outer pile.
                local view=camera-center
                local light=view/math.max(.01,view.Magnitude)
                local vx,vy=light:Dot(x),light:Dot(y)
                if cord then radius*=math.max(.001,alpha) end
                x*=radius
                y*=radius
                for _,index in ring do
                    local v=pattern[index]
                    fabric.positions[index]=center+x*v.X+y*v.Y
                    if not cord then
                        local edge=math.clamp(.14+1.65*(v.X*vx+v.Y*vy),.025,1)
                        if tint then fabric.tint[index]=tint end
                        fabric.alpha[index]=if k<=6 then alpha*edge else alpha
                    end
                end
            elseif i%2==0 then
                if last then
                    local q=s.simple[j][i-1]
                    if alpha>.03 then stroke(q,last,origin*center,width,radius*alpha,1,1-.76*alpha)
                    else hideStroke(q) end
                end
                last,width=origin*center,radius*alpha
            end
        end
    end
    if s.yarn then
        s.wool.mesh:BatchSetValues(s.wool.pattern.ids,s.wool.positions)
        s.wool.mesh:BatchSetValues(s.wool.pattern.colors,s.wool.alpha)
        if s.lit then
            s.wool.mesh:BatchSetValues(s.wool.pattern.colors,s.wool.tint)
        elseif s.wool.tint then
            for i=1,#s.wool.tint do s.wool.tint[i]=WHITE end
            s.wool.mesh:BatchSetValues(s.wool.pattern.colors,s.wool.tint)
            s.wool.tint=nil
        end
        s.cord.mesh:BatchSetValues(s.cord.pattern.ids,s.cord.positions)
        s.cord.part.Transparency=if rows[0].a<.01 then 1 else 0
        s.yarn.Transparency=.045
    end
end

local function scatter(s,t,length,scale)
    for _,bit in s.bits do
        local u=(bit.phase+t*(bit.cotton and .221 or .147))%1
        local d=.55+u*29
        local index=math.clamp(N*d/math.max(.001,length),0,N)
        local i=math.min(N-1,math.floor(index))
        local a,b=s.spine[i],s.spine[i+1]
        local f=a.f:Lerp(b.f,index-i)
        local fade=(a.a+(b.a-a.a)*(index-i))*smooth(u/.063)*(1-smooth((u-.75)/.25))
        local p=bit.p
        p.Transparency=1-fade
        if fade>.001 then
            local angle=bit.turn+t*.86+.25*math.cos(d)
            local r=(a.r+(b.r-a.r)*(index-i))*(bit.cotton and 1.07 or 1.01)
            r*=1+a.open*(.3+.29*a.flash)
            local pos=f*Vector3.new(r*math.cos(angle),r*(.78+.36*math.sin(angle)),0)
            local turn=if bit.cotton then CFrame.new(pos)*CFrame.Angles(t,angle,bit.turn) else
                CFrame.new(pos)*f.Rotation*CFrame.Angles(2.32+.38*math.sin(angle*1.4),.41*math.cos(angle),angle)*buttonFace
            p.CFrame=turn
            p.Size=bit.size*(scale*(.44+.56*smooth(d/3))*(1-.46*u))
        end
    end
end

function Threads.step(s,now,frame,eye)
    if not eye then return end
    if not s.previewSpeed and (eye-frame.Position).Magnitude>155 then
        if s.nextThread and now<s.nextThread then
            -- Carry the distant mesh with the tail between lower-rate bends.
            if s.yarn and s.yarn.Transparency<1 then
                local delta=frame*s.anchor.CFrame:Inverse()
                s.yarn.CFrame=delta*s.yarn.CFrame
                s.cord.part.CFrame=s.yarn.CFrame
                for _,bit in s.bits do bit.p.CFrame=delta*bit.p.CFrame end
                s.anchor.CFrame=frame
            end
            return
        end
        s.nextThread=now+((eye-frame.Position).Magnitude>420 and .095 or .05)
    end
    local plane=s.plane
    local signal=0
    if plane and plane:GetAttribute("Skin")=="toybox_cursed_plush" then
        signal=math.max(plane:GetAttribute("PlushCombo") or 0,plane:GetAttribute("PlushPreview") or 0)
        if not s.threadScale then
            local a=plane:FindFirstChild("Appearance")
            local body=a and a:FindFirstChild("Skin-body")
            if body then s.threadScale=body.Size.Z/16.83 end
        end
    end
    local elapsed=workspace:GetServerTimeNow()-signal
    local power=if signal>0 then smooth(elapsed/.33)*smooth((10-elapsed)/.65) else 0
    local t=now-s.start
    local scale=math.clamp(s.threadScale or 1,.55,1.55)
    s.anchor.CFrame=frame
    local length=wind(s,frame,t,if s.previewSpeed then nil else eye,scale,power,elapsed)
    if s.simple and not s.loading and os.clock()>=s.retry then request(s) end
    draw(s,t,power,eye)
    scatter(s,t,length,scale)
end

function Threads.stop(s)
    s.ended=true
    release(s)
end
return Threads
