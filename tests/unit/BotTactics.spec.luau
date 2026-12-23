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
		assert(Config.bots.profiles.ace.fight_back>=.9 and Config.bots.profiles.rookie.fight_back<=.2)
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
	test("a bot swerves from a player's plane like a person: some never, none before they react or while it is far off; better ones more",function()
		local rookie=Config.bots.profiles.rookie
		assert(Tactics.dodges(rookie,true,0.9,0.8,0.5),"saw it, had the time, it is close")
		assert(not Tactics.dodges(rookie,false,5,0.8,0.5),"doesn't mind")
		assert(not Tactics.dodges(rookie,true,0.5,0.8,0.5),"hasn't reacted yet")
		assert(not Tactics.dodges(rookie,true,5,0.8,1.2),"still far off")
		local previous
		for _,tier in ipairs(ORDER) do
			local p=Config.bots.profiles[tier]
			assert(p.dodge_chance<1 and p.dodge_ahead_seconds<1.5,tier)
			if previous then assert(p.dodge_chance>previous.dodge_chance and p.dodge_ahead_seconds>previous.dodge_ahead_seconds,tier) end
			previous=p
		end
	end)
	return result
end
return Spec
