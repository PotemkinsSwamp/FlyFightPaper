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
 -- Phone auto-fire (Alan 2026-10-28, Settings): FIRE (weapon 1) shoots by itself while its ring says the shots land.
 -- The 2 weapon stays hold-to-use.
 local auto=false
 -- A burst stays "held" until its last round is out, so a quick click's later rounds still get a fresh aim
 -- (Alan 2026-11-06: tapped staples drifted off the ring; after the release they flew along a stale aim).
 local burstUntil={0,0}
 local function down(which) return held[which] or which==1 and auto or os.clock()<burstUntil[which] end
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
  local direction,range,onRing=effects.aim(body,which)
  remote:FireServer({group=which,down=down(which) and not Root:GetAttribute("OverlayOpen"),repeating=Touch.active() or nil,direction=direction,range=range,onRing=Run:IsStudio() and onRing or nil,at=workspace:GetServerTimeNow(),life=life,seq=seq})
 end
 Input.InputBegan:Connect(function(input,processed)
  if processed or Input:GetFocusedTextBox() or Root:GetAttribute("OverlayOpen") then return end
  local which=groupFor(input)
  if which then held[which]=true;burst(which);effects.press(which,true);send(which) end
 end)
 Input.InputEnded:Connect(function(input)
  local which=groupFor(input)
  if which then held[which]=false;effects.press(which,false);send(which) end
 end)
 local finger2=false -- phones: a finger on the 2 button (held[2] follows it, see phone2)
 Input.WindowFocusReleased:Connect(function()held={false,false};finger2=false;effects.press(1,false);effects.press(2,false);send(1);send(2)end)
 -- Not in the lessons (Alan 2026-10-29: they teach firing when the dot turns red); the Range keeps it.
 local function inLesson() return Root:GetAttribute("TutorialOpen")==true and Root:GetAttribute("TutorialLesson")~="range" end
 -- Phones, holding 2 (Alan 2026-12-14): a one-shot-at-a-time weapon (crayon, pencil) waits until its diamond is red or
 -- yellow (its shots land), FIRE's auto-fire rule, so the first shot isn't spent before the aim guide has the nose on.
 -- Held on, it fires as each shot is ready while it stays on. Sprays fire at once. Settings > Auto-fire off: at once.
 local function phone2()
  local waits=Root:GetAttribute("AutoFire")~=false and not inLesson() and effects.oneAtATime(2)
  local want=finger2 and (not waits or FlightState.onTarget2==true) and not Root:GetAttribute("OverlayOpen")
  if want==held[2] then return end
  held[2]=want;if want then burst(2) end;effects.press(2,down(2));send(2)
 end
 -- Phones: the Fire buttons (TouchControls) hold the triggers like the mouse buttons.
 Touch.onFire=function(which,isDown) if Root:GetAttribute("OverlayOpen") then isDown=false end;if which==2 then finger2=isDown;phone2();return end;held[which]=isDown;if isDown then burst(which) end;effects.press(which,down(which));send(which) end
 -- Studio test hook: the player attribute DevFire holds the left trigger (Studio MCP can't press the game's mouse).
 if Run:IsStudio() then
  local player=Players.LocalPlayer
  player:GetAttributeChangedSignal("DevFire"):Connect(function() held[1]=player:GetAttribute("DevFire")==true;effects.press(1,held[1]);send(1) end)
  -- DevFire2: a finger on the phone's 2 button (the waiting rule above); set DevSecond too for the aim guide's diamond.
  player:GetAttributeChangedSignal("DevFire2"):Connect(function() Touch.onFire(2,player:GetAttribute("DevFire2")==true) end)
 end
 -- While firing, refresh the aim 30 times a second: the server fires each round along the latest aim it has,
 -- and a 0.1 s old aim misses a turning plane at range. Idle triggers resync 10 times a second.
 Run.Heartbeat:Connect(function(dt)
  clock+=dt
  effects.setRepeating(Touch.active())
  local nowAuto=Touch.active() and Root:GetAttribute("AutoFire")~=false and FlightState.onTarget==true and not Root:GetAttribute("OverlayOpen") and not inLesson()
  if nowAuto~=auto then auto=nowAuto;effects.press(1,down(1));send(1) end
  if finger2 then phone2() end
  -- Phones, Settings "Fast gun on FIRE" (on by default; Alan 2026-12-14): the server puts the faster gun on the big
  -- FIRE button and says so in the player attribute FastFirst, which the HUD and these triggers read.
  local fast=Touch.active() and Root:GetAttribute("FasterOnFire")~=false
  if fast~=fastSent then fastSent=fast;flightAction:FireServer("fastFirst",fast) end
  for which=1,2 do if burstUntil[which]>0 and os.clock()>=burstUntil[which] then burstUntil[which]=0;effects.press(which,down(which));send(which) end end
  local firing=down(1) or down(2)
  if clock>=(firing and 1/30 or .1) then
   clock=0
   for which=1,2 do if down(which) or not firing then send(which) end end
  end
 end)
end
return Controller
