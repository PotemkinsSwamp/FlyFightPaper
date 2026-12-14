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
 test("the aim guide is full outside the close zone, gone inside it and past its reach, and eases in",function()
  local ease,zero,full=Combat.touch_guide_ease_in_s,Combat.touch_guide_zone_zero_deg,Combat.touch_guide_zone_full_deg
  assert(AimHelp.guide(Combat,full,300,ease)==1 and AimHelp.guide(Combat,(full+Combat.touch_guide_cone_deg)/2,300,ease)==1)
  assert(AimHelp.guide(Combat,zero,300,ease)==0 and AimHelp.guide(Combat,zero/2,300,ease)==0)
  assert(math.abs(AimHelp.guide(Combat,(zero+full)/2,300,ease)-.5)<1e-6)
  assert(AimHelp.guide(Combat,Combat.touch_guide_cone_deg,300,ease)==0)
  assert(AimHelp.guide(Combat,full,Combat.touch_assist_max_range_studs+1,ease)==0)
  assert(AimHelp.guide(Combat,full,300,0)==0 and math.abs(AimHelp.guide(Combat,full,300,ease/2)-.5)<1e-6)
  -- the close zone stops where shots start landing, so the guide never lands them by itself
  assert(zero>=Combat.touch_gun_assist_deg*Combat.touch_assist_inner_fraction)
 end)
 test("trying: a thumb at rest or pointing at the ring is full, sideways half, away none",function()
  assert(AimHelp.trying(Combat,0,-1)==1)
  assert(AimHelp.trying(Combat,1,1)==1 and AimHelp.trying(Combat,1,0)==.5 and AimHelp.trying(Combat,1,-1)==0)
 end)
 test("the pull has a top speed and never pulls past the ring",function()
  local dt=1/60
  assert(math.abs(AimHelp.pull(Combat,math.rad(1),dt)-math.rad(1)*Combat.touch_guide_pull_per_s*dt)<1e-9)
  assert(math.abs(AimHelp.pull(Combat,math.rad(14),dt)-math.rad(Combat.touch_guide_pull_max_deg_s)*dt)<1e-9)
  assert(AimHelp.pull(Combat,math.rad(.01),1)<=math.rad(.01)+1e-12)
 end)
 -- The numbers (Alan's OK 2026-12-14): pilots chase a weaving plane's lead ring for a minute, in degrees across the view.
 -- The thumb steers the aim; the nose follows the aim like the autopilot (settling, at the plane's turn speed); the guide
 -- pulls the nose (and the aim with it) the way FlightController does. "On" = the nose within the touch gun assist's
 -- full bend (shots land). breakAway: once on (after 20 s) the pilot pushes away with this share of the stick; returns
 -- the seconds until the ring is past the guide's reach.
 local TURN=100
 local function chase(pilot,guided,seed,breakAway)
  local rng,dt=Random.new(seed),1/60
  local aim,nose,wob,seen,on,offUntil,since,breakAt=Vector2.zero,Vector2.zero,Vector2.zero,{},0,-1,nil,nil
  local function gauss() return math.sqrt(-2*math.log(1-rng:NextNumber()))*math.cos(2*math.pi*rng:NextNumber()) end
  for step=1,3600 do
   local t=step*dt
   local ring=Vector2.new(8.4*math.sin(2*math.pi*.35*t)+3.6*math.sin(2*math.pi*.9*t+1),4.8*math.sin(2*math.pi*.25*t+2)+2.4*math.sin(2*math.pi*.7*t))
   table.insert(seen,ring)
   local late=seen[math.max(1,#seen-math.floor(pilot.delay/dt))]
   wob+=-wob*dt/.3+Vector2.new(gauss(),gauss())*pilot.wobble*math.sqrt(2*dt/.3) -- a slow wobble
   local wish=(late-aim)*pilot.gain+wob -- deg/s the hand asks for
   if wish.Magnitude>pilot.top then wish=wish.Unit*pilot.top end
   if breakAway and not breakAt and t>20 and (ring-nose).Magnitude<1.5 then breakAt=t end
   if breakAt then
    if (ring-nose).Magnitude>Combat.touch_guide_cone_deg then return t-breakAt end
    wish=-(ring-nose).Unit*breakAway*pilot.top
   end
   local toAim=ring-aim
   if pilot.touch and toAim.Magnitude<Combat.touch_slowdown_cone_deg and not (wish:Dot(toAim)<0 and toAim.Magnitude>Combat.touch_slowdown_cone_deg*.5) then wish*=Combat.touch_slowdown_scale end
   aim+=wish*dt
   local gap,spent=ring-nose,0
   since=gap.Magnitude<Combat.touch_guide_cone_deg and (since or t) or nil
   if guided and gap.Magnitude>1e-6 then
    local push=wish.Magnitude/pilot.top
    local cos=push>1e-3 and wish.Unit:Dot(gap.Unit) or 1
    if cos<0 and push>=Combat.touch_guide_release_push then offUntil=t+Combat.touch_guide_release_s end
    if t>=offUntil then
     local s=AimHelp.guide(Combat,gap.Magnitude,300,since and t-since or 0)*AimHelp.trying(Combat,push,cos)
     spent=math.min(math.deg(AimHelp.pull(Combat,math.rad(gap.Magnitude),dt))*s,TURN*dt)
     nose+=gap.Unit*spent; aim+=gap.Unit*spent
    end
   end
   local d=aim-nose
   if d.Magnitude>1e-9 then nose+=d.Unit*math.min(math.max(0,TURN*dt-spent),d.Magnitude*(1-math.exp(-Flight.autopilot_settle_per_s*dt))) end
   if (ring-nose).Magnitude<=Combat.touch_gun_assist_deg*Combat.touch_assist_inner_fraction then on+=1 end
  end
  return on/3600
 end
 local function average(pilot,guided) local sum=0 for seed=1,5 do sum+=chase(pilot,guided,seed) end return sum/5 end
 test("the guide lifts a clumsy thumb and leaves a skilled thumb no better than a mouse",function()
  local clumsy={delay=.35,gain=4,wobble=45,top=Flight.touch_stick_deg_per_s,touch=true}
  local skilled={delay=.2,gain=8,wobble=15,top=Flight.touch_stick_deg_per_s,touch=true}
  local mouse={delay=.15,gain=10,wobble=10,top=400}
  local c0,c1,s0,s1,m=average(clumsy,false),average(clumsy,true),average(skilled,false),average(skilled,true),average(mouse,false)
  print(string.format("Aim guide chase, shots landing: clumsy thumb %d%% -> %d%%, skilled thumb %d%% -> %d%%, mouse %d%%",c0*100,c1*100,s0*100,s1*100,m*100))
  assert(c1>=c0*1.5,"the guide should lift a clumsy thumb")
  assert(s1<=m+.05,"a skilled thumb with the guide should not beat a mouse")
 end)
 test("a pilot pushing hard away from the plane gets away about as fast as with no guide: never a lock",function()
  local thumb={delay=.2,gain=8,wobble=15,top=Flight.touch_stick_deg_per_s,touch=true}
  for _,push in {1,Combat.touch_guide_release_push} do
   local bare,helped=chase(thumb,false,7,push),chase(thumb,true,7,push)
   assert(type(bare)=="number" and type(helped)=="number" and helped<=bare+.05,"push "..push..": "..tostring(bare).." vs "..tostring(helped))
  end
 end)
 return result
end
return Spec
