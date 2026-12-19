-- Moving surfaces on the approved review hulls. Group indices come from
-- their source meshes. No atlas copies, trail particles or collision changes.
local Panel = {}
local V,C,R = Vector3.new,CFrame.new,CFrame.Angles
local white = Color3.new(1,1,1)
local sin = math.sin

local function light(part,pos,color,range)
	local a=Instance.new("Attachment")
	a.Position=pos
	a.Parent=part
	local l=Instance.new("PointLight")
	l.Color=color
	l.Range=range
	l.Parent=a
	return l
end

local function group(mesh,ids,vertices)
	local points,lo,hi={},Vector3.one*math.huge,-Vector3.one*math.huge
	for _,index in ids do
		local id=vertices[index]
		local p=mesh:GetPosition(id)
		lo,hi=lo:Min(p),hi:Max(p)
		points[id]=p
	end
	return {points=points,center=(lo+hi)*.5,span=hi-lo}
end

local function move(mesh,g,cf)
	if g.pose then g.pose(cf) return end
	for id,p in g.points do mesh:SetPosition(id,cf*p) end
end

local function tint(w,key,value)
	if w.tint then w.tint(key,value) return end
	local color=w.colors[key]
	if color then w.mesh:SetColor(color,Color3.new(value,value,value)) end
end

