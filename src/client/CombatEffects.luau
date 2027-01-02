local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local Root=RS:WaitForChild("FlyFightPaper")
local Rooms=require(Root.Shared.Rooms)
local Fans=require(Root.Generated.Gameplay).world.fans
local Catalog=require(Root.Shared.Catalog).new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
local Rules=require(Root.Shared.CombatRules)
local Config=require(Root.Generated.Gameplay).combat
local Aircraft=require(Root.Shared.Aircraft)
local Lines=require(Root.Shared.Lines)
local NameLine=require(script.Parent.NameLine)
local PaperUI=require(script.Parent.PaperUI)
local Audio=require(script.Parent.Audio)
local HitFeel=require(script.Parent.HitFeel)
local Motion=require(script.Parent.WeaponMotion)
local FireShot=require(script.Parent.FireShot)
local MythicalMotion=require(script.Parent.MythicalMotion)
local NoobRider=require(script.Parent.NoobRider)
local NoobGuns=require(script.Parent.NoobGuns)
local FlightState=require(script.Parent.FlightController).state
local BlimpWorld=require(script.Parent.BlimpWorld)
local BlimpBar=require(script.Parent.BlimpBar)
local AimHelp=require(Root.Shared.AimHelp)
local Touch=require(script.Parent.TouchControls)
local convergence=require(Root.Generated.Gameplay).combat.gun_convergence_studs
local Effects={}
-- Gun assist: when the nose is within combat.gun_assist_deg (3; a mouse more the closer the plane, up to 6) of the lead marker, shots go to the marker: a
-- nudge for the nose trailing a moving aim. Alan 2026-10-19: 7 degrees felt like magnetised bullets ("like War
-- Thunder" is the model), 1 too hard; lessons get the same. Phones get a wider one that fades at its edge (AimHelp).
-- `above`, the 4th thing it returns: how far a kicking gun's nose still is over the marker (CombatRules.recoil).
-- Also returns the target's range: both guns meet there. At a fixed 150 studs they crossed and flew past either
-- side of a plane seen from behind at 300 (measured 2026-10-19), though the dot was red on the ring.
function Effects.aim(body,weapon)
 -- The Range has no assist: shots go where the green dot (the nose) points, at the crosshair's range, as in a match
 -- (Alan 2026-10-21). They used to go to the crosshair, which the nose trails while tracking, so the dot sat on the
 -- ring and showed red while the shots flew ~2 degrees ahead: 2% hits on the long row.
 local point=FlightState.aimPoint
 if point then return body.CFrame.LookVector,(point-body.Position).Magnitude end
 local lead=weapon and FlightState.leadFor and FlightState.leadFor(weapon) -- (nil out of this gun's reach: no mark, no help)
 if lead then
  local offset=lead-body.Position
  local look=body.CFrame.LookVector
  local bend=AimHelp.bend(Config,math.deg(math.acos(math.clamp(look:Dot(offset.Unit),-1,1))),offset.Magnitude,Touch.active() or nil,weapon)
  local up=weapon.kick_deg and bend>0 and (FlightState.aimUp or body.CFrame.UpVector)
  local above=up and up*math.max(0,(look-offset.Unit):Dot(up))*bend or nil
  if bend>=1 then return offset.Unit,offset.Magnitude,true,above end -- true: this shot leaves right on the ring (Studio's shot log)
  if bend>0 then return look:Lerp(offset.Unit,bend).Unit,offset.Magnitude,nil,above end
  return look,offset.Magnitude
 end
 -- No target: the guns meet at the shot's full reach, so the streams never cross and spread out on the way
 -- (Alan 2026-11-06: an X past the old fixed 150 studs).
 return body.CFrame.LookVector,weapon and Rules.shotRange(weapon)
end
local colors={pellet=Color3.fromRGB(255,240,170),staple=Color3.fromRGB(220,230,240),rubber=Color3.fromRGB(250,180,100),popper=Color3.fromRGB(90,90,100),thumbtack=Color3.fromRGB(235,60,60),crayon=Color3.fromRGB(60,110,230),spitball=Color3.fromRGB(235,235,225),paperclip=Color3.fromRGB(125,225,255),eraser=Color3.fromRGB(255,145,175),pencil=Color3.fromRGB(255,210,70)}
function Effects.start(getPlane)
 local folder=Instance.new("Folder");folder.Name="CombatEffects";folder.Parent=workspace
 local pool,active={},{}
 local created,activeCount=0,0
 local equipment=Root.Assets:FindFirstChild("EquipmentParts")
 local function acquire(weapon)
  local kind=weapon or "paper"
  pool[kind]=pool[kind] or {}
  local cap=Root:GetAttribute("Quality")=="Low" and 64 or Root:GetAttribute("Quality")=="Medium" and 128 or 256
  if activeCount>=cap then return nil end
  if #pool[kind]>0 then activeCount+=1;local p=table.remove(pool[kind]);p.Transparency=0;return p end
  if created>=cap then
   -- A full pool of another projectile type must not silence this weapon's visuals.
   for _,free in pairs(pool) do if #free>0 then table.remove(free):Destroy();created-=1;break end end
   if created>=cap then return nil end
  end
  created+=1;activeCount+=1
  local look=Aircraft.shotLook(weapon)
  local template=look or weapon and equipment and equipment:FindFirstChild("ammo_"..Aircraft.look(weapon))
  local p=template and template.MeshId~="" and template:Clone() or Instance.new("Part")
  p:SetAttribute("OwnLook",look~=nil)
  p:SetAttribute("EffectKind",kind);p:SetAttribute("EffectRotation",template and template.CFrame.Rotation or CFrame.identity)
  p.Name="ShotVisual";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
  local start=Instance.new("Attachment");start.Name="StreakStart";start.Parent=p
  local finish=Instance.new("Attachment");finish.Name="StreakEnd";finish.Parent=p
  local beam=Instance.new("Beam");beam.Name="Streak";beam.Attachment0=start;beam.Attachment1=finish;beam.FaceCamera=true
  beam.LightEmission=1;beam.Width0=.5;beam.Width1=.15;beam.Enabled=false;beam.Parent=p
  return p
 end
 local function release(id)
  local shot=active[id];if not shot then return end
  if shot.fire then FireShot.release(shot.fire,shot.last or shot.position) end -- a themed shot pops in sparks (or little petals) where it ends
  shot.part.Streak.Enabled=false;shot.part.Parent=nil;table.insert(pool[shot.part:GetAttribute("EffectKind")],shot.part);active[id]=nil;activeCount-=1
 end
 -- Paper shreds and dust puffs: a few pooled emitters moved to each impact and fired with Emit().
 local function emitter(name,texture,color,lifetime,speed)
  local e=Instance.new("ParticleEmitter");e.Name=name;e.Texture=texture;e.Color=ColorSequence.new(color)
  e.Lifetime=lifetime;e.Speed=speed;e.SpreadAngle=Vector2.new(180,180);e.Rate=0;e.LightInfluence=1
  return e
 end
 local function sizes(e,from,to) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,from),NumberSequenceKeypoint.new(1,to)}) end
 local function shredEmitter()
  local e=emitter("Shreds","rbxasset://textures/particles/SquareParticle.png",Color3.fromRGB(246,243,230),NumberRange.new(.6,1.2),NumberRange.new(12,30))
  e.Squash=NumberSequence.new(.6);e.Rotation=NumberRange.new(0,360);e.RotSpeed=NumberRange.new(-420,420)
  e.Acceleration=Vector3.new(0,-35,0);e.Drag=3;sizes(e,.45,.3)
  e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.8,0),NumberSequenceKeypoint.new(1,1)})
  return e
 end
 local function puffEmitter(color)
  local e=emitter("Puff","rbxasset://textures/particles/smoke_main.dds",color,NumberRange.new(.35,.6),NumberRange.new(4,10))
  e.Drag=4;sizes(e,1,4);e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(1,1)})
  return e
 end
 local bursts,burstIndex={},0
 for i=1,8 do
  local a=Instance.new("Attachment");a.Name="CombatBurst";a.Parent=workspace.Terrain
  shredEmitter().Parent=a;puffEmitter(Color3.fromRGB(225,220,205)).Parent=a;bursts[i]=a
 end
 local function burst(position,shreds,puffs,scale)
  if not position or (position-workspace.CurrentCamera.CFrame.Position).Magnitude>700 then return end
  if Root:GetAttribute("Quality")=="Low" then shreds=math.ceil(shreds/2) end
  burstIndex=burstIndex%#bursts+1;local a=bursts[burstIndex];a.WorldPosition=position
  sizes(a.Shreds,.45*scale,.3*scale);sizes(a.Puff,scale,4*scale)
  if shreds>0 then a.Shreds:Emit(shreds) end
  if puffs>0 then a.Puff:Emit(puffs) end
 end
 local feed,feedAt,fading={},0,{}
 -- One more slip in the feed; `entry` = { text, parts, paper }.
 local function addSlip(entry)
  table.insert(feed,entry)
  local full=#feed>4;if full then table.remove(feed,1) end
  -- One notebook slip per line (FlightHUD makes Slip1..4), on FlightHUD's MatchInfo layer, which stays up at the desk too.
  local info=Players.LocalPlayer.PlayerGui:FindFirstChild("MatchInfo");local slips=info and info:FindFirstChild("KillFeed")
  if not slips then return end
  local function paint(i,clear)
   local slip=slips:FindFirstChild("Slip"..i);if not slip then return end
   slip.Visible=feed[i]~=nil;slip.Words.Text=feed[i] and feed[i].text or "" -- (plain, for FlightHUD's pin colour)
   slip.ImageColor3=feed[i] and feed[i].paper or Color3.new(1,1,1)
   for _,piece in {slip,slip.Pin} do piece.ImageTransparency=clear end
   NameLine.draw(slip.Words,feed[i] and feed[i].parts,slip.Size.X.Offset*.82,clear)
  end
  if #fading>0 then -- some were on their way out: all of them again at full strength
   for _,tween in fading do tween:Cancel() end;table.clear(fading)
   for i=1,4 do paint(i,0) end
  else
   -- Only the new line is drawn; the others move up as they are (redrawing all four on every fold was about 200 pieces
   -- made and thrown away, in the busiest moments: 2026-12-21).
   if full then
    local rows={};for i=1,4 do rows[i]=slips:FindFirstChild("Slip"..i) end
    if #rows==4 then
     local places={};for i,row in rows do places[i]=row.Position end
     for i,row in rows do local to=(i-2)%4+1;row.Name="Slip"..to;row.Position=places[to] end
    end
   end
   paint(#feed,0)
  end
  -- After 6 s with nothing new the slips fade, oldest first, and the list starts empty again.
  feedAt=os.clock();local at=feedAt
  task.delay(6,function()
   for i=1,#feed do
    if feedAt~=at then return end
    local slip=slips:FindFirstChild("Slip"..i)
    local line=slip and slip.Words:FindFirstChild("NameLine")
    for _,piece in slip and {slip,slip.Pin,table.unpack(line and line:GetDescendants() or {})} or {} do
     local goal=piece:IsA("TextLabel") and {TextTransparency=1} or piece:IsA("ImageLabel") and {ImageTransparency=1}
     if goal and piece.Parent and not piece.Parent:IsA("TextLabel") then -- (a word's own shadow and edge copies follow it)
      local tween=Tween:Create(piece,TweenInfo.new(.6),goal);table.insert(fading,tween);tween:Play()
     end
    end
    task.wait(.25)
   end
   task.wait(.6);if feedAt~=at then return end
   table.clear(feed);for i=1,4 do paint(i,0) end
  end)
 end
 local FEED_PAPER={fold=Color3.fromRGB(255,205,70),death=Color3.fromRGB(235,110,100),assist=Color3.fromRGB(110,165,240)} -- tints on the white slip
 local myId=tostring(Players.LocalPlayer.UserId)
 -- Hit marker: a red X that snaps in round the nose dot for each confirmed hit (Alan 2026-12-22, of Real Plane Damage's: it "flashed
 -- red on every hit"; white before); a takedown's is bigger, its white edge thicker.
 -- (24 with a hair of white edge since 2026-12-24: 26 and thick was "a little big", 20 with no edge "hard to see".)
 local function marker(gui,kill)
  local nose=gui:FindFirstChild("NoseDot");local x=gui:FindFirstChild("HitMarker")
  if not x then
   x=Instance.new("Frame");x.Name="HitMarker";x.AnchorPoint=Vector2.new(.5,.5);x.BackgroundTransparency=1;x.Parent=gui
   for i,angle in ipairs({45,-45}) do
    local bar=Instance.new("Frame");bar.Name="Bar"..i;bar.AnchorPoint=Vector2.new(.5,.5);bar.Position=UDim2.fromScale(.5,.5)
    bar.Rotation=angle;bar.BorderSizePixel=0
    local edge=Instance.new("UIStroke");edge.Color=Color3.new(1,1,1);edge.Thickness=2;edge.Parent=bar;bar.Parent=x
   end
  end
  x.Position=nose and nose.Position or UDim2.fromScale(.5,.5);local wide=kill and 34 or 24
  x.Size=UDim2.fromOffset(wide*1.6,wide*1.6);Tween:Create(x,TweenInfo.new(.07,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(wide,wide)}):Play()
  for _,bar in ipairs(x:GetChildren()) do
   local fade=TweenInfo.new(kill and .6 or .34,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
   bar.Size=UDim2.new(1,0,0,kill and 4 or 3);bar.BackgroundColor3=Color3.fromRGB(255,45,38);bar.BackgroundTransparency=0;bar.UIStroke.Transparency=0;bar.UIStroke.Thickness=kill and 2 or 1
   Tween:Create(bar,fade,{BackgroundTransparency=1}):Play();Tween:Create(bar.UIStroke,fade,{Transparency=1}):Play()
  end
 end
 local function notify(event)
  if event.kind=="hit" or event.kind=="soak" then
   -- (Deaths have their own animation: PlaneDeaths.) Bigger hits tear off more paper: a pellet a few scraps, a pencil a shower.
   -- A soaking spitball (CombatService:soak) only sheds a few scraps: no hit marker or sound.
   burst(event.position,math.clamp(math.floor(3+event.damage/2),3,30),event.damage>=20 and 2 or 1,event.damage>=20 and 1.6 or 1)
   -- A themed shot goes out in a little puff (smoke, pollen) where it hit (the hit does not say which weapon: a middling shot's width).
   local themed=event.kind=="hit" and FireShot.themed(workspace.Planes:FindFirstChild(event.owner),event.weapon)
   if themed then FireShot.smoke(event.position,.7,themed) end
   if event.target=="blimp" then BlimpWorld.hit(event) end
  end
  local gui=Players.LocalPlayer.PlayerGui:FindFirstChild("FlightHUD");if not gui then return end
  if event.kind=="hit" and event.owner==myId then
   -- (the shot landing, then the paper tearing: HitFeel, in place of the ping that climbed with the combo)
   local target=workspace.Planes:FindFirstChild(event.target)
   marker(gui,event.weak==true);HitFeel.hit(target,event.weapon,event.damage)
   if event.target=="blimp" then BlimpBar.show(event) end
  elseif event.kind=="hit" and event.target==myId then
   FlightState.hitBy={id=event.owner,at=os.clock()} -- (FlightHUD's big red arrow follows them)
  elseif event.kind=="wanted" then
   local mine=event.id==myId
   local raw=mine and "You are MOST WANTED!" or "\1 is MOST WANTED!"
   addSlip({text=raw:gsub("\1",event.name),parts=NameLine.parts(raw,{["\1"]={event.name,event.level and (event.rank or 1),event.prestige}}),paper=FEED_PAPER.death})
  elseif event.kind=="bountyNo" or event.kind=="duelNo" then
   addSlip({text=event.text,paper=FEED_PAPER.death})
  elseif event.kind=="death" or event.kind=="prop" then
   if event.kind=="death" then
   if event.killerId==myId then
    -- The Noob Blade: the old sword's two hits in place of the explosion when you fold someone ("because you're
    -- flying a sword"; "that explosion should be replaced with the sword sound", Alan 2026-12-11).
    local mine=workspace.Planes:FindFirstChild(myId)
    marker(gui,true);Audio.play(mine and mine:GetAttribute("Skin")=="noob_blade" and "old_slash" or "kill")
   end
   -- Lesson crashes and leaving a lesson never reach the kill feed (Alan: they carried into the next match).
   -- The list fills from the top down, newest at the bottom (Alan 2026-10-29); four slips, the oldest drops off the top.
   if event.practice then return end
   -- The names go in as marks (\1 victim, \2 killer) so each gets its rank badge (NameLine); your own name stays "you",
   -- with no badge.
   local victim=event.victimId==myId and "you" or event.victim and "\1"
   local killer=event.killer and (event.killerId==myId and "you" or "\2")
   -- The wanted pilot went down (Alan 2026-12-16): the feed says that instead of how.
   local raw=event.bounty and killer and event.victimId~=myId and (killer=="you" and "You" or killer).." claimed the "..PaperUI.commas(event.bounty).." Paper bounty on "..victim
    or event.wanted and killer and event.victimId~=myId and (killer=="you" and "You" or killer).." took down the MOST WANTED "..victim or Lines.death(event.how or {kind=event.cause=="weapon" and "weapon" or "crash"},victim,killer)
   local parts=NameLine.parts(raw,{["\1"]={event.victim,event.victimRank,event.victimPrestige},["\2"]={event.killer,event.killerRank,event.killerPrestige}})
   -- A slip about you wears a colour (Alan 2026-12-13): red when you are folded, gold when you fold, blue for your assist.
   local paper=event.victimId==myId and FEED_PAPER.death or event.killerId==myId and FEED_PAPER.fold or table.find(event.assists or {},myId) and FEED_PAPER.assist
   addSlip({text=raw:gsub("\1",event.victim or ""):gsub("\2",event.killer or ""),parts=parts,paper=paper})
   end
  end
 end
 local SLIDE=15 -- studs over which a shot drawn from a moved (shape-skin) gun joins its real path
 -- shooter: the plane that fired, when known: a skin with its own shot (the Dragon's fire, the Crane's petal: FireShot) draws that instead.
 local function drawShot(id,weapon,position,direction,speed,expires,time,enemy,fan,shooter,big)
  local part=acquire(weapon)
  if not part then return end
  -- Erasers are missiles: drawn big, with a smoke trail, so everyone can see one coming.
  local row=Catalog:get(weapon);local missile=row and row.homing
  if missile and not part:FindFirstChild("Smoke") then
   local smoke=puffEmitter(Color3.fromRGB(240,236,228));smoke.Name="Smoke";smoke.Rate=70;smoke.Speed=NumberRange.new(1,3)
   smoke.Lifetime=NumberRange.new(.7,1.1);sizes(smoke,1.2,3.5);smoke.Parent=part
  end
  -- The paperclip is a thin wire: a trail of metal glints lets you see it coming (Alan's note 16).
  if weapon=="paperclip" and not part:FindFirstChild("Glint") then
   local glint=emitter("Glint","rbxasset://textures/particles/sparkles_main.dds",Color3.fromRGB(235,245,255),NumberRange.new(.15,.3),NumberRange.new(0))
   glint.Rate=60;glint.LightEmission=1;glint.LightInfluence=0;glint.Rotation=NumberRange.new(0,360);sizes(glint,1.6,0);glint.Parent=part
  end
  if part:IsA("MeshPart") then
   part.Size=Aircraft.shotSize(weapon,missile,part:GetAttribute("OwnLook") and Aircraft.shotLook(weapon))
   if not part:GetAttribute("OwnLook") then part.Material=Enum.Material.SmoothPlastic;part.Color=Color3.new(1,1,1) end
  else part.Material=Enum.Material.Neon;part.Color=colors[weapon];part.Size=Vector3.new(.14,.14,4) end
  big=big or 1;part.Size*=big;part.Streak.Width0=.5*big;part.Streak.Width1=.15*big -- (the blimp's guns are big, and so is what they shoot)
  local rotation=part:GetAttribute("EffectRotation") or CFrame.identity
  local length=math.clamp(speed*.018,8,24)*big
  -- The streak grows out of the gun (see the draw loop): at its full length from the first frame it reached back through
  -- the plane and out behind it (Alan 2026-12-09: "why can I see the weapons shooting starting from behind"; measured on
  -- a plain plane, one frame in seven had a streak 20 studs behind). A reused picture also starts at the gun, not
  -- where its last shot ended.
  part.StreakEnd.Position=Vector3.zero
  part.CFrame=CFrame.lookAt(position,position+direction)*rotation
  part.Parent=folder
  -- Off until it has grown (the draw loop): a reused streak showed its last length behind the gun for a frame or two
  -- each shot, as the reset above, made while the part is out of the world, did not reach the screen (Alan 2026-12-14,
  -- every Paper Pellet shot; gone with the streak hidden).
  part.Streak.Color=ColorSequence.new(colors[weapon]);part.Streak.Enabled=false
  Audio.flight(part,weapon)
  local themed=FireShot.themed(shooter,weapon)
  local fire=themed and FireShot.new(themed,math.max(2*(row and row.projectile_radius or .3),.5),shooter:FindFirstChild("Root")) or nil
  part.LocalTransparencyModifier=fire and 1 or 0 -- the weapon's own shot hides under the themed one (pooled: set every time)
  if fire then part.Streak.Enabled=false end
  active[id]={fire=fire,part=part,length=length,rotation=rotation,position=position,direction=direction,speed=speed,expires=expires,time=time,homing=missile,ballistic=row and not missile and row or nil,flown=0,wobble=row and row.wobble_studs or 0,enemy=enemy,fan=fan,shooter=shooter}
 end
 local function hostile(ownerId)
  local mine=workspace.Planes:FindFirstChild(myId);local other=workspace.Planes:FindFirstChild(ownerId)
  local team=mine and mine:GetAttribute("Team") or ""
  return ownerId~=myId and (team=="" or not other or other:GetAttribute("Team")~=team)
 end
 -- replay: the Director's recorded messages (Studio). While it replays, the live match's messages are not drawn.
 local function receive(events,replay)
  if not replay and Root:GetAttribute("DevReplaying") then return end
  for _,event in ipairs(events) do
   if event.kind=="shot" then
    if event.owner==myId and event.weapon=="eraser" then Players.LocalPlayer:SetAttribute("EraserAwayAt",os.clock()) end
    -- The shooter already drew its own shots on the click frame (erasers wait for the server's lock check).
    if replay or event.owner~=myId or event.weapon=="eraser" then
     if (event.lead or 1)==1 then Motion.fired(workspace.Planes:FindFirstChild(event.owner),event.slot) end
     MythicalMotion.fired(workspace.Planes:FindFirstChild(event.owner),event.slot) -- a gun that opens to fire (the Crane's blossom)
     local shooter=workspace.Planes:FindFirstChild(event.owner);local fired=Catalog:get(event.weapon)
     NoobGuns.fired(shooter,event.slot,fired and fired.shot_interval) -- the Noob Blade: the piece that is the shot leaves its gun
     local move=shooter and shooter:FindFirstChild("Root") and shooter:GetAttribute("SkinGunMove"..tostring(event.slot))
     drawShot(event.id,event.weapon,event.position,event.direction,event.speed,event.expires,event.time,hostile(event.owner),event.fan,shooter,event.owner=="blimp" and 4 or nil)
     if event.owner=="blimp" then BlimpWorld.fired(event.slot);burst(event.position,0,3,5) end
     if move and active[event.id] then active[event.id].slide=shooter.Root.CFrame:VectorToWorldSpace(move)+MythicalMotion.offset(shooter,event.slot) end -- (+ where a hovering gun is right now)
    end
   elseif event.kind=="end" then
    local shot=active[event.id]
    if shot and event.wall and not (shot.fire and FireShot.smoke(event.position,shot.fire.size,shot.fire.kind)) then burst(event.position,2,2,.8) end -- (a look whose hit is all its own, the wisp's plasma, has no paper burst)
    if shot then
     -- A close hit can be received in the same packet as its shot. Give its trail one visible pulse.
     shot.position=event.position;shot.time=workspace:GetServerTimeNow();shot.speed=0;shot.ballistic=nil;shot.expires=shot.time+.08
    end
   elseif event.kind=="update" and active[event.id] then
    local shot=active[event.id];shot.position=event.position;shot.direction=event.direction;shot.flown=event.flown or shot.flown;shot.time=event.time
   else notify(event) end
  end
 end
 Effects.replay=function(events) receive(events,true);if Audio.replay then Audio.replay(events) end end
 Root:WaitForChild("CombatEvents").OnClientEvent:Connect(receive)
 Root:WaitForChild("CombatCosmetics").OnClientEvent:Connect(receive)
 local nearMissAt=0
 local moving,places={},{} -- every shot's move this frame, sent in one call
 -- Moving them was the dearest thing our scripts do (2026-12-30), so shots nobody can see well take turns: behind the camera, and far off in low mode.
 local FAR_SHOT=450
 Run.RenderStepped:Connect(function()
  local now=workspace:GetServerTimeNow()
  local me=workspace.Planes:FindFirstChild(myId);local body=me and me:GetAttribute("State")=="FLYING" and me:FindFirstChild("Root")
  table.clear(moving);table.clear(places)
  local eye,plain=workspace.CurrentCamera.CFrame,Root:GetAttribute("LightMode")==true
  for id,shot in pairs(active) do
   if now>=shot.expires then release(id)
   else
    local elapsed=math.max(0,now-shot.time)
    local speed=shot.homing and Rules.eraserSpeed(shot.speed,shot.flown,Config) or shot.speed
    local position=shot.follow and shot.follow.CFrame:PointToWorldSpace(shot.offset) or shot.ballistic and shot.position+Rules.shotOffset(shot.ballistic,shot.direction,elapsed,shot.fan) or shot.position+shot.direction*speed*(shot.homing and math.min(elapsed,.5) or elapsed)
    if shot.homing then shot.flown+=(position-shot.position).Magnitude;shot.position=position;shot.time=now end
    -- Under a shape skin the gun is drawn moved (SkinShapes): the shot starts there and slides onto its real path within
    -- SLIDE studs, so near its target it is drawn exactly where it is (Alan 2026-11-16: hits looked like misses).
    if shot.slide then position+=shot.slide*math.max(0,1-(shot.homing and shot.flown or shot.speed*elapsed)/SLIDE) end -- erasers count what they have flown
    -- Near miss: an enemy shot passing within a few studs this frame shakes the camera and whooshes.
    if shot.enemy and body and not shot.passed and shot.last then
     local step=position-shot.last;local rel=body.Position-shot.last
     local along=step.Magnitude>0 and math.clamp(rel:Dot(step.Unit),0,step.Magnitude) or 0
     if (rel-(step.Magnitude>0 and step.Unit*along or Vector3.zero)).Magnitude<12 then
      shot.passed=true
      if os.clock()-nearMissAt>.25 then nearMissAt=os.clock();Players.LocalPlayer:SetAttribute("NearMissAt",nearMissAt) end
     end
    end
    if shot.last then NoobRider.passing(shot.shooter,shot.last,position) end -- the Noob Blade's rider turns to wave at whoever shoots at him
    -- A falling shot noses down along its arc.
    local step=shot.ballistic and shot.last and position-shot.last
    local look=step and step.Magnitude>.01 and step.Unit or shot.direction
    shot.last=position
    local off=position-eye.Position
    local turn=if off:Dot(eye.LookVector)<-20 then .1 elseif plain and off.Magnitude>FAR_SHOT then .05 else 0
    if turn>0 and shot.placed and now-shot.placed<turn and now>=shot.placed then continue end
    shot.placed=now
    if shot.wobble and shot.wobble>0 then position+=CFrame.lookAt(Vector3.zero,shot.direction).RightVector*math.sin(elapsed*40)*shot.wobble end
    table.insert(moving,shot.part);table.insert(places,CFrame.lookAt(position,position+look)*(shot.rotation or CFrame.identity))
    if shot.length and not shot.fire then -- themed shots have their own trail
     shot.origin=shot.origin or position
     local grown=math.min(shot.length,(position-shot.origin).Magnitude)
     -- Most frames are at full length. Still allow a homing shot to turn back
     -- toward its starting point. drawShot resets both properties on reuse.
     if grown~=(shot.grown or 0) then
      shot.part.StreakEnd.Position=shot.rotation:VectorToObjectSpace(Vector3.new(0,0,grown))
      shot.part.Streak.Enabled=grown>0
      shot.grown=grown
     end
    end
    if shot.fire then FireShot.place(shot.fire,position,look) end
   end
  end
  workspace:BulkMoveTo(moving,places,Enum.BulkMoveMode.FireCFrameChanged)
  FireShot.flush()
 end)
 local fanClock=0
 Run.Heartbeat:Connect(function(dt)
  fanClock+=dt;if fanClock<.25 then return end;fanClock%=.25
  for _,fan in ipairs(Fans) do
   local center=Vector3.new(table.unpack(fan.center));local half=Vector3.new(table.unpack(fan.halfsize))
   if (center-workspace.CurrentCamera.CFrame.Position).Magnitude<350+half.Magnitude then
    for i=1,3 do
     local part=acquire();if not part then break end
     part.Material=Enum.Material.Neon;part.Color=fan.kind=="upward" and Color3.fromRGB(150,235,245) or Color3.fromRGB(235,245,255);part.Transparency=.55;part.Size=Vector3.new(.12,.12,4)
     local direction=Vector3.new(table.unpack(fan.direction)).Unit
     local now=workspace:GetServerTimeNow();local offset=Vector3.new(math.sin(now*3+i*2)*half.X*.7,math.cos(now*2+i)*half.Y*.7,math.cos(now*3+i*2)*half.Z*.7)
     part.CFrame=CFrame.lookAt(center+offset,center+offset+direction);part.Parent=folder
     active["wind_"..now.."_"..fan.id..i]={part=part,position=center+offset,direction=direction,speed=35,expires=now+.65,time=now}
    end
   end
  end
 end)
 -- Protection bubbles: anchored and moved each frame (no welds onto planes the server simulates), reused when they end.
 local domes,domePool,spareDomes={},{},{}
 local function dome(plane)
  local part=table.remove(spareDomes) or Instance.new("Part")
  part.Name,part.Shape,part.Material,part.Color="ProtectionDome",Enum.PartType.Ball,Enum.Material.ForceField,Color3.fromRGB(120,200,255)
  part.Anchored,part.CanCollide,part.CanQuery,part.CanTouch,part.CastShadow=true,false,false,false,false
  local reach=plane:GetAttribute("ContactSize") or Vector3.new(16,6,16)
  part.Size=Vector3.one*math.max(reach.X,reach.Z)*1.1;part.Parent=folder;domePool[plane]=part
  return part
 end
 -- Damaged planes shed paper below half health and trail grey smoke below a quarter, so a weak plane reads at a glance.
 local damageClock=0
 Run.Heartbeat:Connect(function(dt)
  damageClock+=dt;if damageClock<.25 then return end;damageClock=0
  for _,plane in ipairs(workspace.Planes:GetChildren()) do
   local root=plane:FindFirstChild("Root")
   if root then
    local tatters=root:FindFirstChild("Shreds")
    if not tatters then
     tatters=shredEmitter();tatters.Speed=NumberRange.new(3,8);tatters.Parent=root
     local smoke=puffEmitter(Color3.fromRGB(120,118,112));smoke.Name="DamageSmoke";smoke.Lifetime=NumberRange.new(.8,1.4);smoke.Parent=root
    end
    local ratio=(plane:GetAttribute("Health") or 1)/math.max(1,plane:GetAttribute("OriginalHealth") or plane:GetAttribute("MaxHealth") or 1)
    local flying=plane:GetAttribute("State")=="FLYING"
    tatters.Rate=flying and (ratio<.25 and 14 or ratio<.5 and 5 or 0) or 0
    root.DamageSmoke.Rate=flying and ratio<.25 and 12 or 0
    -- A light-blue bubble while the plane can't be hurt (takeoff and the launch protection).
    local state=plane:GetAttribute("State")
    -- (not round a plane hidden for its launch throw: InHand, LaunchThrow)
    domes[plane]=plane:GetAttribute("Protected") and not plane:GetAttribute("InHand") and (flying or state=="TAKEOFF") and (domes[plane] or dome(plane)) or nil
   end
  end
  for plane,part in pairs(domePool) do if domes[plane]~=part then part.Parent=nil;domePool[plane]=nil;table.insert(spareDomes,part) end end
 end)
 Run.RenderStepped:Connect(function()
  for plane,part in pairs(domes) do local root=plane:FindFirstChild("Root");if root then part.CFrame=root.CFrame else domes[plane]=nil end end
 end)
 -- Prediction: draw this player's shots, muzzle flashes and sounds on the click frame, using the same
 -- mounts and reload times as the server. The server still decides every hit.
 local room=RaycastParams.new();room.FilterType=Enum.RaycastFilterType.Include
 room.FilterDescendantsInstances=Rooms.solid()
 local held,mounts,mountKey,serial,roundRobin,altAt={false,false},{},nil,0,{0,0},{0,0}
 local mountPlane,mountLife=nil,nil
 local function flying()
  local plane=getPlane()
  if plane and plane.Parent and plane:GetAttribute("State")=="FLYING" and not Root:GetAttribute("OverlayOpen") and plane:FindFirstChild("Root") then return plane end
 end
 local function refresh(plane)
  local fast=Players.LocalPlayer:GetAttribute("FastFirst")==true -- phones: the faster gun on FIRE (CombatService:fastFirst)
  local key=tostring(plane:GetAttribute("Mounts")).."|"..tostring(plane:GetAttribute("Life")).."|"..tostring(fast)
  if key==mountKey and plane==mountPlane then return end
  local previous={};local now=workspace:GetServerTimeNow()
  if plane==mountPlane and plane:GetAttribute("Life")==mountLife then for _,mount in ipairs(mounts) do previous[mount.slot]=mount end end
  mountPlane,mountLife=plane,plane:GetAttribute("Life")
  mountKey,mounts=key,{}
  local ids=string.split(plane:GetAttribute("Mounts") or "",",");local groups=assert(Rules.triggerGroups({weapon_mounts=ids},fast and Catalog or nil))
  roundRobin={0,0}
  for slot,id in ipairs(ids) do
   local weapon=id~="" and Catalog:get(id)
   if weapon and not weapon.homing then
    local old=previous[slot];local same=old and old.weapon.id==id
    local heat,cooling=plane:GetAttribute("MountHeat"..slot) or 0,(plane:GetAttribute("MountCoolingUntil"..slot) or 0)>0
    heat,cooling=Rules.heatStep(heat,cooling,held[groups[slot]],now-(plane:GetAttribute("HeatUpdatedAt") or now),weapon)
    local ready=old and old.readyAt or 0
    if old and old.cooling and not same then ready=math.max(ready,now+old.heat*old.weapon.cooldown_seconds/old.weapon.shots_before_cooldown) end
    table.insert(mounts,{slot=slot,weapon=weapon,group=groups[slot],readyAt=ready,burstLeft=0,
     heat=same and old.heat or heat,cooling=same and old.cooling or cooling,heatAt=same and old.heatAt or now})
   end
  end
 end
 local function coolMount(plane,mount,firing,now)
  local weapon=mount.weapon
  mount.heat,mount.cooling=Rules.heatStep(mount.heat,mount.cooling,firing,now-mount.heatAt,weapon);mount.heatAt=now
  -- Local heat blocks instant feedback at the limit; the server's deadline also blocks a drifting prediction.
  local untilAt=weapon.shots_before_cooldown and plane:GetAttribute("MountCoolingUntil"..mount.slot) or 0 -- (a gun that never overheats isn't asked, every frame)
  if untilAt>now then
   mount.heat=math.max(mount.heat,(untilAt-now)*weapon.shots_before_cooldown/weapon.cooldown_seconds);mount.cooling=true
  end
 end
 local spreadRandom=Random.new()
 local function shoot(plane,mount,now)
  local body,weapon=plane.Root,mount.weapon
  Motion.fired(plane,mount.slot);MythicalMotion.fired(plane,mount.slot);NoobGuns.fired(plane,mount.slot,weapon.shot_interval)
  local factor=plane:GetAttribute("MountScale") or 1
  local position=body.CFrame:PointToWorldSpace(Aircraft.muzzleOffset(mount.slot,factor,mount.weapon.id,Aircraft.fitOf(plane)))
  -- Under a shape skin the gun you see hangs lower (SkinShapes): the drawn shot starts there and slides onto the real path.
  local move=body.CFrame:VectorToWorldSpace(plane:GetAttribute("SkinGunMove"..mount.slot) or Vector3.zero)+MythicalMotion.offset(plane,mount.slot) -- (+ where a hovering gun is right now)
  local aim,range,_,above=Effects.aim(body,weapon)
  local direction=Aircraft.converge(body,position,aim,range or convergence)
  if weapon.kick_deg then
   direction=Rules.recoil(weapon,direction,Rules.burstFired(mount),above)
   local together=0;for _,other in ipairs(mounts) do if other.group==mount.group then together+=1 end end
   FlightState.kick=(FlightState.kick or 0)+weapon.kick_deg/together -- FlightController turns the nose (guns fired together kick as one)
  end
  if weapon.spread_deg>0 then
   local spread=math.rad(weapon.spread_deg)
   direction=(CFrame.lookAt(Vector3.zero,direction)*CFrame.Angles(spreadRandom:NextNumber(-spread,spread),spreadRandom:NextNumber(-spread,spread),0)).LookVector
  end
  local fans=Rules.leadFans(weapon,direction,body.CFrame.UpVector)
  for lead=1,fans and #fans or 1 do
   local fan=fans and fans[lead]
   serial+=1
   -- The wall or floor this shot meets along its arc (it falls past its range): cast in short steps.
   local life,hitAfter,wallAt=Rules.shotLife(weapon),nil,nil
   local last,steps=position,fans and 12 or 24 -- (a spray of leads: half the steps each)
   for i=1,steps do
    local at=position+Rules.shotOffset(weapon,direction,life*i/steps,fan)
    local wall=Rooms.raycast(last,at-last,room)
    if wall then hitAfter=life*(i-1+wall.Distance/(at-last).Magnitude)/steps;wallAt=wall.Position;break end
    last=at
   end
   if hitAfter then
    local themed=FireShot.themed(plane,weapon.id)
    task.delay(hitAfter,function() if not (themed and FireShot.smoke(wallAt,math.max(2*(weapon.projectile_radius or .3),.5),themed)) then burst(wallAt,2,2,.8) end end)
   end
   drawShot("local"..serial,weapon.id,position,direction,weapon.projectile_speed,now+(hitAfter or life),now,nil,fan,plane)
   if move.Magnitude>0 and active["local"..serial] then active["local"..serial].slide=move end
  end
  -- A skin with its own shot has its own flash at its own gun (FireShot, MythicalMotion): the plane's guns are hidden
  -- under it, so this one showed as an orange puff from under the plane (Alan, flying the UFO, 2026-12-09).
  local flash=not FireShot.themed(plane,weapon.id) and acquire()
  if flash then
   flash.Material=Enum.Material.Neon;flash.Color=Color3.fromRGB(255,240,180);flash.Size=Vector3.new(.7,.7,1.6)
   flash.CFrame=CFrame.lookAt(position,position+direction);flash.Parent=folder -- (at the gun from its first frame: a reused one was last at the gun a shot ago, 10 studs back)
   active["flash"..serial]={part=flash,position=position,direction=direction,speed=0,expires=now+.05,time=now,follow=body,offset=body.CFrame:PointToObjectSpace(position)}
  end
  Audio.shot(weapon.id,plane)
 end
 -- Phones: FIRE held keeps the one-shot-per-click weapons firing as each is ready (CombatService.receive).
 local repeating=false
 local function step(plane,now,pressed)
  for _,mount in ipairs(mounts) do
   local weapon=mount.weapon
   coolMount(plane,mount,held[mount.group],now)
   if held[mount.group] and mount.readyAt<=now then
    if weapon.fire_mode=="automatic" then
     local heat,cooling,allowed=Rules.heatShot(mount.heat,mount.cooling,weapon)
     if allowed then shoot(plane,mount,now);mount.readyAt=now+weapon.shot_interval;mount.heat,mount.cooling=heat,cooling end
    elseif weapon.fire_mode=="alternate" and (pressed==mount.group or repeating) then
     local index,nextAt=Rules.alternateMount(mounts,mount.group,now,roundRobin[mount.group],altAt[mount.group])
     if index then
      local turn=mounts[index]
      shoot(plane,turn,now);turn.readyAt=now+weapon.shot_interval;roundRobin[mount.group],altAt[mount.group]=index,nextAt
     end
    elseif weapon.fire_mode=="burst" and mount.burstLeft==0 and (not weapon.per_click or pressed==mount.group or repeating) then mount.burstLeft,mount.burstNext,mount.readyAt=weapon.burst_count,now,now+weapon.burst_period
    elseif weapon.fire_mode=="semiautomatic" and repeating and not weapon.homing and pressed==nil then shoot(plane,mount,now);mount.readyAt=now+weapon.shot_interval end
   end
   while mount.burstLeft>0 and now>=mount.burstNext do shoot(plane,mount,now);mount.burstLeft-=1;mount.burstNext+=weapon.burst_spacing end
  end
  -- Semi-automatic weapons fire once per press, one mount at a time.
  if pressed then
   for offset=1,#mounts do
    local index=(roundRobin[pressed]+offset-1)%#mounts+1;local mount=mounts[index]
    if mount.group==pressed and mount.weapon.fire_mode=="semiautomatic" and mount.readyAt<=now then
     shoot(plane,mount,now);mount.readyAt=now+mount.weapon.shot_interval;roundRobin[pressed]=index;break
    end
   end
  end
 end
 Run.RenderStepped:Connect(function()
  local plane=getPlane();if not plane or not plane.Parent then return end
  refresh(plane);local now=workspace:GetServerTimeNow()
  local activePlane=flying()
  if activePlane then step(plane,now)
  else for _,mount in ipairs(mounts) do coolMount(plane,mount,false,now) end end
 end)
 -- The aim sent for a trigger leads for the first unguided gun on it.
 local function aimFor(body,group)
  for _,mount in ipairs(mounts) do if mount.group==group then return Effects.aim(body,mount.weapon) end end
  return body.CFrame.LookVector
 end
 -- How long a burst on this trigger takes to leave the guns (nil: not a burst weapon).
 local function burstSeconds(group)
  for _,mount in ipairs(mounts) do
   if mount.group==group and mount.weapon.fire_mode=="burst" then return mount.weapon.burst_count*mount.weapon.burst_spacing end
  end
 end
 return {aim=aimFor,burstSeconds=burstSeconds,setRepeating=function(on) repeating=on end,press=function(which,down)
  local plane=flying();local now=workspace:GetServerTimeNow()
  if plane then refresh(plane);for _,mount in ipairs(mounts) do if mount.group==which then coolMount(plane,mount,held[which],now) end end end
  held[which]=down
  if down and plane then step(plane,now,which) end
 end}
end
return Effects
