local Root=game.ReplicatedStorage.FlyFightPaper
local Tuner=require(game:GetService("ServerScriptService").FlyFightPaper.AimTuner)
local Rating=require(Root.Shared.PilotRating)
local T=require(Root.Generated.Gameplay).combat.aim_tuning
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}

-- Eight players of very different skill and four bots, forty matches of about 7 minutes. What full help is worth: a clumsy thumb lands
-- 40% of the time without it and 68% with it (AimHelp.spec's chase), 1.65 times the shots, so about 1.65 times the odds of a duel.
local WORTH=400*math.log10(1.65)
local TRUE={900,1000,1080,1160,1240,1320,1400,1500}
local function play(tuned,seed,matches,watch)
	local rng=Random.new(seed)
	local all={}
	for i,true_ in TRUE do all[i]={true_=true_,me=Tuner.fresh(T.from),folds=0,downs=0,late=0} end
	for _=1,4 do table.insert(all,{true_=1200,bot=true,folds=0,downs=0,late=0}) end
	local function strength(p) return p.true_+(tuned and p.me and Tuner.help(p.me.skill)*WORTH or 0) end
	local function rated(p) return p.me and math.clamp(p.me.skill,1000,1600) or p.true_ end
	local function tell(p,kind,other)
		if not p.me then return end
		local was=Tuner.help(p.me.skill); Tuner.event(p.me,kind,other)
		if watch then watch.step=math.max(watch.step or 0,math.abs(Tuner.help(p.me.skill)-was)); watch.moves=(watch.moves or 0)+(p.me.skill~=was and 1 or 0) end
	end
	for match=1,matches do
		for _,p in all do p.now=0 end
		for _=1,70 do
			local a,b=all[rng:NextInteger(1,#all)],all[rng:NextInteger(1,#all)]
			if a==b then continue end
			if rng:NextNumber()>Rating.expected(strength(a),strength(b)) then a,b=b,a end
			local ra,rb=rated(a),rated(b)
			tell(a,"fold",rb); tell(b,"down",ra); a.folds+=1; b.downs+=1; a.now+=1
			if match>matches/2 then a.late+=1 end
			for _,p in {a,b} do for _=1,40 do tell(p,"shot"); if rng:NextNumber()<Tuner.lands(strength(p)) then tell(p,"hit") end end end
		end
		table.sort(all,function(x,y) return x.now>y.now end)
		for i,p in all do if p.me then
			local above,below={},{} for j,o in all do if j~=i then table.insert(j<i and above or below,rated(o)) end end
			Tuner.finish(p.me,above,below)
		end end
	end
	local people={} for _,p in all do if p.me then table.insert(people,p) end end
	table.sort(people,function(x,y) return x.true_<y.true_ end)
	return people
end

function Spec.run()
	local result,test=Suite.new()
	test("a new player starts with all the help; an old save where its numbers say, never on folds alone",function()
		local function help(folds,downs,rating) return Tuner.help(Tuner.start({eliminations=folds,deaths=downs,rating=rating})) end
		assert(help(0,0,1000)>.99 and help(5,0,1000)>.97 and help(1000,1000,950)==1)
		assert(help(500,150,1400)<help(500,150,1200) and help(500,150,1200)<help(500,300,1200) and help(500,150,1200)<help(50,15,1200))
	end)
	test("everything a player does moves it, the way it should",function()
		local function after(kind,other,n) local me=Tuner.fresh(1150); for _=1,n or 1 do Tuner.event(me,kind,other) end return me.skill-1150 end
		assert(after("fold",1400)>after("fold",1000) and after("fold",1000)>0,"a stronger plane folded counts more")
		assert(after("down",1000)<after("down",1400) and after("down",1400)<0,"folded by a weaker plane costs more")
		assert(after("crash")<0 and after("assist")>0 and after("fold",1150,3)>3*after("fold",1150)*1.02,"a streak counts more")
		assert(after("air",T.quiet_s)<0 and after("air",T.quiet_s-1)==0)
		local function shoot(share) local me=Tuner.fresh(1150); for i=1,T.shots+1 do Tuner.event(me,"shot"); if i<=T.shots*share then Tuner.event(me,"hit") end end return me.skill-1150 end
		assert(shoot(.5)>0 and shoot(0)<0)
		local me=Tuner.fresh(T.to); for _=1,500 do Tuner.event(me,"fold",1600) end assert(me.skill<=T.to+T.past and Tuner.help(me.skill)==0)
		for _=1,2000 do Tuner.event(me,"crash") end assert(me.skill>=T.from-T.past and Tuner.help(me.skill)==1)
	end)
	test("it brings players closer together and the best stay the best, in steps nobody feels",function()
		local watch={}
		local plain,tuned={},{}
		for i in TRUE do plain[i],tuned[i]=0,0 end
		local help={}
		for seed=1,4 do
			for i,p in play(false,seed,40) do plain[i]+=p.late end
			for i,p in play(true,seed,40,watch) do tuned[i]+=p.late; help[i]=(help[i] or 0)+Tuner.help(p.me.skill)/4 end
		end
		local function line(list) local t=0 for _,n in list do t+=n end local out={} for i,n in list do out[i]=string.format("%d",n/80+.5) end return table.concat(out," ") end
		local h={} for i,x in help do h[i]=string.format("%d%%",x*100) end
		print("Aim tuning, weakest to best of 8: folds a match without "..line(plain).." | with "..line(tuned).." | help "..table.concat(h," ").." | best against weakest "..string.format("%.1f -> %.1f times",plain[8]/plain[1],tuned[8]/tuned[1])..string.format(" | biggest single step %.2f%%",watch.step*100))
		assert(tuned[8]/tuned[1]<plain[8]/plain[1]*.85,"closer")
		for i=1,#TRUE-2 do assert(tuned[i]<tuned[i+2],"the order stays "..i); assert(help[i]>=help[i+2],"the better the less help "..i) end
		assert(tuned[8]>=tuned[7] and watch.step<=.02)
	end)
	test("a player who has a bad spell gets help back; a server that couldn't read the kept number never writes over it",function()
		local me=Tuner.fresh(1350); for _=1,20 do Tuner.event(me,"down",1200); Tuner.event(me,"crash") end
		assert(Tuner.help(me.skill)>Tuner.help(1350)+.2)
		local wrote=0
		local store={GetAsync=function() error("down") end,SetAsync=function() wrote+=1 end}
		local player={UserId=5,SetAttribute=function(self,name,value) self[name]=value end}
		local tuner=Tuner.new(store); tuner:join(player,{eliminations=0,deaths=0,rating=1000}); tuner:leave(player); assert(wrote==0)
		store.GetAsync=function() return 1175 end
		tuner:join(player,{eliminations=0,deaths=0,rating=1000}); task.wait(); assert(player.EasyAim==.5,tostring(player.EasyAim))
		tuner:note(player,"fold",1400); tuner:leave(player); task.wait(); assert(wrote==1 and tuner.of[player]==nil)
	end)
	test("a match's shots, hits, folds and falls reach it, bots' and practice ones don't",function()
		local Runtime=require(game:GetService("ServerScriptService").FlyFightPaper.RoundRuntime)
		local got={}
		local rt={engine={phase="ACTIVE",round={participants={b={rating=1400}}}},aim={note=function(_,player,kind,other) table.insert(got,{player,kind,other}) end}}
		local me,bot={id="a",player={},identity={}},{id="b",identity={}}
		Runtime.aimNote(rt,me,"shot"); Runtime.aimNote(rt,me,"fold",bot); Runtime.aimNote(rt,me,"air",.5); Runtime.aimNote(rt,me,"down",{id="gone"})
		assert(#got==4 and got[1][1]==me.player and got[2][2]=="fold" and got[2][3]==1400 and got[3][3]==.5 and got[4][3]==1000)
		Runtime.aimNote(rt,bot,"fold",me); Runtime.aimNote(rt,nil,"fold",me); me.practice=true; Runtime.aimNote(rt,me,"shot"); me.practice=nil
		rt.engine.phase="RESULTS"; Runtime.aimNote(rt,me,"shot"); assert(#got==4)
	end)
	return result
end
return Spec
