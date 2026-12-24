local Root=game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Schema=require(Root.Shared.ProfileSchema)
local Missions=require(Root.Shared.Missions)
local Economy=require(Root.Shared.EconomyRules)
local EconomyConfig=require(Root.Generated.Economy)
local Playtime=require(Root.Shared.PlaytimeRules)
local Catalog=require(Root.Shared.Catalog)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
function Spec.run()
	local result,test=Suite.new()
	local catalog=Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
	local function fresh() return Schema.defaults(catalog) end
	test("explicit defaults grant only catalog starter ownership and five legal match and Range presets",function()
		local p=assert(Schema.validate(fresh(),catalog)); local starter=assert(Economy.starterOwnership(catalog))
		assert(Schema.canonical(p.ownership)==Schema.canonical(starter) and #p.presets==5 and #p.rangePresets==5 and p.rangeSlot==1)
		for i,preset in ipairs(p.rangePresets) do
			assert(preset.name=="Range "..i and Schema.canonical(preset.loadout)==Schema.canonical(catalog:starterLoadout()))
		end
		assert(p.paperMilli==require(Root.Generated.Economy).initial_paper*1000)
		assert(p.xpMilli==require(Root.Generated.Economy).initial_total_xp*1000)
		assert(p.unlocksSeen==Economy.levelForXP(p.xpMilli))
		assert(p.schemaVersion==Schema.VERSION and p.prestige==0 and next(p.lessons)==nil)
		assert(type(p.doubleLocks)=="table" and next(p.doubleLocks)==nil)
		assert(Schema.canonical(p.playtime)==Schema.canonical({day=-1,seconds=0,taken=0}))
	end)
	test("schema 22 gives old gifts an empty queue without reopening an already paid day",function()
		local old=fresh()
		old.schemaVersion=22
		old.dailyGift={next=6,lastDay=20700,playedDay=20700,freeSaveDay=20714}
		local migrated=assert(Schema.migrate(old,catalog))
		assert(Schema.canonical(migrated.dailyGift)==Schema.canonical({next=6,lastDay=20700,playedDay=20700,freeSaveDay=20714,waiting={}}))
		assert(old.dailyGift.waiting==nil)
	end)
	test("up to 5 matches count toward leaving beginner rooms; a save with 6 is refused",function()
		for count=0,6 do
			local p=fresh();p.qualification.count=count
			for i=1,count do p.qualification.history["m"..i]=true end
			assert((Schema.validate(p,catalog) and true or false)==(count<=5),"count "..count)
		end
	end)
	test("waiting accepts up to 400 calendar rows and rejects malformed queues",function()
		local p=fresh()
		p.dailyGift.waiting=table.create(400,28)
		assert(Schema.validate(p,catalog))
		for _,bad in {false,{0},{29},{1.5},{"1"},{[2]=1},{row=1},table.create(401,1)} do
			p.dailyGift.waiting=bad
			assert(not Schema.validate(p,catalog))
		end
	end)
	test("schema 14 keeps earned chests and the current daily gift through later migrations",function()
		local old=Schema.defaults(catalog)
		old.schemaVersion=14
		old.missions=nil
		old.chests.stock.sticker=3
		old.dailyGift={next=6,lastDay=20700}
		old.chests.paidStock=nil
		old.chests.progress={daily={last=0,counts="",beforeOdd=false},weekly={last=3000,counts=string.rep("0",31).."2",beforeOdd=false},monthly={last=0,counts="",beforeOdd=false}}
		local before=Schema.canonical(old)
		local migrated=assert(Schema.migrate(old,catalog))
		assert(migrated.chests.stock.sticker==3 and migrated.chests.paidStock.trail_sticker==0)
		assert(migrated.chests.progress==nil and Schema.canonical(migrated.missions)==Schema.canonical(Missions.defaults()))
		assert(migrated.dailyGift.next==6 and migrated.dailyGift.lastDay==20700)
		assert(Schema.canonical(old)==before)
	end)
	test("schema 15 adds independent mission defaults and removes only retired chest progress",function()
		local old=fresh();old.schemaVersion=15;old.missions=nil
		old.chests.progress={weekly={last=3000,counts=string.rep("0",31).."2"}}
		old.chests.stock.sticker=3;old.chests.paidStock.trail_sticker=2
		old.paperMilli=123456;old.extensions={keep=true}
		local before=Schema.canonical(old)
		local expected=assert(Schema.copy(old));expected.schemaVersion=Schema.VERSION
		expected.missions=Missions.defaults();expected.chests.progress=nil
		local migrated=assert(Schema.migrate(old,catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected) and Schema.canonical(old)==before)
		migrated.missions.dailySwaps=1
		assert(not Schema.validate(migrated,catalog) and fresh().missions.dailySwaps==0)
	end)
	test("schema 16 adds two free emote picks and preserves every old field",function()
		local old=fresh();old.schemaVersion=16;old.emotes=nil;old.playtime=nil
		old.paperMilli=123456;old.looks.owned.confetti=true;old.looks.worn=nil;old.looks.skin="";old.looks.trail="confetti"
		old.dailyGift={next=6,lastDay=20700};old.receiptIds.earlier=true;old.seenAt=nil;old.tallyMarks=nil
		local before=Schema.canonical(old)
		local expected=assert(Schema.copy(old));expected.schemaVersion=Schema.VERSION
		expected.emotes={owned={},leader="ToyPilot",runnerUp="GoodGame"}
		expected.looks={owned={confetti=true},worn={}}
		for i=1,5 do expected.looks.worn["loadout"..i]={skin="",trail="confetti"} end
		expected.dailyGift={next=6,lastDay=20700,playedDay=-1,freeSaveDay=0,waiting={}};expected.seenAt=0;expected.tallyMarks=0
		expected.playtime={day=-1,seconds=0,taken=0}
		local migrated=assert(Schema.migrate(Schema.freeze(old),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected) and Schema.canonical(old)==before)
		migrated.emotes.owned.Nap=true
		assert(next(fresh().emotes.owned)==nil)
	end)
	test("playtime saves require an exact chart with a valid day, whole seconds and a 16-bit mask",function()
		for _,change in ipairs({
			function(p) p.playtime=nil end,
			function(p) p.playtime.extra=true end,
			function(p) p.playtime.day=nil end,
			function(p) p.playtime.day=-2 end,
			function(p) p.playtime.day=1.5 end,
			function(p) p.playtime.seconds=nil end,
			function(p) p.playtime.seconds=-1 end,
			function(p) p.playtime.seconds=Playtime.CARRY+1 end, -- (one more map can wait past the treasure)
			function(p) p.playtime.seconds=1.5 end,
			function(p) p.playtime.taken=nil end,
			function(p) p.playtime.taken=-1 end,
			function(p) p.playtime.taken=65536 end,
			function(p) p.playtime.taken=1.5 end,
			function(p) p.playtime.taken="1" end,
		}) do
			local p=fresh();change(p);assert(not Schema.validate(p,catalog))
		end
		local p=fresh();p.playtime={day=0,seconds=Playtime.CARRY,taken=65535}
		assert(Schema.validate(p,catalog))
	end)
	test("emote saves require a paid ownership set and valid picks for both slots",function()
		for _,change in ipairs({
			function(p) p.emotes=nil end,
			function(p) p.emotes.owned.ToyPilot=true end,
			function(p) p.emotes.owned.missing=true end,
			function(p) p.emotes.owned.Nap=false end,
			function(p) p.emotes.runnerUp="Nap" end,
			function(p) p.emotes.owned.Nap=true; p.emotes.leader="Nap" end,
		}) do
			local p=fresh();change(p);assert(not Schema.validate(p,catalog))
		end
		local p=fresh();p.emotes.owned.Nap=true;p.emotes.leader="Nap";p.emotes.runnerUp="missing"
		local migrated=assert(Schema.migrate(p,catalog))
		assert(migrated.emotes.owned.Nap and migrated.emotes.leader=="ToyPilot" and migrated.emotes.runnerUp=="GoodGame")
	end)
	test("schema 10 migration adds empty double locks without changing the old save",function()
		local p=fresh();p.schemaVersion=10;p.doubleLocks=nil;p.paperMilli=123456;p.extensions={keep=true}
		local before=Schema.canonical(p);local expected=assert(Schema.copy(p))
		expected.schemaVersion=Schema.VERSION;expected.doubleLocks={}
		local migrated=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected))
		assert(Schema.canonical(p)==before and not Schema.validate(p,catalog))
		assert(Schema.canonical(assert(Schema.migrate(migrated,catalog)))==Schema.canonical(migrated))
	end)
	test("all eleven double locks fit the copy bounds with maximum match ids and receipt history",function()
		local p=fresh();local Commerce=require(Root.Shared.CommerceRules)
		for _,step in ipairs(Commerce.MATCH_DOUBLE_STEPS) do
			p.doubleLocks["match_double_"..step]={matchId=string.rep("m",120),paper=step*10,xp=0}
		end
		for i=1,require(Root.Generated.Server).schema.max_receipts do p.receiptIds["receipt_"..i]=true end
		local copied=assert(Schema.copy(p));assert(Schema.validate(copied,catalog))
		assert(Schema.canonical(copied.doubleLocks)==Schema.canonical(p.doubleLocks))
	end)
	test("a full list of purchase records still fits the save and bad records are refused",function()
		local p=fresh()
		-- Real receipt names: "r_" and Roblox's purchase id.
		for i=1,require(Root.Generated.Server).schema.max_receipts do p.receiptIds[string.format("r_a1b2c3d4-e5f6-7890-abcd-ef12345%05d",i)]="part_body_standard_mk2_skip_10,1999,1765000000" end
		assert(Schema.validate(assert(Schema.copy(p)),catalog))
		for _,bad in ipairs({"x","a,b,c","paper_pack_1500,99",",99,1","paper pack,99,1",string.rep("a",120)..",99,1765000000",{},false,1}) do
			local q=fresh();q.receiptIds.r_one=bad;assert(not Schema.validate(q,catalog),tostring(bad))
		end
		-- The size check counts plain words at their real size and anything else at the worst case.
		local plain,spaced={},{}
		for i=1,40 do plain[i]=string.rep("a",1000);spaced[i]=string.rep("a ",500) end
		assert(Schema.copy(plain) and not Schema.copy(spaced))
	end)
	test("double locks require exact entries, real product keys, whole amounts and bounded match ids",function()
		local changes={
			function(p)p.doubleLocks=nil end,function(p)p.doubleLocks=false end,
			function(p)p.doubleLocks.match_double_50=p.doubleLocks.match_double_49 end,
			function(p)p.doubleLocks.paper_pack_1500=p.doubleLocks.match_double_49 end,
			function(p)p.doubleLocks.match_double_49=false end,
			function(p)p.doubleLocks.match_double_49.paper=0 end,function(p)p.doubleLocks.match_double_49.paper=-1 end,
			function(p)p.doubleLocks.match_double_49.paper=1.5 end,function(p)p.doubleLocks.match_double_49.paper="500" end,
			function(p)p.doubleLocks.match_double_49.paper=nil end,function(p)p.doubleLocks.match_double_49.xp=-1 end,
			function(p)p.doubleLocks.match_double_49.xp=0.5 end,function(p)p.doubleLocks.match_double_49.xp="900" end,
			function(p)p.doubleLocks.match_double_49.xp=nil end,function(p)p.doubleLocks.match_double_49.matchId=nil end,
			function(p)p.doubleLocks.match_double_49.matchId="" end,function(p)p.doubleLocks.match_double_49.matchId=1 end,
			function(p)p.doubleLocks.match_double_49.matchId=string.rep("m",121) end,
			function(p)p.doubleLocks.match_double_49.extra=true end}
		for _,change in ipairs(changes) do
			local p=fresh();p.doubleLocks.match_double_49={matchId="m1",paper=500,xp=900};change(p)
			assert(not Schema.validate(p,catalog) and not Schema.migrate(p,catalog))
		end
		local p=fresh();p.doubleLocks.match_double_10={matchId="m",paper=1,xp=0};assert(Schema.validate(p,catalog))
	end)
	test("builds saved when big bodies had 6 and 5 mounts load with the guns that fit their 3 mounts (2026-11-12)",function()
		local p=fresh();p.ownership.body_heavy=true;p.ownership.body_heavy_mk2=true;p.ownership.crayon=true
		p.xpMilli=500000000 -- (high enough for every part)
		p.presets[1].loadout={body="body_heavy",nose="nose_0",wings="wings_0",tail="tail_0",weapon_mounts={"pellet","pellet",false,false,"pellet","pellet"}}
		p.presets[2].loadout={body="body_heavy_mk2",nose="nose_0",wings="wings_0",tail="tail_0",weapon_mounts={"crayon",false,false,"pellet","pellet"}}
		p.rangePresets[1].loadout={body="body_heavy",nose="nose_0",wings="wings_0",tail="tail_0",weapon_mounts={"pencil",false,"eraser",false,false,false}}
		local migrated=assert(Schema.migrate(p,catalog))
		assert(Schema.canonical(migrated.presets[1].loadout.weapon_mounts)==Schema.canonical({"pellet","pellet","pellet"}))
		assert(Schema.canonical(migrated.presets[2].loadout.weapon_mounts)==Schema.canonical({"crayon","pellet","pellet"}))
		assert(Schema.canonical(migrated.rangePresets[1].loadout.weapon_mounts)==Schema.canonical({"pencil","eraser",false}))
		assert(catalog:fitMounts(migrated.presets[1].loadout)==nil,"a build that fits is left alone")
	end)
	test("a plane saved before the Pellet weighed 2 loses only the guns that don't fit, cheapest first (Alan 2026-12-22)",function()
		local p=fresh();for _,id in ipairs({"body_heavy_mk2","crayon","eraser","spitball"}) do p.ownership[id]=true end
		p.xpMilli=500000000
		local function build(body,...) return {body=body,nose="nose_0",wings="wings_0",tail="tail_0",weapon_mounts={...}} end
		p.presets[1].loadout=build("body_standard","pellet","pellet","pellet","pellet")
		p.presets[2].loadout=build("body_standard","crayon",false,"pellet","pellet")
		p.presets[3].loadout=build("body_standard","pellet","popper","pellet","pellet")
		p.rangePresets[1].loadout=build("body_standard","pellet","pellet","pellet","spitball")
		p.rangePresets[2].loadout=build("body_standard","pencil",false,"pellet",false)
		p.rangePresets[3].loadout=build("body_heavy_mk2","crayon","pellet","pellet")
		local m=assert(Schema.migrate(p,catalog))
		local function is(preset,...) local got=Schema.canonical(preset.loadout.weapon_mounts);assert(got==Schema.canonical({...}),tostring(got)) end
		is(m.presets[1],"pellet","pellet","pellet",false)
		is(m.presets[2],"crayon",false,"pellet",false)
		is(m.presets[3],"pellet","popper",false,false)
		is(m.rangePresets[1],"pellet","pellet",false,"spitball") -- (the one that cost Paper stays)
		is(m.rangePresets[2],"pencil",false,false,false)
		is(m.rangePresets[3],"crayon","pellet","pellet")
		assert(m.presets[1].loadout.body=="body_standard" and Schema.canonical(assert(Schema.migrate(m,catalog)).presets)==Schema.canonical(m.presets),"loading it again changes nothing")
	end)
	test("Range presets allow unowned high-level parts while match presets still reject them",function()
		local p=fresh(); local loadout=p.rangePresets[1].loadout
		loadout.nose="nose_5"; loadout.weapon_mounts[1]="eraser"; loadout.utility="boost_twin"
		for _,id in ipairs({"nose_5","eraser","boost_twin"}) do
			assert(not p.ownership[id] and catalog:get(id).min_level>Economy.levelForXP(p.xpMilli))
		end
		assert(Schema.validate(p,catalog))
		p.presets[1].loadout=assert(Schema.copy(loadout)); assert(not Schema.validate(p,catalog))
	end)
	test("Range presets still reject excess capacity and a third weapon type",function()
		for _,mounts in ipairs({{"eraser",false,"rubber","rubber"},{"pellet","staple","rubber",false}}) do
			local p=fresh(); p.rangePresets[2].loadout.weapon_mounts=mounts
			assert(not Schema.validate(p,catalog))
		end
	end)
	test("Range presets require five exact entries and the same bounded names as match presets",function()
		for _,name in ipairs({"",string.rep("x",49),string.rep(utf8.char(0x2603),17),"bad\nname",string.char(255),false}) do
			local p=fresh(); p.rangePresets[1].name=name; assert(not Schema.validate(p,catalog))
		end
		local p=fresh(); p.rangePresets[1].name=string.rep(utf8.char(0x2603),16); assert(Schema.validate(p,catalog))
		p=fresh(); p.rangePresets[5]=nil; assert(not Schema.validate(p,catalog))
		p=fresh(); p.rangePresets[6]={name="Extra",loadout=catalog:starterLoadout()}; assert(not Schema.validate(p,catalog))
		p=fresh(); p.rangePresets[1].extra=true; assert(not Schema.validate(p,catalog))
		p=fresh(); p.rangePresets[1].loadout=nil; assert(not Schema.validate(p,catalog))
		p=fresh(); p.rangePresets=nil; assert(not Schema.validate(p,catalog))
	end)
	test("Range slot must be an integer from one through five",function()
		for slot=1,5 do local p=fresh(); p.rangeSlot=slot; assert(Schema.validate(p,catalog)) end
		for _,slot in ipairs({0,6,-1,1.5,"1",false}) do
			local p=fresh(); p.rangeSlot=slot; assert(not Schema.validate(p,catalog))
		end
		local p=fresh(); p.rangeSlot=nil; assert(not Schema.validate(p,catalog))
	end)
	test("prestige accepts ranks zero through the configured maximum and rejects invalid ranks",function()
		for rank=0,EconomyConfig.prestige_max do
			local p=fresh(); p.prestige=rank; assert(Schema.validate(p,catalog))
		end
		for _,rank in ipairs({-1,EconomyConfig.prestige_max+1,0.5,"1",false,0/0,math.huge}) do
			local p=fresh(); p.prestige=rank; assert(not Schema.validate(p,catalog))
		end
		local p=fresh(); p.prestige=nil; assert(not Schema.validate(p,catalog))
	end)
	test("seen unlocks require a whole level from one through the configured cap",function()
		for _,level in ipairs({0,1.5,"3",EconomyConfig.level_cap+1}) do
			local p=fresh(); p.unlocksSeen=level
			local valid,err=Schema.validate(p,catalog); assert(not valid and err:find("invalid_unlocks_seen",1,true))
		end
		local p=fresh(); p.unlocksSeen=nil; assert(not Schema.validate(p,catalog))
	end)
	test("seen unlocks may exceed the current level up to the configured cap",function()
		local p=fresh(); p.unlocksSeen=EconomyConfig.level_cap
		assert(p.unlocksSeen>Economy.levelForXP(p.xpMilli) and Schema.validate(p,catalog))
	end)
	test("new profiles have valid default crosshair settings",function()
		local p=fresh()
		assert(p.settings.crosshairColor=="blue" and p.settings.crosshairSize=="Medium")
		assert(Schema.validate(p,catalog))
	end)
	test("auto-fire, speed match, the aim guide, the launch throw and the react menu are on for new profiles, optional for older saves and only true or false",function()
		for _,key in ipairs({"autoFire","speedMatch","aimGuide","launchThrow","reactMenu"}) do
			local p=fresh(); assert(p.settings[key]==true and Schema.validate(p,catalog))
			p.settings[key]=false; assert(Schema.validate(p,catalog))
			p.settings[key]=nil; assert(Schema.validate(p,catalog))
			p.settings[key]="on"; assert(not Schema.validate(p,catalog))
		end
	end)
	test("staying upright, auto-fire and the legacy camera: not in a new save (on, off and off), then only true or false",function()
		for _,key in ipairs({"stayUpright","autoShoot","calmCamera","legacyCamera","vibration"}) do
			local p=fresh(); assert(p.settings[key]==nil and Schema.validate(p,catalog))
			for _,value in {true,false} do p.settings[key]=value; assert(Schema.validate(p,catalog)) end
			p.settings[key]="on"; assert(not Schema.validate(p,catalog))
		end
	end)
	test("graphics: Auto on every save (nothing kept), then Low, Medium or High only",function()
		local p=fresh(); assert(p.settings.graphics==nil and Schema.validate(p,catalog))
		for _,pick in {"Low","Medium","High"} do p.settings.graphics=pick; assert(Schema.validate(p,catalog)) end
		p.settings.graphics="Auto"; assert(not Schema.validate(p,catalog))
	end)
	test("may enemies hear you: not asked yet on a new save, then yes or no only",function()
		local p=fresh(); assert(p.settings.enemyVoice==nil and Schema.validate(p,catalog))
		for _,answer in {true,false} do p.settings.enemyVoice=answer; assert(Schema.validate(p,catalog)) end
		p.settings.enemyVoice="yes"; assert(not Schema.validate(p,catalog))
	end)
	test("a moved phone button layout saves; anything else in it rejects",function()
		local p=fresh(); assert(p.settings.touchLayout==nil and Schema.validate(p,catalog))
		p.settings.touchLayout={Brake={x=.7,y=.4}}; assert(Schema.validate(p,catalog))
		p.settings.touchLayout={Brake={x=7,y=.4}}; assert(not Schema.validate(p,catalog))
		p.settings.touchLayout={Stick={x=.2,y=.4}}; assert(not Schema.validate(p,catalog))
		p.settings.touchLayout=nil;p.settings.keys={boost="E"}; assert(Schema.validate(p,catalog))
		p.settings.keys={boost="Escape"}; assert(not Schema.validate(p,catalog))
	end)
	test("every allowed crosshair color and size validates",function()
		for _,color in ipairs({"green","red","blue","yellow","purple","white"}) do
			local p=fresh(); p.settings.crosshairColor=color; assert(Schema.validate(p,catalog))
		end
		for _,size in ipairs({"Small","Medium","Large"}) do
			local p=fresh(); p.settings.crosshairSize=size; assert(Schema.validate(p,catalog))
		end
	end)
	test("invalid or missing crosshair settings reject",function()
		for _,color in ipairs({"orange",1}) do
			local p=fresh(); p.settings.crosshairColor=color
			local valid,err=Schema.validate(p,catalog); assert(not valid and err:find("invalid_crosshair_color",1,true))
		end
		for _,size in ipairs({"Huge",1}) do
			local p=fresh(); p.settings.crosshairSize=size
			local valid,err=Schema.validate(p,catalog); assert(not valid and err:find("invalid_crosshair_size",1,true))
		end
		local p=fresh(); p.settings.crosshairColor=nil; assert(not Schema.validate(p,catalog))
		p=fresh(); p.settings.crosshairSize=nil; assert(not Schema.validate(p,catalog))
	end)
	test("v3 migration adds crosshair and prestige defaults without mutating input",function()
		local p=fresh(); p.schemaVersion=3; p.prestige=nil; p.settings.crosshairColor=nil; p.settings.crosshairSize=nil
		p.paperMilli=1234567; p.settings.music=0.25; p.settings.quality="Low"; p.extensions={custom={kept=true}}
		local original=Schema.canonical(p)
		local migrated=assert(Schema.migrate(p,catalog))
		assert(migrated.schemaVersion==Schema.VERSION and migrated.settings.crosshairColor=="blue" and migrated.settings.crosshairSize=="Medium")
		assert(Schema.validate(migrated,catalog))
		assert(Schema.canonical(p)==original,"migration mutated input")
		local expected=assert(Schema.copy(p)); expected.schemaVersion=Schema.VERSION; expected.prestige=0; expected.lessons={}
		expected.settings.crosshairColor="blue"; expected.settings.crosshairSize="Medium"
		assert(Schema.canonical(migrated)==Schema.canonical(expected),"migration changed unrelated fields")
	end)
	test("v4 migration adds current defaults while keeping the complete save",function()
		local p=fresh(); p.schemaVersion=4; p.prestige=nil; p.version=12; p.generation=3
		p.paperMilli=1234567; p.earnedPaperMilli=987654; p.purchasedPaperMilli=555000; p.xpMilli=60000000
		p.ownership.staple=true; p.presets[1].name="Old build"; p.presets[1].loadout.weapon_mounts[1]="staple"
		p.settings.music=0.25; p.settings.crosshairColor="red"; p.settings.crosshairSize="Large"
		p.boosts={paperSeconds=12.5,xpSeconds=900,permanentPaper=true,permanentXP=false}
		p.qualification={count=2,history={first=true,second=true}}
		p.statistics={matches=8,wins=3,eliminations=40,deaths=12}
		p.operationIds={old=7}; p.operationSessions={"old"}; p.receiptIds={receipt=true}; p.extensions={kept=true}
		p.lease={nonce="old",generation=3,expires=100}
		p.refolds={pending={state="reserved",costMilli=require(Root.Generated.Gameplay).service.full_refold_paper*1000,
			loadout=catalog:starterLoadout(),fence={nonce="old",generation=3,sessionGeneration=1,actorId="pilot",lifeId="1",matchId="match",participationId="pilot",padId="desk"}}}
		local original=Schema.canonical(p); local expected=assert(Schema.copy(p))
		expected.schemaVersion=Schema.VERSION; expected.prestige=0; expected.lessons={}
		expected.unlocksSeen=assert(Economy.levelForXP(p.xpMilli))
		expected.statistics.rating=1000; expected.statistics.rated=0 -- every account starts at the start rating (Alan 2026-12-14)
		expected.boosts.xpSeconds=0; expected.keptBoosts={xp_900=1} -- (the Paper time is dormant under its pass: left alone)
		local migrated=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected),"v4 migration changed unrelated fields")
		assert(Schema.canonical(p)==original,"v4 migration mutated input")
		assert(Schema.canonical(Schema.migrate(migrated,catalog))==Schema.canonical(migrated))
	end)
	test("v20 migration starts the pilot rating at the start, whatever the folds per death",function()
		local p=fresh(); p.schemaVersion=20; p.statistics={matches=10,wins=1,eliminations=44,deaths=11}
		local expected=assert(Schema.copy(p)); expected.schemaVersion=Schema.VERSION
		expected.statistics.rating=1000; expected.statistics.rated=0
		local migrated=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected),"v20 migration changed unrelated fields")
		assert(Schema.validate(migrated,catalog))
	end)
	test("schema 24 hands running boost time back as kept boosts, rounded up to whole minutes",function()
		local function from(boosts)
			local p=fresh(); p.schemaVersion=24; p.keptBoosts=nil; p.boosts=boosts
			local before=Schema.canonical(p)
			local q=assert(Schema.migrate(Schema.freeze(p),catalog)); assert(Schema.canonical(p)==before and q.schemaVersion==Schema.VERSION)
			return q
		end
		local q=from({paperSeconds=2161.4,xpSeconds=18000,permanentPaper=false,permanentXP=false})
		assert(q.keptBoosts.paper_2220==1 and q.keptBoosts.xp_18000==1 and q.boosts.paperSeconds==0 and q.boosts.xpSeconds==0)
		q=from({paperSeconds=0,xpSeconds=50,permanentPaper=false,permanentXP=true})
		assert(next(q.keptBoosts)==nil and q.boosts.xpSeconds==50)
		q=from({paperSeconds=Economy.MAX_SAFE_INTEGER,xpSeconds=0,permanentPaper=false,permanentXP=false}) -- still readable
		assert(next(q.keptBoosts)~=nil)
		for _,bad in ipairs({{xp_900=0},{xp_900=1.5},{xp_0=1},{other_900=1},{["xp_0900"]=1},{1},false}) do
			local p=fresh(); p.keptBoosts=bad; assert(not Schema.validate(p,catalog))
		end
	end)
	test("v21 migration puts a rating no match has moved back to the start, and keeps one a match has",function()
		-- Alan's own account (2026-12-14): seeded to 1600 from 44 folds and 11 deaths, no rated match since.
		local p=fresh(); p.schemaVersion=21; p.statistics={matches=7,wins=4,eliminations=44,deaths=11,rating=1600,rated=0}
		local expected=assert(Schema.copy(p)); expected.schemaVersion=Schema.VERSION; expected.statistics.rating=1000
		local migrated=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected),"v21 migration changed unrelated fields")
		assert(Schema.validate(migrated,catalog))
		local played=fresh(); played.schemaVersion=21; played.statistics={matches=20,wins=5,eliminations=60,deaths=30,rating=1340,rated=12}
		local kept=assert(Schema.migrate(Schema.freeze(played),catalog))
		assert(kept.statistics.rating==1340 and kept.statistics.rated==12,"a rating matches have moved stays")
	end)
	test("v5 migration adds an empty lesson list and nothing else",function()
		local p=fresh(); p.schemaVersion=5; p.lessons=nil; p.paperMilli=4321; p.statistics.matches=3
		local expected=assert(Schema.copy(p)); expected.schemaVersion=Schema.VERSION; expected.lessons={}
		local migrated=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected),"v5 migration changed unrelated fields")
	end)
	test("v6 migration adds Range defaults while preserving match builds, names and the complete save",function()
		local p=fresh(); p.schemaVersion=6; p.rangePresets=nil; p.rangeSlot=nil
		p.ownership.eraser=true; p.presets[2].name="Saved match build"; p.presets[2].loadout.weapon_mounts[1]="eraser"
		p.version=12; p.paperMilli=4321; p.prestige=2; p.lessons={flight=true}; p.statistics.matches=3
		p.settings.music=0.25; p.extensions={custom={kept=true}}
		local original=Schema.canonical(p); local expected=assert(Schema.copy(p)); local defaults=fresh()
		expected.schemaVersion=Schema.VERSION; expected.rangePresets=defaults.rangePresets; expected.rangeSlot=1
		local migrated=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected),"v6 migration changed unrelated fields")
		assert(Schema.canonical(p)==original,"v6 migration mutated input")
		assert(Schema.canonical(assert(Schema.migrate(migrated,catalog)))==Schema.canonical(migrated))
	end)
	test("v7 migration marks the current level's unlocks seen without changing the saved input",function()
		local p=fresh(); p.schemaVersion=7; p.unlocksSeen=nil; p.xpMilli=EconomyConfig.xp_next_level_base*1000
		local level=assert(Economy.levelForXP(p.xpMilli)); assert(level>fresh().unlocksSeen)
		local original=Schema.canonical(p); local expected=assert(Schema.copy(p))
		expected.schemaVersion=Schema.VERSION; expected.unlocksSeen=level
		local migrated=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(migrated)==Schema.canonical(expected),"v7 migration changed unrelated fields")
		assert(Schema.canonical(p)==original,"v7 migration mutated input")
		assert(Schema.canonical(assert(Schema.migrate(migrated,catalog)))==Schema.canonical(migrated))
	end)
	test("lesson ticks accept only known lessons marked true",function()
		local p=fresh(); p.lessons={flight=true,combat=true,hangar=true}; assert(Schema.validate(p,catalog))
		for _,bad in ipairs({{secret=true},{flight=false},{flight=1},{[1]=true}}) do local q=fresh(); q.lessons=bad; assert(not Schema.validate(q,catalog)) end
		local q=fresh(); q.lessons=nil; assert(not Schema.validate(q,catalog))
	end)
	test("v1 migration preserves exact value and unrelated fields",function()
		local p=fresh(); p.schemaVersion=1; p.prestige=nil; p.streams=nil; p.journal={}; p.operationIds=nil; p.operationSessions=nil; p.receiptIds=nil; p.paperMilli=1234567; p.xpMilli=98765
		p.settings.crosshairColor=nil; p.settings.crosshairSize=nil
		p.boosts.xpSeconds=10.25; p.extensions={custom={kept=true}}
		assert(catalog:get("pencil") and not p.ownership.pencil); p.ownership.pencil=true
		local ownership=Schema.canonical(p.ownership)
		local migrated=assert(Schema.migrate(p,catalog))
		assert(migrated.schemaVersion==Schema.VERSION and migrated.prestige==0 and migrated.paperMilli==1234567 and migrated.xpMilli==98765)
		assert(migrated.boosts.xpSeconds==0 and migrated.keptBoosts.xp_60==1 and migrated.extensions.custom.kept and p.schemaVersion==1)
		assert(migrated.ownership.pencil and Schema.canonical(migrated.ownership)==ownership)
		assert(Schema.canonical(p.ownership)==ownership,"migration mutated input ownership")
		assert(migrated.settings.crosshairColor=="blue" and migrated.settings.crosshairSize=="Medium" and Schema.validate(migrated,catalog))
		p.ownership=nil; assert(not Schema.migrate(p,catalog))
	end)
	test("v2 migration continues through crosshair and prestige defaults",function()
		local p=fresh(); p.schemaVersion=2; p.prestige=nil; p.journal={}; p.streams={}; p.operationIds=nil; p.operationSessions=nil; p.receiptIds=nil
		p.settings.crosshairColor=nil; p.settings.crosshairSize=nil
		local migrated=assert(Schema.migrate(p,catalog))
		assert(migrated.schemaVersion==Schema.VERSION and migrated.prestige==0 and migrated.settings.crosshairColor=="blue" and migrated.settings.crosshairSize=="Medium")
		assert(migrated.journal==nil and migrated.streams==nil and Schema.validate(migrated,catalog))
	end)
	test("malformed and future versions fail closed",function()
		local p=fresh(); p.schemaVersion=Schema.VERSION+1; assert(not Schema.migrate(p,catalog))
		p=fresh(); p.schemaVersion=Schema.VERSION-1; p.settings=nil; assert(not Schema.migrate(p,catalog))
		p=fresh(); p.paperMilli=-1; assert(not Schema.validate(p,catalog))
		p=fresh(); p.presets[5]=nil; assert(not Schema.validate(p,catalog))
		p=fresh(); p.injected=true; assert(not Schema.validate(p,catalog))
	end)
	test("nonfinite money, unsafe integers, keys, cycles, functions, Instances and metatables reject",function()
		for _,n in ipairs({0/0,math.huge,-math.huge,9007199254740992}) do local p=fresh(); p.xpMilli=n; assert(not Schema.validate(p,catalog)) end
		local cycle={}; cycle.self=cycle; assert(not Schema.copy(cycle))
		assert(not Schema.copy({[false]=true})); assert(not Schema.copy({[1.5]=true}))
		assert(not Schema.copy({[1]="x",[3]="z"})); assert(not Schema.copy({[1]="x",name="z"}))
		assert(not Schema.copy({callback=function() end})); assert(not Schema.copy(setmetatable({},{__index={}})))
		local object=Instance.new("Folder"); local copied=Schema.copy({object=object}); object:Destroy(); assert(not copied)
	end)
	test("depth, entries, bytes, strings and operation IDs are bounded",function()
		local root={}; local p=root; for _=1,Schema.MAX_DEPTH do p.next={}; p=p.next end; assert(not Schema.copy(root))
		local entries={}; for i=1,Schema.MAX_ENTRIES+1 do entries[i]=true end; assert(not Schema.copy(entries))
		local bytes={}; for i=1,60 do bytes[i]=string.rep("x",4000) end; assert(not Schema.copy(bytes)) -- 240,000 real bytes
		assert(not Schema.copy({value=string.rep("x",4097)}))
		p=fresh(); for i=1,require(Root.Generated.Server).profiles.session_id_history+1 do local token="session"..i;table.insert(p.operationSessions,token);p.operationIds[token]=1 end; assert(not Schema.validate(p,catalog))
	end)
	test("ownership and level gates validate every saved loadout with exact mount order",function()
		local p=fresh(); p.presets[1].loadout.weapon_mounts[1]="pencil"; assert(not Schema.validate(p,catalog))
		p=fresh(); table.insert(p.presets[1].loadout.weapon_mounts,false); assert(not Schema.validate(p,catalog))
		p=fresh(); p.ownership.invented=true; assert(not Schema.validate(p,catalog))
		local expensive
		for _,item in ipairs(catalog.weapons) do if item.min_level>1 then expensive=item; break end end
		-- An owned part flies at any level (early unlocks, shop plan 2026-10-18); an unowned one stays locked.
		assert(expensive); p=fresh(); p.presets[1].loadout.weapon_mounts[1]=expensive.id
		assert(not Schema.validate(p,catalog))
		p.ownership[expensive.id]=true; assert(Schema.validate(p,catalog))
	end)
	test("capacity tuning recovers only the affected preset and preserves the account",function()
		local p=fresh();p.xpMilli=60000000;p.paperMilli=1234567;p.ownership.eraser=true;p.ownership.rubber=true
		p.presets[2].name="Guided build";p.presets[2].loadout.weapon_mounts={"eraser",false,"rubber","rubber"}
		p.settings.music=.25;p.extensions={custom={kept=true}}
		local original=Schema.canonical(p)
		assert(not Schema.validate(p,catalog),"ordinary validation must still reject an over-capacity build")
		local recovered=assert(Schema.migrate(p,catalog));local expected=assert(Schema.copy(p))
		expected.presets[2].loadout.weapon_mounts={"eraser",false,"rubber",false} -- (one gun lighter, not the starter plane: Alan 2026-12-22)
		assert(Schema.canonical(recovered)==Schema.canonical(expected),"recovery changed unrelated progress")
		assert(Schema.canonical(p)==original,"recovery mutated the saved input")
		assert(Schema.canonical(assert(Schema.migrate(recovered,catalog)))==Schema.canonical(recovered),"recovery must be idempotent")
	end)
	test("Range recovery repairs capacity and weapon types while keeping legal unowned builds and names",function()
		local p=fresh(); p.rangeSlot=3; p.rangePresets[1].name="Old heavy guns"; p.rangePresets[2].name="Three old guns"
		p.rangePresets[1].loadout.weapon_mounts={"eraser",false,"rubber","rubber"}
		p.rangePresets[2].loadout.weapon_mounts={"pellet","staple","rubber",false}
		p.rangePresets[3].loadout.weapon_mounts[1]="eraser"; assert(not p.ownership.eraser)
		local original=Schema.canonical(p); local expected=assert(Schema.copy(p))
		expected.rangePresets[1].loadout.weapon_mounts={"eraser",false,"rubber",false}; expected.rangePresets[2].loadout=catalog:starterLoadout()
		assert(not Schema.validate(p,catalog))
		local recovered=assert(Schema.migrate(Schema.freeze(p),catalog))
		assert(Schema.canonical(recovered)==Schema.canonical(expected),"Range recovery changed unrelated fields")
		assert(Schema.canonical(p)==original,"Range recovery mutated input")
		assert(Schema.canonical(assert(Schema.migrate(recovered,catalog)))==Schema.canonical(recovered))
	end)
	test("Range recovery still rejects unknown parts and incompatible mounts",function()
		local p=fresh(); p.rangePresets[1].loadout.weapon_mounts[1]="invented"; assert(not Schema.migrate(p,catalog))
		p=fresh(); p.rangePresets[1].loadout.weapon_mounts[3]="pencil"; assert(not Schema.migrate(p,catalog))
	end)
	test("a saved third weapon type recovers only its preset and pending refold",function()
		local p=fresh();p.xpMilli=60000000;p.paperMilli=1234567;p.ownership.staple=true;p.ownership.rubber=true
		p.presets[2].name="Three old guns";p.presets[2].loadout.weapon_mounts={"pellet","staple","rubber",false}
		p.presets[3].loadout.weapon_mounts={"staple","pellet",false,false}
		p.qualification.count=2;p.qualification.history={first=true,second=true};p.statistics.matches=3;p.settings.music=.25;p.extensions={custom={kept=true}}
		p.refolds={pending={state="reserved",costMilli=require(Root.Generated.Gameplay).service.full_refold_paper*1000,
			loadout=assert(Schema.copy(p.presets[2].loadout)),fence={nonce="old",generation=1,sessionGeneration=1,actorId="pilot",lifeId="1",matchId="match",participationId="pilot",padId="desk"}}}
		local original=Schema.canonical(p);assert(not Schema.validate(p,catalog))
		local migrated=assert(Schema.migrate(p,catalog));local expected=assert(Schema.copy(p))
		expected.presets[2].loadout=catalog:starterLoadout();expected.refolds.pending.loadout=catalog:starterLoadout()
		assert(Schema.canonical(migrated)==Schema.canonical(expected) and Schema.canonical(p)==original)
		assert(Schema.canonical(Schema.migrate(migrated,catalog))==Schema.canonical(migrated))
	end)
	test("capacity recovery still rejects unknown parts, wrong mounts and unowned or locked presets",function()
		local p=fresh();p.presets[1].loadout.weapon_mounts[1]="invented";assert(not Schema.migrate(p,catalog))
		p=fresh();p.presets[1].loadout.weapon_mounts[3]="pencil";assert(not Schema.migrate(p,catalog))
		p=fresh();p.xpMilli=60000000;p.presets[1].loadout.weapon_mounts[1]="rubber";assert(not Schema.migrate(p,catalog))
		p=fresh();p.presets[1].loadout.weapon_mounts[1]="rubber";assert(not Schema.migrate(p,catalog))
		p.ownership.rubber=true;assert(Schema.migrate(p,catalog),"an owned part is legal at any level")
	end)
	test("settings agree with SessionProtocol and names reject invalid UTF8/control bytes",function()
		local p=fresh(); p.settings={sensitivity=0.2,sound=0,music=0.5,reducedShake=true,quality="Low",crosshairColor="blue",crosshairSize="Medium"}; assert(Schema.validate(p,catalog))
		p.settings.sensitivity=0.1; assert(not Schema.validate(p,catalog))
		p=fresh(); p.presets[1].name="bad\nname"; assert(not Schema.validate(p,catalog))
		p.presets[1].name=string.char(255); assert(not Schema.validate(p,catalog))
	end)
	test("economic view is narrow immutable and merges without changing unrelated state",function()
		local p=fresh(); p.extensions={nested={journal={inner={value=true}}}}
		p.version=1; p.operationIds.old=1;p.operationSessions={"old"}
		local view=Schema.economicView(p); assert(view.journal==nil and view.boosts==nil)
		assert(not pcall(function() view.ownership.fake=true end))
		local earned=assert(Economy.applyContribution(view,1,{paper=1,xp=2},"immutable"))
		Schema.mergeEconomic(p,earned.profile)
		assert(p.paperMilli==182 and p.xpMilli==1360 and p.operationIds.old==1 and p.extensions.nested.journal.inner.value)
	end)
	test("canonical identities distinguish types, payloads and delimiter-containing strings",function()
		assert(Schema.canonical({a="1"})~=Schema.canonical({a=1}))
		assert(Schema.canonical({a="b:c",d="e"})~=Schema.canonical({a="b",c="d:e"}))
		assert(Schema.canonical({a=1,b=2})==Schema.canonical({b=2,a=1}))
	end)
	test("a first match's stamp: checked to the field; old saves come up to 26 without one",function()
		local p=fresh(); p.firstMatch={day=20000,folds=3,deaths=0,device="tablet",lessons=true}
		assert(Schema.validate(p,catalog))
		for _,bad in ipairs({{day=1,folds=1,deaths=1,device="toaster",lessons=true},{day=1,folds=-1,deaths=1,device="pc",lessons=true},{day=1,folds=1,deaths=1,device="pc",lessons=1},
			{day=1,folds=1,deaths=1,device="pc",lessons=true,extra=1},{day=1.5,folds=1,deaths=1,device="pc",lessons=true},"x"}) do
			local q=fresh(); q.firstMatch=bad; assert(not Schema.validate(q,catalog))
		end
		local old=fresh(); old.schemaVersion=25
		local up=assert(Schema.migrate(Schema.freeze(old),catalog)); assert(up.schemaVersion==26 and up.firstMatch==nil and Schema.validate(up,catalog))
	end)
	return result
end
return Spec
