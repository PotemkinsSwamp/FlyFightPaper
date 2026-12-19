-- Snow Day, local trial. Use the existing round epoch, including on late joins.
local Blizzard = {}
local root = script.Parent.Parent
local player = game:GetService("Players").LocalPlayer
local starts = {45,160,275,390}
local duration, warning = 40, 8
function Blizzard.window(epoch,now)
    for _,offset in starts do
        local first=epoch+offset
        if now>=first and now<first+duration then return first,first+duration end
    end
end
local function ease(t)
	t=math.clamp(t,0,1)
	return t*t*(3-2*t)
end

-- Strength, warning, wind direction, time since the leading edge.
function Blizzard.sample(elapsed)
	if elapsed then
		for i,start in starts do
			local age=elapsed-start
			if age>=-warning and age<duration then
				if age<0 then return 0,math.ceil(-age),0,age end
				local envelope=ease(age/7)*ease((duration-age)/9)
				-- Stagger the gusts. The nearby opening stays visible even at the peak.
				local gust=.90+.065*math.sin(age*.71)+.035*math.sin(age*1.43)
				return envelope*gust,0,if i%2==1 then 1 else -1,age
			end
		end
	end
	return 0,0,0,0
end

-- Cold ramps with the front and eases with the retreat, without pulsing
-- the plane's speed on every visual gust.
function Blizzard.cold(elapsed)
	local power,_,_,age=Blizzard.sample(elapsed)
	if power==0 then return 0 end
	return ease(age/7)*ease((duration-age)/9)
end

function Blizzard.current()
	-- The enclosed showroom is above the playable room. Keep the storm
	-- clock running, but keep its fog and camera snow outside the set.
	local camera=workspace.CurrentCamera
	if player and camera and camera.CFrame.Position.Y>2500 and root:GetAttribute("OverlayOpen") then return 0,0,0,0 end
	local epoch=root:GetAttribute("SnowRound")
	if not epoch or not player or not player:GetAttribute("InMatch") or root:GetAttribute("WinnersMoment")
		or root:GetAttribute("TutorialOpen") then return 0,0,0,0 end
	return Blizzard.sample(workspace:GetServerTimeNow()-epoch)
end

function Blizzard.notice()
	local paper=script.Parent.SnowNotice
	local setArt=require(paper).start(root,function(now)
		local _,count,_,age=Blizzard.current()
		if count>0 then return now-age-warning end
	end,warning)
	local ok=pcall(function()
		local chunks={}
		for i=1,#paper:GetChildren() do chunks[i]=paper["SnowInk"..i].Value end
		local raw=game:GetService("EncodingService"):Base64Decode(buffer.fromstring(table.concat(chunks)))
		local sheet=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(612,408)})
		sheet:WritePixelsBuffer(Vector2.zero,sheet.Size,raw)
		setArt(Content.fromObject(sheet))
	end)
	if not ok then warn("Blizzard uses the plain paper notice") end
end

function Blizzard.range(power)
	return 900-600*ease(power)
end

function Blizzard.obscured(from,to)
	local power=Blizzard.current()
	return power>0 and (from-to).Magnitude>Blizzard.range(power)
end

-- One fog owner. Chalk can interrupt the snow and give it back mid-gust.
function Blizzard.visibility(lighting,atmosphere,clear,chalkColor)
	local changed=false
	local winter=Color3.fromRGB(205,222,248)
	return function(chalk,power)
		local on=chalk or power>0
		if not on and not changed then return end
		if changed~=on and atmosphere then atmosphere.Parent=if on then nil else lighting end
		changed=on
		if chalk then
			lighting.FogColor,lighting.FogStart,lighting.FogEnd=chalkColor,40,380
		elseif on then
			lighting.FogColor=winter
			lighting.FogStart=80
			lighting.FogEnd=math.min(clear.finish,495/math.max(power,.01))
		else
			lighting.FogColor,lighting.FogStart,lighting.FogEnd=clear.color,clear.start,clear.finish
		end
	end
end

return Blizzard
