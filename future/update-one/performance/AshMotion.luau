local function billows(s,now,frame,eye)
	local mesh = s.mesh
	local elapsed = now-s.start
	local camera = eye or (frame * Vector3.new(0,12,18))
	local dragon = s.kind == "dragon_embers"
	local dark, lightAsh = if dragon then dragonCoal else coal, if dragon then dragonAsh else ashLight
	local look
	if eye and not s.previewSpeed and (eye-frame.Position).Magnitude<=180 and not game:GetService("VRService").VREnabled then
		local cam=workspace.CurrentCamera
		if cam and cam.ViewportSize.Y>1 then look=cam.CFrame.LookVector end
	end
	local batch=s.ashBatch
	if not batch then
		batch={{},{},{},{},{},{}}
		s.ashBatch=batch
	end
	local points,positions,tints,colors,alphaIds,alphas=table.unpack(batch)
	for _,buffer in batch do table.clear(buffer) end
	local np,nc,na=0,0,0
	for bank=0,BANKS-1 do
		local phase = elapsed/2.3 + bank/BANKS
		local k = phase%1
		local seed = bank*2.39996 + math.floor(phase)*1.7
		local opacity = (if dragon then smooth(k/0.068) else smooth((k-0.065)/0.105))*(1-smooth((k-0.63)/0.37))
		if not s.previewSpeed then opacity *= smooth((elapsed-k*2.3)/0.12) end
		local f = past(s,now-k*DURATION)
		-- Each pair of smaller rolls grows out of the same parent and moves
		-- with it. The broad centres overlap along the flight path.
		local swell = (if dragon then 0.72+1.27*smooth(k/0.16)+0.54*k else 0.62+1.55*smooth(k/0.25)+0.84*k)*s.lavaScale
		local bankSize = swell*(0.94+0.16*math.sin(bank*1.32)+0.07*math.sin(seed*3.2))
		local a = seed+0.55*math.sin(4*k+seed)
		local radial = f.RightVector*math.cos(a)+f.UpVector*math.sin(a)
		local base = f.Position + radial*swell*0.23
		local roll = f.Rotation*CFrame.Angles(k*2,seed+k,seed+2*k)
		local axis = frame:VectorToObjectSpace(f.ZVector)
		local light = roll:VectorToObjectSpace(Vector3.new(-0.35,0.84,-0.41))
		local heat = if dragon then (1-smooth(k/0.60))*(0.51+0.23*math.sin(seed)) else (1-smooth(k/0.28))*(0.82+0.18*math.sin(seed))
		local density=opacity
		for child=0,2 do
			local lobe=s.billows[bank*3+child+1]
			local centre,size,outward,opacity=base,bankSize,radial,density
			if child > 0 then
				local angle = a+(child-1)*2.75+0.65*k
				outward = f.RightVector*math.cos(angle)+f.UpVector*math.sin(angle)
				centre += size*(outward*0.91+f.LookVector*0.32*math.sin(seed+child))
				size *= 0.68+0.16*math.sin(seed*2+child)
			end
			local view = camera-centre
			if eye and not s.previewSpeed then opacity *= smooth((view.Magnitude-5)/9) end
			-- A lobe is a separate closed mesh island. Only suppress it when
			-- its entire stretched hull is behind the active world camera.
			if opacity < 0.002 or (look and view:Dot(look)>size*lobe[1].bound+1) then
				if not lobe[1].hidden then
					for _,v in lobe do
						if v.lastAlpha~=0 then
							na+=1
							alphaIds[na],alphas[na]=v.tint,0
							v.lastAlpha=0
						end
					end
					lobe[1].hidden = true
				end
				continue
			end
			lobe[1].hidden = false
			local localPose = frame:ToObjectSpace(CFrame.new(centre)*roll)
			local sight = roll:VectorToObjectSpace(view/math.max(view.Magnitude,0.01))
			local inward = roll:VectorToObjectSpace(-outward)
			for _,v in lobe do
				local facing = v.n:Dot(sight)
				local alpha = opacity*smooth((facing+0.05)/0.79)
				if alpha~=v.lastAlpha then
					na+=1
					alphaIds[na],alphas[na]=v.tint,alpha
					v.lastAlpha=alpha
				end
				local point = localPose*(v.offset*size)
				if child == 0 then
					point += axis*((point-localPose.Position):Dot(axis)*(if dragon then 0.85 else 0.42))
				end
				np+=1
				points[np],positions[np]=v.id,point
				if alpha > 0 then
					local shade = smooth(0.46+0.50*v.n:Dot(light)+v.rough*0.36)
					local hot = heat*smooth((v.n:Dot(inward)+0.53+v.rough*0.4)/0.85)
					nc+=1
					local ash=dark:Lerp(lightAsh,shade)
					tints[nc],colors[nc]=v.tint,if hot==0 then ash else ash:Lerp(ember:Lerp(gold,hot^4),hot)
				end
			end
		end
	end
	if np>0 then mesh:BatchSetValues(points,positions) end
	if nc>0 then mesh:BatchSetValues(tints,colors) end
	if na>0 then mesh:BatchSetValues(alphaIds,alphas) end
end

-- Each row keeps its own identifiers. Only the world-space samples and
-- fades change with the path. Send one set of values per attribute.
local function stripBuffers(s)
	local strips=s.stripData
	if not strips then
		strips={points={},positions={},tints={},alphas={},uv={},coords={}}
		s.stripData=strips
	end
	-- The final visible fire row changes as the wake grows.
	for _,array in strips do table.clear(array) end
	return strips
end

local function submitStrip(s,b)
	local m=s.mesh
	if #b.points>0 then
		m:BatchSetValues(b.points,b.positions)
		m:BatchSetValues(b.tints,b.alphas)
		if #b.uv>0 then m:BatchSetValues(b.uv,b.coords) end
	end
end

local function lavaSection(s,i,frame,k,now,fade,b)
	-- Keep the boundary row. Clear the fully transparent tail once.
	if k>.42 and i>0 and k*(i-1)/i>=.42 then
		local marker=s.slices[1][i]
		if not marker.fullyClear then
			for _,rows in s.slices do
				for j in profile do s.mesh:SetColorAlpha(rows[i].tint[j],0) end
			end
			marker.fullyClear=true
		end
		return
	end
	s.slices[1][i].fullyClear=nil
	local flow=22*k-3.8*now
	local drift=.5*math.sin(7*k-now)
	local span=.12+.6*smooth(k/.15)
	local falloff=1-smooth(k/.42)
	local base=.64+.8*smooth(k/.14)
	local n=#b.points
	for layer,rows in s.slices do
		local row=rows[i]
		local a=layer*math.pi/3+drift
		local shift=Vector3.new(math.sin(flow+layer*2),math.cos(flow*.8+layer),0)*span*s.lavaScale
		local dir=Vector3.new(math.cos(a),math.sin(a),0)*((base+.27*math.sin(flow+layer)^2)*s.lavaScale)
		local v=.76*k-(now*.21%1)+layer*.17
		for j,weight in profile do
			n+=1
			b.points[n],b.positions[n]=row[j],frame*(shift+dir*((j-5)/4))
			b.tints[n],b.alphas[n]=row.tint[j],fade*math.sqrt(weight)*falloff
			if s.mask then
				b.uv[n],b.coords[n]=row.uv[j],Vector2.new((j-1)/42,v)
			end
		end
	end
end
