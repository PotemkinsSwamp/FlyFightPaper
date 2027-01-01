-- A paper print is a material pass over selected existing faces. Roblox allows
-- one texture per MeshPart, so share one thin draw surface per original mesh.
-- Changing the skin only changes TextureID. No uploads or per-skin geometry.
local Asset = game:GetService("AssetService")
local V = Vector3.new
local Print = {}
local cache = {}
local building
local requests = setmetatable({}, {__mode="k"})

-- Authored paint swatches. Preserve trim, accent colours and transparent art.
local paper = {
 crayon={fec90c=true,d89700=true},
 eraser={["111417"]=true,["181c20"]=true},
 rubber={["14161a"]=true},
 paperclip={ffffff=true},
 pencil={c9a46e=true,e7daaf=true,["5b3e1f"]=true},
 popper={fa8d0c=true,ce5e02=true},
 thumbtack={bf732e=true,["6e3e17"]=true},
 spitball={e12323=true,ebe4de=true,f5f5ee=true},
 pellet={}, staple={},
}

-- A gun's faces are gone through a little every frame: the pellet gun's took 45 ms in one go on Alan's PC, several times that on
-- a phone, whenever the first one with a skin came into the room, in the air too (2027-01-01).
local SLICE = .002
local since = 0
local function breathe()
 if os.clock()-since>SLICE then task.wait();since=os.clock() end
end

-- Some originals use a single painted image. Follow the continuous paper
-- island across UV seams instead of cutting a straight line across triangles.
local function island(mesh)
 local keys, links, low = {}, {}, nil
 for _,id in mesh:GetVertices() do
  local p=mesh:GetPosition(id)*10000
  local k=V(math.round(p.X),math.round(p.Y),math.round(p.Z))
  keys[id]=k
  links[k]=links[k] or {}
  if not low or k.Y<low.Y then low=k end
  breathe()
 end
 for _,f in mesh:GetFaces() do
  local ids=mesh:GetFaceVertices(f)
  for i=1,3 do
   local a,b=keys[ids[i]],keys[ids[i%3+1]]
   links[a][b],links[b][a]=true,true
  end
  breathe()
 end
 local seen,queue={[low]=true},{low}
 local i=1
 while queue[i] do
  for k in links[queue[i]] do
   if not seen[k] then seen[k]=true;table.insert(queue,k) end
  end
  i+=1
  breathe()
 end
 return function(id) return seen[keys[id]] end
end

-- Sample the original paint, including its shaded reds. Sampling inside the
-- triangle avoids picking up the neighbouring island across a UV seam.
local redMask
local function redPaint()
 if redMask then return redMask end
 -- AircraftPieces' original colour map. Roblox restricts reading the
 -- SurfaceAppearance.ColorMap property to plugins.
 local image=assert(Asset:CreateEditableImageAsync(Content.fromUri("rbxassetid://125531909434717")),"paint mask memory")
 local size=image.Size
 local pixels=image:ReadPixelsBuffer(Vector2.zero,size)
 image:Destroy()
 local function red(uv)
  local x=math.clamp(math.floor(uv.X*size.X),0,size.X-1)
  local y=math.clamp(math.floor(uv.Y*size.Y),0,size.Y-1)
  local i=4*(y*size.X+x)
  local r,g,b=buffer.readu8(pixels,i),buffer.readu8(pixels,i+1),buffer.readu8(pixels,i+2)
  return r>45 and r>1.55*g and r>1.5*b
 end
 redMask=function(mesh,f)
  local ids=mesh:GetFaceUVs(f)
  local a,b,c=mesh:GetUV(ids[1]),mesh:GetUV(ids[2]),mesh:GetUV(ids[3])
  local mid=(a+b+c)/3
  if not red(mid) then return false end
  local hits=0
  for _,p in {a,b,c} do if red(mid:Lerp(p,.62)) then hits+=1 end end
  return hits>=2
 end
 -- The four pieces normally arrive together. Release the pixel buffer once
 -- their face selections are cached, including if a preview was cancelled.
 local current=redMask
 task.delay(8,function() if redMask==current then redMask=nil end end)
 return redMask
end

