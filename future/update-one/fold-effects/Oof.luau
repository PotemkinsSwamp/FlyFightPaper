-- Oof! The real rider and the victim's aircraft pop apart on the same beat.
local Oof={needsPlane=true}
local C,R,V=CFrame.new,CFrame.Angles,Vector3.new
local hit,finish=.36,2.43
local rng=Random.new()
local function clamp(t) return math.clamp(t,0,1) end
local function ease(t) t=clamp(t) return t*t*(3-2*t) end
local assets=game:GetService("AssetService")
local cache={}
local open=true

function Oof.keep(p)
    if p.Transparency>=.97 then return false end
    local name=p.Name
    if name:match("^Skin%-") then
        return not (name:match("^Skin%-gun") or name:match("^Skin%-Paw") or name:match("^Skin%-orb"))
    end
    return name:match("^body%-") or name:match("^nose%-") or name:match("^wings%-") or name:match("^tail%-")
end

-- A large skin may be a single textured mesh. Clip the outside wings
-- first, then the nose, body and tail. Keep the actual UV seams.
local function cut(poly,axis,k)
    local a,b={},{}
    if #poly==0 then return a,b end
    local prev=poly[#poly]
    local d=prev.p[axis]-k
    for _,point in poly do
        local e=point.p[axis]-k
        if d*e<0 then
            local t=d/(d-e)
            local q={p=prev.p:Lerp(point.p,t),uv=prev.uv:Lerp(point.uv,t),n=prev.n:Lerp(point.n,t)}
            table.insert(a,q)
            table.insert(b,q)
        end
        if e<=0 then table.insert(a,point) end
        if e>=0 then table.insert(b,point) end
        prev,d=point,e
    end
    return a,b
end

local function clear(entry)
    if entry.input then entry.input:Destroy() entry.input=nil end
    for _,chunk in entry.chunks do
        if chunk.part then chunk.part:Destroy() end
        if chunk.mesh then chunk.mesh:Destroy() end
    end
    table.clear(entry.chunks)
end

local function slice(entry,content)
    local compact=require(script.Parent:FindFirstChild("CompactMesh") or script.Parent.Parent:FindFirstChild("CompactMesh"))
    local src=assert(assets:CreateEditableMeshAsync(content,{FixedSize=true}),"No readable source")
    entry.input=src
    local d=src:GetSize()
    entry.d=d
    local center=src:GetCenter()
    local sections={{},{},{},{},{},{}}
    local normals=#src:GetNormals()>0
    local uvs=#src:GetUVs()>0
    local function keep(index,poly)
        if #poly>=3 then table.insert(sections[index],poly) end
    end
    for i,f in src:GetFaces() do
        if i%660==0 then
            task.wait()
            if not open then return end
        end
        local normal=normals and src:GetFaceNormals(f)
        local uv=uvs and src:GetFaceUVs(f)
        local tri={}
        for j,id in src:GetFaceVertices(f) do
            tri[j]={p=src:GetPosition(id)-center,uv=uv and src:GetUV(uv[j]) or Vector2.zero,
                n=normal and src:GetNormal(normal[j]) or Vector3.yAxis}
        end
        local left,rest=cut(tri,"X",-d.X*.145)
        local middle,right=cut(rest,"X",d.X*.145)
        keep(1,left)
        keep(2,right)
        local nose,back=cut(middle,"Z",-d.Z*.21)
        local fore,aft=cut(back,"Z",.037*d.Z)
        local spine,tail=cut(aft,"Z",.245*d.Z)
        keep(3,nose)
        keep(4,fore)
        keep(5,spine)
        keep(6,tail)
    end
    src:Destroy()
    entry.input=nil
    for index,polys in sections do
        if not open then return end
        if #polys==0 then continue end
        local lo,hi=Vector3.one*1e5,-Vector3.one*1e5
        for _,poly in polys do
            for _,q in poly do lo,hi=lo:Min(q.p),hi:Max(q.p) end
        end
        local mid=(lo+hi)*.5
        local chunk={mid=mid,size=hi-lo,index=index}
        table.insert(entry.chunks,chunk)
        local mesh=assert(assets:CreateEditableMesh(),"No working mesh")
        chunk.mesh=mesh
        local vertices={}
        for _,poly in polys do
            for _,q in poly do
                if not vertices[q] then
                    vertices[q]={v=mesh:AddVertex(q.p-mid),uv=mesh:AddUV(q.uv),
                        n=mesh:AddNormal(q.n.Magnitude>.001 and q.n.Unit or Vector3.yAxis)}
                end
            end
            local a=vertices[poly[1]]
            for j=3,#poly do
                local b,c=vertices[poly[j-1]],vertices[poly[j]]
                local face=mesh:AddTriangle(a.v,b.v,c.v)
                mesh:SetFaceUVs(face,{a.uv,b.uv,c.uv})
                mesh:SetFaceNormals(face,{a.n,b.n,c.n})
            end
        end
        chunk.mesh=compact(mesh)
        chunk.part=assets:CreateMeshPartAsync(Content.fromObject(chunk.mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
        local p=chunk.part
        p.DoubleSided=true
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    end
    assert(#entry.chunks>=2,"No separation")
    entry.ready=true
end

local function mainPiece(p)
    return p:IsA("MeshPart") and p.Name:match("^Skin%-") and Oof.keep(p)
        and p.Size.X>=6 and p.Size.Z>=3 and p.MeshId~=""
end

-- Bounded lazy cache. Never preload a lobby. Start with the local pilot,
-- then prepare on demand for a visible full hit. Drop on unequip.
local function prepare(p)
    local key=p.MeshId
    if cache[key] then cache[key].at=os.clock() return cache[key] end
    local count,oldest=0,nil
    for _,item in cache do
        count+=1
        if not item.busy and item.refs==0 and (not oldest or item.at<oldest.at) then oldest=item end
    end
    if count>=2 then
        if not oldest then return end
        cache[oldest.key]=nil
        clear(oldest)
    end
    local entry={key=key,chunks={},busy=true,refs=0,at=os.clock()}
    cache[key]=entry
    local content=p.MeshContent
    task.defer(function()
        local ok,err=pcall(slice,entry,content)
        entry.busy=false
        if not open or not ok then
            clear(entry)
            if open then warn("Oof using loose blocks: "..tostring(err)) end
        end
    end)
    return entry
end
function Oof.prepare(model)
    if not model then return end
    local source=model:FindFirstChild("Appearance") or model
    local count=0
    for _,p in source:GetDescendants() do
        if mainPiece(p) then
            prepare(p)
            count+=1
            if count==2 then break end
        end
    end
end
-- Desk swaps can arrive after this effect was requested by a different pilot.
Oof.refreshLocal=Oof.prepare
function Oof.release()
    open=false
    for _,e in cache do if not e.busy then clear(e) end end
    table.clear(cache)
end

-- The fallback uses six loose pieces in the familiar Noob palette.
local colors={Color3.fromRGB(255,219,38),Color3.fromRGB(255,219,38),Color3.fromRGB(255,219,38),
    Color3.fromRGB(26,104,239),Color3.fromRGB(119,191,48),Color3.fromRGB(119,191,48)}
local function separate(v,b,out)
    local original=b.p
    local e=b.entry
    if e and e.ready then
        local ratio=original.Size/e.d
        for _,chunk in e.chunks do
            local p=chunk.part:Clone()
            p.Name="LoosePanel"..chunk.index
            p.TextureID=original.TextureID
            p.Color,p.Material,p.Transparency=original.Color,original.Material,original.Transparency
            for _,a in original:GetChildren() do
                if a:IsA("SurfaceAppearance") then a:Clone().Parent=p end
            end
            p.Size=chunk.size*ratio
            p.CFrame=original.CFrame*C(chunk.mid*ratio)
            p.Parent=v.group
            table.insert(out,p)
        end
        v.panels+=#e.chunks
    else
        local d=original.Size
        for i=1,6 do
            local p=props.take("LooseBlock",nil,v.group)
            p.Color=colors[i]
            local wing=i<3
            local z=if wing then .076 else (i-4.5)*.24
            p.Size=if wing then V(d.X*.34,math.min(1.1,d.Y*.7),d.Z*.34) else V(d.X*.26,math.min(1.6,d.Y),d.Z*.22)
            p.CFrame=original.CFrame*C(wing and (i*2-3)*d.X*.315 or 0,0,z*d.Z)
            table.insert(out,p)
            table.insert(v.blocks,p)
        end
    end
    original:Destroy()
end

local function pop(v)
    v.popped=true
    local out={}
    for _,b in v.hull do
        if b.cut then separate(v,b,out) else table.insert(out,b.p) end
    end
    table.clear(v.hull)
    local middle,n=Vector3.zero,0
    for _,p in out do
        if p.Name:match("^Skin%-rider%-") then n+=1 middle+=p.Position end
    end
    if n>0 then middle/=n end
    v.rider=n
    for _,p in out do
        local rider=p.Name:match("^Skin%-rider%-")
        local dir=p.Position-(rider and middle or v.at)
        dir=if dir.Magnitude>.05 then dir.Unit else Vector3.yAxis
        local impulse=if rider then rng:NextNumber(LIMB_POP[1],LIMB_POP[2]) else rng:NextNumber(7.5,12.4)
        local vel=v.base+dir*impulse+Vector3.yAxis*(rider and 3 or rng:NextNumber(-2,2))
        local spin=Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))
        local face=p:FindFirstChildWhichIsA("Decal")
        if face then face.LocalTransparencyModifier=0 end
        table.insert(v.bits,{p=p,face=face,cf=p.CFrame,alpha=p.Transparency,vel=vel,
            radius=math.clamp(math.min(p.Size.X,p.Size.Y,p.Size.Z)*.5,.08,.91),
            spin=spin*(rider and LIMB_SPIN or 4.8)})
    end
    if not props.preview then
        local audio=require(script.Parent.Audio)
        if v.mine then audio.play("oof") else audio.play("oof",v.at,155) end
    end
end

local function stepPiece(b,dt,cheap)
    if b.rest then return end
    b.vel-=Vector3.yAxis*BALL_GRAVITY*dt
    local pos,normal
    if props.preview or cheap then pos=b.cf.Position+b.vel*dt
    else pos,normal=roll(b.cf.Position,b.vel*dt,b.radius) end
    if normal then
        local into=b.vel:Dot(normal)
        if into<0 then b.vel=(b.vel-into*normal)*.7-into*normal*.35 end
        b.spin*=.6
        b.rest=normal.Y>.6 and b.vel.Magnitude<6
    end
    b.cf=C(pos)*b.cf.Rotation*R(b.spin.X*dt,b.spin.Y*dt,b.spin.Z*dt)
    b.p.CFrame=b.cf
end

function Oof.finish(model,v)
    if v.grade then v.grade:Destroy() end
    for _,p in v.blocks do props.put(p) end
    v.group:Destroy()
    for _,entry in v.refs do entry.refs-=1 end
end
function Oof.advance(model,v,now)
    local t=now-v.start
    if t>=finish or not model.Parent then Oof.finish(model,v) return true end
    local age=t-hit
    local reduced=Root:GetAttribute("ReducedShake")
    local power=if age>=0 then math.exp(-11*age) else 0
    v.kick=if reduced then 0 else power*math.cos(age*41)
    if v.grade then
        v.grade.Brightness=power*(reduced and .05 or .32)
        v.grade.TintColor=Color3.new(1,1,1-.38*power)
        v.grade.Contrast=power*.19
    end
    if not v.popped then
        -- A sharp double take, then a clean joint break.
        local k=ease(t/hit)
        local tilt=math.sin(k*math.pi)
        local root=v.origin:Lerp(v.locked,k)*R(.22*tilt,.08*tilt,.24*tilt)
        v.at=root.Position
        for _,b in v.hull do b.p.CFrame=root*b.frame end
        v.focus=v.at
        if age>=0 then pop(v) end
    end
    if v.popped then
        local delta=(age-v.age)*.58
        v.age=age
        local slices=math.clamp(math.ceil(delta*45),1,5)
        local sum=Vector3.zero
        local fade=ease((age-1.45)/.52)
        for _,b in v.bits do
            for i=1,slices do stepPiece(b,delta/slices,v.cheap) end
            sum+=b.cf.Position
            b.p.Transparency=b.alpha+(1-b.alpha)*fade
            if b.face then b.face.Transparency=fade end
        end
        if #v.bits>0 then v.focus=sum/#v.bits end
    end
    remains[model]=v.focus
end

function Oof.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="Oof"
    local flat=cf.LookVector*V(1,0,1)
    local facing=CFrame.lookAlong(Vector3.zero,if flat.Magnitude>.01 then flat.Unit else -Vector3.zAxis)
    local v={group=group,origin=cf,at=cf.Position,cheap=cheap,mine=model.Name==myId and not props.preview,
        refs={},hull={},blocks={},bits={},rider=0,panels=0,age=0,base=facing.LookVector*6+V(0,21,0)}
    local pos=cf.Position+V(0,1.5,0)
    if not props.preview then
        for _,axis in {facing.LookVector,-facing.LookVector,facing.RightVector,-facing.RightVector,Vector3.yAxis,-Vector3.yAxis} do
            local contact=workspace:Raycast(pos-axis,axis*6.5,solid)
            if contact then pos-=axis*(6.5-contact.Distance) end
        end
    end
    v.locked=C(pos)*facing*R(.18,-.36,-.09)
    for _,p in parts do
        p.Parent=group
        local cut=mainPiece(p)
        local entry=cut and (cache[p.MeshId] or (not cheap and prepare(p)))
        if entry then entry.refs+=1 table.insert(v.refs,entry) end
        table.insert(v.hull,{p=p,frame=cf:ToObjectSpace(p.CFrame),cut=cut,entry=entry})
    end
    if v.mine then
        v.grade=Instance.new("ColorCorrectionEffect")
        v.grade.Name="OofFlash"
        v.grade.Parent=workspace.CurrentCamera
    end
    v.start=os.clock()
    model:SetAttribute("FoldVisualStart",v.start)
    Oof.advance(model,v,v.start)
    return v
end
return Oof
