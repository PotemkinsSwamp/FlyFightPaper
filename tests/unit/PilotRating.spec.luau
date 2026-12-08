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
		assert(Rating.level(1300)==2.5 and Rating.level(500)==1 and Rating.level(2500)==4)
	end)
	test("old saves start from their lifetime folds per death",function()
		assert(Rating.seed(0,0)==1000) -- 0.5
		assert(Rating.seed(15,15)==1120) -- 0.8: level 1.6
		assert(Rating.seed(40,10)==1600) -- 2.25: ace
	end)
	test("bots draw around the room's level, a little below",function()
		local function share(room,tier,beginners)
			local n=0;for i=0,999 do if Rating.botTier(room,(i+.5)/1000,beginners)==tier then n+=1 end end;return n/1000
		end
		assert(share(1,"rookie")==1)
		assert(math.abs(share(2,"rookie")-.25)<.01 and math.abs(share(2,"regular")-.75)<.01)
		assert(math.abs(share(3,"regular")-.25)<.01 and math.abs(share(3,"experienced")-.75)<.01)
		assert(math.abs(share(4,"experienced")-.25)<.01 and math.abs(share(4,"ace")-.75)<.01)
		assert(math.abs(share(2.6,"regular")-.65)<.01 and math.abs(share(2.6,"experienced")-.35)<.01)
		assert(share(4,"regular",true)==1) -- a beginner in the room: no veterans or aces
	end)
	return result
end
return Spec
