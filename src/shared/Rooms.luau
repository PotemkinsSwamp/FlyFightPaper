-- The places with desks, walls and toys: the classroom (workspace.Arena), and the small towns the server puts up beside it for the people in
-- them (server/SmallTown; workspace.SmallTowns, a folder made as the server starts).
local RunService=game:GetService("RunService")
local Rooms={}
-- A slow phone's own hidden world (Alan 2026-12-30, docs/plan/SLOW-PHONES-PLAN.md): LightMode moves the real town in here once its plain copy
-- stands. A WorldModel outside the workspace is never drawn, yet answers rays and touches with the very same pieces, so a plane still
-- crashes exactly where it did. Whatever asks where the room is solid on a player's screen asks through the calls below: they look in both.
local hidden=RunService:IsClient() and Instance.new("WorldModel") or nil
if hidden then hidden.Name="HiddenTown";hidden.Parent=game:GetService("ReplicatedStorage") end
Rooms.hidden=hidden
Rooms.moved=0 -- pieces in there now (LightMode); none: only the workspace is asked
local here={workspace}
local both={workspace,hidden}
function Rooms.worlds() return Rooms.moved>0 and both or here end
local function nearer(a,b) return if b and (not a or b.Distance<a.Distance) then b else a end
function Rooms.raycast(from,way,params)
 local hit=workspace:Raycast(from,way,params)
 return if Rooms.moved>0 then nearer(hit,(hidden::any):Raycast(from,way,params)) else hit
end
function Rooms.spherecast(from,radius,way,params)
 local hit=workspace:Spherecast(from,radius,way,params)
 return if Rooms.moved>0 then nearer(hit,(hidden::any):Spherecast(from,radius,way,params)) else hit
end
-- What planes, shots and cameras stop at, for a raycast's or overlap's Include list. Towns that go up later are in it too.
function Rooms.solid()
 local list={workspace:FindFirstChild("Arena") or workspace:WaitForChild("GreyboxRoom")}
 table.insert(list,workspace:FindFirstChild("SmallTowns") or workspace:WaitForChild("SmallTowns",10))
 table.insert(list,workspace:FindFirstChild("DeskKids") or workspace:WaitForChild("DeskKids",10))
 table.insert(list,hidden)
 return list
end
-- The avatars sitting at the classroom's desks (server/AvatarService).
function Rooms.kids()
 local folder=workspace:FindFirstChild("DeskKids")
 return folder and folder:GetChildren() or {}
end
-- Every place on this screen: `room` holds its desks, `toys` its toys and buildings.
function Rooms.all()
 local list,arena,towns={},workspace:FindFirstChild("Arena"),workspace:FindFirstChild("SmallTowns")
 if arena and arena:FindFirstChild("CityToys") then table.insert(list,{room=arena,toys=arena.CityToys}) end
 for _,town in towns and towns:GetChildren() or {} do table.insert(list,{room=town,toys=town}) end
 return list
end
function Rooms.desk(name)
 for _,place in Rooms.all() do local desk=place.room:FindFirstChild(name);if desk then return desk end end
 return nil
end
return Rooms
