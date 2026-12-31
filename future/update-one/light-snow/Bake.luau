-- Offline only. Build separate rigid meshes for the four existing animation tracks.
assert(not _G.WinterDraft,"Release the previous draft first")
local giant=game.ReplicatedStorage.MapShelf.Winter.PondGiant
local base=giant["01 Packed snow"].Base.Position
for _,kit in {{"Head",2,3,4},{"Left",6,8},{"Right",7,9},{"Tails",5}} do
    local list={}
    for _,g in giant:GetChildren() do
        if not table.find(kit,tonumber(g.Name:sub(1,2))) then continue end
        for _,p in g:GetChildren() do
            if p.Name~="Paper brow" and p.Name~="Knit fold" then table.insert(list,p) end
        end
    end
    faces={}
    draw(list)
    assert(#faces>0 and #faces<PER_MESH)
    build(faces,kit[1],CFrame.new(base),V(225,240,225))
end
local study=game.StarterPlayer.StarterPlayerScripts.SnowStudy
local function decode(source)
    local values={}
    for i=1,#source:GetChildren()-1 do values[i]=source[source.Name..i].Value end
    local b=game:GetService("EncodingService"):Base64Decode(buffer.fromstring(table.concat(values)))
    local function vec(i) return V(buffer.readf32(b,i),buffer.readf32(b,i+4),buffer.readf32(b,i+8)) end
    local nv,nf=buffer.readu16(b,12),buffer.readu16(b,14)
    local verts={}
    for i=0,nv-1 do
        local j=16+i*18
        verts[i]={vec(j),V(buffer.readi8(b,j+12),buffer.readi8(b,j+13),buffer.readi8(b,j+14)).Unit,
            Color3.fromRGB(buffer.readu8(b,j+15),buffer.readu8(b,j+16),buffer.readu8(b,j+17))}
    end
    local frames={}
    for i=16+18*nv+6*nf,buffer.len(b)-1,52 do
        local cf={}
        for j=0,11 do cf[j+1]=buffer.readf32(b,i+4*j) end
        local scale=buffer.readf32(b,i+48)
        table.insert(frames,{CFrame.new(table.unpack(cf))*CFrame.new(vec(0)*scale),scale})
    end
    return verts,frames,nv
end
local function writer(em)
    local colors={}
    local function put(v,cf,scale)
        local pos,normal,c=v[1],v[2],v[3]
        local ck=c:ToHex()
        colors[ck]=colors[ck] or em:AddColor(c,1)
        return {em:AddVertex(cf*(pos*scale)),em:AddNormal(cf:VectorToWorldSpace(normal)),colors[ck]}
    end
    local function tri(i,j,k)
        local id=em:AddTriangle(i[1],j[1],k[1])
        em:SetFaceNormals(id,{i[2],j[2],k[2]})
        em:SetFaceColors(id,{i[3],j[3],k[3]})
    end
    return put,tri
end
-- Preserve all six colour bands, the full shoulder and the original tip.
local spikes=decode(study.IceCluster)
mesh("Ice",CFrame.identity,V(.001,.001,.001),function(em)
    local put,tri=writer(em)
    local tip=Vector3.zero
    for i=0,47,8 do tip+=spikes[i+6][1]/6 end
    for i=0,47,8 do
        spikes[i+6][1]=tip
        local v={}
        for _,j in {0,1,2,3,6} do v[j]=put(spikes[i+j],CFrame.identity,1) end
        tri(v[0],v[1],v[3]); tri(v[0],v[3],v[2]); tri(v[2],v[3],v[6])
    end
end)
-- Keep every flake and the two independent winds. Four faces replace six.
for layer=0,1 do
    local name="Flakes"..layer.."_1"
    local pts,_,count=decode(study[name])
    mesh(name,CFrame.identity,V(.001,.001,.001),function(em)
        local put,tri=writer(em)
        for j=0,count-1,5 do
            local v={}
            local c=(pts[j+3][1]+pts[j+4][1])*.5
            local r=(pts[j+3][1]-c).Magnitude
            local rot=CFrame.Angles(j*.1,j*1.23,j*.7)
            for k,d in {V(1,1,1),V(1,-1,-1),V(-1,1,-1),V(-1,-1,1)} do
                local dir=rot*d.Unit
                v[k]=put({c+dir*r*1.08,dir,pts[j][3]},CFrame.identity,1)
            end
            tri(v[1],v[2],v[3]);tri(v[1],v[3],v[4]);tri(v[1],v[4],v[2]);tri(v[2],v[4],v[3])
        end
    end)
end
local regions={}
for _,source in study:GetChildren() do
    local name=source.Name
    if not (name:match("^Powder_car") or name:match("^Powder_tree") or name=="Powder_bus") then continue end
    local pts,frames,count=decode(source)
    for _,frame in frames do
        local at=frame[1].Position
        local index=(if at.X< -325 then 1 elseif at.X>325 then 3 else 2)+(if at.Z<0 then 0 else 3)
        regions[index]=regions[index] or {}
        table.insert(regions[index],{frame[1],frame[2],name,pts,count})
    end
end
local sizes={}
for k=1,6 do
    local items=regions[k]
    local origin=CFrame.new(((k-1)%3-1)*660,228,if k<=3 then -380 else 380)
    sizes[k]=#items
    mesh("Powder"..k,origin,V(995,420,995),function(em)
        local put,tri=writer(em)
        for _,item in items do
            local cf=origin:ToObjectSpace(item[1])
            local vertices=0
            for _,steps in if item[3]=="Powder_tree-bushy" then {9,7,7} elseif item[3]=="Powder_tree-pine" then {12,12,12} else {12} do
                local ring={}
                for level=0,3 do
                    local row={}
                    local keep=if steps==12 then 8 elseif steps==9 then 7 else 6
                    for i=0,keep-1 do
                        local j=math.floor(i*steps/keep+.5)
                        row[i+1]=put(item[4][vertices+level*steps+j],cf,item[2])
                    end
                    if level>0 then
                        for j=1,keep do local prev=(j-2)%keep+1
                            tri(ring[prev],ring[j],row[j]);tri(ring[prev],row[j],row[prev])
                        end
                    end
                    ring=row
                end
                vertices+=steps*4
            end
            assert(vertices==item[5])
        end
    end)
end
local counts={}
for i,row in made do
    local n=#row.mesh:GetFaces()
    counts[row.name]=n
    assert(n<=20000)
end
_G.WinterDraft={made=made,folder=folder,sizes=sizes}
return {counts=counts,sizes=sizes}