function Panel.new(kind,body,groups,stones,fitted)
	local mesh,part=body.em,body.ship
	local w={kind=kind,mesh=mesh,colors={},groups={},lights={},length=16.83}
	local faces,vertices
	if fitted then
		w.groups,w.tint=fitted.groups,fitted.tint
	else
		faces,vertices=mesh:GetFaces(),mesh:GetVertices()
	end
	for key,ids in groups do
		if kind=="mech" then
			w.groups[key]=group(mesh,ids,vertices)
		else
			local c=mesh:AddColor(white,1)
			w.colors[key]=c
			for _,index in ids do mesh:SetFaceColors(faces[index],{c,c,c}) end
		end
	end
	if kind=="crystal" and not fitted then
		w.stones=stones.em
		local v=w.stones:GetVertices()
		assert(#v%6==0)
		for i=1,6 do
			local ids={}
			for j=1,#v/6 do ids[j]=(i-1)*#v/6+j end
			w.groups[i]=group(w.stones,ids,v)
		end
	end
	if kind=="crystal" then
		w.lights.core=light(part,V(0,.48,1),Color3.fromRGB(45,207,255),6)
		w.lights.tail=light(part,V(0,.1,8.1),Color3.fromRGB(53,170,255),2.6)
	elseif kind=="ufo" then
		for _,side in {-1,1} do
			w.lights[side]=light(part,V(side*4.4,.1,4.2),Color3.fromRGB(43,255,68),1.9)
		end
	elseif kind=="rocket" then
		-- A recessed hot disc just inside the existing nozzle.
		local flame=Instance.new("Part")
		flame.Name="Engine glow"
		flame.Shape=Enum.PartType.Cylinder
		flame.Material=Enum.Material.Neon
		flame.Anchored=true
		flame.CanCollide=false
		flame.CanTouch=false
		flame.CanQuery=false
		flame.CastShadow=false
		-- On the hull from the start, its first step sets the spot: made at the world's middle, it counted in the plane's
		-- size and the Hangar hung the Rocket out of sight (2026-12-19).
		flame.Size,flame.CFrame=V(.045,.84,.84),part.CFrame
		flame.Parent=part
		w.flame=flame
		w.lights.jet=light(flame,V(.16,0,0),Color3.fromRGB(255,131,45),3.4)
	elseif kind=="mech" then
		w.vents={}
		for _,side in {-1,1} do
			local a=Instance.new("Attachment")
			a.Position=w.groups[(side<0 and "L" or "R").."3"].center+V(side*.07,.26,0)
			a.Parent=part
			local steam=Instance.new("ParticleEmitter")
			steam.Enabled=false
			steam.Texture="rbxasset://textures/particles/smoke_main.dds"
			steam.EmissionDirection=if side<0 then Enum.NormalId.Left else Enum.NormalId.Right
			steam.Speed=NumberRange.new(3,5)
			steam.SpreadAngle=Vector2.new(13,16)
			steam.VelocityInheritance=.96
			steam.Lifetime=NumberRange.new(.23,.42)
			steam.Size=NumberSequence.new(.17,.86)
			steam.Transparency=NumberSequence.new(.56,1)
			steam.Parent=a
			table.insert(w.vents,steam)
		end
	end
	if fitted then
		w.fitted=fitted
		for _,a in part:GetChildren() do
			if a:IsA("Attachment") and (a:FindFirstChildOfClass("PointLight") or a:FindFirstChildOfClass("ParticleEmitter")) then
				a.Position=(a.Position-fitted.center)*fitted.scale
			end
		end
		for _,l in w.lights do l.Range*=fitted.scale end
	end
	return w
end

function Panel.step(w,s,frame,dt,braking)
	local t=s.time
	if w.kind=="pixel" then
		s.phase += dt*(2.4+1.8*s.wind)
		local tick=math.floor(s.phase)%8
		if tick~=w.tick then
			w.tick=tick
			tint(w,"left",tick%2==0 and 1 or .37)
			tint(w,"right",tick%2==1 and 1 or .37)
			tint(w,"middle",tick%4<2 and 1 or .58)
			tint(w,"pads",tick==7 and .16 or 1)
			tint(w,"tips",tick%2==0 and .63 or 1)
		end
	elseif w.kind=="ufo" then
		s.phase += dt*(3.1+1.7*s.wind+2*s.push)
		for _,side in {-1,1} do
			local pulse=.5+.5*side*sin(s.phase)
			tint(w,side<0 and "L" or "R",math.min(1,.46+.54*pulse+.35*s.push))
			w.lights[side].Brightness=.2+1.9*pulse+2*s.push
		end
		for i=1,4 do tint(w,tostring(i),math.min(1,.69+.3*sin(s.phase-i*.87)+.28*s.push)) end
		-- Lift into a slow hover on the brake. Start each lift on the upward
		-- stroke, then let the hull settle smoothly when thrust resumes.
		local held = braking == true
		local hover = w.hover or 0
		if held and not w.held and hover < .08 then w.wave = 0 end
		w.held = held
		hover += ((held and 1 or 0)-hover)*(1-math.exp(-dt*(held and 6 or 4.5)))
		w.hover = hover
		w.wave = ((w.wave or 0)+dt*3.45)%(2*math.pi)
		local lift = .105*sin(t*2.25)*(1-hover)+hover*(.52+.48*sin(w.wave))
		local pitch = math.rad(hover*(3.1+1.9*sin(w.wave-.45)))
		local roll = math.rad(hover*2.1*sin(w.wave*.57))
		return frame*C(0,lift*(w.fitted and w.fitted.scale or 1),0)*R(pitch,0,roll)
	elseif w.kind=="crystal" then
		local pulse=.5+.5*sin(t*2.7)
		tint(w,"core",.76+.24*pulse)
		w.lights.core.Brightness=.37+.45*pulse+.35*s.push
		w.lights.tail.Brightness=.65+.75*pulse
		w.lag=(w.lag or 0)+(-s.turn*.38-(w.lag or 0))*(1-math.exp(-4*dt))
		for i,g in w.groups do
			local a=t*(1.85+.09*i)+i*2.4
			local drift=V(w.lag+.055*sin(a*.73),.15*sin(a),.19*s.push+.045*sin(a*.8))
			move(w.stones,g,C(g.center+drift)*R(.044*sin(a),.09*sin(a*.6),-.17*w.lag)*C(-g.center))
		end
	elseif w.kind=="rocket" then
		local heat=math.clamp(.27+.45*s.wind+.27*s.push+.05*sin(31*t)+.035*sin(47*t+.8*sin(9*t)),0,1)
		local diameter=.84+.31*heat
		local scale=w.fitted and w.fitted.scale or 1
		w.flame.Size=V(.045,diameter,diameter)*scale
		w.flame.Color=Color3.fromRGB(255,72,14):Lerp(Color3.fromRGB(255,245,153),heat)
		w.flame.CFrame=frame*C(V(0,.67,8.39)*scale)*R(0,-math.pi/2,0)
		w.lights.jet.Brightness=.5+3*heat
	elseif w.kind=="mech" then
		s.phase += dt*(.14+.055*s.wind)
		local age=s.phase%1
		local lift=math.clamp(math.min(age/.044,(.21-age)/.065),0,1)
		lift=lift*lift*(3-2*lift)
		if age>.037 and age<.14 and not w.open then
			for _,v in w.vents do v:Emit(6) end
		end
		w.open=age>.037 and age<.14
		local travel=math.max(lift,.55*s.push)
		if w.travel~=travel then
			w.travel=travel
			for name,g in w.groups do
				local side=name:sub(1,1)=="L" and -1 or 1
				local pivot=g.center+V(0,g.span.Y*.5,-g.span.Z*.24)
				local cf=if name:sub(2)=="ram" then C(0,0,-.16*travel)
					else C(pivot)*R(0,0,side*.41*travel)*C(-pivot)
				move(w.mesh,g,cf)
			end
		end
	end
	return frame
end
return Panel
