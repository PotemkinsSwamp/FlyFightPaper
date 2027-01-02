local Root=game.ReplicatedStorage.FlyFightPaper
local Tactics=require(Root.Shared.BotTactics)
local Config=require(Root.Generated.Gameplay)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local ORDER={"rookie","regular","experienced","ace"}

function Spec.run()
	local result,test=Suite.new()
	test("the trick comes from the build's guns",function()
		assert(Tactics.trick({false,"popper","staple","staple"})=="dart")
		assert(Tactics.trick({"crayon",false,false,false,"rubber","rubber"})=="turnfight") -- Crayon Tank: no stand-off
		assert(Tactics.trick({"rubber","rubber","spitball",false})=="spitball")
		assert(Tactics.trick({"thumbtack","thumbtack","staple"})=="turnfight")
		assert(Tactics.trick({false,false})=="turnfight")
	end)
	test("a perfect approach brakes at 80 studs",function()
		local profile={trick_reliability=1,trick_error=0}
		assert(Tactics.approach(profile,function(a,b) return (a+b)/2 end)==80)
	end)
	test("a fumbled approach doesn't brake; a sloppy one brakes inside its spread",function()
		local fumble=Tactics.approach({trick_reliability=.5,trick_error=.25},function(a,b) return b end)
		assert(fumble==0)
		local early=Tactics.approach({trick_reliability=.5,trick_error=.25},function(a,b) return a==0 and 0 or b end)
		assert(math.abs(early-100)<1e-9,early) -- a veteran: 80-100 studs (Alan)
		local late=Tactics.approach({trick_reliability=.5,trick_error=.25},function(a,b) return a end)
		assert(math.abs(late-74)<1e-9,late)
	end)
	test("a bot knows another plane's health only by its looks: whole, in scraps, smoking",function()
		assert(Tactics.looks(1)==Tactics.looks(.5) and Tactics.looks(.49)==Tactics.looks(.25) and Tactics.looks(.24)==Tactics.looks(.01))
		assert(Tactics.looks(1)==1 and Tactics.looks(.4)<Tactics.DAMAGED and Tactics.looks(.1)<Tactics.looks(.4))
	end)
	test("stealing: only damaged planes; a good pilot finishes its own and never hops damaged to damaged",function()
		assert(not Tactics.shouldSteal(nil,.8,true))
		assert(Tactics.shouldSteal(nil,.4,true) and Tactics.shouldSteal(nil,.4,false))
		assert(Tactics.shouldSteal(.9,.4,true)) -- leaves a healthy plane for the fold
		assert(not Tactics.shouldSteal(.2,.1,true)) -- finishes the plane about to fold
		assert(not Tactics.shouldSteal(.45,.3,true)) -- never damaged to damaged
		assert(Tactics.shouldSteal(.45,.3,false)) -- a poor pilot hops
		assert(not Tactics.shouldSteal(.2,.3,false))
	end)
	test("shot at: a bot runs only when hurt, fights when its roll says so, else dodges; better bots fight more (Alan 2026-12-12)",function()
		assert(Tactics.onShot(.9,.4,true,true)=="fight" and Tactics.onShot(.9,.4,true,false)=="dodge")
		assert(Tactics.onShot(.3,.4,true,true)=="run" and Tactics.onShot(.3,.4,false,true)=="fight" and Tactics.onShot(.3,.4,false,false)=="dodge")
		assert(Tactics.onShot(.4,.4,true,false)=="dodge") -- at the line is not under it
		local previous
		for _,tier in ipairs(ORDER) do
			local chance=Config.bots.profiles[tier].fight_back
			assert(chance>0 and chance<=1 and (not previous or chance>previous),tier)
			previous=chance
		end
		assert(Config.bots.profiles.ace.fight_back>=.9 and Config.bots.profiles.rookie.fight_back<=.25) -- (Alan 2027-01-01: who is new should mostly win, who is good wants a fight)
		local p=Config.bots.profiles
		for i=2,#ORDER do local a,b=p[ORDER[i-1]],p[ORDER[i]];assert(b.hesitate_seconds[2]<a.hesitate_seconds[2] and b.overshoot>a.overshoot and b.misjudge<a.misjudge and b.late_at_walls<a.late_at_walls,ORDER[i]) end
	end)
	test("a wall: now and then a bot sees it late, one answer a wall; seldom in a duel, never where walls only bounce (Alan 2027-01-01)",function()
		local Root=game.ReplicatedStorage.FlyFightPaper
		local Service=require(game.ServerScriptService.FlyFightPaper.BotService)
		local was=Root:GetAttribute("RoomClass");Root:SetAttribute("RoomClass","regular")
		local function share(p,mode)
			local b,late={random=Random.new(4),mode=mode,profile=Config.bots.profiles.rookie},0
			for wall=1,2000 do
				local first=Service.overlooks(nil,p,b,100,100,wall*10)
				assert(Service.overlooks(nil,p,b,100,100,wall*10+.5)==first) -- (the same wall, the same answer)
				assert(not Service.overlooks(nil,p,b,0,100,wall*10+.9)) -- at the nose it is seen after all
				if first then late+=1 end
			end
			return late/2000
		end
		local want=Config.bots.profiles.rookie.late_at_walls
		assert(math.abs(share({},"chase")-want)<.04 and math.abs(share({},"patrol")-want*Config.bots.late_calm_share)<.04)
		assert(math.abs(share({duel={}},"chase")-want*Config.bots.late_duel_share)<.03)
		Root:SetAttribute("RoomClass","rookie");assert(share({},"chase")==0)
		Root:SetAttribute("RoomClass",was)
	end)
	test("before a ram a bot goes by how big a plane is and how it looks, not by its number, and can be wrong",function()
		assert(Tactics.guess("heavy",1,0)>Tactics.guess("standard",1,0) and Tactics.guess("standard",1,0)>Tactics.guess("slim",1,0))
		assert(Tactics.guess("slim",.375,0)<Tactics.guess("slim",1,0) and Tactics.guess(nil,1,.5)==Tactics.USUAL.standard*1.5)
	end)
	test("better bots fly tricks more often and more exactly, steal and judge switches better (Alan 2026-11-08)",function()
		local previous
		for _,tier in ipairs(ORDER) do
			local p=assert(Config.bots.profiles[tier],tier)
			if previous then
				assert(p.trick_reliability>previous.trick_reliability and p.trick_error<previous.trick_error,tier)
				assert(p.steal_notice>previous.steal_notice and p.steal_bonus>previous.steal_bonus,tier)
				assert(p.switch_judgment>previous.switch_judgment,tier)
				assert(p.turn_factor>previous.turn_factor and p.aim_error_deg[2]<previous.aim_error_deg[2],tier)
				assert(p.reaction_seconds[2]<previous.reaction_seconds[2],tier)
			end
			previous=p
		end
		-- An Ace brakes at about 80 studs almost exactly, a veteran at 80-100 (Alan).
		assert(80*(1+Config.bots.profiles.ace.trick_error)<=85 and math.abs(80*(1+Config.bots.profiles.experienced.trick_error)-100)<1e-9)
	end)
	test("a player's plane coming at it: the bot with less health always breaks off early, about even its character decides, the stronger one mostly holds (Alan 2026-12-25)",function()
		local bots=Config.bots
		local rookie,bold,careful=bots.profiles.rookie,bots.personalities.aggressive.nerve,bots.personalities.cautious.nerve
		local function holds(nerve,mine,theirs) local n=0;for i=0,99 do if Tactics.breakOff(bots,rookie,nerve,mine,theirs,i/100)==0 then n+=1 end end;return n end
		assert(holds(bold,50,100)==0 and holds(careful,84,100)==0,"weaker: never holds")
		assert(Tactics.breakOff(bots,rookie,bold,50,100,0)==bots.break_off_seconds and bots.break_off_seconds>bots.profiles.ace.dodge_ahead_seconds,"and earlier than any other swerve")
		assert(holds(bold,100,100)==50 and holds(careful,100,100)<=10 and holds(bold,90,100)==holds(bold,100,90),"about even: character")
		assert(holds(careful,100,50)>holds(careful,100,100) and holds(bold,100,50)>holds(bold,100,100) and holds(careful,100,50)<100,"stronger: mostly holds")
		assert(bots.break_off_seconds<1.5,"BotService looks 1.5 s ahead")
		for _,style in pairs(bots.personalities) do assert(style.nerve>0 and style.nerve<1) end
		local previous
		for _,tier in ipairs(ORDER) do
			local ahead=bots.profiles[tier].dodge_ahead_seconds
			assert(not previous or ahead>previous,tier);previous=ahead
		end
	end)
	return result
end
return Spec
