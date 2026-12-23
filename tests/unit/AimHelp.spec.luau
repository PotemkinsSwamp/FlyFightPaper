local AimHelp=require(game.ReplicatedStorage.FlyFightPaper.Shared.AimHelp)
local Combat=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).combat
local Flight=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).flight
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Hooked=table.clone(Combat);Hooked.touch_hook_on=true;Hooked.touch_guide_cone_deg=25
local New=AimHelp.eased(Combat,1) -- a new player's guide
-- (the hook's tests run with it on and the reach it was built for, whatever the game has)
local Spec={}
function Spec.run()
 local result,test=Suite.new()
 test("mouse players keep the plain hard-edged gun assist",function()
  local far=Combat.gun_assist_fade_studs
  assert(AimHelp.bend(Combat,Combat.gun_assist_deg-.1,far)==1 and AimHelp.bend(Combat,Combat.gun_assist_deg+.1,far)==0)
 end)
 test("a mouse gets more degrees the closer the plane, 3 from 500 studs to 6 at 100, never 7 (Alan 2026-12-23), and a phone its own",function()
  local near,plain=Combat.gun_assist_near_deg,Combat.gun_assist_deg
  assert(near<7 and near<Combat.input_aim_slack_deg)
  for _,range in {20,60,Combat.gun_assist_near_studs} do assert(AimHelp.bend(Combat,near-.05,range)==1 and AimHelp.bend(Combat,near+.05,range)==0) end
  local half=(Combat.gun_assist_near_studs+Combat.gun_assist_fade_studs)/2
  assert(AimHelp.bend(Combat,(near+plain)/2-.05,half)==1 and AimHelp.bend(Combat,(near+plain)/2+.05,half)==0)
  assert(AimHelp.bend(Combat,near-.05,100,true)<1,"a phone's is unchanged")
 end)
 test("the Paperclip gets a little less help than the rest, on a mouse and on a phone (Alan 2026-12-22)",function()
  local clip={assist_deg=Combat.gun_assist_deg/2}
  assert(AimHelp.bend(Combat,1.4,500,nil,clip)==1 and AimHelp.bend(Combat,1.6,500,nil,clip)==0 and AimHelp.bend(Combat,2.9,100,nil,clip)==1 and AimHelp.bend(Combat,3.1,100,nil,clip)==0 and AimHelp.degrees(Combat,clip)==1.5)
  assert(AimHelp.bend(Combat,Combat.touch_gun_assist_deg/2-.1,300,true,clip)>0 and AimHelp.bend(Combat,Combat.touch_gun_assist_deg/2,300,true,clip)==0)
  assert(AimHelp.degrees(Combat,{})==Combat.gun_assist_deg)
  for _,weapon in ipairs(require(game.ReplicatedStorage.FlyFightPaper.Generated.Catalog).weapons) do assert((weapon.assist_deg~=nil)==(weapon.id=="paperclip"),weapon.id) end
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
 test("touch help is never less than the mouse's from 500 studs on (closer, a mouse has more)",function()
  for _,range in {Combat.gun_assist_fade_studs,Combat.touch_assist_max_range_studs+100} do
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
 -- Alan, 2026-12-17: "a still thumb gets no help", found by the pilot within 10 degrees, no jumping to the next plane.
 local EASE,GRACE,REST=Combat.touch_guide_ease_in_s,Combat.touch_guide_grace_s,Combat.touch_guide_rest_s
 local START,KEEP,FAR=Combat.touch_guide_cone_deg,Combat.touch_guide_keep_deg,Combat.touch_assist_max_range_studs
 test("the aim guide starts near the marker, eases in, holds a little further out and lets go past that",function()
  local m={}
  assert(AimHelp.guide(Combat,m,0,"a",false,START+.1,300,1,1)==0 and AimHelp.guide(Combat,m,9,"a",false,START+.1,300,1,1)==0)
  assert(AimHelp.guide(Combat,m,10,"a",false,START-.1,300,1,1)==0 and math.abs(AimHelp.guide(Combat,m,10+EASE/2,"a",false,1,300,1,1)-.5)<1e-6)
  assert(AimHelp.guide(Combat,m,10+EASE,"a",false,0,300,1,1)==1 and AimHelp.guide(Combat,m,11,"a",false,KEEP-.1,300,1,1)==1)
  assert(AimHelp.guide(Combat,m,11.1,"a",false,KEEP+.1,300,1,1)==0 and AimHelp.guide(Combat,m,11.2,"a",false,KEEP-.1,300,1,1)==0,"found again by hand")
  assert(AimHelp.guide(Combat,{},0,"a",false,1,FAR+1,1,1)==0)
 end)
 test("a still thumb, or one pushing the wrong way, gets no help; a short lift doesn't drop it",function()
  for _,thumb in {{0,-1},{0,1},{Combat.touch_guide_hold_push-.01,1},{1,-.1}} do
   local m={} for t=0,2,.1 do assert(AimHelp.guide(Combat,m,t,"a",false,1,300,thumb[1],thumb[2])==0) end
  end
  local m={} AimHelp.guide(Combat,m,0,"a",false,1,300,1,1)
  assert(AimHelp.guide(Combat,m,1,"a",false,1,300,1,1)==1 and AimHelp.guide(Combat,m,1+GRACE-.01,"a",false,1,300,0,-1)==1)
  assert(AimHelp.guide(Combat,m,1+GRACE+.01,"a",false,1,300,0,-1)==0)
  assert(AimHelp.guide(Combat,m,2,"a",false,1,300,1,1)==1 and AimHelp.guide(Combat,m,2.02,"a",false,1,300,1,-1,true)==0,"no grace for a push away")
 end)
 test("after a fold the guide rests, then the next plane has to be found by hand; planes crossing don't make it rest",function()
  local m={} AimHelp.guide(Combat,m,0,"a",false,1,300,1,1)
  assert(AimHelp.guide(Combat,m,1,"b",true,1,300,1,1)==0)
  assert(AimHelp.guide(Combat,m,1+REST-.01,"b",false,1,300,1,1)==0 and not m.on)
  assert(AimHelp.guide(Combat,m,1+REST+.01,"b",false,1,300,1,1)==0 and m.on)
  assert(AimHelp.guide(Combat,m,1+REST+.01+EASE,"b",false,1,300,1,1)==1)
  AimHelp.guide(Combat,m,5,"c",false,1,300,1,1); assert(m.on==5)
  assert(AimHelp.guide(Combat,m,6,nil,false,1,300,1,1)==0 and not m.on)
 end)
 test("a new player's hold: caught by steering at the plane, kept through a wrong push, lost a second after the thumb stops or on leaving",function()
  local m={}
  assert(AimHelp.hold(New,m,0,"a",false,5,300,0,-1)==0 and AimHelp.hold(New,m,.1,"a",false,5,300,1,-1)==0 and AimHelp.hold(New,m,.2,"a",false,20,300,1,1)==0,"not by resting, pushing away or from far off")
  AimHelp.hold(New,m,1,"a",false,15,300,1,1); local follow,pull=AimHelp.hold(New,m,1+EASE,"a",false,5,300,1,1); assert(follow>.99 and pull>.99)
  assert(math.abs(AimHelp.soft(New,m,false)-Combat.easy_hold_soft)<1e-9 and math.abs(AimHelp.soft(New,m,true)-Combat.easy_hold_wrong)<1e-9)
  local short follow,pull,short=AimHelp.hold(New,m,2,"a",false,20,300,.5,-1)
  assert(follow==1 and pull==1 and short>math.rad(Combat.touch_gun_assist_deg*Combat.touch_assist_inner_fraction),"the wrong way: it keeps up, and pulls to just outside where shots land")
  assert(select(3,AimHelp.hold(New,m,2,"a",false,20,300,1,1))==0,"the last bit only for a thumb that goes there")
  local rest=Combat.easy_hold_rest_s
  assert(AimHelp.hold(New,m,2+rest*.9,"a",false,5,300,0,-1)==1 and AimHelp.hold(New,m,2+rest*1.1,"a",false,5,300,0,-1)==0,"a resting thumb")
  assert(AimHelp.soft(New,m,true)==1,"full thumb again")
  AimHelp.hold(New,m,5,"a",false,5,300,1,1); assert(AimHelp.hold(New,m,5+EASE,"a",false,5,300,1,1,true)==0,"leaving")
  AimHelp.hold(New,m,6,"a",false,5,300,1,1); assert(AimHelp.hold(New,m,6.5,"b",true,5,300,1,1)==0 and AimHelp.hold(New,m,6.5+Combat.touch_guide_rest_s*.9,"b",false,5,300,1,1)==0,"after a fold it rests")
  AimHelp.hold(New,m,8,"b",false,5,300,1,1); assert(AimHelp.hold(New,m,8.5,"b",false,Combat.easy_guide_keep_deg+1,300,1,1)==0,"too far off")
 end)
 test("the easier aim eases off evenly with takedowns, down to everybody's guide",function()
  local full,none=Combat.easy_aim_full,Combat.easy_aim_none
  assert(AimHelp.easy(Combat,0)==1 and AimHelp.easy(Combat,full)==1 and AimHelp.easy(Combat,none)==0 and AimHelp.easy(Combat,999)==0)
  assert(math.abs(AimHelp.easy(Combat,(full+none)/2)-.5)<1e-9)
  assert(AimHelp.eased(Combat,0)==Combat and New.touch_guide_cone_deg==Combat.easy_guide_cone_deg )
  assert(AimHelp.eased(Combat,.001).hold_soft>.99,"the thumb is its own again at the end")
  local half=AimHelp.eased(Combat,.5); assert(math.abs(half.touch_guide_cone_deg-(Combat.easy_guide_cone_deg+Combat.touch_guide_cone_deg)/2)<1e-9)
  assert(half.touch_gun_assist_deg==Combat.touch_gun_assist_deg,"the shots' bend stays")
 end)
 test("a mouse is only ever helped by a share of its own move, toward the ring",function()
  local near,gap,moved=math.rad(1),math.rad(1),math.rad(.5)
  local turn,follow=AimHelp.mouse(Combat,1,near,gap,moved,1,moved*9)
  local a,b=AimHelp.mouse(Combat,1,near,gap,0,1,moved)
  assert(turn>0 and turn<=moved*Combat.mouse_guide_share and follow==moved and a==0 and b==0,"a still mouse is never moved")
  a,b=AimHelp.mouse(Combat,1,near,gap,moved,-1,moved); assert(a==0 and b==0,"nor a hand going away")
  assert(AimHelp.mouse(Combat,1,near,gap,moved,-.1,0)==0 and AimHelp.mouse(Combat,0,near,gap,moved,1,0)==0)
  assert(AimHelp.mouse(Combat,1,math.rad(Combat.mouse_guide_cone_deg),gap,moved,1,0)==0 and AimHelp.mouse(Combat,1,0,math.rad(.01),moved,1,0)==math.rad(.01))
 end)
 test("the pull has a top speed and never pulls past the ring",function()
  local dt=1/60
  assert(math.abs(AimHelp.pull(Combat,math.rad(1),dt)-math.rad(1)*Combat.touch_guide_pull_per_s*dt)<1e-9)
  assert(math.abs(AimHelp.pull(Combat,math.rad(20),dt)-math.rad(Combat.touch_guide_pull_max_deg_s)*dt)<1e-9)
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
 local Rules=Combat -- whose guide the chase runs: everybody's, or a new player's (New)
 local function others(t,ring)
  return {ring,ring+Vector2.new(9*math.sin(2*math.pi*.31*t+.5),5*math.sin(2*math.pi*.43*t)),
   ring+Vector2.new(8*math.sin(2*math.pi*.47*t+2),6*math.sin(2*math.pi*.29*t+1)),ring+Vector2.new(10*math.sin(2*math.pi*.23*t+4),4*math.sin(2*math.pi*.37*t+3))}
 end
 local function lead(i,t) return Vector2.new(3.6*math.sin(2*math.pi*.21*t+i*2),2.2*math.sin(2*math.pi*.27*t+i)) end -- a ring off its plane
 local function chase(pilot,guided,seed,breakAway,pack)
  local memory,pushed,holding,marked,markedWas,changes,wanted,swapAt,shoved={},nil,nil,1,1,0,1,nil,nil
  local rng,dt=Random.new(seed),1/60
  local aim,nose,wob,seen,on,offUntil,breakAt,awaySince,was=Vector2.zero,Vector2.zero,Vector2.zero,{},0,-1,nil,nil,nil
  local held={} -- (what the guide remembers)
  local function gauss() return math.sqrt(-2*math.log(1-rng:NextNumber()))*math.cos(2*math.pi*rng:NextNumber()) end
  for step=1,3600 do
   local t=step*dt
   local ring=Vector2.new(8.4*math.sin(2*math.pi*.35*t)+3.6*math.sin(2*math.pi*.9*t+1),4.8*math.sin(2*math.pi*.25*t+2)+2.4*math.sin(2*math.pi*.7*t))
   if pack then
    local planes={}
    local rings=others(t,ring)
    for i,at in rings do planes[i]={angle=math.rad((at-aim).Magnitude),body=math.rad((at-lead(i,t)-aim).Magnitude),nose=math.rad((at-nose).Magnitude),range=300,reach=1000,seen=true,onScreen=true} end
    marked=AimHelp.pick(if Rules==New then New else Hooked,memory,{push=pushed,shoved=shoved,guiding=guided and pack.memory~=false},t,planes) or marked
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
   if pilot.taps and t>3 and t%1.5>pilot.taps or pilot.rest and t>pilot.rest then wish=Vector2.zero end -- (small touches; steers, then rests)
   if breakAway and not breakAt and t>20 and (ring-nose).Magnitude<1.5 then breakAt=t end
   if breakAt then
    if (ring-nose).Magnitude>KEEP then return t-breakAt end
    wish=-(ring-nose).Unit*breakAway*pilot.top
   end
   local push=wish.Magnitude/pilot.top -- (the stick itself, before the slowdown, as in FlightController)
   local goal=ring
   if pack then ring=pack.marker end -- (the help works on the marked plane, wanted or not)
   local toAim=ring-aim
   if pilot.touch and toAim.Magnitude<Combat.touch_slowdown_cone_deg and not (wish:Dot(toAim)<0 and toAim.Magnitude>Combat.touch_slowdown_cone_deg*.5) then wish*=Combat.touch_slowdown_scale end
   if pilot.easy and wish.Magnitude>1e-6 and toAim.Magnitude>1e-6 then -- (a new player's mouse)
    local sweep=was and ring-was or Vector2.zero
    local turn,follow=AimHelp.mouse(Combat,pilot.easy,math.rad(toAim.Magnitude),math.rad(toAim.Magnitude),math.rad(wish.Magnitude)*dt,wish.Unit:Dot(toAim.Unit),math.rad(sweep.Magnitude))
    aim+=toAim.Unit*math.deg(turn)+(sweep.Magnitude>1e-9 and sweep.Unit*math.deg(follow) or Vector2.zero)
   end
   if Rules==New then wish*=AimHelp.soft(New,held,wish:Dot(ring-aim)<0) end
   aim+=wish*dt
   local gap,spent=ring-nose,0
   if guided and gap.Magnitude>1e-6 then
    local off=ring-aim -- (a push away is judged from the aim circle, as in FlightController)
    local cos=push>1e-3 and off.Magnitude>Combat.touch_guide_leave_deg and wish.Unit:Dot(off.Unit) or 1
    if push>=Combat.touch_hook_swap_push and cos<=Combat.touch_hook_swap_away_cos then shoved=t end
    awaySince=push>=Combat.touch_guide_release_push and cos<=Combat.touch_guide_away_cos and (awaySince or t) or nil
    if awaySince and t-awaySince>=Combat.touch_guide_release_hold_s then
     offUntil=t+Combat.touch_guide_release_s
     holding=holding or {plane=marked}; holding.at=t; pushed=holding; held.on=nil
    else holding=nil end
    local away=push>=Rules.touch_guide_away_push and cos<=Combat.touch_guide_away_cos
    if Rules==New or t>=offUntil and not away then
     local course=gap+(was and (ring-was)/dt or Vector2.zero)*Combat.touch_guide_ahead_s
     local well=push>1e-3 and course.Magnitude>1e-6 and wish.Unit:Dot(course.Unit) or -1
     local s,pulls,short=AimHelp.hold(New,held,t,marked,false,gap.Magnitude,300,push,well,t<offUntil)
     if Rules~=New then s=AimHelp.guide(Rules,held,t,marked,false,gap.Magnitude,300,push,well); pulls,short=s,0 end
     local move=(was and (ring-was)*Rules.touch_guide_follow*s or Vector2.zero) -- the follow: the marker's own move
     local left=ring-(nose+move)
     if left.Magnitude>1e-6 then move+=left.Unit*math.deg(AimHelp.pull(Rules,math.max(0,math.rad(left.Magnitude)-(short or 0)),dt))*pulls end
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
 -- (Alan 2026-12-14: "it needs to help a lot more", knowing a good phone pilot then beats a mouse; 2026-12-17: "no skill
 -- whatsoever", a still thumb scored like a good one. So: it lifts a thumb that tries, a good one more, and a still one not at all.)
 test("the guide lifts both thumbs that steer, the better one more, and a still one not at all",function()
  local clumsy={delay=.35,gain=4,wobble=45,top=Flight.touch_stick_deg_per_s,touch=true}
  local skilled={delay=.2,gain=8,wobble=15,top=Flight.touch_stick_deg_per_s,touch=true}
  local mouse={delay=.15,gain=10,wobble=10,top=400}
  local c0,c1,s0,s1,m=average(clumsy,false),average(clumsy,true),average(skilled,false),average(skilled,true),average(mouse,false)
  local still={delay=.2,gain=0,wobble=0,top=Flight.touch_stick_deg_per_s,touch=true}
  local n0,n1=average(still,false),average(still,true)
  print(string.format("Aim guide chase, shots landing: still thumb %d%% -> %d%%, clumsy thumb %d%% -> %d%%, skilled thumb %d%% -> %d%%, mouse %d%%",n0*100,n1*100,c0*100,c1*100,s0*100,s1*100,m*100))
  assert(c1>=c0*2 and s1>=s0*2,"the guide should lift both thumbs a lot")
  assert(n1<=n0+.001,"a still thumb gets no help")
  assert(s1>=c1*1.4,"steering well should pay")
 end)
 -- (Alan 2026-12-23: one that worked by itself was "way too strong", "you're not even playing"; one that dropped every wrong push was
 -- "extremely hard", "you end up fighting with the aim assist". So: it stays with a thumb that works, however clumsy, and leaves one that rests.)
 test("a new player's guide: nothing for a thumb that rests, much for one that works, and a mouse gets a little",function()
  local top=Flight.touch_stick_deg_per_s
  local pilots={still={delay=.2,gain=0,wobble=0},rests={delay=.2,gain=8,wobble=15,rest=5},touches={delay=.25,gain=6,wobble=20,taps=.5},
   overcorrects={delay=.45,gain=6,wobble=35},clumsy={delay=.35,gain=4,wobble=45},good={delay=.2,gain=8,wobble=15}}
  local on={}
  Rules=New
  for name,pilot in pilots do pilot.top,pilot.touch=top,true; on[name]=average(pilot,true) end
  Rules=Combat
  local hand={delay=.25,gain=6,wobble=30,top=400}
  local m0=average(hand,false); hand.easy=1; local m1=average(hand,false)
  local said=string.format("still %d%%, steers then rests %d%%, small touches %d%%, overcorrects %d%%, clumsy %d%%, good %d%%, new mouse %d%% -> %d%%",on.still*100,on.rests*100,on.touches*100,on.overcorrects*100,on.clumsy*100,on.good*100,m0*100,m1*100)
  print("Easy aim chase, shots landing: "..said)
  assert(on.still<.1 and on.rests<.25 and on.touches>.6 and on.overcorrects>.55 and on.clumsy>.55 and on.good>.8 and on.good<.95 and m1>m0 and m1<m0*2.5,said)
 end)
 test("a pilot pushing hard away from the plane gets away about as fast as with no guide: never a lock",function()
  local thumb={delay=.2,gain=8,wobble=15,top=Flight.touch_stick_deg_per_s,touch=true}
  for _,rules in {Combat,New} do for _,push in {1,Combat.touch_guide_release_push} do
   Rules=rules
   local bare,helped=chase(thumb,false,7,push),chase(thumb,true,7,push)
   assert(type(bare)=="number" and type(helped)=="number" and helped<=bare+(rules==New and .6 or .05),"push "..push..": "..tostring(bare).." vs "..tostring(helped))
  end end
  Rules=Combat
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
  for _,rules in {Combat,New} do Rules=rules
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
  end
  Rules=Combat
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
