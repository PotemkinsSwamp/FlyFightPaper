-- Loose Threads runs inside LegendaryTrailEffects. All layers share the flight
-- history, including the cotton and buttons when the pilot doubles back.
local Threads={}
local assets=game:GetService("AssetService")
local uri="rbxasset://textures/firstfold_vault_paper/LooseThreads/"
local felt="rbxasset://textures/firstfold_vault_paper/CursedPlush/SET/"
local N,reach=88,36
local simpleStrands={1,4,5}
local glow=Color3.fromRGB(243,160,255)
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
        local width=if cotton then .88+.28*math.sin(i*2.2) else 1.38+.15*math.sin(i*2.6)
        local size=base.MeshSize*(width/math.max(base.MeshSize.X,base.MeshSize.Y,base.MeshSize.Z))
        table.insert(s.bits,{p=bit,size=size,cotton=cotton,turn=i*2.4,
            phase=(i-1+(cotton and .65 or .16)+.11*math.sin(i*2.8))/count})
    end
end

-- Three rolls of brushed fleece, two spun cords and the wisps peeling off.
-- A single textured surface batch bends through the actual 3D wake.
local strands={
    {0,.31,1.34,WHITE,.94},{2.1,.43,1.18,Color3.fromRGB(218,183,251),.9},
    {4.2,.45,1.11,WHITE,.88},{0,1.02,.128,pink,1},{math.pi,.98,.126,blue,1},
    {.6,1.43,.022,pink,.77},{2.6,1.58,.016,blue,.78},{4,1.32,.031,lilac,.72},
    {5.7,1.19,.013,pink,.84},{3.1,1.7,.014,lilac,.64},
}
local function weave(s)
    local mesh=assert(assets:CreateEditableMesh(),"no editable mesh budget")
    s.loom=mesh
    local rows={}
    for i=0,N do
        local row={}
        rows[i]=row
        for j,b in strands do
            local a=mesh:AddVertex(Vector3.new(-3,j*.6-3,(i/N-.5)*reach))
            local c=mesh:AddVertex(Vector3.new(3,j*.6-3,(i/N-.5)*reach))
            local l=mesh:AddUV(Vector2.new(i/N,j<=3 and .002 or .826))
            local r=mesh:AddUV(Vector2.new(i/N,j<=3 and .798 or .972))
            local col=mesh:AddColor(b[4],0)
            row[j]={a=a,b=c,l=l,r=r,col=col}
            if i>0 then
                local prev=rows[i-1][j]
                local f=mesh:AddTriangle(prev.a,prev.b,c)
                mesh:SetFaceUVs(f,{prev.l,prev.r,r})
                mesh:SetFaceColors(f,{prev.col,prev.col,col})
                f=mesh:AddTriangle(prev.a,c,a)
                mesh:SetFaceUVs(f,{prev.l,r,l})
                mesh:SetFaceColors(f,{prev.col,col,col})
            end
        end
    end
    s.loom=nil
    mesh=Compact(mesh)
    if s.ended or not s.anchor.Parent then mesh:Destroy() return end
    s.loom=mesh
    local p=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    if s.ended or not s.anchor.Parent then p:Destroy() return end
    p.DoubleSided,p.Material,p.Color=true,Enum.Material.SmoothPlastic,WHITE
    p.TextureID=uri.."Skein.png"
    s.rows=rows
    s.yarn=part(p,"LooseThreads",s.anchor)
    -- A nearly opaque part switches to the opaque pass and loses the soft fiber edges.
    s.yarn.Transparency=.07
end

