-- Move the Crane's folded panels about the original paper seams.
local Flight = require(script.Parent.FlightMotion)
local InView = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.InView)
local Paper = {}
local worn = {}
local C,R = CFrame.new,CFrame.Angles
function Paper.clear(model) worn[model]=nil end

function Paper.new(model,shape,placed,preview)
	local pivots = {}
	for _,name in {"head","tail","wingL","wingR"} do
		local box = shape.pieces[name]
		local lo,hi = Vector3.new(table.unpack(box.min)),Vector3.new(table.unpack(box.max))
		local cf,size = table.unpack(placed[name])
		pivots[name] = cf*C(-(lo+hi)*.5*size/(hi-lo))
	end
	local w = {pivots=pivots,parts={},drive=Flight.new(),preview=preview,base=placed.body[1]}
	worn[model]=w
	return w
end

function Paper.add(w,part,cf,weld)
	local name = part.Name:sub(6)
	if name=="body" then w.body=part return end
	-- Small decorations on each wing travel with that sheet. Leave the centreline fixed.
	if not w.pivots[name] then
		if math.abs(cf.X)<math.abs(w.pivots.wingR.X) then return end
		name = if cf.X<0 then "wingL" else "wingR"
	end
	table.insert(w.parts,{part=part,weld=weld,base=cf,group=name})
end

function Paper.step(now,eye,near)
	for model,w in worn do
		local body = w.body
		if not model.Parent or (body and not body.Parent) then worn[model]=nil continue end
		if not body or model:GetAttribute("Still") then continue end
		local dt = math.clamp(now-(w.last or now),0,.1)
		w.last=now
		if not w.preview and ((body.Position-eye).Magnitude>near or not InView.sees(body.Position,40)) then continue end
		local frame = body.CFrame*w.base:Inverse()
		local state = model:GetAttribute("State")
		local s = w.drive
		Flight.sample(s,frame,dt,not w.preview and (state=="FLYING" or state=="TAKEOFF"))
		s.phase += dt*(2.2+1.1*s.wind+.9*s.push)
		local beat = math.sin(s.phase+.18*math.sin(s.phase))*math.rad(5+4*s.wind+2*s.push)
		local trim = .022*s.turn
		local pose = {
			wingR=R(0,0,beat-trim),wingL=R(0,0,-beat-trim),
			head=R(.017*math.sin(s.phase-.6),-.032*s.turn,0),
			tail=R(-.034*math.sin(s.phase-.9),-.067*s.turn,0),
		}
		for name,p in w.pivots do pose[name]=p*pose[name]*p:Inverse() end
		for _,item in w.parts do
			local cf = pose[item.group]*item.base
			if item.weld then item.weld.C0=cf else item.part.CFrame=frame*cf end
		end
	end
end
return Paper
