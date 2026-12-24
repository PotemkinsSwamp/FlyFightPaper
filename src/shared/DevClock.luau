-- The game's day clock (UTC seconds). Studio only: the FlyFightPaper folder's DevDays attribute ("Dev: next day")
-- moves it on whole days, so the daily gift, missed days and new missions can be tried without waiting a day.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local studio = game:GetService("RunService"):IsStudio()
local Clock = {}

local function offset() return studio and (Root:GetAttribute("DevDays") or 0) * 86400 or 0 end
function Clock.unix() return os.time() + offset() end -- server
function Clock.now() return workspace:GetServerTimeNow() + offset() end -- client: the server's time
function Clock.ahead() -- client: how many seconds this player's own clock is ahead of UTC (0 when it can't be read)
	local ok, seconds = pcall(function()
		local now = DateTime.now()
		local here = now:ToLocalTime()
		return DateTime.fromUniversalTime(here.Year, here.Month, here.Day, here.Hour, here.Minute, here.Second).UnixTimestamp - now.UnixTimestamp
	end)
	return ok and seconds or 0
end

return Clock
