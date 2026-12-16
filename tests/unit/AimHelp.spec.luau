local AimHelp=require(game.ReplicatedStorage.FlyFightPaper.Shared.AimHelp)
local Combat=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).combat
local Flight=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).flight
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Hooked=table.clone(Combat);Hooked.touch_hook_on=true -- (the hook's tests run with it on, whatever the game has)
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
 test("the aim guide is full right up to the marker, none past its reach, and eases in",function()
  local ease=Combat.touch_guide_ease_in_s
  assert(AimHelp.guide(Combat,0,300,ease)==1 and AimHelp.guide(Combat,Combat.touch_guide_cone_deg-.1,300,ease)==1)
  assert(AimHelp.guide(Combat,Combat.touch_guide_cone_deg,300,ease)==0)
  assert(AimHelp.guide(Combat,1,Combat.touch_assist_max_range_studs+1,ease)==0)
  assert(AimHelp.guide(Combat,1,300,0)==0 and math.abs(AimHelp.guide(Combat,1,300,ease/2)-.5)<1e-6)
 end)
 test("trying: a thumb at rest, pointing at the marker or sideways is trying; pushing away is not",function()
  assert(AimHelp.trying(Combat,0,-1)==1)
  assert(AimHelp.trying(Combat,1,1)==1 and AimHelp.trying(Combat,1,0)==1 and AimHelp.trying(Combat,1,-1)==0)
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
 -- pack: three more planes weave through the chased one's path (they overlap it several times a second at worst) and
 -- AimHelp.pick says which one the marker is on; { memory = false } leaves the guide's hook out (how it was until
 -- 2026-12-15), { swapAt } = the pilot goes for plane 2 the first time it is 8 degrees off after that. Returns the share of
 -- time on the plane wanted, how often the marker changed plane and, with swapAt, the seconds until it was on plane 2.
 local TURN=100
 local function others(t,ring)
  return {ring,ring+Vector2.new(9*math.sin(2*math.pi*.31*t+.5),5*math.sin(2*math.pi*.43*t)),
   ring+Vector2.new(8*math.sin(2*math.pi*.47*t+2),6*math.sin(2*math.pi*.29*t+1)),ring+Vector2.new(10*math.sin(2*math.pi*.23*t+4),4*math.sin(2*math.pi*.37*t+3))}
 end
 local function lead(i,t) return Vector2.new(3.6*math.sin(2*math.pi*.21*t+i*2),2.2*math.sin(2*math.pi*.27*t+i)) end -- a ring off its plane
 local function chase(pilot,guided,seed,breakAway,pack)
  local memory,pushed,holding,marked,markedWas,changes,wanted,swapAt,shoved={},nil,nil,1,1,0,1,nil,nil
  local rng,dt=Random.new(seed),1/60
  local aim,nose,wob,seen,on,offUntil,since,breakAt,awaySince,was=Vector2.zero,Vector2.zero,Vector2.zero,{},0,-1,nil,nil,nil,nil
  local function gauss() return math.sqrt(-2*math.log(1-rng:NextNumber()))*math.cos(2*math.pi*rng:NextNumber()) end
  for step=1,3600 do
   local t=step*dt
   local ring=Vector2.new(8.4*math.sin(2*math.pi*.35*t)+3.6*math.sin(2*math.pi*.9*t+1),4.8*math.sin(2*math.pi*.25*t+2)+2.4*math.sin(2*math.pi*.7*t))
   if pack then
    local planes={}
    local rings=others(t,ring)
    for i,at in rings do planes[i]={angle=math.rad((at-aim).Magnitude),body=math.rad((at-lead(i,t)-aim).Magnitude),nose=math.rad((at-nose).Magnitude),range=300,reach=1000,seen=true,onScreen=true} end
    marked=AimHelp.pick(Hooked,memory,{push=pushed,shoved=shoved,guiding=guided and pack.memory~=false},t,planes) or marked
    if marked~=markedWas then changes+=1; was,awaySince,markedWas=nil,nil,marked end
    if pack.swapAt and not swapAt and t>=pack.swapAt and (rings[1]-rings[2]).Magnitude>=8 then swapAt,wanted=t,2 end
    if swapAt and marked==2 then return on/step,changes,t-swapAt end
    ring=marked==wanted and rings[wanted] or rings[wanted]-lead(wanted,t) -- (a ring is drawn only on the marked plane)
    pack.marker=rings[marked]
   end
   table.insert(seen,ring)
   local late=seen[math.max(1,#seen-math.floor(pilot.delay/dt))]
   wob+=-wob*dt/.3+Vector2.new(gauss(),gauss())*pilot.wobble*math.sqrt(2*dt/.3) -- a slow wobble
   local wish=(late-aim)*pilot.gain+wob -- deg/s the hand asks for
   if swapAt and (late-aim).Magnitude>2 then wish=(late-aim).Unit*pilot.top end
   if wish.Magnitude>pilot.top then wish=wish.Unit*pilot.top end
   if breakAway and not breakAt and t>20 and (ring-nose).Magnitude<1.5 then breakAt=t end
   if breakAt then
    if (ring-nose).Magnitude>Combat.touch_guide_cone_deg then return t-breakAt end
    wish=-(ring-nose).Unit*breakAway*pilot.top
   end
   local push=wish.Magnitude/pilot.top -- (the stick itself, before the slowdown, as in FlightController)
   local goal=ring
   if pack then ring=pack.marker end -- (the help works on the marked plane, wanted or not)
   local toAim=ring-aim
   if pilot.touch and toAim.Magnitude<Combat.touch_slowdown_cone_deg and not (wish:Dot(toAim)<0 and toAim.Magnitude>Combat.touch_slowdown_cone_deg*.5) then wish*=Combat.touch_slowdown_scale end
   aim+=wish*dt
   local gap,spent=ring-nose,0
   since=gap.Magnitude<Combat.touch_guide_cone_deg and (since or t) or nil
   if guided and gap.Magnitude>1e-6 then
    local cos=push>1e-3 and wish.Unit:Dot(gap.Unit) or 1
    if push>=Combat.touch_hook_swap_push and cos<=Combat.touch_hook_swap_away_cos then shoved=t end
    awaySince=push>=Combat.touch_guide_release_push and cos<=Combat.touch_guide_away_cos and (awaySince or t) or nil
    if awaySince and t-awaySince>=Combat.touch_guide_release_hold_s then
     offUntil=t+Combat.touch_guide_release_s
     holding=holding or {plane=marked}; holding.at=t; pushed=holding
    else holding=nil end
    if t>=offUntil then
     local s=AimHelp.guide(Combat,gap.Magnitude,300,since and t-since or 0)*AimHelp.trying(Combat,push,cos)
     local move=(was and (ring-was)*Combat.touch_guide_follow*s or Vector2.zero) -- the follow: the marker's own move
     local left=ring-(nose+move)
     if left.Magnitude>1e-6 then move+=left.Unit*math.deg(AimHelp.pull(Combat,math.rad(left.Magnitude),dt))*s end
     if move.Magnitude>TURN*dt then move=move.Unit*TURN*dt end
     spent=move.Magnitude
     nose+=move; aim+=move
    end
   end
   was=ring
   local d=aim-nose
   if d.Magnitude>1e-9 then nose+=d.Unit*math.min(math.max(0,TURN*dt-spent),d.Magnitude*(1-math.exp(-Flight.autopilot_settle_per_s*dt))) end
   if (goal-nose).Magnitude<=Combat.touch_gun_assist_deg*Combat.touch_assist_inner_fraction then on+=1 end
  end
  return on/3600,changes
 end
 local function average(pilot,guided) local sum=0 for seed=1,5 do sum+=chase(pilot,guided,seed) end return sum/5 end
 -- (Alan 2026-12-14: all the way onto the marker and flying the plane with it, "it needs to help a lot more"; knowing a
 -- good phone pilot then beats a mouse, no cap at the mouse.)
 test("the guide lifts both thumbs a lot",function()
  local clumsy={delay=.35,gain=4,wobble=45,top=Flight.touch_stick_deg_per_s,touch=true}
  local skilled={delay=.2,gain=8,wobble=15,top=Flight.touch_stick_deg_per_s,touch=true}
  local mouse={delay=.15,gain=10,wobble=10,top=400}
  local c0,c1,s0,s1,m=average(clumsy,false),average(clumsy,true),average(skilled,false),average(skilled,true),average(mouse,false)
  print(string.format("Aim guide chase, shots landing: clumsy thumb %d%% -> %d%%, skilled thumb %d%% -> %d%%, mouse %d%%",c0*100,c1*100,s0*100,s1*100,m*100))
  assert(c1>=c0*3 and s1>=s0*3,"the guide should lift both thumbs a lot")
 end)
 test("a pilot pushing hard away from the plane gets away about as fast as with no guide: never a lock",function()
  local thumb={delay=.2,gain=8,wobble=15,top=Flight.touch_stick_deg_per_s,touch=true}
  for _,push in {1,Combat.touch_guide_release_push} do
   local bare,helped=chase(thumb,false,7,push),chase(thumb,true,7,push)
   assert(type(bare)=="number" and type(helped)=="number" and helped<=bare+.05,"push "..push..": "..tostring(bare).." vs "..tostring(helped))
  end
 end)
 local skilled={delay=.2,gain=8,wobble=15,top=Flight.touch_stick_deg_per_s,touch=true}
 local clumsy={delay=.35,gain=4,wobble=45,top=Flight.touch_stick_deg_per_s,touch=true}
 test("four planes overlapping: the guide stays on the one it hooked (Alan 2026-12-15)",function()
  for name,pilot in {skilled=skilled,clumsy=clumsy} do
   local was,now,wasChanges,changes=0,0,0,0
   for seed=1,5 do
    local a,b=chase(pilot,true,seed,nil,{memory=false}); was+=a/5; wasChanges+=b/5
    a,b=chase(pilot,true,seed,nil,{}); now+=a/5; changes+=b/5
   end
   print(string.format("Aim guide, four overlapping planes, %s thumb: shots landing on the chased plane %d%% -> %d%%, marker changes a minute %d -> %d",name,was*100,now*100,wasChanges,changes))
   assert(changes<=wasChanges*.1 and now>was,name)
  end
 end)
 test("going for another plane of the pack gets the marker there",function()
  for name,pilot in {skilled=skilled,clumsy=clumsy} do
   local worst,sum,missed=0,0,0
   for seed=1,30 do
    local _,_,took=chase(pilot,true,seed,nil,{swapAt=12+seed*1.3})
    if not took then missed+=1; took=60-(12+seed*1.3) end -- (the minute ran out: counted as all of it)
    worst=math.max(worst,took); sum+=took/30
   end
   print(string.format("Aim guide, changing plane in a pack of four, %s thumb: %.1f s on average, %.1f s at worst, %d of 30 never",name,sum,worst,missed))
   assert(sum<(pilot==skilled and 3 or 5) and missed<=(pilot==skilled and 0 or 6),name) -- (known limit: a very shaky thumb misses about 1 in 6) -- (the shaky thumb keeps slipping off the new plane too)
  end
 end)
 local function plane(angle,more) local p={angle=math.rad(angle),body=math.rad(angle),nose=math.rad(angle),range=300,reach=1000,seen=true,onScreen=true}; for k,v in more or {} do p[k]=v end; return p end
 local LOST,SKIP=Combat.touch_hook_lost_s,Combat.touch_hook_skip_s
 test("the hook lets go when its plane is folded, too far, or out of sight, off screen or without a thumb for a second",function()
  local far={range=Combat.touch_assist_max_range_studs+1}
  for name,case in {folded={false,0},far={far,0},hidden={{seen=false},LOST},["off screen"]={{onScreen=false},LOST},thumb={{},LOST,true}} do
   local memory={}
   assert(AimHelp.pick(Hooked,memory,{guiding=true},0,{a=plane(5),b=plane(12)})=="a")
   assert(AimHelp.pick(Hooked,memory,{guiding=true},1,{a=plane(20),b=plane(1)})=="a",name..": stays while another is nearer the aim")
   local function look(t) return AimHelp.pick(Hooked,memory,{guiding=not case[3]},t,{a=case[1] and plane(20,case[1]) or nil,b=plane(1)}) end
   if case[2]>0 then assert(look(1+case[2]-.05)~="b",name..": let go too early") end
   assert(look(1+case[2]+.01)=="b",name..": never let go")
  end
 end)
 test("a hidden plane gets no marker but is remembered",function()
  local memory={}
  AimHelp.pick(Hooked,memory,{guiding=true},0,{a=plane(5),b=plane(12)})
  assert(AimHelp.pick(Hooked,memory,{guiding=true},.5,{a=plane(5,{seen=false}),b=plane(1)})==nil)
  assert(AimHelp.pick(Hooked,memory,{guiding=true},.6,{a=plane(5),b=plane(1)})=="a")
 end)
 test("a hard push away lets go, skips that plane for a second, and leaves it alone only if it's the only one",function()
  local memory={}
  AimHelp.pick(Hooked,memory,{guiding=true},0,{a=plane(2),b=plane(12)})
  local push={plane="a",at=1}
  assert(AimHelp.pick(Hooked,memory,{push=push,guiding=true},1,{a=plane(2),b=plane(12)})=="b" and not memory.hook)
  assert(AimHelp.pick(Hooked,memory,{push=push,guiding=true},1+Combat.touch_guide_release_s+.01,{a=plane(2),b=plane(12)})=="b" and memory.hook=="b")
  memory={}
  AimHelp.pick(Hooked,memory,{guiding=true},0,{a=plane(2)})
  assert(AimHelp.pick(Hooked,memory,{push=push,guiding=true},1.6,{a=plane(2)})=="a" and not memory.hook)
  assert(AimHelp.pick(Hooked,memory,{push=push,guiding=true},1+SKIP+.01,{a=plane(2)})=="a" and memory.hook=="a","an old push must not let go of a new hook")
  assert(AimHelp.pick(Hooked,memory,{push=push,guiding=true},1+SKIP+.1,{a=plane(2)})=="a" and memory.hook=="a")
 end)
 test("steering onto one other plane and staying there takes the hook; overlapping planes or a resting thumb never do",function()
  local function hold(more,a,b) local memory,got={},nil; AimHelp.pick(Hooked,memory,{guiding=true},0,{a=plane(1),b=plane(12)})
   for step=1,60 do got=AimHelp.pick(Hooked,memory,{guiding=true,shoved=more.still and -9 or step/60},step/60,{a=plane(a,more.a),b=plane(b,more.b)}); if got=="b" then return step/60 end end end
  local took=hold({},10,1)
  assert(took and math.abs(took-Combat.touch_hook_swap_s)<.05,"took "..tostring(took))
  assert(hold({b={body=0}},12,9),"aiming at the plane itself, not its undrawn ring, must count")
  assert(not hold({},Combat.touch_hook_swap_off_deg-.5,0),"overlapping planes swapped")
  assert(not hold({a={body=0}},10,1),"on the hooked plane itself: not leaving")
  assert(not hold({},10,Combat.touch_hook_swap_on_deg+.5) and not hold({still=true},10,1))
 end)
 test("switched off, the hook never takes hold: the marker goes to the nearest lead",function()
  local Off,memory=table.clone(Combat),{}; Off.touch_hook_on=false
  assert(AimHelp.pick(Off,memory,{guiding=true},0,{a=plane(1),b=plane(12)})=="a" and not memory.hook)
  assert(AimHelp.pick(Off,memory,{guiding=true,push={plane="b",at=.1}},.1,{a=plane(12),b=plane(1)})=="b")
 end)
 test("with no guide (PC, no thumb) the marker goes to the nearest lead, kept until another is 3 degrees nearer",function()
  local memory={}
  assert(AimHelp.pick(Hooked,memory,{guiding=false},0,{a=plane(5),b=plane(7)})=="a")
  assert(AimHelp.pick(Hooked,memory,{guiding=false},0,{a=plane(7),b=plane(5)})=="a")
  assert(AimHelp.pick(Hooked,memory,{guiding=false},0,{a=plane(9),b=plane(5)})=="b" and not memory.hook)
  assert(AimHelp.pick(Hooked,memory,{guiding=false},0,{a=plane(40),b=plane(5,{range=1001})})==nil)
 end)
 return result
end
return Spec
