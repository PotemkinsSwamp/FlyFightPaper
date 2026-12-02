-- The game's day clock (UTC seconds). Studio only: the FlyFightPaper folder's DevDays attribute ("Dev: next day")
-- moves it on whole days, so the daily gift, missed days and new missions can be tried without waiting a day.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local studio = game:GetService("RunService"):IsStudio()
local Clock = {}

local function offset() return studio and (Root:GetAttribute("DevDays") or 0) * 86400 or 0 end
function Clock.unix() return os.time() + offset() end -- server
function Clock.now() return workspace:GetServerTimeNow() + offset() end -- client: the server's time

return Clock
