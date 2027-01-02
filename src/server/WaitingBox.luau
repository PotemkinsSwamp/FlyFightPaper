-- Last Plane Flying's glass box above the classroom (docs/plan/COME-BACK-TOMORROW-PLAN.md "Last Plane Flying"): whoever is
-- out of the round stands and walks there as their own character until the round ends. The only characters in the game
-- (CharacterAutoLoads is off). Bots get none. The box is built once a match, above all a plane can reach (the ducts end
-- at 768); it is not part of the room, so no plane or shot ever asks about it. DayModes starts this.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Box={}
local FLOOR,WIDE,DEEP,HIGH=790,560,280,130 -- the floor's top and the room inside, studs
local TALL,WALK,JUMP=20,40,10 -- a person's height up there, and how fast and high they go

local function part(parent,name,size,at,colour,see)
 local p=Instance.new("Part");p.Name,p.Size,p.Position,p.Color=name,size,at,colour
 p.Anchored,p.CanTouch,p.CastShadow,p.Transparency,p.Material=true,false,false,see,Enum.Material.SmoothPlastic
 p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
 p.Parent=parent;return p
end
local function build()
 local box=Instance.new("Model");box.Name="WaitingBox";box.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
 local glass,white=Color3.fromRGB(150,190,255),Color3.fromRGB(255,255,255)
 local middle=FLOOR+HIGH/2
 -- (`Shine`: the client's Reflectance, off in low mode)
 local function pane(name,size,at,see,shine)
  local p=part(box,name,size,at,glass,see);p.Reflectance=shine;p:SetAttribute("Shine",shine)
 end
 pane("Floor",Vector3.new(WIDE,2,DEEP),Vector3.new(0,FLOOR-1,0),.5,.2)
 pane("Roof",Vector3.new(WIDE,2,DEEP),Vector3.new(0,FLOOR+HIGH+1,0),.96,.05)
 for _,side in {-1,1} do
  pane("Wall",Vector3.new(2,HIGH,DEEP),Vector3.new(side*(WIDE/2+1),middle,0),.93,.08)
  pane("Wall",Vector3.new(WIDE,HIGH,2),Vector3.new(0,middle,side*(DEEP/2+1)),.93,.08)
 end
 local function edge(size,at)
  local p=part(box,"Edge",size,at,white,.25);p.Material,p.CanCollide,p.CanQuery=Enum.Material.Neon,false,false
 end
 for _,a in {-1,1} do
  for _,b in {-1,1} do
   edge(Vector3.new(WIDE,.5,.5),Vector3.new(0,middle+a*HIGH/2,b*DEEP/2))
   edge(Vector3.new(.5,.5,DEEP),Vector3.new(b*WIDE/2,middle+a*HIGH/2,0))
   edge(Vector3.new(.5,HIGH,.5),Vector3.new(a*WIDE/2,middle,b*DEEP/2))
  end
 end
 -- White lines across the floor: you see what you stand on (Alan 2027-01-01: it looked like floating).
 for x=-WIDE/2+40,WIDE/2-40,40 do edge(Vector3.new(.8,.2,DEEP),Vector3.new(x,FLOOR,0)) end
 for z=-DEEP/2+40,DEEP/2-40,40 do edge(Vector3.new(WIDE,.2,.8),Vector3.new(0,FLOOR,z)) end
 box.Parent=workspace
 return box
end

-- The highest and lowest point of a character's own body (not its hats).
local function span(character,root)
 local top,bottom=-math.huge,math.huge
 for _,limb in character:GetChildren() do
  if limb:IsA("BasePart") and limb~=root then top=math.max(top,limb.Position.Y+limb.Size.Y/2);bottom=math.min(bottom,limb.Position.Y-limb.Size.Y/2) end
 end
 return top,bottom
end

local function drop(player)
 local character=player.Character
 if character then player.Character=nil;character:Destroy() end
end

function Box.start(day)
 local flight,random=day.flight,Random.new()
 local box,builtFor
 local seats={} -- [player] = a token while they have (or are getting) a character

 local function wanted(player)
  local rules=day.rules
  if day.mode~="LAST" or not rules or day.over or rules.phase~="FIGHT" or not player.Parent then return false end
  local p=flight.byId[tostring(player.UserId)]
  -- (respawnAt: the fold's own moment first, longer while they watch who got them: FlightService:watch)
  return p~=nil and p.out==true and p.model:GetAttribute("State")~="FLYING" and workspace:GetServerTimeNow()>=(p.respawnAt or 0)
 end
 -- A free place on the floor: of a few, the one furthest from everybody.
 local function spot()
  local best,room=nil,-1
  for _=1,10 do
   local at=Vector3.new(random:NextNumber(-WIDE/2+TALL,WIDE/2-TALL),FLOOR+TALL*.7,random:NextNumber(-DEEP/2+TALL*.6,DEEP/2-TALL*.6))
   local near=math.huge
   for other in seats do
    local root=other.Character and other.Character:FindFirstChild("HumanoidRootPart")
    if root then near=math.min(near,(root.Position-at).Magnitude) end
   end
   if near>room then best,room=at,near end
  end
  return best
 end
 local function spawnIn(player)
  local token={};seats[player]=token
  task.spawn(function()
   local ok,failed=pcall(function()
    player:LoadCharacterAsync()
    local character=assert(player.Character,"no character")
    local humanoid=assert(character:WaitForChild("Humanoid",5),"no humanoid")
    local root=assert(character:WaitForChild("HumanoidRootPart",5),"no root")
    Run.Heartbeat:Wait() -- (joints settle before the measure)
    local top,bottom=span(character,root)
    -- The hips grow with the rest. (Measured off the feet until 2027-01-01: a limb not yet in place made them far too high, and Alan hung in the air, falling.)
    local hips,grow=humanoid.HipHeight,TALL/math.max(1,top-bottom)
    character:ScaleTo(character:GetScale()*grow);humanoid.HipHeight=hips*grow
    humanoid.WalkSpeed,humanoid.UseJumpPower,humanoid.JumpHeight=WALK,false,JUMP
    humanoid.NameDisplayDistance,humanoid.HealthDisplayType=400,Enum.HumanoidHealthDisplayType.AlwaysOff
    character:PivotTo(CFrame.new(spot()))
   end)
   if not ok then warn("WaitingBox: "..tostring(failed)) end
   -- (the round ended or they left while it loaded)
   if seats[player]~=token then if not seats[player] then drop(player) end
   elseif not wanted(player) then seats[player]=nil;drop(player)
   elseif not ok then drop(player);task.wait(2);if seats[player]==token then seats[player]=nil end end
  end)
 end
 local function step()
  local on=day.mode=="LAST" and day.rules~=nil and not day.over
  if box and (not on or builtFor~=day.rules) then box:Destroy();box=nil end
  if on and not box then box,builtFor=build(),day.rules end
  for player in seats do
   if not wanted(player) then seats[player]=nil;drop(player) end
  end
  if not on then return end
  for _,player in Players:GetPlayers() do
   if not wanted(player) then continue end
   if not seats[player] then spawnIn(player);continue end
   local character=player.Character
   local humanoid=character and character:FindFirstChildOfClass("Humanoid")
   local root=character and character:FindFirstChild("HumanoidRootPart")
   if not humanoid or not root or humanoid.WalkSpeed~=WALK then continue end -- (still being made)
   local at=root.Position
   if humanoid.Health<=0 then seats[player]=nil;drop(player) -- (a new one at the next step)
   elseif at.Y<FLOOR-5 or at.Y>FLOOR+HIGH or math.abs(at.X)>WIDE/2+2 or math.abs(at.Z)>DEEP/2+2 then character:PivotTo(CFrame.new(spot())) end
  end
 end

 Players.PlayerRemoving:Connect(function(player) if seats[player] then seats[player]=nil;drop(player) end end)
 local clock=0
 Run.Heartbeat:Connect(function(dt)
  clock+=dt
  if clock<.2 then return end
  clock=0;step()
 end)
end
return Box
