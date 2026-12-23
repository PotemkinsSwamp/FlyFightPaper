local Root=game.ReplicatedStorage.FlyFightPaper
local server=game:GetService("ServerScriptService").FlyFightPaper
local Tuner=require(server.AimTuner)
local Rating=require(Root.Shared.PilotRating)
local T=require(Root.Generated.Gameplay).combat.aim_tuning
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}

local function match(more) local m=Tuner.fresh(); m.air=240; for k,v in more or {} do m[k]=v end return m end
local GREAT=match({folds=10,downs=1,shots=400,hits=140,best=7})
local POOR=match({folds=0,downs=6,shots=200,hits=4})

-- Eight people of very different skill and four bots, match after match. What all the help is worth over none: a clumsy thumb lands 40%
-- of the time without it and 68% with it (AimHelp.spec's chase), 1.7 times the shots, so about that much better odds in a duel.
local WORTH=400*math.log10(1.7)
local TRUE={900,1000,1080,1160,1240,1320,1400,1500}
local LANDS={{900,.02},{1000,.06},{1200,.23},{1400,.32},{1600,.35}} -- by rating, the bots' in the match records
local function lands(r) for i=2,#LANDS do local a,b=LANDS[i-1],LANDS[i]; if r<=b[1] then return a[2]+(b[2]-a[2])*math.clamp((r-a[1])/(b[1]-a[1]),0,1) end end return .35 end
local function play(tuned,seed,matches)
	local rng=Random.new(seed)
	local all={}
	for i,skill in TRUE do all[i]={skill=skill,help=1,late=0,path={}} end
	for _=1,4 do table.insert(all,{skill=1200,bot=true,late=0}) end
	local function strength(p) return p.skill+(p.help or 0)*WORTH end
	for n=1,matches do
		for _,p in all do p.m=Tuner.fresh(); p.m.air=240 end
		for _=1,50 do
			local a,b=all[rng:NextInteger(1,#all)],all[rng:NextInteger(1,#all)]
			if a==b then continue end
			if rng:NextNumber()>Rating.expected(strength(a),strength(b)) then a,b=b,a end
			Tuner.event(a.m,"fold"); Tuner.event(b.m,"down")
			if n>matches/2 then a.late+=1 end
			for _,p in {a,b} do for _=1,40 do Tuner.event(p.m,"shot"); if rng:NextNumber()<lands(strength(p)) then Tuner.event(p.m,"hit") end end end
		end
		table.sort(all,function(x,y) return x.m.folds>y.m.folds end)
		for i,p in all do if p.help then
			if tuned then p.help=Tuner.after(p.help,p.m,1-(i-1)/(#all-1)) end
			table.insert(p.path,p.help)
		end end
	end
	local people={} for _,p in all do if p.help then table.insert(people,p) end end
	table.sort(people,function(x,y) return x.skill<y.skill end)
	return people
end

function Spec.run()
	local result,test=Suite.new()
	test("a match's score goes by the player's own flying: folds, times down, shots landed, streak and place",function()
		local base={folds=4,downs=3,shots=300,hits=45,best=2}
		local function score(more,place) local m=match(base); for k,v in more or {} do m[k]=v end return Tuner.score(m,place or .5) end
		assert(score({folds=6})>score() and score({downs=5})<score() and score({hits=80})>score() and score({best=4})>score() and score({assists=3})>score() and score({},1)>score())
		assert(Tuner.score(GREAT,1)>T.strong and Tuner.score(POOR,0)<T.weak and Tuner.score(Tuner.fresh())<=1)
		local m=Tuner.fresh(); for _,kind in {"fold","fold","down","fold","shot","hit"} do Tuner.event(m,kind) end Tuner.event(m,"air",9)
		assert(m.folds==3 and m.downs==1 and m.best==2 and m.streak==1 and m.shots==1 and m.hits==1 and m.air==9)
	end)
	test("it takes many matches to feel, and never goes under half (Alan 2026-12-23)",function()
		local help,n=1,0
		while help>T.least+.02 and n<200 do local was=help; help=Tuner.after(help,GREAT,1); n+=1; assert(was-help<=.03+1e-9 and help>=.5) end
		assert(n>=15 and n<60,n)
		for _=1,200 do help=Tuner.after(help,GREAT,1) end assert(help>=.5)
		local back=Tuner.after(.6,POOR,0); assert(back>.6 and back<=.63+1e-9)
		local short=match({folds=3,best=3,shots=60,hits=30}); short.air=60; assert(1-Tuner.after(1,short)<.0101,"a short stay says little")
		print("Aim tuning: a pilot who wins everything goes from all the help to half in "..n.." matches")
	end)
	test("it brings players closer together and the best stay the best",function()
		local plain,tuned,help,low,high={},{},{},{},{}
		for i in TRUE do plain[i],tuned[i],help[i],low[i],high[i]=0,0,0,1,0 end
		for seed=1,6 do
			for i,p in play(false,seed,80) do plain[i]+=p.late end
			for i,p in play(true,seed,80) do tuned[i]+=p.late
				for n=41,80 do help[i]+=p.path[n]/240; low[i]=math.min(low[i],p.path[n]); high[i]=math.max(high[i],p.path[n]) end
			end
		end
		local function line(list,f) local out={} for i,n in list do out[i]=f(n,i) end return table.concat(out," ") end
		local function folds(n) return string.format("%.1f",n/240) end
		print("Aim tuning, weakest to best of 8: folds a match with all the help for everybody "..line(plain,folds).." | tuned "..line(tuned,folds).." | help "..line(help,function(n,i) return string.format("%d%% (%d-%d)",n*100,low[i]*100,high[i]*100) end)..string.format(" | best against weakest %.1f -> %.1f times",plain[8]/plain[1],tuned[8]/tuned[1]))
		assert(tuned[8]/tuned[1]<plain[8]/plain[1],"closer")
		for i=1,#TRUE-2 do assert(tuned[i]<tuned[i+2],"the order stays "..i); assert(help[i]>help[i+2]-.01,"the better the less help "..i) end
		assert(tuned[8]>tuned[7])
	end)
	test("nothing changes while they fly; kept for the next server, and never written over when it couldn't be read",function()
		local wrote={}
		local store={GetAsync=function() error("down") end,SetAsync=function(_,_,value) table.insert(wrote,value) end}
		local player={UserId=5,SetAttribute=function(self,name,value) self[name]=value end}
		local tuner=Tuner.new(store)
		local function fly() for _=1,8 do tuner:note(player,"fold") end tuner:note(player,"air",200) end
		tuner:join(player); assert(player.EasyAim==1); fly(); assert(player.EasyAim==1,"not in the match")
		tuner:finished(player,1); assert(player.EasyAim==.97 and #wrote==0,tostring(player.EasyAim))
		tuner:leave(player); assert(tuner.of[player]==nil)
		store.GetAsync=function() return .75 end
		tuner:join(player); task.wait(); assert(player.EasyAim==.75)
		tuner:note(player,"air",10); tuner:finished(player,0); assert(player.EasyAim==.75 and #wrote==0,"too short")
		fly(); tuner:leave(player); task.wait(); assert(#wrote==1 and wrote[1]<.75 and wrote[1]>=.72)
	end)
	test("a real match's shots, hits, folds and falls reach it; bots' and practice ones don't",function()
		local Runtime=require(server.RoundRuntime)
		local got={}
		local rt={engine={phase="ACTIVE"},aim={note=function(_,player,kind,seconds) table.insert(got,{player,kind,seconds}) end}}
		local me,bot={id="a",player={},identity={}},{id="b",identity={}}
		Runtime.aimNote(rt,me,"shot"); Runtime.aimNote(rt,me,"air",.5)
		assert(#got==2 and got[1][1]==me.player and got[2][3]==.5)
		Runtime.aimNote(rt,bot,"fold"); Runtime.aimNote(rt,nil,"fold"); me.practice=true; Runtime.aimNote(rt,me,"shot"); me.practice=nil
		rt.engine.phase="RESULTS"; Runtime.aimNote(rt,me,"shot"); assert(#got==2)
	end)
	return result
end
return Spec
