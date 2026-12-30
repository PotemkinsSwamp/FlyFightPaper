-- The places with desks, walls and toys: the classroom (workspace.Arena), and the small towns the server puts up beside it for the people in
-- them (server/SmallTown; workspace.SmallTowns, a folder made as the server starts).
local Rooms={}
-- What planes, shots and cameras stop at, for a raycast's or overlap's Include list. Towns that go up later are in it too.
function Rooms.solid()
 local list={workspace:FindFirstChild("Arena") or workspace:WaitForChild("GreyboxRoom")}
 table.insert(list,workspace:FindFirstChild("SmallTowns") or workspace:WaitForChild("SmallTowns",10))
 return list
end
-- Every place on this screen: `room` holds its desks and seated kids, `toys` its toys and buildings.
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
