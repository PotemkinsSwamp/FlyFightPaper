-- Run on the Play client after loading Pirate. Replay turns on a copy of the
-- approved vertices without steering the player or touching the visible mesh.
local p = _G.PXTest
local original = p.cloth
local ids = original.mesh:GetVertices()
local rest = {}
for _, points in {original.front, original.rear, original.flag} do
 for _, v in points do
  rest[v.a], rest[v.b] = v.centre + v.half, v.centre - v.half
 end
end
local function run(sign, hz)
 local pos = table.clone(rest)
 local mesh = {
  GetVertices = function() return ids end,
  GetPosition = function(_, id) return pos[id] end,
  SetPosition = function(_, id, value) assert(rest[id]); pos[id] = value end,
 }
 local s = p.motion.new(mesh, p.groups)
 local dt, at, heading = 1/hz, Vector3.zero, 0
 local tip = s.flag[7]
 local first, moved = {}, {}
 local function step(turn)
  heading += turn*dt
  local rotation = CFrame.Angles(0,heading,0)*CFrame.Angles(0,0,turn*0.6)
  at += rotation.LookVector*105*dt
  p.motion.step(s,CFrame.new(at)*rotation,dt,true)
  for _, sail in {s.front,s.rear} do
   for i=1,9 do
    local v=sail[i]
    assert(pos[v.a]==rest[v.a] and pos[v.b]==rest[v.b],"yard moved")
   end
   local hem=pos[sail[63].a]
   first[sail]=first[sail] or hem
   moved[sail]=math.max(moved[sail] or 0,(hem-first[sail]).Magnitude)
  end
  for _,i in {1,8,15} do
   local v=s.flag[i]
   assert(pos[v.a]==rest[v.a] and pos[v.b]==rest[v.b],"hoist moved")
  end
 end
 for _=1,hz do step(sign) end
 local x=pos[tip.a].X-pos[s.flag[1].a].X
 assert(sign*x>0.65,"flag must trail opposite steering")
 assert(moved[s.front]>0.06 and moved[s.rear]>0.06,"both hems must ripple")
 local before=s.tip
 step(0)
 assert(math.abs(s.tip)>math.abs(before)*0.7,"tip snapped back")
 for _=1,2*hz do step(0) end
 assert(math.abs(s.tip)<0.01 and math.abs(s.bend)<0.01,"turn did not settle")
 return x
end
local results={}
for _,hz in {15,30,60,120} do
 -- Positive Roblox yaw turns the nose left. Local positive X points right.
 results[tostring(hz)]={left=run(1,hz),right=run(-1,hz)}
end
return results
