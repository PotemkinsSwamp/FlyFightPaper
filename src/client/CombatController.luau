local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local Root=RS:WaitForChild("FlyFightPaper")
local Controller={}
function Controller.start(getPlane,effects)
 local remote=Root:WaitForChild("CombatInput")
 local flightAction,fastSent=Root:WaitForChild("FlightAction"),nil
 local held={false,false};local seq,life,clock=0,nil,0
 local Touch=require(script.Parent.TouchControls)
 local FlightState=require(script.Parent.FlightController).state
 -- Phone auto-fire (Alan 2026-10-28; on for everybody and for both weapons since 2026-12-26, docs/decisions/2026-12-26-auto-fire-always-on-shoots-what-lands.md):
 -- each weapon shoots by itself while its own shots land, so both do where the two marks cross. The Guided Eraser has its own lock and stays a tap.
 local auto={false,false}
 -- A burst stays "held" until its last round is out, so a quick click's later rounds still get a fresh aim
 -- (Alan 2026-11-06: tapped staples drifted off the ring; after the release they flew along a stale aim).
 local burstUntil={0,0}
 -- A menu or the scoreboard is up: a click is for it, not for the guns.
 local function menu() return Root:GetAttribute("OverlayOpen") or Root:GetAttribute("StandingsOpen") end
 local function down(which) return held[which] or auto[which] or os.clock()<burstUntil[which] end
 local function burst(which) local seconds=effects.burstSeconds(which);if seconds then burstUntil[which]=os.clock()+seconds end end
 local function groupFor(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.KeyCode==Enum.KeyCode.ButtonR2 then return 1 end
  if input.UserInputType==Enum.UserInputType.MouseButton2 or input.KeyCode==Enum.KeyCode.ButtonL2 then return 2 end
 end
 local function send(which)
  local p=getPlane();if not p or not p.Parent or p:GetAttribute("State")~="FLYING" then return end
  if life~=p:GetAttribute("Life") then life=p:GetAttribute("Life");seq=0 end
  local body=p:FindFirstChild("Root");if not body then return end
  seq+=1
  local direction,range,onRing,above=effects.aim(body,which)
  remote:FireServer({group=which,down=down(which) and not menu(),repeating=Touch.active() or nil,direction=direction,range=range,above=above,onRing=Run:IsStudio() and onRing or nil,at=workspace:GetServerTimeNow(),life=life,seq=seq})
 end
 Input.InputBegan:Connect(function(input,processed)
  if processed or Input:GetFocusedTextBox() or menu() then return end
  local which=groupFor(input)
  if which then held[which]=true;burst(which);effects.press(which,true);send(which) end
 end)
 Input.InputEnded:Connect(function(input)
  local which=groupFor(input)
  if which then held[which]=false;effects.press(which,false);send(which) end
 end)
 local function letGo() held={false,false};effects.press(1,false);effects.press(2,false);send(1);send(2) end
 Input.WindowFocusReleased:Connect(letGo)
 Root:GetAttributeChangedSignal("StandingsOpen"):Connect(function() if Root:GetAttribute("StandingsOpen") then letGo() end end)
 -- Not in the lessons (Alan 2026-10-29: they teach firing when the dot turns red); the Range keeps it.
 local function inLesson() return Root:GetAttribute("TutorialOpen")==true and not ({range=true,quick=true,crash=true,crash2=true,crash3=true})[Root:GetAttribute("TutorialLesson")] end -- (the Crash Course offers it)
 -- Phones: the Fire buttons (TouchControls) hold the triggers like the mouse buttons. The aim guide locks onto the weapon
 -- whose button was pressed last (Alan 2026-12-15: "basically like a switch": with 2 held to aim, a one-shot crayon or
 -- pencil could not be timed). Auto-fire is no press: it never takes the lock back.
 Touch.onFire=function(which,isDown)
  if menu() then isDown=false end
  held[which]=isDown
  if isDown then FlightState.guideGroup=which;burst(which) end
  effects.press(which,down(which));send(which)
 end
 -- Studio test hook: the player attribute DevFire holds the left trigger (Studio MCP can't press the game's mouse).
 if Run:IsStudio() then
  local player=Players.LocalPlayer
  player:GetAttributeChangedSignal("DevFire"):Connect(function() held[1]=player:GetAttribute("DevFire")==true;effects.press(1,held[1]);send(1) end)
  -- DevFire2: a finger on the phone's 2 button (the aim guide locks onto its diamond); DevFire1: one on FIRE.
  player:GetAttributeChangedSignal("DevFire1"):Connect(function() Touch.onFire(1,player:GetAttribute("DevFire1")==true) end)
  player:GetAttributeChangedSignal("DevFire2"):Connect(function() Touch.onFire(2,player:GetAttribute("DevFire2")==true) end)
 end
 -- While firing, refresh the aim 30 times a second: the server fires each round along the latest aim it has,
 -- and a 0.1 s old aim misses a turning plane at range. Idle triggers resync 10 times a second.
 Run.Heartbeat:Connect(function(dt)
  clock+=dt
  effects.setRepeating(Touch.active())
  local allowed=Touch.active() and Root:GetAttribute("AutoFire")~=false and not menu() and not inLesson() and not Touch.noAuto -- (noAuto: the course's eraser step; the pellets shot too, Alan 2026-12-29)
  for which=1,2 do
   local on=allowed and FlightState.lands[which]==true
   if on~=auto[which] then auto[which]=on;effects.press(which,down(which));send(which) end
  end
  -- Phones, Settings "Fast gun on FIRE" (on by default; Alan 2026-12-14): the server puts the faster gun on the big
  -- FIRE button and says so in the player attribute FastFirst, which the HUD and these triggers read.
  local fast=Touch.active() and Root:GetAttribute("FasterOnFire")~=false
  if fast~=fastSent then fastSent=fast;flightAction:FireServer("fastFirst",fast) end
  for which=1,2 do if burstUntil[which]>0 and os.clock()>=burstUntil[which] then burstUntil[which]=0;effects.press(which,down(which));send(which) end end
  local firing=down(1) or down(2)
  FlightState.firing=firing -- (MatchTips: the first shots end the "how to shoot" line)
  FlightState.firing2=down(2) -- (MatchTips: and the first of the second gun, the line about it)
  if clock>=(firing and 1/30 or .1) then
   clock=0
   for which=1,2 do if down(which) or not firing then send(which) end end
  end
 end)
end
return Controller
