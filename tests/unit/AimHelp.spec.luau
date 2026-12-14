local AimHelp=require(game.ReplicatedStorage.FlyFightPaper.Shared.AimHelp)
local Combat=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).combat
local Flight=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).flight
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
function Spec.run()
 local result,test=Suite.new()
 test("mouse players keep the plain hard-edged gun assist",function()
  assert(AimHelp.bend(Combat,Combat.gun_assist_deg-.1,300)==1)
  assert(AimHelp.bend(Combat,Combat.gun_assist_deg+.1,300)==0)
 end)
 test("touch bends fully near the marker, fades to nothing at the cone's edge, and never far away",function()
  local cone=Combat.touch_gun_assist_deg
  assert(AimHelp.bend(Combat,0,300,true)==1)
  local mid=AimHelp.bend(Combat,cone*(1+Combat.touch_assist_inner_fraction)/2,300,true)
  assert(mid>.4 and mid<.6)
  assert(AimHelp.bend(Combat,cone,300,true)==0)
  assert(AimHelp.bend(Combat,cone*.9,Combat.touch_assist_max_range_studs+1,true)==0)
  assert(cone>Combat.gun_assist_deg)
 end)
 test("touch help is never less than the mouse's, near or far",function()
  for _,range in {100,Combat.touch_assist_max_range_studs+100} do
   for angle=0,10,.25 do assert(AimHelp.bend(Combat,angle,range,true)>=AimHelp.bend(Combat,angle,range)) end
  end
 end)
 test("the server's aim check leaves room for the widest touch bend",function()
  assert(Combat.touch_gun_assist_deg<Combat.input_aim_slack_deg)
 end)
 test("the slowdown eases in over an enemy and lets go outside its cone or when leaving",function()
  local cone=Combat.touch_slowdown_cone_deg
  assert(AimHelp.slowdown(Combat,1,0,false)==1)
  assert(math.abs(AimHelp.slowdown(Combat,1,10,false)-Combat.touch_slowdown_scale)<1e-6)
  assert(AimHelp.slowdown(Combat,cone+.1,10,false)==1)
  assert(AimHelp.slowdown(Combat,cone*.75,10,true)==1)
  assert(AimHelp.slowdown(Combat,cone*.25,10,true)<1)
 end)
 test("the aim guide is full near the ring, fades to nothing at its edge, never far away, and eases in",function()
  local ease=Combat.touch_guide_ease_in_s
  assert(AimHelp.guide(Combat,Combat.touch_guide_full_deg,300,ease)==1)
  assert(AimHelp.guide(Combat,Combat.touch_guide_cone_deg,300,ease)==0)
  local mid=AimHelp.guide(Combat,(Combat.touch_guide_full_deg+Combat.touch_guide_cone_deg)/2,300,ease)
  assert(mid>.45 and mid<.55)
  assert(AimHelp.guide(Combat,1,Combat.touch_assist_max_range_studs+1,ease)==0)
  assert(AimHelp.guide(Combat,1,300,0)==0 and math.abs(AimHelp.guide(Combat,1,300,ease/2)-.5)<1e-6)
 end)
 test("the guide's follow and pull have top speeds that together stay under half the thumb's",function()
  local dt=1/60
  local follow,pull=AimHelp.guideTurns(Combat,math.rad(.2),math.rad(.5),dt)
  assert(math.abs(follow-math.rad(.2)*Combat.touch_guide_follow)<1e-9)
  assert(math.abs(pull-math.rad(.5)*Combat.touch_guide_pull_per_s*dt)<1e-9)
  follow,pull=AimHelp.guideTurns(Combat,math.rad(30),math.rad(9),dt) -- a ring flashing past, far off
  assert(math.abs(follow-math.rad(Combat.touch_guide_follow_max_deg_s)*dt)<1e-9)
  assert(math.abs(pull-math.rad(Combat.touch_guide_pull_max_deg_s)*dt)<1e-9)
  assert(Combat.touch_guide_follow_max_deg_s+Combat.touch_guide_pull_max_deg_s<=Flight.touch_stick_deg_per_s/2)
  local _,last=AimHelp.guideTurns(Combat,0,math.rad(.01),1) -- a long frame never pulls past the ring
  assert(last<=math.rad(.01)+1e-12)
 end)
 -- The numbers (PHONE-AIM-GUIDE-PLAN): a pilot chases a weaving plane's lead ring for a minute, in degrees across the
 -- view. A thumb sees the ring late and wobbles; a mouse sees it sooner and steadier and turns faster. Time "on" = the
 -- aim within the full-bend cone of the touch gun assist (shots land).
 -- breakAway: once the aim is on the ring (after 20 s) the pilot pushes away with this share of the stick; returns how
 -- many seconds until the ring is past the guide's edge.
 local function chase(pilot,guided,breakAway)
  local rng,dt=Random.new(7),1/60
  local aim,ring,was,since,offUntil,on,seen,breakAt=0,0,0,nil,-1,0,{},nil
  for step=1,3600 do
   local t=step*dt
   ring=14*math.sin(2*math.pi*.35*t)+6*math.sin(2*math.pi*.9*t+1) -- a weave with a quicker jink on top
   table.insert(seen,ring)
   local late=seen[math.max(1,#seen-math.floor(pilot.delay/dt))]
   local wish=(late-aim)*pilot.gain+rng:NextNumber(-1,1)*pilot.wobble -- deg/s the hand asks for
   local turn=math.clamp(wish,-pilot.top,pilot.top)
   local gap=ring-aim
   if breakAway and not breakAt and t>20 and math.abs(gap)<1.5 then breakAt=t end
   if breakAt then
    if math.abs(gap)>Combat.touch_guide_cone_deg then return t-breakAt end
    turn=-breakAway*pilot.top*(gap<0 and -1 or 1)
   end
   if pilot.touch then -- (FlightController's rules: leaving past the middle of the slowdown, a hard push away)
    local away=turn*gap<0
    if guided and away and math.abs(turn)>=Combat.touch_guide_release_push*pilot.top then offUntil=t+Combat.touch_guide_release_s end
    if math.abs(gap)<Combat.touch_slowdown_cone_deg and not (away and math.abs(gap)>Combat.touch_slowdown_cone_deg*.5) then turn*=Combat.touch_slowdown_scale end
   end
   aim+=turn*dt
   gap=ring-aim
   since=math.abs(gap)<Combat.touch_guide_cone_deg and (since or t) or nil
   if guided and t>=offUntil then
    local s=AimHelp.guide(Combat,math.abs(gap),300,since and t-since or 0)
    local follow,pull=AimHelp.guideTurns(Combat,math.rad(math.abs(ring-was)),math.rad(math.abs(gap)),dt)
    aim+=s*(math.deg(follow)*math.sign(ring-was)+math.deg(pull)*math.sign(gap))
   end
   was=ring
   if math.abs(ring-aim)<=Combat.touch_gun_assist_deg*Combat.touch_assist_inner_fraction then on+=1 end
  end
  return on/3600
 end
 test("a thumb with the guide stays on a weaving plane far longer, close to a mouse but not above it",function()
  local thumb={delay=.25,gain=6,wobble=60,top=Flight.touch_stick_deg_per_s,touch=true}
  local mouse={delay=.15,gain=9,wobble=25,top=400}
  local bare,helped,hand=chase(thumb,false),chase(thumb,true),chase(mouse,false)
  print(string.format("Aim guide chase, time on the plane: thumb %d%%, thumb + guide %d%%, mouse %d%%",bare*100,helped*100,hand*100))
  assert(helped>bare*1.25,"the guide should help a thumb a lot")
  assert(helped<=hand*1.1,"a guided thumb should not out-aim a mouse")
 end)
 test("a pilot pushing away from the plane gets away about as fast as with no guide: never a lock",function()
  local thumb={delay=.25,gain=6,wobble=60,top=Flight.touch_stick_deg_per_s,touch=true}
  for _,push in {1,.75,.6,.4} do
   local bare,helped=chase(thumb,false,push),chase(thumb,true,push)
   assert(type(bare)=="number" and type(helped)=="number" and helped<=bare+.05,"push "..push..": "..tostring(bare).." vs "..tostring(helped))
  end
 end)
 return result
end
return Spec
