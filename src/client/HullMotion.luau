-- Local deformation only. Keep the fitted MeshPart, its appearance and its weld.
-- If editable memory is unavailable the original painted hull stays in place.
local assets = game:GetService("AssetService")
local Flight = require(script.Parent.FlightMotion)
local Hull = {}
local V,C = Vector3.new,CFrame.new
local bodies = setmetatable({},{__mode="k"}) -- body -> its w

function Hull.clear(w)
	w.closed = true
	w.generation = (w.generation or 0)+1
	if w.original then w.original:Destroy() w.original,w.weld=nil,nil end
	if w.mesh then w.mesh:Destroy() w.mesh=nil end
	if w.rim then w.rim.mesh:Destroy() w.rim=nil end
end

function Hull.sleep(w)
	if not w.started then return end
	if w.points and w.original and w.body.Parent then
		local size=w.body.Size
		w.body:ApplyMesh(w.original)
		w.body.Size=size
	end
	if w.rim and w.rim.part.Parent then
		local size=w.rim.part.Size
		w.rim.part:ApplyMesh(w.rim.plain)
		w.rim.part.Size=size
	end
	Hull.clear(w)
	w.points,w.started,w.angle=nil,nil,nil
end

-- Roblox draws no shadow for an editable mesh (by design), so the plain copy rides inside the body and throws it.
-- Black ForceField at .7 is all but unseen and still casts; from .75 up the shadow is gone (measured 2026-12-16).
-- It sits beside Appearance, not in it: deaths and throws copy every part in there.
local function shade(w)
	local copy = w.original
	copy.Name = "SkinShadow"
	copy.Material,copy.Color,copy.Transparency = Enum.Material.ForceField,Color3.new(),.7
	copy.CFrame = w.body.CFrame
	w.weld = Instance.new("Weld")
	w.weld.Part0,w.weld.Part1 = w.body,copy
	w.weld.Parent = copy
	copy.Parent = w.body.Parent.Parent
end

-- The points of `mesh` that move, added to the list.
local function moving(w,mesh,center,points)
	for _,id in mesh:GetVertices() do
		local v = mesh:GetPosition(id)
		local p = (v+center)/8.4
		local aft = p.Z+.5
		if w.id=="race_car" then
			-- Board and both end plates only. The two supports and tall fins stay fixed.
			if math.abs(p.X)>.12 and p.Y>.21 and aft<.85 then
				table.insert(points,{id,v,mesh=mesh})
			end
		elseif aft>.79 then
			local u = math.clamp((aft-.79)/.206,0,1)
			table.insert(points,{id,v,u*u,mesh=mesh})
		end
	end
	return points
end

local function build(w,center,generation)
	local mesh = assets:CreateEditableMeshAsync(w.body.MeshContent,{FixedSize=true})
	if not mesh then return end
	if generation~=w.generation then mesh:Destroy() return end
	w.mesh = mesh
	local points = moving(w,mesh,center,{})
	assert(#points>0,"Missing moving surface")
	local part = assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
	if generation==w.generation and w.body.Parent then
		w.original=w.body:Clone()
		w.original:ClearAllChildren()
		if not w.preview then shade(w) end
		local size = w.body.Size
		w.body:ApplyMesh(part)
		w.body.Size = size
		w.points = points
	end
	part:Destroy()
	-- A torn hole's white edge (PaperBites) goes along.
	local rim = w.points and w.body.Parent and w.body.Parent:FindFirstChild("TornEdge-"..w.body.Name)
	if not rim then return end
	local edge = assets:CreateEditableMeshAsync(rim.MeshContent,{FixedSize=true})
	local bent = edge and assets:CreateMeshPartAsync(Content.fromObject(edge),{CollisionFidelity=Enum.CollisionFidelity.Box})
	if bent and generation==w.generation and rim.Parent then
		w.rim = {part=rim,plain=rim:Clone(),mesh=edge}
		w.rim.plain:ClearAllChildren()
		local size = rim.Size
		rim:ApplyMesh(bent)
		rim.Size = size
		w.angle = nil
		moving(w,edge,center,w.points)
	elseif edge then edge:Destroy() end
	if bent then bent:Destroy() end
end

function Hull.new(w,box)
	w.drive = Flight.new()
	local center = (V(table.unpack(box.min))+V(table.unpack(box.max)))*.5
	w.pivot = V(0,.246,.764-.5)*8.4-center
	w.center = center
end

-- The body holds still, in the mesh it was given, so another can be put on it (PaperBites); the next step bends that one.
function Hull.still(body)
	if bodies[body] then Hull.sleep(bodies[body]) end
end

local function start(w)
	bodies[w.body] = w
	w.started = true
	w.closed = false
	w.generation = (w.generation or 0)+1
	local generation=w.generation
	task.spawn(function()
		local ok,err = pcall(build,w,w.center,generation)
		if not ok and generation==w.generation then
			Hull.clear(w)
			warn("Skin motion "..w.id..": "..tostring(err))
		end
	end)
end

function Hull.step(w,model,dt)
	if not w.started then start(w) end
	if w.weld then -- a hair behind the body as the sun sees it: level with it, it would shade the paint
		w.weld.C0 = C(w.body.CFrame:VectorToObjectSpace(game.Lighting:GetSunDirection()*-.06))
	end
	local s = w.drive
	local state = model:GetAttribute("State")
	Flight.sample(s,w.body.CFrame,dt,not w.preview and (state=="FLYING" or state=="TAKEOFF"))
	if w.id=="race_car" then
		s.phase = (s.phase+dt*(.48+.7*s.wind+.22*s.push))%1
		local sweep = math.min(2*s.phase,1)*2.05-.45
		w.top.Transparency = 0
		w.top.UVOffset = Vector2.new(0,.5+(sweep-w.tail)/.7)
		local target = if w.preview then math.max(0,math.sin(s.time*1.35))^5
			elseif state=="FLYING" and model:GetAttribute("Braking") then 1 else 0
		s.brake += (target-s.brake)*(1-math.exp(-10*dt))
		local angle = math.rad(6*s.wind-28*s.brake)
		if w.points and (not w.angle or math.abs(angle-w.angle)>.001) then
			w.angle = angle
			local cf = C(w.pivot)*CFrame.Angles(angle,0,0)*C(-w.pivot)
			for _,p in w.points do p.mesh:SetPosition(p[1],cf*p[2]) end
		end
	else
		s.phase += dt*(3.5+3*s.wind+1.3*math.abs(s.turn))
		if not w.points or s.time<(w.nextSwim or 0) then return end
		w.nextSwim = s.time+1/45
		local bend = (.22+.15*s.wind+.09*math.abs(s.turn))*math.sin(s.phase)-.29*s.turn
		for _,p in w.points do p.mesh:SetPosition(p[1],p[2]+V(bend*p[3],0,0)) end
	end
end
return Hull
