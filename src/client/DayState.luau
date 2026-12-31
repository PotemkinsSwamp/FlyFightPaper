-- The day's mode as the server last told it (DayView; server/DayModes, docs/systems/day-modes.md), for every screen that shows it.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local DayState = { view = nil, changed = Instance.new("BindableEvent"), me = tostring(game:GetService("Players").LocalPlayer.UserId) }
local planes = workspace:WaitForChild("Planes")
local names = {}

Root:WaitForChild("DayView").OnClientEvent:Connect(function(view)
	DayState.view = view
	DayState.changed:Fire()
end)
Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snapshot)
	for _, pilot in snapshot.pilots or {} do names[pilot.actorId] = pilot.displayName end
end)

function DayState.mode() return DayState.view and DayState.view.mode end
function DayState.left(at) return at and math.max(0, at - workspace:GetServerTimeNow()) or 0 end
function DayState.plane(id) return id and planes:FindFirstChild(id) or nil end
function DayState.name(id) return names[id] or "?" end
return DayState