-- The chosen faces, as a mesh of their own. (Taking the others out of a copy needs RemoveUnused: 29 ms that can't be split.)
local function selectFaces(mesh,key,paint)
 local connected=if key=="pellet" then island(mesh) else nil
 local lo,hi=V(1,1,1)*math.huge,V(1,1,1)*-math.huge
 local selected,normals={},{}
 for _,f in mesh:GetFaces() do
  local ids=mesh:GetFaceVertices(f)
  local a,b,c=mesh:GetPosition(ids[1]),mesh:GetPosition(ids[2]),mesh:GetPosition(ids[3])
  local normal=(b-a):Cross(c-a).Unit
  local color=mesh:GetColor(mesh:GetFaceColors(f)[1]):ToHex():lower()
  local take=if connected then connected(ids[1]) else paper[key][color]
  if paint then take=paint(mesh,f) end
  if key=="spitball" then
   take=take and math.abs(normal.Y)<.6 and (color~="f5f5ee" or (a+b+c).Y>0)
  end
  if take then
   lo=lo:Min(a):Min(b):Min(c)
   hi=hi:Max(a):Max(b):Max(c)
   table.insert(selected,{f=f,ids=ids,n=normal})
   for _,p in {a,b,c} do normals[p]=(normals[p] or Vector3.zero)+normal end
  end
  breathe()
 end
 if not selected[1] then return nil end
 local center,span=(lo+hi)*.5,hi-lo
 local length=math.max(span.X,span.Y,span.Z,.001)
 local print=assert(Asset:CreateEditableMesh({FixedSize=false}),"print memory")
 local white=print:AddColor(Color3.new(1,1,1),1)
 local points,ways={},{}
 for _,face in selected do
  local n,uv,at,way=face.n,{},{},{}
  for i,id in face.ids do
   local own=mesh:GetPosition(id)
   local p=(own-center)/length
   local u,v=p.Z,p.Y
   if math.abs(n.Y)>.7 then v=p.X
   elseif math.abs(n.Z)>.75 then u=p.X end
   if key=="spitball" then
    u=math.asin(math.sin(math.atan2(p.X,p.Z)))*.24
    v=p.Y*.95
   end
   uv[i]=print:AddUV(Vector2.new(.5+.77*u,.5-.77*v))
   if not points[id] then
    -- Lift along the surface, including inside folds. Scaling the whole print
    -- outward buries recessed faces under the original colour.
    local out=normals[own]
    points[id]=print:AddVertex(own-center+(if out.Magnitude>.001 then out.Unit*length*.0018 else Vector3.zero))
   end
   at[i]=points[id]
  end
  for i,id in mesh:GetFaceNormals(face.f) do
   ways[id]=ways[id] or print:AddNormal(mesh:GetNormal(id))
   way[i]=ways[id]
  end
  local f=print:AddTriangle(at[1],at[2],at[3])
  print:SetFaceUVs(f,uv)
  print:SetFaceColors(f,{white,white,white})
  print:SetFaceNormals(f,way)
  breathe()
 end
 return center,print
end

local function make(part,key)
 local mesh=assert(Asset:CreateEditableMeshAsync(part.MeshContent,{FixedSize=false}),"print memory")
 local ok,result=pcall(function()
  since=os.clock()
  local center,print=selectFaces(mesh,key,key=="staple" and redPaint() or nil)
  mesh:Destroy()
  if not center then return {plain=true} end
  mesh=print
  -- Drop the editable topology buffers before caching. The print never bends.
  local fixed=assert(Asset:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true}),"compact print memory")
  mesh:Destroy()
  mesh=fixed
  local template=Asset:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  template.Name="PaperPrint"
  template.CanCollide=false
  template.CanTouch=false
  template.CanQuery=false
  template.CastShadow=false
  template.Massless=true
  return {mesh=mesh,template=template,center=center}
 end)
 if not ok then mesh:Destroy();error(result) end
 return result
end

local function shared(part,key)
 local id=part.MeshId
 -- Only one temporary full-size edit at a time, even when the hangar
 -- preloads several previews together.
 while building and not cache[id] do building.Event:Wait() end
 if cache[id] then return cache[id] end
 local ready=Instance.new("BindableEvent")
 building=ready
 local ok,value=pcall(make,part,key)
 if ok then cache[id]=value else warn("Paper print "..key..": "..tostring(value)) end
 building=nil
 ready:Fire()
 ready:Destroy()
 return cache[id]
end

function Print.apply(part,skin,shape)
 local key=part:GetAttribute("Look")
 if not paper[key] or (key~="staple" and not part.Name:match("Mount%d+%-body$")) then return end
 local image=skin and skin.tier~="mythical" and not part:GetAttribute("SkinHidden")
  and (skin.picture or (shape and shape.pictures and shape.pictures.color))
 requests[part]=image
 local old=part:FindFirstChild("PaperPrint")
 if not image then
  if old then old:Destroy() end
  return
 end
 local data=shared(part,key)
 if not data or data.plain or not part.Parent or requests[part]~=image or part:GetAttribute("SkinHidden") then return end
 old=part:FindFirstChild("PaperPrint")
 local surface=old or data.template:Clone()
 surface.TextureID="rbxassetid://"..image
 if old then return end
 surface.Size=data.template.MeshSize*(part.Size/part.MeshSize)
 -- The scale is read each time: a plane hung in the Hangar is shrunk after its print is made.
 local function follow() surface.CFrame=part.CFrame*CFrame.new(data.center*(part.Size/part.MeshSize)) end
 follow()
 surface.Transparency=part.Transparency
 surface.LocalTransparencyModifier=part.LocalTransparencyModifier
 surface.Anchored=part.Anchored
 if not surface.Anchored then
  local weld=Instance.new("WeldConstraint")
  weld.Part0,weld.Part1=part,surface
  weld.Parent=surface
 end
 surface.Parent=part
 local connections={}
 for _,property in {"Transparency","LocalTransparencyModifier"} do
  table.insert(connections,part:GetPropertyChangedSignal(property):Connect(function()
   surface[property]=part[property]
  end))
 end
 if surface.Anchored then
  -- Once the move is over: set in the middle of a whole plane's PivotTo, the print was moved twice and the hung
  -- planes' guns lost theirs (2026-12-19).
  table.insert(connections,part:GetPropertyChangedSignal("CFrame"):Connect(function() task.defer(follow) end))
 end
 surface.Destroying:Once(function()
  for _,connection in connections do connection:Disconnect() end
 end)
end
return Print
