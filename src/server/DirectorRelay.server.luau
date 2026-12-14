-- Director relay (Studio only; marketing lane, docs/systems/director.md). The Director runs on the client, which can't
-- reach the PC; this carries its takes and tracks to and from tools/director_files.py (127.0.0.1:8766) in pieces.
-- Outside Studio, or for a player without the server's Dev mark, it does nothing.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Http = game:GetService("HttpService")
local relay = Instance.new("RemoteFunction")
relay.Name = "DirectorFiles"
relay.OnServerInvoke = function(player, how, name, part, of, body)
	if player:GetAttribute("Dev") ~= true or type(name) ~= "string" or not name:match("^[%w%.%-_]+$") then return nil, "refused" end
	local ok, result = pcall(function()
		if how == "put" then
			return Http:PostAsync(string.format("http://127.0.0.1:8766/%s?part=%d&of=%d", name, part, of), body, Enum.HttpContentType.TextPlain)
		end
		return Http:GetAsync(string.format("http://127.0.0.1:8766/%s?size=%d&part=%d", name, of, part), true)
	end)
	if ok then return result end
	return nil, tostring(result)
end
relay.Parent = game:GetService("ReplicatedStorage") -- (not under FlyFightPaper: Bootstrap files away what it doesn't know)
