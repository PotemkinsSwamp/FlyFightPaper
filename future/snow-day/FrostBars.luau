-- Edge ice grows on the existing paper, leaving the lettering and cells intact.
local Frost = require(script.Parent.Frost)
local blue = Color3.fromRGB(132,207,255)
local ink = Color3.fromRGB(21,62,102)
local heat = Color3.fromRGB(164,50,14)

local function ice(parent, side, dx, length)
	local tip = Instance.new("Frame")
	tip.Name, tip.BackgroundTransparency = "IceTip", 1
	tip.Position = UDim2.new(side,side==0 and dx or -dx-12,1,-6)
	tip.Parent = parent
	for j=0,1 do
		local facet=Instance.new("Frame")
		facet.BorderSizePixel = 0
		facet.Size, facet.Position = UDim2.fromScale(.5,1), UDim2.fromScale(j*.5,0)
		facet.BackgroundColor3 = j==0 and Color3.fromRGB(92,172,230) or Color3.fromRGB(202,247,255)
		local g = Instance.new("UIGradient")
		g.Rotation = j==0 and 135 or 45
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.48,0),
			NumberSequenceKeypoint.new(.52,1),NumberSequenceKeypoint.new(1,1),
		})
		g.Parent,facet.Parent = facet,tip
	end
	return function(f)
		tip.Visible = f>.1
		tip.Size = UDim2.fromOffset(12, math.floor(length*f))
	end
end

local function direction(plane,elapsed)
	local origin = plane:FindFirstChild("Root")
	if not origin or not elapsed then return "" end
	local nearest, dist
	for i,pos in Frost.sites do
		local on,fade=Frost.phase(i,elapsed)
		if not on then continue end
		local d=(pos-origin.Position).Magnitude + (fade < .45 and 3000 or 0)
		if not dist or d<dist then nearest,dist=pos,d end
	end
	if not nearest then return "" end
	local v = workspace.CurrentCamera.CFrame:PointToObjectSpace(nearest)
	local turn = math.deg(math.atan2(v.X,-v.Z))
	local way = math.abs(turn)<16 and "ahead" or math.abs(turn)>148 and "behind" or turn<0 and "left" or "right"
	if origin.Position.Y > 195 then way ..= " & low" end
	return "Heater "..way
end

return function(left, rows, paper, art)
	local strip = paper.image(left,"WinterNote",art.hud.notebook,0,0,558,63)
	paper.keepShape(strip,art.hud.notebook)
	strip.AnchorPoint = Vector2.zero
	local label = paper.words(strip,"ColdStatus","",32,4,494,55,34)
	label.TextScaled,label.TextXAlignment=true,Enum.TextXAlignment.Center
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize,cap.Parent = 34,label
	local crystals={}
	local edges={}
	for _,row in rows do
		local gradient = Instance.new("UIGradient")
		table.insert(edges, gradient)
		gradient.Parent = row.strip
		for side=0,1 do
			for i,length in {12,19,10,15} do
				table.insert(crystals,ice(row.strip,side,4+i*12,length))
			end
		end
	end
	local intensity, last, drawn = 0, 0, -1
	return function(plane,touch,boost)
		local now=workspace:GetServerTimeNow()
		local epoch=script.Parent.Parent:GetAttribute("SnowRound")
		local active=epoch and plane:GetAttribute("State")=="FLYING"
		local frost=active and plane:GetAttribute("SnowFrost") or 0
		local mode=active and plane:GetAttribute("SnowHeat") or ""
		local dt=math.min(.2,now-last)
		last=now
		intensity += (frost-intensity)*math.min(1,dt*5)
		if intensity<.001 then intensity=0 end
		local step=math.round(intensity*40)
		if step~=drawn then
			drawn=step
			local white=Color3.new(1,1,1)
			local rim=white:Lerp(Color3.fromRGB(50,160,255),math.min(1,intensity*2))
			local field=white:Lerp(blue,intensity*.78)
			local colors=ColorSequence.new({
				ColorSequenceKeypoint.new(0,rim), ColorSequenceKeypoint.new(.04+.26*intensity,field),
				ColorSequenceKeypoint.new(.5,white:Lerp(blue,intensity*.45)),
				ColorSequenceKeypoint.new(.96-.26*intensity,field),ColorSequenceKeypoint.new(1,rim),
			})
			for _,edge in edges do edge.Color=colors end
			for _,update in crystals do update(intensity) end
		end
		strip.Visible = frost>0 or mode~=""
		if not strip.Visible then return end
		strip.Position = UDim2.fromOffset(0,touch and 244 or boost and -61 or 10)
		local warming = mode ~= ""
		strip.ImageColor3 = warming and Color3.fromRGB(255,218,137) or Color3.fromRGB(191,234,255)
		label.TextColor3 = warming and heat or ink
		local penalty = math.round((plane:GetAttribute("SnowLoss") or 0)*100)
		local powered = (plane:GetAttribute("Lift") or 0)>0 or plane:GetAttribute("Boosting")
		local status = powered and penalty>0 and ("Frost  -%d%% speed"):format(penalty) or "Frost"
		label.Text = mode=="Warm" and "Warmed up!" or mode=="Thaw" and "Thawing" or status.."   /   "..direction(plane,now-epoch)
	end
end
