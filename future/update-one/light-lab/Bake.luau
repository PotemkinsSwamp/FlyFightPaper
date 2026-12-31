draw(pieces)
local lists={{},{},{},{}}
local function placement(i)
    return CFrame.new(if i%2==1 then -660 else 660,480,if i<=2 then -420 else 420)
end
local extents=V(1018,550,1018)
for _,f in faces do
    local pos=f[4] and f[4].Position or f[1][1]
    local i=(if pos.X<0 then 1 else 2)+(if pos.Z<0 then 0 else 2)
    local cf=placement(i)
    for _,v in f[1] do
        local p=cf:PointToObjectSpace(v):Abs()
        assert(p.X<extents.X and p.Y<extents.Y and p.Z<extents.Z, tostring(v).." "..tostring(f[4]))
    end
    table.insert(lists[i],f)
end
for i,list in lists do build(list,"Town",placement(i),extents) end
local built={}
for _,d in arena.CityToys:GetChildren() do
    if d.Name~="desk-hangar" then continue end
    local kind=labDeskType(d)
    if built[kind] then continue end
    local own={}
    for _,p in arena.CityToys:GetChildren() do
        if DESK[p.Name] and labBelongs(p,d.CFrame,kind) then table.insert(own,p) end
    end
    faces={}
    draw(own)
    assert(not next(unread),"Desk mesh unreadable")
    local before=#made
    build(faces,kind,d.CFrame,V(175,200,301))
    assert(#made==before+1)
    built[kind]=#own
end
local sizes={}
for i,m in made do
    local n=#m.mesh:GetFaces()
    assert(n<=20000)
    table.insert(sizes,n)
end
_G.FFP_LAB_DRAFT={made=made,folder=folder,groups=groups,pieces=pieces}
return {parts=#pieces,meshes=#made,triangles=triangles,counts=table.concat(sizes,","),desks=built,seconds=os.clock()-started}
