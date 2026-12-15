-- Snow Day, local trial. Use the existing round epoch, including on late joins.
local Blizzard = {}
local root = script.Parent.Parent
local player = game:GetService("Players").LocalPlayer
local starts = {45,160,275,390}
local duration, warning = 40, 8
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
	local epoch=root:GetAttribute("SnowRound")
	if not epoch or not player or not player:GetAttribute("InMatch") or root:GetAttribute("WinnersMoment")
		or root:GetAttribute("TutorialOpen") then return 0,0,0,0 end
	return Blizzard.sample(workspace:GetServerTimeNow()-epoch)
end

function Blizzard.notice()
	local _,count=Blizzard.current()
	if count>0 then return ("Blizzard in %ds"):format(count) end
	return nil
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