function Threads.start(s,plane)
    s.plane,s.bits,s.spine,s.centers=plane,{},{},{}
    for i=0,N do s.spine[i]={} end
    task.spawn(sew,s,false)
    task.spawn(sew,s,true)
    task.spawn(function()
        local ok,err=pcall(weave,s)
        if ok or s.ended or not s.anchor.Parent then return end
        if s.loom then s.loom:Destroy() s.loom=nil end
        warn("Loose Threads using simple yarn",err)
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

-- Only the last 36 studs matter. Step through the samples once by distance
-- so braking doesn't fling a button off a bend or pull the yarn off the cuffs.
local function wind(s,frame,t,eye,scale,power)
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
        local phase=d*.42-t*1.85
        local dx=(1.17+1.28*u)*math.sin(phase)*grow
        local dy=(.44*math.cos(phase)-.58)*grow
        row.f=f*CFrame.new(dx*scale,dy*scale,0)
        row.r=(.54+1.23*grow+.35*math.sin(phase+.6)*grow)*scale*(1-.75*smooth((u-.56)/.44))
        row.a=(1-smooth((u-.59)/.41))*smooth(length/2)
        if eye then row.a*=smooth(((row.f.Position-eye).Magnitude-4.5)/6.5) end
        row.twist=d*.51-t*2.14+.29*math.sin(phase)+power*.56*math.sin(phase*1.7-t*3)
        row.d=d
    end
    return length
end

local function draw(s,eye,t,power)
    local rows=s.spine
    local origin=rows[N/2].f
    local mesh=s.loom
    if not s.yarn and not s.simple then return end
    if s.yarn then
        s.yarn.CFrame=origin
        s.yarn.Material=power>.05 and Enum.Material.Neon or Enum.Material.SmoothPlastic
    end
    for j in strands do
        if not s.yarn and j>3 then break end
        local k=if s.yarn then j else simpleStrands[j]
        local spec=strands[k]
        local tint=spec[4]:Lerp(glow,power*(k<4 and .06 or .36))
        local last,width
        local centers=s.centers
        for i=0,N do
            local row=rows[i]
            local angle=spec[1]+row.twist
            local rr=row.r*spec[2]
            if k>5 then
                local flutter=math.sin(row.d*.55-t*2.6+k)
                angle+=.51*flutter+.26*math.sin(k*row.d*.085-t*4)
                rr*=1+.15*flutter+.32*power
            elseif k<4 then
                angle+=.25*math.sin(row.d*.62-k+t*1.4)
            end
            local point=Vector3.new(rr*math.cos(angle),rr*math.sin(angle),0)
            if row.d<2.7 then
                local side=(k%2==0 and 1 or -1)
                point=Vector3.new(side*.59*(s.threadScale or 1),0,0):Lerp(point,smooth(row.d/2.7))
            end
            centers[i]=row.f*point
        end
        for i=0,N do
            local row=s.spine[i]
            local center=centers[i]
            local w=row.r*spec[3]*(1-.68*smooth((i/N-.64)/.36))
            if s.yarn then
                local pt=s.rows[i][j]
                local direction=centers[math.min(N,i+1)]-centers[math.max(0,i-1)]
                local side=direction:Cross(eye-center)
                if side.Magnitude<.001 then side=row.f.RightVector else side=side.Unit end
                if last then
                    if side:Dot(last)<0 then side=-side end
                    side=last:Lerp(side,k<=3 and .36 or .77).Unit
                end
                last=side
                if k<4 then side*=1.08 end
                mesh:SetPosition(pt.a,origin:PointToObjectSpace(center-side*w))
                mesh:SetPosition(pt.b,origin:PointToObjectSpace(center+side*w))
                mesh:SetColorAlpha(pt.col,row.a*spec[5])
                if s.lastPower~=power then mesh:SetColor(pt.col,tint) end
            elseif i%2==0 then
                if last then
                    local q=s.simple[j][i-1]
                    if row.a>.03 then stroke(q,last,center,width,w*row.a,1,1-.76*row.a) else hideStroke(q) end
                end
                last,width=center,w*row.a
            end
        end
    end
    if s.yarn then s.lastPower=power end
end

local function scatter(s,eye,t,length,scale)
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
            local r=(a.r+(b.r-a.r)*(index-i))*(bit.cotton and 1.04 or .9)
            local pos=f*Vector3.new(r*math.cos(angle),r*(.78+.36*math.sin(angle)),0)
            local turn=if bit.cotton then CFrame.new(pos)*CFrame.Angles(t,angle,bit.turn) else
                CFrame.lookAt(pos,eye)*CFrame.Angles(.46*math.sin(angle*2),.74*math.cos(angle),angle)*buttonFace
            p.CFrame=turn
            p.Size=bit.size*(scale*(.44+.56*smooth(d/3))*(1-.46*u))
        end
    end
end

function Threads.step(s,now,frame,eye)
    if not eye then return end
    if not s.previewSpeed and (eye-frame.Position).Magnitude>155 then
        if s.nextThread and now<s.nextThread then return end
        s.nextThread=now+.05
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
    local length=wind(s,frame,t,if s.previewSpeed then nil else eye,scale,power)
    draw(s,eye,t,power)
    scatter(s,eye,t,length,scale)
end

function Threads.stop(s)
    s.ended=true
    if s.loom then s.loom:Destroy() s.loom=nil end
end
return Threads
