local Root=game.ReplicatedStorage.FlyFightPaper
local Rating=require(Root.Shared.PilotRating)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function rep(n,value) local list={};for i=1,n do list[i]=value end;return list end

function Spec.run()
	local result,test=Suite.new()
	test("a new player's fights move the rating as in Alan's note",function()
		assert(Rating.matchChange(1000,0,{1200},{},{},{})==12) -- folds a regular
		assert(Rating.matchChange(1000,0,{1000},{},{},{})==8) -- folds a rookie
		assert(Rating.matchChange(1000,0,{},{1600},{},{})==0) -- folded by an ace: -0.5
		assert(Rating.matchChange(1000,0,{},{1000},{},{})==-8) -- folded by a rookie
		-- 8 folds, 2 deaths, first of 12 in a room of rookies: +64 -16 +22
		assert(Rating.matchChange(1000,0,rep(8,1000),rep(2,1000),{},rep(11,1000))==70)
	end)
	test("settled players move less",function()
		assert(Rating.matchChange(1000,30,{1000},{},{},{})==3) -- 6 x 0.5
		assert(Rating.matchChange(1000,15,{1000},{},{},{})==6) -- halfway: 11 x 0.5
	end)
	test("rating to bot level",function()
		assert(Rating.level(1000)==1 and Rating.level(1200)==2 and Rating.level(1400)==3 and Rating.level(1600)==4)
		assert(Rating.level(1300)==2.5 and Rating.level(500)==0 and Rating.level(2500)==5)
		for level=0,5,.5 do assert(Rating.level(Rating.of(level))==level) end
		assert(Rating.tier(0)=="rookie" and Rating.tier(1.4)=="rookie" and Rating.tier(2.5)=="experienced" and Rating.tier(5)=="ace")
	end)
	test("the bots follow each player until they win the wanted share, whatever the player's real strength",function()
		for _,real in {700,1000,1200,1500,1700} do -- what they are worth against bots
			local random,rating,won,fights,late=Random.new(real),1000,0,0,0
			for match=1,400 do
				local folds,deaths={},{}
				for _=1,8 do
					local bot=Rating.of(Rating.botLevel(Rating.level(rating),random:NextNumber()))
					if random:NextNumber()<Rating.expected(real,bot) then table.insert(folds,{bot}) else table.insert(deaths,{bot}) end
				end
				if match>100 then won+=#folds;fights+=8;late+=rating end
				rating+=Rating.match(rating,match-1,folds,deaths,{},{{1000}}) -- (the place against bots counts for nothing)
			end
			local wanted=Rating.wanted(Rating.level(late/300))
			if real>=1000 then assert(math.abs(won/fights-wanted)<.05,`{real}: won {won/fights}, wanted {wanted}`) end
		end
	end)
	test("one match moves the bots a little, never more than three quarters of a level",function()
		assert(Rating.match(1000,0,{{1000},{1000},{1000}},{{1000}},{},{})==math.round(48*(3-4*.65)))
		assert(Rating.match(1000,0,rep(50,{1000}),{},{},{})==150 and Rating.match(1400,0,{},rep(50,{1400}),{},{})==-150)
		assert(Rating.match(1400,0,{},{},{{1000},{1000}},{})==0) -- crashed a lot, came last: no bot beat them
		assert(Rating.match(1000,0,{{1200,person=true}},{},{},{})==12) -- a person: as it was
	end)
	test("bots draw around the room's level",function()
		local function share(room,tier,beginners)
			local n=0;for i=0,999 do if Rating.tier(Rating.botLevel(room,(i+.5)/1000,beginners))==tier then n+=1 end end;return n/1000
		end
		assert(share(1,"rookie")==1 and share(0,"rookie")==1)
		assert(share(2,"regular")==1)
		assert(math.abs(share(2.5,"regular")-.5)<.01 and math.abs(share(2.5,"experienced")-.5)<.01)
		assert(share(4,"ace")==1 and share(5,"ace")==1)
		assert(share(4,"regular",true)==1) -- a beginner in the room: no veterans or aces
	end)
	return result
end
return Spec
